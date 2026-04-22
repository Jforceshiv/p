/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-15-2025
 * @last modified by  : Suyog Deshmukh
**/
public class DigiLockerResponse {
    public Data data;
    public Integer status_code;
    public String message_code;
    public String message;
    public Boolean success;
    
    public class Data {
        public String client_id;
        public String token;
        public String url;
        public Decimal expiry_seconds;
    }
}