/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger DocumentTrigger on Document__c (before insert, before update, after update, after insert) {
    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(Trigger.isUpdate && Trigger.isAfter){
            DocumentTriggerHandler DocumentTriggerHandler = new DocumentTriggerHandler();
            DocumentTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap);
        }

        if (Trigger.isInsert && Trigger.isAfter) {
            DocumentTriggerHandler DocumentTriggerHandler = new DocumentTriggerHandler();
            DocumentTriggerHandler.onAfterInsert(Trigger.New, trigger.newmap);
        }
    }
}