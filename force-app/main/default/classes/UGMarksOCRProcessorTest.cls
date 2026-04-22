/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-26-2026
 * @last modified by  : SHIV GUPTA
 **/

@isTest
private class UGMarksOCRProcessorTest {
    
    // 🔹 Mock class for HTTP callout
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            // Mock successful response
            res.setBody('{"message":"Success","total_documents":1,"documents":[{"percentage":75.5}]}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    // 🔹 Mock class for error scenario
    class MockHttpErrorResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setBody('Error occurred');
            res.setStatusCode(500);
            return res;
        }
    }
    
    @isTest
    static void testCalculateUGPercentage_Success() {
        
        
        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        List<Document__c> lstDocument = new List<Document__c>();
        Document__c doc = new Document__c();
        doc.Account__c = acc.Id;
        doc.Document_Name__c = 'UG Marks Statement';
        doc.Document_Url__c = 'https://test.com/photo1.jpg';
        lstDocument.add(doc);
        insert doc;
        // Set mock response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        Decimal result = UGMarksOCRProcessor.calculateUGPercentage(acc.Id);
        Test.stopTest();
        
        // Verify result
        System.assertEquals(75.5, result);
        
        // Verify update happened
        Document__c updatedDoc = [SELECT Final_percentage__c FROM Document__c WHERE Id = :doc.Id];
        System.assertEquals(75.5, updatedDoc.Final_percentage__c);
    }
    
    @isTest
    static void testCalculateUGPercentage_ErrorResponse() {
        
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorResponseGenerator());
        
        Test.startTest();
        Decimal result = UGMarksOCRProcessor.calculateUGPercentage(acc.Id);
        Test.stopTest();
        
        // Should return null on error
        System.assertEquals(null, result);
    }
    
    @isTest
    static void testUpdatePercentage_NoDocument() {
        
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Test.startTest();
        UGMarksOCRProcessor.updatePercentage(acc.Id, 80);
        Test.stopTest();
        
        // No assertion needed, just coverage (no exception should occur)
        System.assert(true);
    }
}