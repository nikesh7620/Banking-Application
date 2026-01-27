package Servlets;

import java.io.IOException;
import java.io.StringWriter;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;

import org.w3c.dom.Document;
import org.w3c.dom.Element;

import utils.AccountXMLWriter;

@WebServlet("/CreateAccount")
public class CreateAccount extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        try {
            // ===============================
            // 1. Build XML for RPG BANK02
            // ===============================
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            DocumentBuilder builder = factory.newDocumentBuilder();
            Document doc = builder.newDocument();

            Element accountDataElement = doc.createElement("accountData");
            doc.appendChild(accountDataElement);

            // pgmname
            Element pgmElement = doc.createElement("pgmname");
            pgmElement.appendChild(doc.createTextNode("add")); // add new account
            accountDataElement.appendChild(pgmElement);

            // Fields
            String[] fields = { "userPassword", "email", "mobile", "aadhaar" };
            for (String field : fields) {
                Element elem = doc.createElement(field);
                String value = request.getParameter(field);
                if (value != null && !value.trim().isEmpty()) {
                    elem.appendChild(doc.createTextNode(value));
                }
                accountDataElement.appendChild(elem);
            }

            // ===============================
            // 2. Transform XML to String
            // ===============================
            TransformerFactory transformerFactory = TransformerFactory.newInstance();
            Transformer transformer = transformerFactory.newTransformer();
            transformer.setOutputProperty(OutputKeys.INDENT, "yes");
            transformer.setOutputProperty(OutputKeys.ENCODING, "EBCDIC-CP-US");
            transformer.setOutputProperty(OutputKeys.STANDALONE, "no");

            StringWriter writer = new StringWriter();
            transformer.transform(new DOMSource(doc), new StreamResult(writer));
            String xmlString = writer.toString();

            // ===============================
            // 3. Generate file paths per session
            // ===============================
            String sessionId = session.getId();
            String xmlFileName = "/home/NIKESHM/createAccountInp_" + sessionId + ".xml";
            String responseFileName = "/home/NIKESHM/createAccountOut_" + sessionId + ".xml";

            // ===============================
            // 4. Write XML & Call RPG program BANK02
            // ===============================
            AccountXMLWriter.writeOrderToIFS(xmlString, xmlFileName);
            AccountXMLWriter.callRPGProgram(xmlFileName, responseFileName);

            // ===============================
            // 5. Read response
            // ===============================
            Map<String, String> resultMsg = AccountXMLWriter.readResponseFromIFS(responseFileName);

            // ===============================
            // 6. Store response messages in session
            // ===============================
            session.setAttribute("responseMessage", resultMsg.get("responseMessage"));
            session.setAttribute("responseCode", resultMsg.get("responseCode"));

            // ===============================
            // 7. Retain or clear form fields
            // ===============================
            if ("1".equals(resultMsg.get("responseCode"))) { // ERROR: retain fields
                for (String field : fields) {
                    String value = request.getParameter(field);
                    if (value != null) session.setAttribute(field, value);
                }
            } else { // SUCCESS: clear all fields
                for (String field : fields) {
                    session.removeAttribute(field);
                }
            }

        } catch (ParserConfigurationException | TransformerException e) {
            e.printStackTrace();
            session.setAttribute("responseMessage", "✖ Error: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("responseMessage", "✖ Unexpected Error: " + e.getMessage());
        }

        // ===============================
        // 8. Redirect back to CreateAccount.jsp
        // ===============================
        response.sendRedirect("CreateAccount.jsp");
    }
}
