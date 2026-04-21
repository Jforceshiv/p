/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-07-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class DownloadSPInvoiceHandler {

    /**
    * @description 
    * @author Hrithik Gupta | 12-16-2024 
    * @param recordId 
    * @return string 
    **/
    @AuraEnabled
    public static string getInvoiceLink(String recordId){
        try {
            
            Service_Provider_Invoice__c spInvoice = [SELECT Id,Invoice_Link__c FROM Service_Provider_Invoice__c WHERE Id=:recordId LIMIT 1];
            if(spInvoice.Invoice_Link__c != null){
                return spInvoice.Invoice_Link__c;
            }
            else{
                return null;
            }
        } catch (Exception e) {
            System.debug('error-->'+e.getMessage()+' lineNumber-->'+e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-07-2025 
    * @param recordId 
    * @return string 
    **/
    @AuraEnabled
    public static string getCreditNoteLink(String recordId){
        try {
            
            Service_Provider_Invoice__c spInvoice = [SELECT Id,	Credit_Note_Link__c FROM Service_Provider_Invoice__c WHERE Id=:recordId LIMIT 1];
            if(spInvoice.Credit_Note_Link__c != null){
                return spInvoice.Credit_Note_Link__c;
            }
            else{
                return null;
            }
        } catch (Exception e) {
            System.debug('error-->'+e.getMessage()+' lineNumber-->'+e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

}