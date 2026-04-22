/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-15-2025
 * @last modified by  : Suyog Deshmukh
**/
public class DigiLockerListDocumentsResponse {
    public Data data;
    public Integer status_code;
    public String message_code;
    public String message;
    public Boolean success;
    
    public class Data {
        public List<Document> documents;
    }
    
    public class Document {
        public String file_id;
        public String name;
        public String doc_type;
        public Boolean downloaded;
        public String issuer;
        public String description;
    }
}