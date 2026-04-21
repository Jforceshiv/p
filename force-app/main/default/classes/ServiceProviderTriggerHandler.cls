/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-07-2024
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class ServiceProviderTriggerHandler {

    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;

    /**
    * @description 
    * @author Hrithik Gupta | 10-07-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void onAfterUpdate(list<Service_Provider__c> triggerNew, map<id,Service_Provider__c> triggerOldMap){
        if(isAfterUpdateRunOnce){
            return;
        }
        isAfterUpdateRunOnce = true;
        checkDuplicateCities(triggerNew, triggerOldMap);

    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-07-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void checkDuplicateCities(list<Service_Provider__c> triggerNew, map<id,Service_Provider__c> triggerOldMap){
        List<Service_Provider__c> lstServiceProviderToUpdate = new List<Service_Provider__c>();
        for(Service_Provider__c objSP : triggerNew){
            if (objSP.Cities__c != triggerOldMap.get(objSP.Id).Cities__c) {
                Set<String> setOfCityLst = String.isNotBlank(objSP.Cities__c) ? new Set<String>(objSP.Cities__c.split(';')) : new Set<String>();
                List<String> newCitiesWithOrder = (new List<String>(setOfCityLst));
                newCitiesWithOrder.sort();
                System.debug(objSP.Id +'-->'+ String.join(newCitiesWithOrder, ';'));
                lstServiceProviderToUpdate.add(new Service_Provider__c(Id = objSP.Id, Cities__c = String.join(newCitiesWithOrder, ';')));
            }
        }

        if (lstServiceProviderToUpdate.size() > 0 ) {
            update lstServiceProviderToUpdate;
        }


        
    }
}