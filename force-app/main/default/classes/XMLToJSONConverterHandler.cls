/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-06-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class XMLToJSONConverterHandler {

    // Method to convert XML to JSON
    public static String convertXmlToJson(String xmlString) {
        // Parse the XML string
        Dom.Document doc = new Dom.Document();
        doc.load(xmlString);

        // Get the root XML node
        Dom.XMLNode root = doc.getRootElement();

        // Convert XML node to JSON map
        Map<String, Object> jsonMap = processXmlNode(root);

        // Convert the map to a JSON string
        return JSON.serializePretty(jsonMap);
    }

    // Helper method to process each XML node and convert to a map structure
    public static Map<String, Object> processXmlNode(Dom.XMLNode node) {
        Map<String, Object> jsonMap = new Map<String, Object>();

        // Get child elements
        for (Dom.XMLNode child : node.getChildElements()) {
            if (child.getChildElements().size() > 0) {
                // Recursive call if there are nested elements
                jsonMap.put(child.getName(), processXmlNode(child));
            } else {
                // Put value if it's a leaf node (no children)
                jsonMap.put(child.getName(), child.getText());
            }
        }

        return jsonMap;
    }
}