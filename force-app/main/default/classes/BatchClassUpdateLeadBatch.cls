/**
 * @description       : Update Lead to an active Batch if their current Batch is inactive
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 11-04-2025
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassUpdateLeadBatch implements Database.Batchable<sObject>, Database.Stateful,Schedulable {
    
    public Map<Id,Batch__c> mapOfActiveBatches = new Map<Id,Batch__c>(); 
    public List<String> errorMessages = new List<String>(); 

    public Database.QueryLocator start(Database.BatchableContext bc){
        String leadQuery = 'SELECT Id,Program__c,Batch__c FROM Lead WHERE Batch__c != null AND Batch__r.Is_Active__c = false AND Batch__r.Is_Visible_On_Landing_Page__c = false AND IsConverted = false';
        mapOfActiveBatches = getActiveBatchesMap();
        return Database.getQueryLocator(leadQuery);
    }

     public void execute(SchedulableContext sc) {
        BatchClassUpdateLeadBatch b = new BatchClassUpdateLeadBatch();
        Database.executeBatch(b, 20);
    }

    public void execute(Database.BatchableContext bc, List<Lead> scope){

        List<Lead> lstLeadsToUpdate = new List<Lead>();
        for(Lead leadObj : scope){
            Id progId = leadObj.Program__c;
            if (progId == null) {continue;}
            if(mapOfActiveBatches.containsKey(progId)){
                Batch__c activeBatch = mapOfActiveBatches.get(progId);
                if (leadObj.Batch__c == null || leadObj.Batch__c != activeBatch.Id){
                    lstLeadsToUpdate.add(new Lead(Id = leadObj.Id, Batch__c = activeBatch.Id));
                }
            }
        }

        if (!lstLeadsToUpdate.isEmpty()) {
            try{
                updateLeads(lstLeadsToUpdate);
            } catch (Exception e) {
                errorMessages.add('Catch execute, Error updating Leads to active Batch: ' + e.getMessage());
            }
        }
    }

    private Map<Id,Batch__c> getActiveBatchesMap(){
        Map<Id,Batch__c> activeBatchesMap = new Map<Id,Batch__c>();
        List<Batch__c> lstOfActiveBatches= [SELECT Id,Program__c FROM Batch__c WHERE Is_Active__c = true AND Is_Visible_On_Landing_Page__c = true];

        for(Batch__c batchObj : lstOfActiveBatches){
            if(batchObj.Program__c != null){
                activeBatchesMap.put(batchObj.Program__c, batchObj);
            }
        }
        return activeBatchesMap;
    }

    public void updateLeads(List<Lead> leadsToUpdate){
        try{
            Database.SaveResult[] results = Database.update(leadsToUpdate, false);
            for (Integer i = 0; i < results.size(); i++) {
                Database.SaveResult sr = results[i];
                if (!sr.isSuccess()) { 
                    Integer count = 0; 
                    for (Database.Error err : sr.getErrors()) {
                        count++;
                        if(count < 25){
                            errorMessages.add('Lead Id : ' + leadsToUpdate[i].Id + ' - Error Message: ' + err.getMessage());
                        }
                        
                    }
                    errorMessages.add('Total Errors for Lead : ' + count);
                }
            }

        } catch (DmlException e) {
            // Capture unexpected DML exception
            errorMessages.add('Catch execute, Error updating Leads to active Batch: ' + e.getMessage());
        }
    }

    public void finish(Database.BatchableContext bc){
        if(!errorMessages.isEmpty()){
            String subject = 'Errors in BatchClassUpdateLeadBatch while updating Leads to active Batch';
            String body = String.join(errorMessages, '\n\n');
            SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
        }
    }
}