/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-05-2025
 * @last modified by  : @BK
**/
public without sharing class ConvertedLeadUpdater {
    
    public class LeadUpdateRequest {
        @InvocableVariable(required=true)
        public Id accountId;

        @InvocableVariable(required=true)
        public String leadStatus;
    }

    @InvocableMethod(label='Update Converted Leads' description='Updates specific fields on converted leads')
    public static void updateLeads(List<LeadUpdateRequest> requests) {
        Map<Id,String> accountIdVsStatus = new Map<Id,String>();
        for (LeadUpdateRequest req : requests) {
            if (req.accountId != null) {
                accountIdVsStatus.put(req.accountId, req.leadStatus);
            }
        }

        if (accountIdVsStatus.isEmpty()) {
            return;
        }

        List<Lead> convertedLeads = [SELECT Id,Check_Duplicate_For_Email__c,Check_Duplicate_For_Mobile__c,Reference_Number__c,School__c,
            FirstName,LastName,Email,MobilePhone,Service_Provider__c,Gender__c,Date_of_Birth__c,LeadSource,City,Country,PostalCode,State,ConvertedAccountId,
            Street,Program__c,Consent_Status__c,Consent_Time__c,Lead_Subsource__c,Lead_Source_Details__c,Service_Provider__r.Reports_To__c FROM Lead 
            WHERE ConvertedAccountId IN :accountIdVsStatus.keySet() LIMIT 1];
        if(convertedLeads.isEmpty()) {
            return;
        }
        Lead convertedLead = convertedLeads[0];
        convertedLead.Check_Duplicate_For_Email__c = convertedLead.Check_Duplicate_For_Email__c + '_Cancel_' + convertedLead.Reference_Number__c;
        convertedLead.Check_Duplicate_For_Mobile__c = convertedLead.Check_Duplicate_For_Mobile__c + '_Cancel_' + convertedLead.Reference_Number__c;

        // Clone the converted lead and set the necessary fields
        Lead cloneLead = convertedLead.clone(false, false, false, false);
        cloneLead.Id = null;
        cloneLead.Check_Duplicate_For_Email__c = null;
        cloneLead.Check_Duplicate_For_Mobile__c = null;
        cloneLead.Reference_Number__c = null;
        cloneLead.Status = accountIdVsStatus.get(convertedLead.ConvertedAccountId);
        cloneLead.Service_Provider__c = convertedLead.Service_Provider__r.Reports_To__c;
        List<Batch__c> lstBatches = [SELECT Id FROM Batch__c WHERE Program__c = :convertedLead.Program__c AND Is_Visible_On_Landing_Page__c=true AND Is_Active__c=true LIMIT 1];
        if(!lstBatches.isEmpty()) {
            cloneLead.Batch__c = lstBatches[0].Id;
        }



        // Update the leads in a single DML operation
        try {
            update convertedLead; // First update the converted lead
        } catch (DmlException e) {
            System.debug('DML Exception: ' + e.getMessage());
        }

        try {
            insert cloneLead; // Then insert the cloned lead
        } catch (DmlException e) {
            System.debug('DML Exception: ' + e.getMessage());
        }
    }
}