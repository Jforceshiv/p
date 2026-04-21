/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-24-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class UploadDocument {

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param recordId 
    * @param objectName 
    * @return List<DocumentObject> 
    **/
    @AuraEnabled
    public static List<DocumentObject> getDocumentList(String recordId, String objectName) {
        List<DocumentObject> lstDocumentObject = new List<DocumentObject>();
        List<Document__c> lstDoc = new List<Document__c>();
        if (objectName == 'Lead') {
            lstDoc = [SELECT Id, Document_Name__c, Status__c, Document_Url__c FROM Document__c WHERE Lead__c = :recordId AND Status__c != 'Document Approved' ];
        } else if(objectName == 'OnBoarding') {
            lstDoc = [SELECT Id, Document_Url__c, Document_Name__c, Status__c,Reason__c FROM Document__c WHERE Service_Provider_Onboarding__c = :recordId ];
        }
        if (lstDoc.size() > 0) {
            for (Document__c objDoc : lstDoc) {
                DocumentObject documentObject = new DocumentObject();
                documentObject.DocumentId = objDoc.Id;
                documentObject.DocumentName = objDoc.Document_Name__c;
                documentObject.DocumentStatus = getDocumentStatus(objDoc.Status__c);
                documentObject.DocumentReason = objDoc.Reason__c;
                documentObject.isUploadDocumentAvailable = getIsDocumentAvailabelToUpload(documentObject.DocumentStatus);
                documentObject.DocumentUrl = objDoc.Document_Url__c;
                lstDocumentObject.add(documentObject);
            }
        }
        system.debug(lstDocumentObject);
        return lstDocumentObject;
    }

    // @AuraEnabled
    // public static string uploadFiles(Map<String, Object> filesUploaded){
    //     try {
    //         system.debug('uploadFiles --> ');
    //         FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(JSON.serialize(filesUploaded) , FileUploadWrapper.class);
    //         GoogleCloudStorageBucketController.upload(fileUpload);
    //         // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
    //         // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
    //         // update new Document__c(Id= fileUpload.recordId, Document_Url__c = url, Status__c = 'Document Submitted');
    //         return 'true';
    //     } catch (Exception e) {
    //        System.debug(e.getMessage() + '---' + e.getLineNumber());
    //        throw new AuraHandledException(e.getMessage() + '---' + e.getLineNumber());
    //     }
    //     // return 'false';

    // }
    
    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param filesUploaded 
    * @return string 
    **/
    @AuraEnabled
    public static string uploadFiles(Map<String, Object> filesUploaded){
        try {
            system.debug('uploadFiles --> ');
            FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(JSON.serialize(filesUploaded) , FileUploadWrapper.class);
            UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
            String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
            update new Document__c(Id= fileUpload.recordId, Document_Url__c = url, Status__c = 'Document Submitted');
            return 'true';
        } catch (Exception e) {
           System.debug(e.getMessage() + '---' + e.getLineNumber());
           throw new AuraHandledException(e.getMessage() + '---' + e.getLineNumber());
        }
        // return 'false';

    }

    /**
    * @description to get Servic Provider Onboarding record
    * @author @BK | 08-05-2024 
    * @param string serviceProviderOnboardingId
    * @return Service_Provider_Onboarding__c 
    **/
    @AuraEnabled
    public static Service_Provider_Onboarding__c getServiceProviderOnboaring(String serviceProviderOnboardingId){
        try {
            return [SELECT id,Document_Status__c FROM Service_Provider_Onboarding__c WHERE Id=:serviceProviderOnboardingId LIMIT 1];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description to update Submitted/re-submitted status on Servic Provider Onboarding record
    * @author @BK | 08-05-2024 
    * @param String recordId
    * @return Boolean 
    **/
    @AuraEnabled
    public static Boolean updateStatus(String recordId, String documentStatus){
        try {
            Service_Provider_Onboarding__c sopRecord = new Service_Provider_Onboarding__c(
                Id = recordId,
                Document_Status__c = documentStatus);
            update sopRecord;

            return true;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param status 
    * @return string 
    **/
    public static string getDocumentStatus(string status) {
        switch on status {
            when null, 'Document Created' {
               return 'Document not submitted';
            }
            when else {
                return status;
            }
         }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param status 
    * @return Boolean 
    **/
    public static Boolean getIsDocumentAvailabelToUpload(string status) {
        switch on status {
            when 'Document not submitted', 'Document Rejected' {
               return true;
            }
            when else {
                return false;
            }
         }
    }
    

    public class RelatedFile {
        public String pathOnClient;
        public String title;
        public Blob versionData;
    }

    public class DocumentObject {
        public @auraEnabled string DocumentName;
        public @auraEnabled string DocumentStatus;
        public @auraEnabled string DocumentUrl;
        public @auraEnabled string DocumentId;
        public @auraEnabled string DocumentReason;
        public @auraEnabled boolean isUploadDocumentAvailable;

        public DocumentObject() {
            this.DocumentName = '';
            this.DocumentStatus = '';
            this.DocumentUrl = '';
            this.DocumentId = '';
            this.DocumentReason = '';
            this.isUploadDocumentAvailable = false;
        }
    }

}