/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-30-2025
 * @last modified by  : SHIV GUPTA
**/
public without sharing class LeadEmailPhoneManagerHandler {
   
    /**
    * @description 
    * @author Hrithik Gupta | 09-12-2024 
    * @param recordId 
    * @return Lead 
    **/
    @AuraEnabled(cacheable=true)
    public static LeadWrapper getLeadEmailPhoneDetails(String recordId){

        //List<LeadWrapper> lstLeadWrapper = new List<LeadWrapper>();
        Lead lead = [SELECT Id, Email, MobilePhone,First_Service_Provider_Visit__c FROM LEAD WHERE Id =: recordId LIMIT 1];

        return lead != null ? new LeadWrapper(lead.Email, lead.MobilePhone) : null;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 09-13-2024 
    * @param leadId 
    * @param email 
    * @param mobilePhone 
    **/
    @AuraEnabled
    public static void updateLeadEmailPhoneDetails(String leadId, String email, String mobilePhone) {
        System.debug('mobilePhone-->'+mobilePhone);
        System.debug('email-->'+email);
        Lead lead = [SELECT Id, Email, MobilePhone,First_Service_Provider_Visit__c FROM Lead WHERE Id = :leadId LIMIT 1];
        lead.Email = email;
        lead.MobilePhone = mobilePhone;
       
        update lead;
    }

@AuraEnabled
public static void updateFirstVisitIfEmpty(String leadId) {
    if (String.isBlank(leadId)) {
        return; // Avoid unnecessary query if ID is missing
    }

    Lead lead = [
        SELECT Id, First_Service_Provider_Visit__c,Status 
        FROM Lead 
        WHERE Id = :leadId 
        LIMIT 1
    ];

    if (lead.First_Service_Provider_Visit__c == null && lead.Status== 'Not Contacted') {
        lead.First_Service_Provider_Visit__c = System.now();
        update lead;
    }
}

    public class LeadWrapper {
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String mobilePhone { get; set; }

        public LeadWrapper(String email, String mobilePhone) {
            this.email = email;
            this.mobilePhone = mobilePhone;
        }
    }
}