/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger OpportunityTrigger on Opportunity (before insert, before update, after insert, after update) {
    OpportunityTriggerHandler opportunityTriggerHandler = new OpportunityTriggerHandler();

    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(Trigger.isInsert && Trigger.isAfter) {
            opportunityTriggerHandler.onAfterInsert(Trigger.New, trigger.newMap);
        }

        if(Trigger.isUpdate && Trigger.isAfter) {
            opportunityTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap, trigger.newMap);
        }

        if(Trigger.isUpdate && Trigger.isBefore) {
            opportunityTriggerHandler.onBeforeUpdate(Trigger.New, trigger.oldMap);
        }

        if(Trigger.isInsert && Trigger.isBefore) {
            opportunityTriggerHandler.onBeforeInsert(Trigger.New);
        }
    }
    
}