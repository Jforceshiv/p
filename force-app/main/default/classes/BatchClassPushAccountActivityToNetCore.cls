/**
 * @description       : 
 * Test Class         : BatchPushAcctActivityNetCoreTest 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 22-12-2025
 * @last modified by  : @BK
**/
public without sharing class BatchClassPushAccountActivityToNetCore implements Database.Batchable<sObject>, Schedulable, Database.AllowsCallouts, Database.Stateful {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime dt = System.Now().addHours(-1);
        String query = 'SELECT Account.Application_Confirmation_Number__c, Account.Reference_Number__c, Account.Document_Status__c,'+
            'Account.School__r.NetCore_Asset_Id__c, Account.DEB_Status__c, Account.Is_DEB_Verified__c, Account.Admission_Status__c, Account.School__r.Netcore_Auth_Key__c, '+
            'Account.Scholarship_Approved_Status__c, Account.Cancellation_Status__c, Account.Admission_Payment_Status__c, Account.Batch__r.DEB_Verification__c From AccountHistory '+
            'WHERE Account.IsPersonAccount = TRUE AND Account.School__r.Netcore_Auth_Key__c!=null AND Account.School__r.NetCore_Asset_Id__c!=null AND (NOT Account.PersonLeadSource LIKE \'Service Provider -%\') ' + 
            'AND CreatedDate >=:dt ORDER BY CreatedDate DESC';
        System.debug('Query = ' + query);
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext bc, List<AccountHistory> scope) {
        Map<String, List<Map<String, Object>>> mapOfSchoolVsData = new Map<String, List<Map<String, Object>>>();
       
        for (AccountHistory acc : scope) {
            String netCoreAPIKey = (acc.Account.School__r != null) ? (String)acc.Account.School__r.Netcore_Auth_Key__c : null;
            if (String.isBlank(netCoreAPIKey)) {
                continue;
            }
            if (!mapOfSchoolVsData.containsKey(netCoreAPIKey)) {
                mapOfSchoolVsData.put(netCoreAPIKey, new List<Map<String, Object>>());
            }
            List<Map<String, Object>> schoolList = mapOfSchoolVsData.get(netCoreAPIKey);
            if (schoolList.size() < 1000) {
                Map<String, Object> mapOfFieldVsAccount = mapAccountFields(acc.Account);
                schoolList.add(mapOfFieldVsAccount);
            }
        }
       
        if (!mapOfSchoolVsData.isEmpty()) {
            LeadActivityHelper.callQueryAPI(mapOfSchoolVsData);
        }
    }

    public static Map<String,Object> mapAccountFields(Account objAccount) {

        Map<String,Object> mapOfAccountVsDetail = new Map<String,Object>{
            'asset_id' => objAccount.School__r.NetCore_Asset_Id__c,
            'activity_name' => 'Account Updated',
            'timestamp' => System.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\''),
            'identity' => objAccount.Reference_Number__c,
            'activity_source' => 'web'
        };

        Map<String,Object> mapOfFieldVsAccount = new Map<String,Object>();
        mapOfFieldVsAccount.put('APPLICATIONCONFIRMATIONNUMBER',objAccount.Application_Confirmation_Number__c);
        if(objAccount.Batch__r.DEB_Verification__c) {
            mapOfFieldVsAccount.put('DEBSTATUS', objAccount.DEB_Status__c);
            mapOfFieldVsAccount.put('ISDEBVERIFIED', objAccount.Is_DEB_Verified__c);
        }
        mapOfFieldVsAccount.put('CANCELLATIONSTATUS', objAccount.Cancellation_Status__c);
        mapOfFieldVsAccount.put('ADMISSIONSTATUS', objAccount.Admission_Status__c);
        mapOfFieldVsAccount.put('SCHOLARSHIPAPPROVEDSTATUS', objAccount.Scholarship_Approved_Status__c);
        mapOfFieldVsAccount.put('ADMISSIONPAYMENTSTATUS', objAccount.Admission_Payment_Status__c);
        mapOfFieldVsAccount.put('DOCUMENTSTATUS', objAccount.Document_Status__c);
        mapOfFieldVsAccount.put('REFERENCENUMBER', objAccount.Reference_Number__c);
        mapOfAccountVsDetail.put('activity_params', mapOfFieldVsAccount);
        return mapOfAccountVsDetail;
    }
   
    public void finish(Database.BatchableContext bc) {
        System.debug('Finished');
    }

    public void execute(SchedulableContext sc) {
        Database.executebatch(new BatchClassPushAccountActivityToNetCore(), 1000);
    }
}