/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-04-2025
 * @last modified by  : @BK
**/
@isTest
public class VTOPWebServiceTest {
    
    private class MockHttpResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('[{"merchantId":"M12345","merchantName":"VL000000123","eventName":"Payment","clientTransactionId":"TX12345","invoiceNumber":"VL000002456","paymentStatus":"Success","receiptName":"Arun Kumar","amount":"1000"}]');
            return res;
        }
    }
    
    @isTest
    static void testGetPaymentStatus() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
        
        String transactionId = 'TX12345';
        List<VTOPPaymentResponseWrapper> responses = VTOPWebService.getPaymentStatus(transactionId);
        
        System.assertNotEquals(null, responses, 'Response should not be null');
        System.assertEquals('Success', responses[0].paymentStatus, 'Payment status should be Success');
        System.assertEquals('TX12345', responses[0].clientTransactionId, 'Client Transaction ID should match');
        Test.stopTest();
    }
    
    @isTest
    static void testGeneratePaymentHash() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
        
        Map<String, String> params = new Map<String, String>{
            'clientTransactionId' => 'TX12345',
            'emailId' => 'test@example.com',
            'registerNumber' => '123456',
            'paymentAmount' => '1000',
            'programme' => 'CS',
            'feeType' => '1',
            'recipientName' => 'John Doe'
        };
        
        String hash = VTOPWebService.generatePaymentHash(params);
        System.assertNotEquals(null, hash, 'Hash should not be null');
        Test.stopTest();
    }
    
    @isTest
    static void testGetPaymentHashForValidation() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
        
        Map<String, String> params = new Map<String, String>{
            'clientTransactionId' => 'TX12345',
            'transactionId' => 'TRANS6789',
            'clientStatus' => 'Success',
            'message' => 'Payment received'
        };
        
        String response = VTOPWebService.getPaymentHashForValidation(params);
        System.assertNotEquals(null, response, 'Response should not be null');
        Test.stopTest();
    }
    
    @isTest
    static void testGetPaymentReceipt() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());
        
        String receipt = VTOPWebService.getPaymentReciept('TX12345');
        System.assertNotEquals(null, receipt, 'Receipt should not be null');
        Test.stopTest();
    }
}