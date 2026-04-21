/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger ServiceProviderTrigger on Service_Provider__c (after update) {

    /**
    * @description 
    * @author Hrithik Gupta | 10-07-2024 
    * @param ; 
    * @return ServiceProviderTriggerHandler 
    **/
    ServiceProviderTriggerHandler serviceProviderTriggerHandler = new ServiceProviderTriggerHandler();
        if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        if(Trigger.isUpdate && Trigger.isAfter) {
            serviceProviderTriggerHandler.onAfterUpdate(Trigger.New, trigger.oldMap);
        }
    }

}