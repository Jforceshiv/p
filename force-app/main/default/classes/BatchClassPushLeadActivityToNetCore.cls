/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 12-16-2025
 * @last modified by  : SHIV GUPTA
 **/
public class BatchClassPushLeadActivityToNetCore implements Database.Batchable<sObject>, Schedulable, Database.AllowsCallouts, Database.Stateful {
    
    public void execute(SchedulableContext sc) {
        BatchClassPushLeadActivityToNetCore b = new BatchClassPushLeadActivityToNetCore();
        Database.executebatch(b, 1000);
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime dt = System.Now().addHours(-1);
        String query = 'SELECT Lead.FirstName, Lead.LastName, Lead.Name, Lead.CreatedDate, Lead.Lead_Sub_Status__c, Lead.School__r.NetCore_Asset_Id__c, Lead.Update_Description_Date_Time__c,' +
            'Lead.Regional_Sales__c, Lead.Utm_Campaign__c, Lead.Utm_Source__c, Lead.Program__c, Lead.Service_Provider__c, Lead.School__r.Netcore_Auth_Key__c, Lead.Status, Lead.Email, ' +
            'Lead.MobilePhone, LeadId, Lead.Program__r.Name, Lead.Batch__r.Name, Lead.Service_Provider__r.Name, Lead.Country, Lead.City, Lead.Reference_Number__c, Lead.Owner.Name, Lead.Owner.Email, ' +
            'Lead.School__c, Lead.School__r.Name, Lead.IsConverted, Field, OldValue, NewValue, CreatedDate FROM LeadHistory ' +
            'WHERE IsPerson = TRUE AND Lead.School__r.Netcore_Auth_Key__c!=null AND Lead.School__r.NetCore_Asset_Id__c!=null AND (NOT Lead.LeadSource LIKE \'Service Provider -%\') ' +
            'AND Lead.IsConverted = FALSE AND CreatedDate >=:dt ORDER BY CreatedDate DESC';
        System.debug('Query = ' + query);
        return Database.getQueryLocator(query);
    }
    
    /**
     * @description
     * @author @BK | 27-12-2024
     * @param Database.BatchableContext BC
     * @param List<LeadHistory> scope
     **/
    public void execute(Database.BatchableContext bc, List<LeadHistory> scope) {
        Map<String, List<Map<String, Object>>> mapOfSchoolVsData = new Map<String, List<Map<String, Object>>>();
        
        for (LeadHistory lh : scope) {
            String netCoreAPIKey = (lh.Lead != null && lh.Lead.School__r != null) ? (String)lh.Lead.School__r.Netcore_Auth_Key__c : null;
            if (String.isBlank(netCoreAPIKey)) {
                continue;
            }
            if (!mapOfSchoolVsData.containsKey(netCoreAPIKey)) {
                mapOfSchoolVsData.put(netCoreAPIKey, new List<Map<String, Object>>());
            }
            List<Map<String, Object>> schoolList = mapOfSchoolVsData.get(netCoreAPIKey);
            if (schoolList.size() < 1000) {
                Map<String, Object> mapOfFieldVsLead = mapLeadFields(lh);
                schoolList.add(mapOfFieldVsLead);
            }
        }
        
        if (!mapOfSchoolVsData.isEmpty()) {
            LeadActivityHelper.callQueryAPI(mapOfSchoolVsData);
        }
    }
    
    /**
     * @description
     * @author @BK | 27-12-2024
     * @param Lead objLead
     * @return Map<String, Object>
     **/
    public Map<String,Object> mapLeadFields(LeadHistory objLead) {
        LeadActivityHelper.LeadData leadData = new LeadActivityHelper.LeadData();
        leadData.leadId = objLead.LeadId;
        leadData.status = objLead.Lead.Status;
        //leadData.leadDescription = objLead.Lead.Lead_Description__c;
        leadData.programName = objLead.Lead.Program__r.Name;
        leadData.batchName = objLead.Lead.Batch__r.Name;
        leadData.FULLNAME= objLead.Lead.FirstName + ' ' + objLead.Lead.LastName;
        leadData.ReferenceNumber = objLead.Lead.Reference_Number__c;
        leadData.MobileNumber = objLead.Lead.MobilePhone;
        leadData.Email = objLead.Lead.Email;
        leadData.City = objLead.Lead.City;
        leadData.Country = objLead.Lead.Country;
        leadData.SCHOOL = objLead.Lead.School__r.Name;
        leadData.UTMSOURCE = objLead.Lead.Utm_Source__c;
        leadData.UTMCAMPAIGN = objLead.Lead.Utm_Campaign__c;
        leadData.RegionalSales = objLead.Lead.Regional_Sales__c;
        leadData.SERVICEPROVIDER = objLead.Lead.Service_Provider__r.Name;
        leadData.OWNER_EMAIL = objLead.Lead.Owner.Email;
        leadData.LEAD_SUB_STATUS = objLead.Lead.Lead_Sub_Status__c;
        
        leadData.lastUpdateStatusDate = null;
        leadData.descriptionLastUpdatedDate = null;
        if(objLead.Field == 'Lead Status' && objLead.CreatedDate!=null) {
            DateTime dt = (DateTime)objLead.CreatedDate;
            leadData.lastUpdateStatusDate = (Date)dt.date();
        }
        
        if(objLead.Lead.Update_Description_Date_Time__c!=null) {
            Date dt2 = (Date)objLead.Lead.Update_Description_Date_Time__c.date();
            leadData.descriptionLastUpdatedDate = dt2;
        }
        
        return LeadActivityHelper.mapLeadFields(leadData, objLead.Lead.School__r.NetCore_Asset_Id__c);
    }
    
    public void finish(Database.BatchableContext bc) {
        System.debug('Finished');
    }
}