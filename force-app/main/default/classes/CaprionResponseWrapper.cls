public class CaprionResponseWrapper {
    public Integer success;
    public String message;
    public String checksum;
    public CaprionDataWrapper data;
    
    public static CaprionResponseWrapper parse(String json) {
        return (CaprionResponseWrapper) System.JSON.deserialize(json, CaprionResponseWrapper.class);
    }
    
    public class CaprionDataWrapper {
        public String application_id;
        public String applicant_id;
    }
}