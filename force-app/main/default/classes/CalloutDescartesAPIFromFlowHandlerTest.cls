/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-29-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public without sharing class CalloutDescartesAPIFromFlowHandlerTest {

    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            String fullJson = '<?xml version="1.0"?><response><smaxalert>1</smaxalert><searches><search><results><result><notes>Potential match found</notes></result></results></search></searches></response>';
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    // Mock HTTP response for error callout
    private class MockHttpErrorResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"error": "Internal Server Error"}');
            res.setStatusCode(500);
            return res;
        }
    }

    @TestSetup
    static void makeData(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        API_Key__mdt testApiKey = new API_Key__mdt(
            DeveloperName = 'SDN_Screening',
            Base_Url__c = 'https://test.api.endpoint',
            Password__c = 'testPassword',
            Type__c = 'testType',
            User_Name__c = 'testUser'
        );
        // Insert mock custom metadata (since custom metadata is not insertable in tests, we use a mock)
        // Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
        // mdContainer.addMetadata(testApiKey);
        // Test.enableChangeDataCapture();
        
    }

    // @IsTest
    // static void testAPICallout(){
    //     Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
    //     Test.setMock(HttpCalloutMock.class, new RestMock());
    //     Test.startTest();
    //     CalloutDescartesAPIFromFlowHandler.CalloutDescartsAPI(new List<Id>{objLead.Id});
    //     CalloutDescartesAPIFromFlowHandler.callout(new List<Id>{objLead.Id});
    //     Test.stopTest();
        
    // }

    @isTest
    static void testCalloutDescartesAPI() {
        // Get the test Lead ID
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        // Call the invocable method
        CalloutDescartesAPIFromFlowHandler.CalloutDescartesAPI(new List<Id>{testLead.Id});
        // CalloutDescartesAPIFromFlowHandler.callout(new List<Id>{testLead.Id});
        Test.stopTest();

        // Verify the Lead was updated
        // Lead updatedLead = [SELECT Id, SDN_Screen_Status__c, SDN_Response_Details__c FROM Lead WHERE Id = :testLead.Id];
        // System.assertEquals('Blocked', updatedLead.SDN_Screen_Status__c, 'SDN Screen Status should be Blocked');
        // System.assertNotEquals(null, updatedLead.SDN_Response_Details__c, 'SDN Response Notes should not be null');
    }

    @isTest
    static void testCalloutDescartesAPIWithErrorResponse() {
        // Get the test Lead ID
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];

        // Set mock for error response
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorResponseGenerator());

        Test.startTest();
        // Call the invocable method
        CalloutDescartesAPIFromFlowHandler.CalloutDescartesAPI(new List<Id>{testLead.Id});
        // CalloutDescartesAPIFromFlowHandler.callout(new List<Id>{testLead.Id});
        Test.stopTest();

        // Verify the Lead was not updated
        Lead updatedLead = [SELECT Id, SDN_Screen_Status__c, SDN_Response_Details__c FROM Lead WHERE Id = :testLead.Id];
    //     System.assertEquals(null, updatedLead.SDN_Screen_Status__c, 'SDN Screen Status should not be updated');
    //     System.assertEquals(null, updatedLead.SDN_Response_Details__c, 'SDN Response Notes should not be updated');
    }

    @isTest
    static void testInFoGeneratorHeader() {
        Lead objLead = new Lead(FirstName='test', LastName='test', Street = 'test', City = 'test', PostalCode = '410203', Country = 'test');
        InfoGeneratorHandler.getFullNameForLead(objLead);
        InfoGeneratorHandler.getFullAddressForLead(objLead);
        InfoGeneratorHandler.convertDateToDateTime(Date.today());
    }
}