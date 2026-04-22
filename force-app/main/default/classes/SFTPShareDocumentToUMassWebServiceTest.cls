@isTest
public class SFTPShareDocumentToUMassWebServiceTest {

    // Mock class to simulate the API response
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testTransferDocument() {
        // 1. Setup Data: Create a test Account
        Account testAcc = new Account(
            Name = 'Test UMass Account',
            UMass_Generated_Document__c = 'https://example.com/doc.pdf',
            UMass_Id__c = 'UM12345'
        );
        insert testAcc;

        // 2. Set the Mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // 3. Execute the @future method
        Test.startTest();
        SFTPShareDocumentToUMassWebService.transferDocument(testAcc.Id);
        Test.stopTest();
        
        // Note: Test.stopTest() ensures the @future method finishes before the test ends.
    }
}