/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-06-2026
 * @last modified by  : SHIV GUPTA
 **/
global class IdCardValidityUpdateBatch implements Database.Batchable<sObject>, Database.Stateful,Schedulable  {
    
    private List<String> errorMessages = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        Date sixMonthsFromToday = today.addMonths(+6);
        return Database.getQueryLocator([
            SELECT Id,
                   Name,
                   Id_Card_Validity_Date__c,Program__r.Program_Name__c,Program__r.Total_Semester__c,
                    (SELECT Id, StageName FROM Opportunities)
               FROM Account
              WHERE IsPersonAccount = true
              
              AND Id_Card_Validity_Date__c != null
              AND Id_Card_Validity_Date__c < :today
              AND Admission_Status__c = 'Confirmed'
              AND School__c != null
              AND Program__r.Id_Card_Validity_Period__c != null
              AND Student_Valid_Till__c != null
              AND  Student_Valid_Till__c >= :sixMonthsFromToday
              
          

        ]);
        
        
    }
    
    
    global void execute(Database.BatchableContext bc, List<Account> scope) {
        
        List<Account> lstAccountToUpdate = new List<Account>();
        
        
        for (Account acc : scope) {
            
            try {
                
                Date newValidityEndDate = acc.Id_Card_Validity_Date__c.addMonths(6);
                Integer totalOpps = acc.Opportunities.size();
                Integer closedWonCount = 0;
                
                for (Opportunity opp : acc.Opportunities) {
                    if (opp.StageName == 'Closed Won') {
                        closedWonCount++;
                    }
                }
                
                Boolean shouldUpdate = false;
                System.debug('Closed Won Count --->'+closedWonCount);
                System.debug('Total Opps --->'+totalOpps);
                System.debug('Program Name --->'+acc.Program__r.Program_Name__c.contains('Master'));
                if (acc.Program__r.Program_Name__c.contains('Master') ) {
                    System.debug('Inside Master');
                    if (totalOpps != Integer.valueOf(acc.Program__r.Total_Semester__c) || closedWonCount != Integer.valueOf(acc.Program__r.Total_Semester__c)) {
                        shouldUpdate = true;
                    }
                    
                } else if (acc.Program__r.Program_Name__c.contains('Bachelor')) {
                    System.debug('Inside Bachelor');
                    if (totalOpps != Integer.valueOf(acc.Program__r.Total_Semester__c) || closedWonCount != Integer.valueOf(acc.Program__r.Total_Semester__c)) {
                        shouldUpdate = true;
                        //return;
                    }
                }
                
                System.debug(
                    'Account: '               + acc.Name +
                    ' | Old Validity End: '   + acc.Id_Card_Validity_Date__c +
                    ' | New Validity End: '   + newValidityEndDate
                    );
                if(shouldUpdate){
                    lstAccountToUpdate.add(new Account(
                        Id = acc.Id,
                    Id_Card_Validity_Date__c  = newValidityEndDate
                        ));
                }
                
            } catch (Exception e) {
                errorMessages.add('Error processing AccountId: ' + acc.Id + ' - ' + e.getMessage());
                System.debug(LoggingLevel.ERROR, 'Error processing AccountId: ' + acc.Id + ' - ' + e.getMessage());
            }
        }
        
        if (!lstAccountToUpdate.isEmpty()) {
            updateAccounts(lstAccountToUpdate);
        }
    }
    
    
    global void finish(Database.BatchableContext bc) {
        
        System.debug('IdCardValidityUpdateBatch Completed Successfully.');
    }
    
    // ─────────────────────────────────────────────
    // HELPER - Update accounts with partial save
    // ─────────────────────────────────────────────
    private void updateAccounts(List<Account> lstAccountToUpdate) {
        try {
            Database.SaveResult[] results = Database.update(lstAccountToUpdate, false);
            for (Integer i = 0; i < results.size(); i++) {
                Database.SaveResult sr = results[i];
                if (!sr.isSuccess()) {
                    for (Database.Error err : sr.getErrors()) {
                        errorMessages.add('Account Id: ' + lstAccountToUpdate[i].Id + ' - Error: ' + err.getMessage());
                    }
                }
            }
        } catch (DmlException e) {
            errorMessages.add('DML Error updating Accounts: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'DML Error updating Accounts: ' + e.getMessage());
        }
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new IdCardValidityUpdateBatch(), 200);
    }
}