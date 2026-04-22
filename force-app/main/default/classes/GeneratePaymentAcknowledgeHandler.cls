/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 09-10-2024
 * @last modified by  : Hrithik Gupta
**/
public without sharing class GeneratePaymentAcknowledgeHandler {

    /**
    * @description get the merchant id related to record Id
    * @author Hrithik Gupta | 09-10-2024 
    * @param recordId 
    * @return String 
    **/
    @AuraEnabled
    public static String getMerchantId(Id recordId){
        List<Payment__c> lstPayment = [SELECT Id,Merchant_Track_Id__c FROM Payment__c WHERE Service_Provider_Onboarding__c =: recordId LIMIT 1];
        System.debug('lstPayment--> '+lstPayment);
        if(lstPayment.size()>0){
            System.debug('Merchant_Track_Id__c--> '+lstPayment[0].Merchant_Track_Id__c);
            return lstPayment[0].Merchant_Track_Id__c;
        }
        return null;
    }

}