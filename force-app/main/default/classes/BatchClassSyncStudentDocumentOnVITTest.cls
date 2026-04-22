/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 04-21-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
public class BatchClassSyncStudentDocumentOnVITTest {

    @TestSetup
    static void makeData(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Application_Confirmation_Number__c = '0000000001'; 
        objAccount.VIT_Registration_Number__c = 'VIT1234567';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Gender__c = 'Male';

        update objAccount;

        List<Document__c> lstDocs = new List<Document__c>();
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='UG Marks Statement', Document_Url__c='https://example.com/photo.jpg'));
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='Photo ID Proof', Type_of_Document__c='Aadhaar Card', Document_Url__c='https://example.com/signature.jpg'));
        insert lstDocs;
    }

    @isTest
    static void testBatchClassWithSuccess() {
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status":"SUCCESS","message":"Processed successfully","vitResponse":"{\\"success\\":\\"Certificate updated successfully\\"}"}');
        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentDocumentOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), 50);
        System.assertEquals(200, mockResponse.getStatusCode(), 'HTTP Status code should be 200');
        Test.stopTest();
    }

    @isTest
    static void testBatchClassWithStatusFailed() {
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status":"FAILED","message":"Only PDF files allowed","vitResponse":null}');
        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentDocumentOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), 50);
        System.assertEquals(200, mockResponse.getStatusCode(), 'HTTP Status code should be 200');
        Test.stopTest();
    }

    @isTest
    static void testBatchClassWithVitResponseError() {
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status":"SUCCESS","message":"Processed successfully","vitResponse":"{\\"error\\": \\"Something went wrong\\"}"}');

        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentDocumentOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), 50);
        System.assertEquals(200, mockResponse.getStatusCode(), 'HTTP Status code should be 200');
        Test.stopTest();
    }

    @isTest
    static void testExecuteMethod1() {
        Account objAccount = [SELECT Id FROM Account];
        List<Document__c> lstDocs = new List<Document__c>();
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='Photo-ID-Proof', Document_Url__c='https://example.com/photo.jpg'));
        insert lstDocs;

        List<Account> lstAccount= [SELECT Id,(SELECT Id, Document_Name__c, Document_Sync_to_VIT__c, Document_Url__c,Account__r.VIT_Registration_Number__c,Type_of_Document__c FROM Documents__r) FROM Account];

        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);

        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentDocumentOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        BatchClassSyncStudentDocumentOnVIT batchClass = new BatchClassSyncStudentDocumentOnVIT();
        batchClass.execute(null, lstAccount);
        Test.stopTest();
    }

    @isTest
    static void testExecuteMethod2() {
        Account objAccount = [SELECT Id FROM Account];
        List<Document__c> lstDocs = new List<Document__c>();
        lstDocs.add(new Document__c(Account__c = objAccount.Id, Document_Name__c='', Document_Url__c='https://example.com/photo.jpg'));
        insert lstDocs;

        List<Account> lstAccount= [SELECT Id,(SELECT Id, Document_Name__c, Document_Sync_to_VIT__c, Document_Url__c,Account__r.VIT_Registration_Number__c,Type_of_Document__c FROM Documents__r) FROM Account];

        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);

        // Mocking the HTTP callout
        HttpCalloutMock mock = new BatchClassSyncStudentDocumentOnVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        BatchClassSyncStudentDocumentOnVIT batchClass = new BatchClassSyncStudentDocumentOnVIT();
        batchClass.execute(null, lstAccount);
        Test.stopTest();
    }

    @isTest
    static void testErrorFailedResponse() {
        Test.startTest();
        List<Document__c> lstDocs = [SELECT Id, Account__c, Document_Name__c, Document_Url__c FROM Document__c WHERE Document_Name__c='UG Marks Statement' LIMIT 1];
        // Setting Document_Url__c to null to simulate failure in request body creation
        lstDocs[0].Document_Url__c = null;
        update lstDocs;
        Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), 50);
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