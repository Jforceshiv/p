/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger AccountTrigger on Account (before insert, before update, after insert, after update) {
    AccountTriggerHandler accountTriggerHandler = new AccountTriggerHandler();
    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(Trigger.isInsert && Trigger.isAfter) {
            accountTriggerHandler.onAfterInsert(Trigger.New, trigger.newMap);
        }
    
        if(Trigger.isUpdate && Trigger.isAfter) {
            accountTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap);
        }
    
        if(Trigger.isUpdate && Trigger.isBefore) {
            accountTriggerHandler.onBeforeUpdate(Trigger.New, trigger.oldMap);
        }
    
        if(Trigger.isInsert && Trigger.isBefore) {
            accountTriggerHandler.onBeforeInsert(Trigger.New);
        }
    }

    
}