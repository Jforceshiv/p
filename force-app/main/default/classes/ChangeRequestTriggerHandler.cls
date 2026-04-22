public without sharing class ChangeRequestTriggerHandler {

    public void handleAfterInsert(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap) {
        handleOnStatusApproved(newList, oldMap, 'INSERT');
    }

    public void handleAfterUpdate(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap) {
        handleOnStatusApproved(newList, oldMap, 'UPDATE');
    }


    
    public void handleOnStatusApproved(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap, String event) {

        Map<Id,Account> accountsToUpdate = new Map<Id,Account>();
        Map<Id,Opportunity> opportunitiesToUpdate = new Map<Id,Opportunity>();

        for (Change_Request__c objChangeRequest : newList) {
            if (objChangeRequest.Type_of_Request__c == 'Specialisation Change - VIT' && objChangeRequest.Status__c == 'Approved' && objChangeRequest.Account__c != null && String.isNotBlank(objChangeRequest.New_Program_Specialisation__c)
                && (event == 'INSERT' || event == 'UPDATE' && oldMap !=null  && objChangeRequest.Status__c != oldMap.get(objChangeRequest.Id).Status__c && objChangeRequest.Status__c == 'Approved')) {
                    Account acc = accountsToUpdate.containsKey(objChangeRequest.Account__c) ? accountsToUpdate.get(objChangeRequest.Account__c) : new Account(Id = objChangeRequest.Account__c);
                    acc.Specialization__c = objChangeRequest.New_Program_Specialisation__c;
                accountsToUpdate.put(objChangeRequest.Account__c, acc);
            }
            if (objChangeRequest.Type_of_Request__c == 'Batch Option Change - VIT' && objChangeRequest.Status__c == 'Approved' && objChangeRequest.Account__c != null && String.isNotBlank(objChangeRequest.New_Batch_Option__c) && objChangeRequest.Opportunity__c != null
                && (event == 'INSERT' || event == 'UPDATE' && oldMap !=null  && objChangeRequest.Status__c != oldMap.get(objChangeRequest.Id).Status__c && objChangeRequest.Status__c == 'Approved')) {
                    Opportunity opp = opportunitiesToUpdate.containsKey(objChangeRequest.Opportunity__c) ? opportunitiesToUpdate.get(objChangeRequest.Opportunity__c) : new Opportunity(Id = objChangeRequest.Opportunity__c);
                    opp.Batch_Option__c = objChangeRequest.New_Batch_Option__c;
                    opportunitiesToUpdate.put(objChangeRequest.Opportunity__c, opp);
            }
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate.values();
        }
        if (!opportunitiesToUpdate.isEmpty()) {
            update opportunitiesToUpdate.values();
        }
    }
}