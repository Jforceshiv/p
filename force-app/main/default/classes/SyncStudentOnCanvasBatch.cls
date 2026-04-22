/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 04-21-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class SyncStudentOnCanvasBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    
    public void execute(SchedulableContext sc) {
        // Schedule the batch job
        Database.executeBatch(new SyncStudentOnCanvasBatch(), 200);
    }
    
    
    /**
     * @description
     * @author @BK | 16-05-2025
     * @param bc
     * @return Database.QueryLocator
     **/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<String> paymentStatus = new List<String>{'Payment Made','Payment Approved'};
        // Query the records you need to process
        return Database.getQueryLocator('SELECT Id, AccountId FROM Opportunity '+
            'WHERE School__r.Sync_with_Canvas_LMS__c=true AND Account.Admission_Status__c=\'Confirmed\' AND '+
            'StageName=\'Closed Won\' AND Account.Application_Confirmation_Number__c!=null AND Student_Synced__c=false AND ((Account.School_Email_Id__c!=null AND Semester__c = \'1\' AND Account.VIT_Registration_Number__c!=null) OR (Semester__c != \'1\')) ');
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> lstOpportunities) {
        Set<Id> accountIds = new Set<Id>();
        for (Opportunity objOpp : lstOpportunities) {
            accountIds.add(objOpp.AccountId);
        }
        if(!accountIds.isEmpty()) {
            SyncStudentOnCanvasHandler.syncStudentOnCanvas(accountIds);
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch process is complete.');
    }
}