public class SessionUser {
    public String objType {get;set;}
    public Id recordId {get;set;}
    public Map<String,String> mapOfParameters {get;set;}
    public DateTime startTime {get;set;}
    public String ipAddress {get;set;}
    public String userAgent {get;set;}
    public Boolean isVerified {get;set;}
    public Integer timeLimit {get;set;}
}