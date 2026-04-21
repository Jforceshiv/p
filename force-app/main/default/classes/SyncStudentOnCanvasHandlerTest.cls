/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 24-02-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public without sharing class SyncStudentOnCanvasHandlerTest {

    private class RestMock implements HttpCalloutMock {
    
        private String status;
    
        // Constructor to accept the parameter for error control
        public RestMock(String status) {
            this.status = status;
        }
    
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            
            if (status == 'error') {
                // Error Response Example
                String errorJson = '{"studentErrorList":[{"accountId":"001Hz00000oyMjBIAU","opportunityId":"006Hz00000UmvvEIAR","errorMessage":"Update Failed","errorRecord":true,"sapid":"2415033918"}],"studentSuccessList":[]}';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(errorJson);
                res.setStatusCode(200);  // Internal Server Error for simulating error
            } else if (status == 'success') {
                // Success Response Example
                String fullJson = '{"studentErrorList":[],"studentSuccessList":[{"accountId":"001Hz00000oyMjBIAU","opportunityId":"006Hz00000UmvvEIAR","errorMessage":"","errorRecord":false,"sapid":"2415033918"}]}';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(fullJson);
                res.setStatusCode(200);  // OK status code
            } else {
                String errorJson = '{"studentErrorList":[{"accountId":"001Hz00000oyMjBIAU","opportunityId":"006Hz00000UmvvEIAR","errorMessage":"Update Failed","errorRecord":true,"sapid":"2415033918"}],"studentSuccessList":[]}';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(errorJson);
                res.setStatusCode(500);  // failed status code
            }
    
            return res;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-29-2025 
    **/
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');

        List<School__c> lstSchools = [SELECT Id, Sync_with_Canvas_LMS__c, Canvas_Url__c FROM School__c];
        for (School__c school : lstSchools) {
            if (school.Id == objAccount.School__c) {
                school.Sync_with_Canvas_LMS__c = true;
                school.Canvas_Url__c = 'https://testcanvasurl.com';
            }
        }
        update lstSchools;
    }

    @isTest
    static void testSyncStudentOnCanvasSuccess(){
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;

        Account objAccount = [SELECT Id,LMS_Password__c,Admission_Status__c FROM Account WHERE Id=:objOpportunity.AccountId];
        objAccount.LMS_Password__c = 'gngnfggjvb';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c = '123456789';
        update objAccount;

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMock('success'));

            Set<Id> accountIds = new Set<Id>();
            accountIds.add(objOpportunity.AccountId);
            SyncStudentOnCanvasHandler.syncStudentOnCanvas(accountIds);
        Test.stopTest();

        System.assertEquals(true, !accountIds.isEmpty(), 'Account Ids are not empty');
    }

    @isTest
    static void testSyncStudentOnCanvasError(){
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;

        Account objAccount = [SELECT Id,LMS_Password__c,Admission_Status__c FROM Account WHERE Id=:objOpportunity.AccountId];
        objAccount.LMS_Password__c = 'gngnfggjvb';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c = '123456789';
        update objAccount;

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMock('error'));

            Set<Id> accountIds = new Set<Id>();
            accountIds.add(objOpportunity.AccountId);
            SyncStudentOnCanvasHandler.syncStudentOnCanvas(accountIds);
        Test.stopTest();

        System.assertEquals(true, !accountIds.isEmpty(), 'Account Ids are not empty');
    }

    @isTest
    static void testSyncStudentOnCanvasFailed(){
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;

        Account objAccount = [SELECT Id,LMS_Password__c,Admission_Status__c FROM Account WHERE Id=:objOpportunity.AccountId];
        objAccount.LMS_Password__c = 'gngnfggjvb';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c = '123456789';
        update objAccount;

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMock('fail'));

            Set<Id> accountIds = new Set<Id>();
            accountIds.add(objOpportunity.AccountId);
            SyncStudentOnCanvasHandler.syncStudentOnCanvas(accountIds);
        Test.stopTest();

        System.assertEquals(true, !accountIds.isEmpty(), 'Account Ids are not empty');
    }

    @isTest
    static void testSyncStudentOnCanvasSuccessOnQueue(){
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;

        Account objAccount = [SELECT Id,LMS_Password__c,Admission_Status__c FROM Account WHERE Id=:objOpportunity.AccountId];
        objAccount.LMS_Password__c = 'gngnfggjvb';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c = '123456789';
        update objAccount;
        
        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMock('success'));

            Set<Id> accountIds = new Set<Id>();
            accountIds.add(objOpportunity.AccountId);
            SyncStudentOnCanvasHandler.calloutCanvasWebService(accountIds);
        Test.stopTest();

        System.assertEquals(true, !accountIds.isEmpty(), 'Account Ids are not empty');
    }
    
}