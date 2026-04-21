trigger ChangeRequestTrigger on Change_Request__c (before insert, before update, after insert, after update) {
    ChangeRequestTriggerHandler obj = new ChangeRequestTriggerHandler();
    if(trigger.isAfter){
        if(trigger.isInsert){
            obj.handleAfterInsert(trigger.new, null);
        }else if(trigger.isUpdate){
            obj.handleAfterUpdate(trigger.new, trigger.oldMap);
        }
    }
}