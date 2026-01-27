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

import utils.XMLWriter;

@WebServlet("/RegistrationForm")
public class RegistrationForm extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        try {
            // ===============================
            // 1. Build XML
            // ===============================
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            DocumentBuilder builder = factory.newDocumentBuilder();
            Document doc = builder.newDocument();

            Element regDataElement = doc.createElement("registrationData");
            doc.appendChild(regDataElement);

            if (request.getParameter("pgmname") != null) {

                // pgmname
                Element pgmElement = doc.createElement("pgmname");
                pgmElement.appendChild(doc.createTextNode(request.getParameter("pgmname")));
                regDataElement.appendChild(pgmElement);

                // Name
                Element nameElem = doc.createElement("Name");
                nameElem.appendChild(doc.createTextNode(request.getParameter("Name")));
                regDataElement.appendChild(nameElem);

                // dob
                Element dobElem = doc.createElement("dob");
                dobElem.appendChild(doc.createTextNode(request.getParameter("dob")));
                regDataElement.appendChild(dobElem);

                // Mobnbr (after dob)
                String mob = request.getParameter("Mobnbr");
                String cc = request.getParameter("countryCode");
                Element mobElem = doc.createElement("Mobnbr");
                if (mob != null && cc != null) {
                    mobElem.appendChild(doc.createTextNode(cc + "-" + mob));
                }
                regDataElement.appendChild(mobElem);

                // Remaining fields (order matters)
                String[] fields = {
                    "email", "gender", "address1", "address2", "address3",
                    "pincode", "country", "state", "city",
                    "accType", "currency", "idType", "idNumber"
                };

                for (String field : fields) {
                    Element elem = doc.createElement(field);
                    String value = request.getParameter(field);

                    // Special handling for currency
                    if ("currency".equals(field)) {
                        String otherCurrency = request.getParameter("otherCurrency");
                        if (otherCurrency != null && !otherCurrency.trim().isEmpty()) {
                            value = otherCurrency; // override currency with otherCurrency
                        }
                    }

                    if (value != null && !value.trim().isEmpty()) {
                        elem.appendChild(doc.createTextNode(value));
                    }
                    regDataElement.appendChild(elem);
                }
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
            String xmlFileName = "/home/NIKESHM/bankInp_" + sessionId + ".xml";
            String responseFileName = "/home/NIKESHM/bankOut_" + sessionId + ".xml";

            // ===============================
            // 4. Write XML & Call RPG program
            // ===============================
            XMLWriter.writeOrderToIFS(xmlString, xmlFileName);
            XMLWriter.callRPGProgram(xmlFileName, responseFileName);

            // ===============================
            // 5. Read response
            // ===============================
            Map<String, String> resultMsg = XMLWriter.readResponseFromIFS(responseFileName);

            // ===============================
            // 6. Store response messages in session
            // ===============================
            session.setAttribute("responseMessage", resultMsg.get("responseMessage"));
            session.setAttribute("responseCode", resultMsg.get("responseCode"));

            // ===============================
            // 7. Retain or clear form fields
            // ===============================
            if ("1".equals(resultMsg.get("responseCode"))) { // ERROR: retain fields
                String[] storeFields = {
                    "Name", "dob", "countryCode", "Mobnbr", "email", "gender",
                    "address1", "address2", "address3", "pincode", "country", "state", "city",
                    "accType", "currency", "otherCurrency", "idType", "idNumber"
                };

                for (String field : storeFields) {
                    String value = request.getParameter(field);

                    // Fallback: if request param is empty, try RPG response
                    if (value == null || value.trim().isEmpty()) {
                        value = resultMsg.getOrDefault(field, "");
                    }

                    // Special fix for state/city: if both request param and RPG response are empty, retain previous session
                    if ((value == null || value.trim().isEmpty()) && (field.equals("state") || field.equals("city"))) {
                        value = (String) session.getAttribute(field); // retain previous selection
                    }

                    if (value != null) {
                        session.setAttribute(field, value);
                    }
                }

            } else { // SUCCESS: clear all fields
                String[] removeFields = {
                    "Name", "dob", "countryCode", "Mobnbr", "email", "gender",
                    "address1", "address2", "address3", "pincode", "country", "state", "city",
                    "accType", "currency", "otherCurrency", "idType", "idNumber"
                };

                for (String field : removeFields) {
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
        // 8. Redirect back to form
        // ===============================
        response.sendRedirect(request.getParameter("redirectPage"));
    }
}