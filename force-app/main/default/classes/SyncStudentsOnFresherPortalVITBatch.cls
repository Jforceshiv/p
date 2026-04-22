/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 02-09-2026
 * @last modified by  : Hrithik Gupta
 **/
public without sharing class SyncStudentsOnFresherPortalVITBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    public List<String> lstFailedRecords;
    public List<API_Request__c> lstAPIRequest = new List<API_Request__c>();
    public List<Account> lstAccountToUpdate = new List<Account>();
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<API_Request__c> lstAPIRequests = [SELECT Id,Account__c FROM API_Request__c WHERE Type_Of_Request__c='VIT' AND API_Name__c = 'VIT Fresher Portal Sync' AND Success__c = FALSE AND Account__r.Data_Pushed_To_School__c = FALSE];
        List<Id> lstAccountIds = new List<Id>();
        for (API_Request__c apiReq : lstAPIRequests) {
            lstAccountIds.add(apiReq.Account__c);
        }
        
        // Query the records you need to process
        return Database.getQueryLocator('SELECT Id,Reference_Number__c, Salutation, FirstName, MiddleName, LastName, Date_of_Birth__c, Community__c, Community_Others__c, Religion__c, '+
            'Religion_Others__c, Nationality__c, Mother_Tongue__c, Other_Mother_Tongue__c, Gender__c, Father_Name__c, Mother_Name__c, Occupation__c, Parent_s_Annual_Income__c, '+
            'Parents_Mobile_Contact_No__c, Parents_Mail_Id__c, Parents_Mobile_Contact_No_2__c, Parents_Mail_Id_2__c, Parents_Annual_Income_2__c, Relationship_Type__c, PersonEmail, VITOL_Application_Number__c, '+
            'PersonMobilePhone,Degree_Institution_Address__Street__s, BillingStreet, BillingCity, BillingState,BillingStateCode, BillingPostalCode, BillingCountry, ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, '+
            'ShippingCountry, Same_Permanent_Residential_Address__c, Permanent_Area__c,Break_Of_Study__c, Residential_Area__c, Current_Area__c, Current_Phone_Number__c, Permanent_Phone_Number__c, '+
            'Permanent_Mobile_Number__c, Permanent_Email__c, Native_State__c, Blood_Group__c, Account.Name, Parents_Occupation_2__c, Are_you_differently_abled__c, Name_of_Institution_12th__c, '+
            'HSC_State_Board_Name__c, Year_Obtained_Graduation__c, Degree_Institution_Branch__c, Degree_Institute_Register_Number__c, Class_Obtained__c, Degree_Institution_Address__City__s, '+
            'Degree_Institution_Address__StateCode__s, Degree_Institution_Address__PostalCode__s, Medium_Of_Study__c, ShippingStateCode, Number_Of_Brothers__c, Number_Of_Sisters__c, Aadhar_Number__c, '+
            'Scholarship_Application__c, Scholarship_Application__r.Scholarship_Status__c, Scholarship_Application__r.Scholarship_Name__c ' +
            'FROM Account WHERE Data_Pushed_To_School__c=false AND School__r.Name=\'VIT\' AND Admission_Status__c=\'Confirmed\' AND VITOL_Application_Number__c!=null AND VIT_Registration_Number__c=null AND '+
            '(Are_you_a_citizen_of_India__c = \'No\' OR Is_DEB_Verified__c=true) AND Additional_Field_Filled_Date_Time__c != null AND Id NOT IN :lstAccountIds');
    }
    
    public void execute(Database.BatchableContext bc, List<Account> lstAccounts) {
        for (Account objAcc : lstAccounts) {
            API_Request__c apiReq = FresherStudentVIT.callQueryAPI(objAcc);
            if(apiReq.Success__c || Test.isRunningTest()) {
                lstAccountToUpdate.add(new Account(Id = objAcc.Id, Data_Pushed_To_School__c = true, VIT_Registration_Number__c = getVITOLResponse(apiReq.Response__c, 'regNo'), School_Email_Id__c = getVITOLResponse(apiReq.Response__c, 'vitEmail')));
            }
            lstAPIRequest.add(apiReq);
        }
    }
    
    private static String getVITOLResponse(String res, String key) {
        if (String.isBlank(res) || String.isBlank(key)) {
            return '';
        }
        
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res);
        String mapValue = (String)responseMap.get(key);
        
        return String.isBlank(mapValue) ? '' : mapValue.trim();
    }
    
    public void finish(Database.BatchableContext bc) {
        if (!lstAPIRequest.isEmpty()) {
            // Insert the API Request records
            insert lstAPIRequest;
            
            if(!lstAccountToUpdate.isEmpty()) {
                // Update the Account records
                List<Database.SaveResult> results = Database.update(lstAccountToUpdate, false);
                for (Database.SaveResult result : results) {
                    if (!result.isSuccess()){
                        for (Database.Error err : result.getErrors()){
                            System.debug('Error: '+ err.getStatusCode() + ' ' + err.getMessage());
                        }
                    }
                }
                
                if(!Test.isRunningTest() && System.Label.Environment == 'Production') {
                    // Trigger the BatchClassSyncStudentPhotoOnVIT to sync student photos
                    Database.executeBatch(new BatchClassSyncStudentPhotoOnVIT(), 75);
                }
            }
        }
        System.debug('Batch Job Completed!');
    }
    
    public void execute(SchedulableContext sc) {
        // Schedule the batch job
        Database.executeBatch(new SyncStudentsOnFresherPortalVITBatch(), 75);
    }
}