/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-19-2025
 * @last modified by  : Hrithik Gupta
**/
trigger LeadRoutingTrigger on Lead_Routing__c (before insert, before update) {
    if(Boolean.valueOf(Label.Is_Trigger_Active)){
        LeadRoutingTriggerHandler obj = new LeadRoutingTriggerHandler();
       if(trigger.isBefore){
            if(trigger.isInsert || trigger.isUpdate){
                obj.beforeInsertOrUpdate(trigger.New,trigger.oldMap);
            }
        } 
    }

}