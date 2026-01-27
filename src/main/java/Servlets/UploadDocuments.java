package Servlets;

import java.io.IOException;
import java.io.OutputStreamWriter;
import java.io.StringWriter;
import java.io.Writer;
import java.nio.charset.Charset;
import java.util.Base64;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;

import org.w3c.dom.Document;
import org.w3c.dom.Element;

import com.ibm.as400.access.AS400;
import com.ibm.as400.access.IFSFile;
import com.ibm.as400.access.IFSFileInputStream;
import com.ibm.as400.access.IFSFileOutputStream;
import com.ibm.as400.access.ProgramCall;
import com.ibm.as400.access.ProgramParameter;

import db.As400Connection;

import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/UploadDocuments")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class UploadDocuments extends HttpServlet {

    private static final String IFS_BASE_PATH = "/home/NIKESHM/";
    private static final String RPG_PROGRAM = "/QSYS.LIB/NIKESHM1.LIB/BNK0030.PGM"; 

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        try {
            if (session == null) {
                response.sendRedirect("UploadDocuments.jsp");
                return;
            }

            String accountNumber = request.getParameter("accountNumber");
            Part aadhaarPart = request.getPart("aadhaar");
            Part photoPart = request.getPart("photo");

            if (accountNumber == null || accountNumber.isEmpty() ||
                aadhaarPart == null || photoPart == null) {
                throw new Exception("Missing input fields or files.");
            }

            String sessionId = session.getId();
            String inputXMLPath = IFS_BASE_PATH + "input_" + sessionId + ".xml";
            String outputXMLPath = IFS_BASE_PATH + "output_" + sessionId + ".xml";

            // 1️⃣ Connect to AS400
            AS400 system = getAS400System();

            // 2️⃣ Create input XML
            String xmlString = createAccountXML(accountNumber);
            writeXMLToIFS(system, xmlString, inputXMLPath);

            // 3️⃣ Call RPG program
            callRPGProgram(system, inputXMLPath, outputXMLPath);

            // 4️⃣ Parse response XML
            Response result = parseResponseXML(system, outputXMLPath);

            if ("1".equals(result.responseCode)) {
                // Response code 1 → Account does not exist, do not insert
                session.setAttribute("docUploadMsg", "❌ Account does not exist. eKYC process failed.");
                response.sendRedirect("UploadDocuments.jsp");
                return;
            }

            // Response code 0 → Success, proceed to insert
            String aadhaarBase64 = convertToBase64(aadhaarPart);
            String photoBase64 = convertToBase64(photoPart);

            insertIntoCustDoc(accountNumber, aadhaarBase64, photoBase64);

            session.setAttribute("docUploadMsg",
                    "✔ Your eKYC verification has been successfully completed. Thank you for verifying your details.");
            response.sendRedirect("UploadDocuments.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            if (session != null) {
                session.setAttribute("docUploadMsg", "❌ Error: " + e.getMessage());
            }
            try { response.sendRedirect("UploadDocuments.jsp"); } catch (Exception ignored) {}
        }
    }

    // -------------------- AS400 connection --------------------
private AS400 getAS400System() {
    String host = System.getProperty("AS400_HOST");
    String user = System.getProperty("AS400_USER");
    String password = System.getProperty("AS400_PASSWORD");

    if (host == null) host = System.getenv("AS400_HOST");
    if (user == null) user = System.getenv("AS400_USER");
    if (password == null) password = System.getenv("AS400_PASSWORD");

    if (host == null || user == null || password == null) {
        throw new RuntimeException("AS400 credentials missing");
    }

    return new AS400(host, user, password);
}
    // -------------------- Create XML --------------------
    private String createAccountXML(String accountNumber) throws Exception {
        DocumentBuilderFactory dbFactory = DocumentBuilderFactory.newInstance();
        DocumentBuilder dBuilder = dbFactory.newDocumentBuilder();
        Document doc = dBuilder.newDocument();

        Element root = doc.createElement("Client");
        doc.appendChild(root);

        Element accElem = doc.createElement("AccountNumber");
        accElem.appendChild(doc.createTextNode(accountNumber));
        root.appendChild(accElem);

        TransformerFactory transformerFactory = TransformerFactory.newInstance();
        Transformer transformer = transformerFactory.newTransformer();
        transformer.setOutputProperty(OutputKeys.INDENT, "yes");
        transformer.setOutputProperty(OutputKeys.ENCODING, "EBCDIC-CP-US");
        transformer.setOutputProperty(OutputKeys.STANDALONE, "no");

        StringWriter writer = new StringWriter();
        transformer.transform(new DOMSource(doc), new StreamResult(writer));
        return writer.toString();
    }

    // -------------------- Write XML to IFS --------------------
    private void writeXMLToIFS(AS400 system, String xmlData, String filePath) throws Exception {
        IFSFile file = new IFSFile(system, filePath);
        try (Writer writer = new OutputStreamWriter(
                new IFSFileOutputStream(file, IFSFileOutputStream.SHARE_ALL, false),
                Charset.forName("Cp037"))) {
            writer.write(xmlData);
            writer.flush();
            file.setCCSID(37);
        }
    }

    // -------------------- Call RPG program --------------------
    private void callRPGProgram(AS400 system, String inputPath, String outputPath) throws Exception {
        ProgramCall program = new ProgramCall(system);

        ProgramParameter[] params = new ProgramParameter[2];
        params[0] = new ProgramParameter((inputPath + "\0").getBytes("Cp037"));  // null-terminated
        params[1] = new ProgramParameter((outputPath + "\0").getBytes("Cp037")); // null-terminated

        program.setProgram(RPG_PROGRAM, params);

        if (!program.run()) {
            StringBuilder sb = new StringBuilder();
            for (com.ibm.as400.access.AS400Message msg : program.getMessageList()) {
                sb.append(msg.getText()).append(" | ");
            }
            throw new Exception("RPG Program call failed: " + sb.toString());
        }
    }

    // -------------------- Parse response XML --------------------
    private Response parseResponseXML(AS400 system, String filePath) throws Exception {
        IFSFile ifsFile = new IFSFile(system, filePath);
        if (!ifsFile.exists()) return new Response("1", "Response XML not found.");

        DocumentBuilderFactory dbFactory = DocumentBuilderFactory.newInstance();
        DocumentBuilder dBuilder = dbFactory.newDocumentBuilder();
        Document doc;
        try (var is = new IFSFileInputStream(ifsFile)) {
            doc = dBuilder.parse(is);
        }

        doc.getDocumentElement().normalize();
        Element root = doc.getDocumentElement();
        String responseCode = getTagValue(root, "responseCode");
        String responseMessage = getTagValue(root, "responseMessage");

        return new Response(responseCode, responseMessage);
    }

    private String getTagValue(Element element, String tagName) {
        Element el = (Element) element.getElementsByTagName(tagName).item(0);
        return (el != null) ? el.getTextContent() : "";
    }

    // -------------------- Convert file to Base64 --------------------
    private String convertToBase64(Part part) throws Exception {
        try (var input = part.getInputStream()) {
            byte[] bytes = input.readAllBytes();
            return Base64.getEncoder().encodeToString(bytes);
        }
    }

    // -------------------- Insert into AS400 table --------------------
    private void insertIntoCustDoc(String accountNumber, String aadhaarBase64, String photoBase64) throws Exception {
        String insertSQL = "INSERT INTO NIKESHM1.CUSTDOC (accountNo, docAadhaar, docPhoto) VALUES (?, ?, ?)";
        try (Connection conn = As400Connection.getConnection();
             PreparedStatement ps = conn.prepareStatement(insertSQL)) {
            ps.setString(1, accountNumber);
            ps.setString(2, aadhaarBase64);
            ps.setString(3, photoBase64);
            ps.executeUpdate();
        }
    }

    // -------------------- Response DTO --------------------
    private static class Response {
        String responseCode;
        String responseMessage;

        Response(String code, String msg) {
            this.responseCode = code;
            this.responseMessage = msg;
        }
    }
}
