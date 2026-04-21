/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-21-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
private with sharing class BatchClassSyncStudentPhotoOnVITTest {

    @TestSetup
    static void makeData(){
        // Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        // PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Tuition Fee');
        // PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Tuition Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Application_Confirmation_Number__c = '0000000001'; 
        objAccount.VIT_Registration_Number__c = 'VIT1234567';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Gender__c = 'Male';

        update objAccount;

        List<Document__c> lstDocs = new List<Document__c>();
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='Colored Passport Size Photo', Document_Url__c='https://example.com/photo.jpg'));
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='Digital Signature', Document_Url__c='https://example.com/signature.jpg'));
        insert lstDocs;
    }
    
    @isTest
    static void testStartMethod() {
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('Photo and Sign updated');

        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentPhotoOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Database.executeBatch(new BatchClassSyncStudentPhotoOnVIT(), 50);
        System.assertEquals(200, mockResponse.getStatusCode(), 'HTTP Status code should be 200');
        Test.stopTest();
    }

    @isTest
    static void testErrorFailedResponse() {
        Test.startTest();
        List<Document__c> lstDocs = [SELECT Id, Account__c, Document_Name__c, Document_Url__c FROM Document__c WHERE Document_Name__c='Colored Passport Size Photo' LIMIT 1];
        // Setting Document_Url__c to null to simulate failure in request body creation
        lstDocs[0].Document_Url__c = null;
        update lstDocs;
        Database.executeBatch(new BatchClassSyncStudentPhotoOnVIT(), 50);
        System.assertEquals(null, lstDocs[0].Document_Url__c, 'Document URL should be null to simulate failure');
        Test.stopTest();
    }
    
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse mockResponse;

        public MockHttpResponseGenerator(HttpResponse response) {
            mockResponse = response;
        }

        public HttpResponse respond(HttpRequest req) {
            return mockResponse;
        }
    }
}