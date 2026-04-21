/**
 * @description : Batch class to route cases using round robin assignment
 * @author      : @BK
 * @last modified on  : 27-10-2025
 * @last modified by  : @BK
**/
public class CaseRouterBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    
    private Set<Id> routedCases;
    private String query;
    
    public CaseRouterBatch(String soqlQuery) {
        this.query = soqlQuery;
        this.routedCases = new Set<Id>();
    }
    
    public CaseRouterBatch() {
        this('SELECT Id, OwnerId, Original_Case_Owner__c FROM Case ' + 
             'WHERE Status != \'Closed\' AND OwnerId IN (SELECT Id FROM Group WHERE Type = \'Queue\') ' +
             'AND Original_Case_Owner__c = null');
        this.routedCases = new Set<Id>();
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> scope) {
        // Route cases using existing logic
        Set<Id> newlyRoutedCases = CaseRouter.routeCases(scope, null);
        
        // Update cases that were assigned
        List<Case> casesToUpdate = new List<Case>();
        for(Case c : scope) {
            if(newlyRoutedCases.contains(c.Id)) {
                casesToUpdate.add(c);
                routedCases.add(c.Id);
            }
        }
        
        if(!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
        
        // Add case team members
        if(!newlyRoutedCases.isEmpty()) {
            CaseRouter.addCaseTeamMembers(casesToUpdate, null, newlyRoutedCases);
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Finished routing cases.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new CaseRouterBatch(), 5); // safe scope size
    }
}