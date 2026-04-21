/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-28-2025
 * @last modified by  : Suyog Deshmukh
**/
public class DigiLockerRequest {
    public Data data;
    
    public class Data {
        public PrefillOptions prefill_options;
        public Integer expiry_minutes;
        public Boolean send_sms;
        public Boolean send_email;
        public Boolean verify_phone;
        public Boolean verify_email;
        public Boolean signup_flow;
        public String redirect_url;
        public String state;
        public String logo_url;
    }
    
    public class PrefillOptions {
        public String full_name;
        public String mobile_number;
        public String user_email;
    }
}