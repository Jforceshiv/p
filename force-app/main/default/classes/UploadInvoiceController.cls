/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-10-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class UploadInvoiceController {

    @AuraEnabled(Cacheable = true) 
    public static List<Service_Provider_Invoice__c> getInvoiceDetails(String invoiceId){
        List<Service_Provider_Invoice__c> lstAEPInvoice = new List<Service_Provider_Invoice__c>();
        try {
            lstAEPInvoice = [SELECT Id, Service_Provider__c, SP_Payment_Share__c, Invoice_Date__c, Amount__c, Invoice_Number__c, Payment_Month__c, Invoice_Link__c, Payment_Year__c, Status__c, Service_Provider__r.Name,Is_Credit_Note_Applicable__c,Credit_Note_Link__c,Credit_Note_Date__c,Credit_Note_Number__c FROM Service_Provider_Invoice__c  WHERE Id =: invoiceId LIMIT 1]; 
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return lstAEPInvoice;
    }

    @AuraEnabled
    public static String uploadFile(String filesUploaded,String type){
        try {
            system.debug('uploadFiles --> ' + filesUploaded);
            FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(filesUploaded , FileUploadWrapper.class);
            fileUpload.folderName = 'Invoice';
            String url =  GoogleCloudStorageBucketController.upload(fileUpload);
            System.debug('url-->'+url);
            if (url != 'NOT OK' && type == 'invoiceLink') {
                update new Service_Provider_Invoice__c(Id= fileUpload.recordId, Invoice_Link__c = url, Status__c = 'Submitted');
                return 'true';
            }else if(url != 'NOT OK' && type == 'creditNote'){
                update new Service_Provider_Invoice__c(Id= fileUpload.recordId, Credit_Note_Link__c = url);
                return 'true';
            }  else {
                return 'kindly try again';
            }
        } catch (Exception e) {
           System.debug(e.getMessage() + '---' + e.getLineNumber());
           throw new AuraHandledException(e.getMessage() + '---' + e.getLineNumber());
        }
    }

    @AuraEnabled
    public static Boolean updateInvoice(String invoiceId, String invoiceLink, Boolean isInvoice){
        try {
            list<Service_Provider_Invoice__c> lstInvoice = [SELECT id,Invoice_Link__c,Status__c FROM Service_Provider_Invoice__c WHERE id=:invoiceId LIMIT 1];
            if(lstInvoice.size() > 0) {
                lstInvoice[0].Invoice_Link__c = invoiceLink;
                lstInvoice[0].Status__c = 'Submitted';
                update lstInvoice;
                return true;
            } 
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return false;
    }


}