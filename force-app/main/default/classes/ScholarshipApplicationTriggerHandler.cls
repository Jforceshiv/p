/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 05-16-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class ScholarshipApplicationTriggerHandler {
    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;

    /**
    * @description 
    * @author Suyog Deshmukh | 07-20-2024 
    * @param triggerNew 
    * @param mapOfNewDocument 
    **/
    public void onAfterInsert(List<Scholarship_Application__c> triggerNew, map<id, Scholarship_Application__c> mapOfNewDocument) {
        if(isAfterInsertRunOnce){
            return;
        }
        isAfterInsertRunOnce = true;
        changeStausOnAccountForScholarshipChange(triggerNew, null, true);

    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-20-2024 
    * @param triggerNew 
    * @param mapOfOldDocument 
    **/
    public void onAfterUpdate(List<Scholarship_Application__c> triggerNew, map<id, Scholarship_Application__c> mapOfOldDocument) {
        if(isAfterUpdateRunOnce){
            return;
        }
        isAfterUpdateRunOnce = true;
        changeStausOnAccountForScholarshipChange(triggerNew, mapOfOldDocument, false);
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 09-21-2024 
    * @param lstScholarshipApp 
    * @param mapOfOldScholarshipApp 
    **/
    public void changeStausOnAccountForScholarshipChange(List<Scholarship_Application__c> lstScholarshipApp, map<id, Scholarship_Application__c> mapOfOldScholarshipApp, Boolean isInsert) {
        set<Id> setOfAccIds = new Set<Id>();
        for (Scholarship_Application__c objScholarshipApp : lstScholarshipApp) {

            Boolean checkForStatusChange = !isInsert && mapOfOldScholarshipApp != null && objScholarshipApp.Scholarship_Status__c != mapOfOldScholarshipApp.get(objScholarshipApp.Id).Scholarship_Status__c;
            Boolean checkForBasicCriteria = objScholarshipApp.Account__c != null && String.isNotBlank(objScholarshipApp.Document_Url__c) && !objScholarshipApp.Is_University_Rebate__c && objScholarshipApp.Admission_Status__c != 'Confirmed';

            if (checkForBasicCriteria && (isInsert || checkForStatusChange)) {
                setOfAccIds.add(objScholarshipApp.Account__c);
            }
        }
        if (setOfAccIds.size() > 0) {
            ScholarshipApplicationHandler.updateScholarshipStatusOnAccount(setOfAccIds);
        }
    }

}