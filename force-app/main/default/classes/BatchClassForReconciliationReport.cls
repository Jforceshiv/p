/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-06-2026
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassForReconciliationReport implements Database.Batchable<sObject>, Schedulable,  Database.Stateful {

   public Map<Id,Id> mapOfAccountIdVsRecDataId = new Map<Id,Id>();

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchClassForReconciliationReport(), 200);
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {

        List<Reconciliation_Data__c> lstReconciliationData = [SELECT Id, Account__c FROM Reconciliation_Data__c];
        if(!lstReconciliationData.isEmpty()) {
            for(Reconciliation_Data__c recData : lstReconciliationData){
                mapOfAccountIdVsRecDataId.put(recData.Account__c,recData.Id);
            }
        }
        

        String query = 'SELECT Id,School__r.Name,Batch__r.Price_Book__c,Program__c,Scholarship_Application__r.Program_Scholarship__r.Discount__c,Scholarship_Application__r.Scholarship_Name__c, '+
                        '(SELECT id,Product__c,Product__r.isFullFee__c,Product__r.Product_Name__c,Subvention_Amount__c,Loan_Detail__r.Loan_Amount__c,Product__r.Pricing_Type__c FROM Opportunities WHERE Is_Re_Registered__c=false AND Product__r.isFullFee__c=true), '+
                        '(SELECT id, Payment_Type__c, Amount__c,Opportunity__r.Semester__c,Payment_Gateway_Name__c,Payment_Transaction_Mode__c,Amount_in_USD__c,Transaction_Date__c,Tax__c,Fee_Charges__c FROM Payments__r WHERE Payment_Status__c IN (\'Payment Made\',\'Payment Approved\')), '+
                        '(SELECT id,Refunded_Amount__c,Refund_Percentage__c,Type_of_Refund__c FROM Refund_Payments__r WHERE Refund_Status__c = \'Payment Refunded\' ), ' +
                        '(SELECT id,Share_Processed__c,Transaction_Type__c,Amount__c,Actual_Amount__c FROM SP_Payment_Transactions__r) '+
                        'FROM Account WHERE IsPersonAccount=true AND Service_Provider__r.Name != \'Testing Service Provider\'';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Account> lstAccounts) {
        System.debug('BatchClassForReconciliationReport - execute - Started-scope: ' + lstAccounts.size());
        System.debug('BatchClassForReconciliationReport - execute - mapOfAccountIdVsRecDataId Size: ' + mapOfAccountIdVsRecDataId.size());
        List<Reconciliation_Data__c> lstReconciliationData = ReconciliationReportHandler.getReconciliationData(lstAccounts);
        for(Reconciliation_Data__c recData : lstReconciliationData) {
            recData.Id = mapOfAccountIdVsRecDataId.containsKey(recData.Account__c) ? mapOfAccountIdVsRecDataId.get(recData.Account__c) : null;
        }
        System.debug('BatchClassForReconciliationReport - execute - Finished - Reconciliation Data Size: ' + lstReconciliationData.size());
        if(!lstReconciliationData.isEmpty()) {
            try{
                upsert lstReconciliationData;
            } catch(Exception e) {
                System.debug('Error updating Reconciliation Data: ' + e.getMessage());
            }
        }
    }
    public void finish(Database.BatchableContext BC) {
        // No post-processing required
    }
}