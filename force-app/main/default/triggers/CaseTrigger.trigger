/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-10-2025
 * @last modified by  : @BK
**/
trigger CaseTrigger on Case (before insert, before update, after insert, after update) {
    CaseTriggerHandler obj = new CaseTriggerHandler();
    
    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(trigger.isAfter){
            if(trigger.isInsert){
                obj.afterInsert(trigger.new, trigger.newMap, trigger.newMap);
            }else if(trigger.isUpdate){
                obj.afterUpdate(trigger.new, trigger.newMap, trigger.oldMap);
            }
        }
        
        if(trigger.isBefore){
            if(trigger.isInsert){
                obj.beforeInsert(trigger.New,trigger.oldMap);
            }else if(trigger.isUpdate){
                obj.beforeUpdate(trigger.New,trigger.oldMap);
            }
        } 
    }
}