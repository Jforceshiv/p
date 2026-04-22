/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-28-2025
 * @last modified by  : Suyog Deshmukh
**/
public class FileUploadWrapper {
    public String pathOnClient {get;set;}
    public String title {get;set;}
    public Blob versionData {get;set;}
    public Id recordId {get;set;}
    public String folderName {get;set;}
    public Boolean checkIfDocumentIsMarkedAsProvisional {get;set;}
    public String documentBaseURL {get;set;}
    public String referenceNumber {get;set;}

}