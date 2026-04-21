/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-10-2025
 * @last modified by  : Hrithik Gupta
**/

@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class ServiceProviderInvoiceDetail {
   
    /**
    * @description 
    * @author Hrithik Gupta | 12-09-2024   
    * @param recordId 
    * @return Service_Provider_Invoice__c 
    **/
    @AuraEnabled
    public static Service_Provider_Invoice__c getServiceProviderInvoice(String recordId){
        if (recordId==null) {
            return null;
        }

        Service_Provider_Invoice__c serviceProviderInvoice = [SELECT Id,Name,Invoice_Number__c,Invoice_Date__c,Service_Provider__c FROM Service_Provider_Invoice__c WHERE Id=:recordId LIMIT 1];
        return serviceProviderInvoice;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-07-2025 
    * @param recordId 
    * @return Service_Provider_Invoice__c 
    **/
    @AuraEnabled
    public static Service_Provider_Invoice__c getServiceProviderCreditNote(String recordId){
        if (recordId==null) {
            return null;
        }

        Service_Provider_Invoice__c serviceProviderInvoice = [SELECT Id,Name,Credit_Note_Number__c,Credit_Note_Date__c,Service_Provider__c,Is_Credit_Note_Applicable__c FROM Service_Provider_Invoice__c WHERE Id=:recordId LIMIT 1];
        return serviceProviderInvoice;
    }

    @AuraEnabled
    public static Boolean checkCreditNoteApplicable(String recordId){
        Service_Provider_Invoice__c serviceProviderInvoice = [SELECT Id,Is_Credit_Note_Applicable__c FROM Service_Provider_Invoice__c WHERE Id=:recordId LIMIT 1];
        return serviceProviderInvoice.Is_Credit_Note_Applicable__c;
    }
}