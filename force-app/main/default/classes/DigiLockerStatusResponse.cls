/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-15-2025
 * @last modified by  : Suyog Deshmukh
**/
public class DigiLockerStatusResponse {
    public Data data;
    public Integer status_code;
    public String message_code;
    public String message;
    public Boolean success;
    
    public class Data {
        public String error_description;
        public String status;
        public Boolean completed;
        public Boolean failed;
        public Boolean aadhaar_linked;
    }
}