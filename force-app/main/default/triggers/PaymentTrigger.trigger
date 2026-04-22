/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger PaymentTrigger on Payment__c (before insert, before update, after insert, after update) {
    PaymentTriggerHandler paymentTriggerHandler = new PaymentTriggerHandler();

    if (Boolean.valueOf(Label.Is_Trigger_Active)) {

        if(Trigger.isInsert && Trigger.isAfter) {
            paymentTriggerHandler.onAfterInsert(Trigger.New, trigger.newMap);
        }

        if(Trigger.isUpdate && Trigger.isAfter) {
            paymentTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap);
        }

        if(Trigger.isUpdate && Trigger.isBefore) {
            paymentTriggerHandler.onBeforeUpdate(Trigger.New, trigger.oldMap);
        }

        if(Trigger.isInsert && Trigger.isBefore) {
            paymentTriggerHandler.onBeforeInsert(Trigger.New);
        }
    }
    
}