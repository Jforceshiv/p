public without sharing class ChangeRequestTriggerHandler {

    public void handleAfterInsert(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap) {
        handleOnStatusApproved(newList, oldMap, 'INSERT');
    }

    public void handleAfterUpdate(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap) {
        handleOnStatusApproved(newList, oldMap, 'UPDATE');
    }


    
    public void handleOnStatusApproved(List<Change_Request__c> newList, Map<Id, Change_Request__c> oldMap, String event) {

        Map<Id,Account> accountsToUpdate = new Map<Id,Account>();

        for (Change_Request__c objChangeRequest : newList) {
            if (objChangeRequest.Type_of_Request__c == 'Specialisation Change - VIT' && objChangeRequest.Status__c == 'Approved' && objChangeRequest.Account__c != null && String.isNotBlank(objChangeRequest.New_Program_Specialisation__c)
                && (event == 'INSERT' || event == 'UPDATE' && oldMap !=null  && objChangeRequest.Status__c != oldMap.get(objChangeRequest.Id).Status__c && objChangeRequest.Status__c == 'Approved')) {
                accountsToUpdate.put(objChangeRequest.Account__c, new Account(Id = objChangeRequest.Account__c, Specialization__c = objChangeRequest.New_Program_Specialisation__c));
            }
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate.values();
        }
    }
}