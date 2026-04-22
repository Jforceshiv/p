/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-15-2025
 * @last modified by  : Suyog Deshmukh
**/
public class DigiLockerDocumentResponse {
    public DataWrapper data;
    public Integer status_code;
    public Boolean success;
    public String message;
    public String message_code;
    
    public class DataWrapper {
        public String download_url;
        public String mime_type;
    }
}