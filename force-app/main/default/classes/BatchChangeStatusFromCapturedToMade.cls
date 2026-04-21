/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-29-2025
 * @last modified by  : Suyog Deshmukh
**/
public class BatchChangeStatusFromCapturedToMade implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable, Database.Stateful{
    List<String> lstError = new List<String>();

    public void execute(SchedulableContext sc) {
        BatchChangeStatusFromCapturedToMade b = new BatchChangeStatusFromCapturedToMade();
        Database.executebatch(b, 10);
    }

    public Database.QueryLocator start(Database.BatchableContext batchableContext) { 
        System.debug('BatchChangeStatusFromCapturedToMade Batch Class Started');
        String query = 'SELECT Id, Payment_Status__c, Lead__c, Lead__r.IsConverted, Lead__r.ConvertedOpportunityId, Lead__r.ConvertedAccountId FROM Payment__c WHERE Payment_Status__c = \'Payment Captured\' AND (Lead__c != null OR Account__c != null)';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext batchableContext, List<SObject> scope) {
        
        for(SObject obj : scope){
            Payment__c objPay = (Payment__c)obj;
            if (objpay.Lead__c != null && objpay.Lead__r.IsConverted && objpay.Lead__r.ConvertedOpportunityId != null && objpay.Lead__r.ConvertedAccountId != null) {
                objpay.Lead__c = null;
                objpay.Opportunity__c = objpay.Lead__r.ConvertedOpportunityId;
                objpay.Account__c = objpay.Lead__r.ConvertedAccountId;
            }
            objPay.Payment_Status__c = 'Payment Made';
            try {
                update objPay;
            } catch (Exception e) {
                System.debug('Error while creating records-->'+e.getMessage());
                lstError.add(objPay.Id + ' - ' + e.getMessage());
            }
        }
    }
    
    public void finish(Database.BatchableContext batchableContext) {
        if (lstError.size() > 0) {
            SendEmailHandler.sendErrorEmailToSFDCDeveloper('Failed to change status to Made from Captured', String.join(lstError, '\n'));
        }
    }
}