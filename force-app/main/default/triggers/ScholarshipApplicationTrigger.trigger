/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger ScholarshipApplicationTrigger on Scholarship_Application__c (before insert, before update, after insert, after update) {
    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(Trigger.isUpdate && Trigger.isAfter){
            ScholarshipApplicationTriggerHandler ScholarshipApplicationTriggerHandler = new ScholarshipApplicationTriggerHandler();
            ScholarshipApplicationTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap);
        }

        if (Trigger.isInsert && Trigger.isAfter) {
            ScholarshipApplicationTriggerHandler ScholarshipApplicationTriggerHandler = new ScholarshipApplicationTriggerHandler();
            ScholarshipApplicationTriggerHandler.onAfterInsert(Trigger.New, trigger.newmap);
        }
    }
}