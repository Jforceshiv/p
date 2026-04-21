/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-19-2024
 * @last modified by  : Suyog Deshmukh
**/

public class BatchClassForSendingPaymentFromSFDCToVIT implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    private static final String schoolName = 'VIT';

    public void execute(SchedulableContext sc) {
        BatchClassForSendingPaymentFromSFDCToVIT b = new BatchClassForSendingPaymentFromSFDCToVIT();
        Database.executebatch(b, 200);
    }

    public Database.QueryLocator start(Database.BatchableContext bc) { 
        System.debug('BatchClassForSendingPaymentFromSFDCToVIT Batch Class Started');
        String query = 'SELECT Id, Amount__c, Actual_Payment_Amount__c,Transaction_ID__c, Merchant_Track_Id__c, Online_Payment_Id__c, Payment_Transaction_Mode__c, Account__r.Name, Account__r.Application_Confirmation_Number__c, Account__r.Batch__r.Admission_Session_Year__c, Account__r.Batch__r.Admission_Session_Month__c, Account__r.Date_of_Birth__c, Account__r.Gender__c, Account__r.PersonEmail, Account__r.PersonMobilePhone, Account__r.Program__r.Program_Name_as_Per_Admission_Team__c, Is_Payment_Sync_with_School__c  FROM Payment__c WHERE Amount__c > 1 AND Opportunity__c != null AND Account__c != null AND Payment_Status__c = \'Payment Approved\' AND Is_Payment_Sync_with_School__c = false AND Account__r.Admission_Status__c = \'Confirmed\' AND Account__r.School__r.Name = :schoolName LIMIT 9999';
        if (test.isRunningTest()) {
            query = 'SELECT Id, Amount__c, Actual_Payment_Amount__c,Transaction_ID__c, Merchant_Track_Id__c, Online_Payment_Id__c, Payment_Transaction_Mode__c, Account__r.Name, Account__r.Application_Confirmation_Number__c, Account__r.Batch__r.Admission_Session_Year__c, Account__r.Batch__r.Admission_Session_Month__c, Account__r.Date_of_Birth__c, Account__r.Gender__c, Account__r.PersonEmail, Account__r.PersonMobilePhone, Account__r.Program__r.Program_Name_as_Per_Admission_Team__c, Is_Payment_Sync_with_School__c  FROM Payment__c';

        }
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Payment__c> lstPayToUpdate = new List<Payment__c>();

        Map<String , SyncPaymentWithVITWebServiceHandler.PaymentRelatedDetialsWrapper> mapOfMerchIdVsPaymentRelatedDetails = new Map<String, SyncPaymentWithVITWebServiceHandler.PaymentRelatedDetialsWrapper>();
        for (SObject obj : scope) {
            Payment__c objPayment = (Payment__c) obj;
            SyncPaymentWithVITWebServiceHandler.PaymentRelatedDetialsWrapper objPaymentRelatedDetialsWrapper = mapOfMerchIdVsPaymentRelatedDetails.containsKey(objPayment.Merchant_Track_Id__c) ? mapOfMerchIdVsPaymentRelatedDetails.get(objPayment.Merchant_Track_Id__c) : new SyncPaymentWithVITWebServiceHandler.PaymentRelatedDetialsWrapper();
            objPaymentRelatedDetialsWrapper.objPayment = objPayment;
            objPaymentRelatedDetialsWrapper.actualPaymentAmount = objPaymentRelatedDetialsWrapper.actualPaymentAmount > 0 ? objPaymentRelatedDetialsWrapper.actualPaymentAmount : objPayment.Actual_Payment_Amount__c;
            objPaymentRelatedDetialsWrapper.totalPaymentAmount = objPaymentRelatedDetialsWrapper.totalPaymentAmount + objPayment.Amount__c;
            objPaymentRelatedDetialsWrapper.setOfPayIds.add(objPayment.Id);
            mapOfMerchIdVsPaymentRelatedDetails.put(objPayment.Merchant_Track_Id__c, objPaymentRelatedDetialsWrapper);
        }

        for (String merchId : mapOfMerchIdVsPaymentRelatedDetails.keySet()) {
            SyncPaymentWithVITWebServiceHandler.PaymentRelatedDetialsWrapper objPaymentRelatedDetialsWrapper = mapOfMerchIdVsPaymentRelatedDetails.get(merchId);
            Boolean isPaymentSyncSucceed = SyncPaymentWithVITWebServiceHandler.handleHttpRespectToSyncWithVIT(objPaymentRelatedDetialsWrapper.objPayment, objPaymentRelatedDetialsWrapper.totalPaymentAmount);
            if (isPaymentSyncSucceed) {
                for (Id payId : objPaymentRelatedDetialsWrapper.setOfPayIds) {
                    lstPayToUpdate.add(new Payment__c(Id = payId, Is_Payment_Sync_with_School__c = true));
                }
            }
        }

        if (lstPayToUpdate.size() > 0) {
            update lstPayToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finished ==>');
    }
    
}