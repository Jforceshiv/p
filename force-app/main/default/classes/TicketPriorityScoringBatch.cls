/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
public class TicketPriorityScoringBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Priority_Score__c FROM Case WHERE Status != 'Closed']);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        for (Case c : scope) {
            c.Priority_Score__c = 0;
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finished Ticket Priority Scoring Batch.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new TicketPriorityScoringBatch(), 200); // safe scope size
    }
}