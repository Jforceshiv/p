/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 14-04-2025
 * @last modified by  : @BK
**/
@isTest
private class VTOPResponseControllerTest {

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            if (req.getEndpoint().contains('onlinestudent/getPaymentHashForValidation')) {
                res.setBody('ValidHashKey');
            } 
            else if (req.getEndpoint().contains('finance/getExternalTransactionStatus')) {
                res.setBody('[{"merchantId":"M12345","merchantName":"VL000000123","clientTransactionId":"Test123","bankTxnId":"VL000002456","paymentStatus":"Success","receiptName":"Arun Kumar","transactionId":"2500000391","statusCode":0,"transactionTimestamp":"2025-04-12 16:45:25.241004"}]');
            }

            res.setStatusCode(200);
            return res;
        }
    }
    
    @testSetup
    static void setupTestData() {
        // Creating test Payment_Initiated__c record
        Payment_Initiated__c payment = new Payment_Initiated__c(
            Merchant_Track_Id__c = 'Test123',
            Additional_param1__c = 'Test_Opportunity_001_TestPage',
            Additional_param2__c = 'AdditionalData',
            Actual_Payment_Amount__c = 100.00
        );
        insert payment;
    }
    
    @isTest
    static void testConstructor() {
        Test.startTest();
        
        // Mocking parameters
        ApexPages.currentPage().getParameters().put('clientStatus', '2');
        ApexPages.currentPage().getParameters().put('clientTransactionId', 'Test123');
        ApexPages.currentPage().getParameters().put('transactionId', 'TXN456');
        ApexPages.currentPage().getParameters().put('message', 'Success');
        ApexPages.currentPage().getParameters().put('hashKey', 'TestHashKey');
        
        // Instantiate Controller
        VTOPResponseController controller = new VTOPResponseController();
        
        // Assertions
        System.assertEquals('2', controller.clientStatus, 'Client Status should be 2');
        System.assertEquals('Test123', controller.clientTransactionId, 'Client Transaction ID should match');
        System.assertEquals('TXN456', controller.transactionId, 'Transaction ID should match');
        System.assertEquals('Success', controller.message, 'Message should be Success');
        System.assertEquals('TestHashKey', controller.hashKey, 'Hash Key should match');
        
        Test.stopTest();
    }
    
    @isTest
    static void testStorePaymentInSystem() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new RestMock());

        // Mocking parameters
        ApexPages.currentPage().getParameters().put('clientStatus', '2');
        ApexPages.currentPage().getParameters().put('clientTransactionId', 'Test123');
        ApexPages.currentPage().getParameters().put('transactionId', 'TXN456');
        ApexPages.currentPage().getParameters().put('hashKey', 'ValidHashKey');
        
        // Instantiate Controller
        VTOPResponseController controller = new VTOPResponseController();
        
        // Mock the hash validation method
        // Test.startTest();
        PageReference pageRef = controller.storePaymentInSystem();
        // Test.stopTest();
        
        // Assertions
        System.assertNotEquals(null, pageRef, 'Page reference should not be null');
        System.assert(pageRef.getUrl().contains('/PaymentStatus'), 'Redirect URL should contain PaymentStatus');
        
        Test.stopTest();
    }
    
    @isTest
    static void testTransactionCancelled() {
        Test.startTest();
        
        // Query test record
        List<Payment_Initiated__c> paymentList = [SELECT Id, Additional_param1__c, Additional_param2__c FROM Payment_Initiated__c WHERE Merchant_Track_Id__c = 'Test123'];
        
        // Instantiate Controller
        VTOPResponseController controller = new VTOPResponseController();
        
        // Set dummy response parameters
        ApexPages.currentPage().getParameters().put('error[code]', 'TXN_FAILED');
        
        // Call method
        controller.transactionCancelled(paymentList);
        
        // Assertions
        System.assertEquals('Transaction Failed', controller.objReqWrapper.responseDescription, 'Response description should be Transaction Failed');
        System.assertEquals('failed', controller.objReqWrapper.status, 'Status should be failed');
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetStatus() {
        Test.startTest();
        
        VTOPResponseController controller = new VTOPResponseController();
        
        // Test different clientStatus values
        controller.clientStatus = '2';
        System.assertEquals('Success', controller.getStatus(),  'Client status 2 should be Success');

        controller.clientStatus = '3';
        System.assertEquals('Cancelled by user', controller.getStatus(), 'Client status 3 should be Cancelled by user');

        controller.clientStatus = '5';
        System.assertEquals('Payment failed', controller.getStatus(), 'Client status 5 should be Payment failed');
        
        Test.stopTest();
    }
}