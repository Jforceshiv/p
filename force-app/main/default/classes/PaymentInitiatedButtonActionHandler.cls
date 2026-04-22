/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-04-2025
 * @last modified by  : @BK
**/
public without sharing class PaymentInitiatedButtonActionHandler {

    @AuraEnabled
    public static void callPaymentCheckBatchClass(String payInitiatedId){
        try {
            Map<String, Payment_Initiated__c> paymentMap = new Map<String, Payment_Initiated__c>();
            List<Payment_Initiated__c> lstPaymentInitiated = [SELECT Merchant_Track_Id__c, CreatedDate, Payment_Gateway_Name__c, Order_Id__c, Lead__c, Lead__r.Batch__c, Account__c, Account__r.Batch__c, Additional_param1__c, Additional_param2__c, Lead__r.Batch__r.Paytm_KEY__c, Lead__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Paytm_KEY__c FROM Payment_Initiated__c WHERE Id = :payInitiatedId LIMIT 1 ];
            if (lstPaymentInitiated.size() > 0) {
                for (Payment_Initiated__c objPayInitiated : lstPaymentInitiated) {
                    paymentMap.put(objPayInitiated.Merchant_Track_Id__c, objPayInitiated);
                }

                PaymentCheckHandler handler = new PaymentCheckHandler();
                handler.processPayments(paymentMap);
            }

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}