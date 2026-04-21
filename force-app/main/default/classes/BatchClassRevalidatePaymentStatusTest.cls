/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-30-2026
 * @last modified by  : SHIV GUPTA
 **/
@isTest
public class BatchClassRevalidatePaymentStatusTest {
    
    
    class MockVTOPResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            // Mock response (statusCode = '1' => Success as per your mapping)
            res.setBody('[{"statusCode":"1"}]');
            res.setStatusCode(200);
            return res;
        }
    }
    
    @isTest
    static void testBatchExecution() {
        
        
        Opportunity opp = new Opportunity(
            Name = 'Test Student',
        StageName = 'Prospecting',
        CloseDate = Date.today()
            );
        insert opp;
        
        
        List<Payment__c> payments = new List<Payment__c>();
        
        payments.add(new Payment__c(
            Merchant_Track_Id__c = 'MTID-001',
        Transaction_ID__c = 'TXN-001',
        Transaction_Date__c = Date.today().addDays(-7),
        Payment_Status__c = 'Payment Made',
        Payment_Mode__c = 'Online',
        Payment_Gateway_Name__c = 'VTOP GateWay',
        
        Opportunity__c = opp.Id
            ));
        
        payments.add(new Payment__c(
            Merchant_Track_Id__c = 'MTID-002',
        Transaction_ID__c = 'TXN-002',
        Transaction_Date__c = Date.today().addDays(-15),
        Payment_Status__c = 'Payment Made',
        Payment_Mode__c = 'Online',
        Payment_Gateway_Name__c = 'VTOP GateWay',
        
        Opportunity__c = opp.Id
            ));
        
        insert payments;
        
        
        Test.setMock(HttpCalloutMock.class, new MockVTOPResponse());
        
        
        Test.startTest();
        Database.executeBatch(new BatchClassRevalidatePaymentStatus(), 200);
        Test.stopTest();
        
        
        List<Payment__c> updatedPayments = [
            SELECT Payment_Revalidation_7_Days__c,
                   Payment_Revalidation_15_Days__c,
                   Payment_Gateway_Response__c
            FROM Payment__c
        ];
        
        System.assert(!updatedPayments.isEmpty(), 'Payments should be updated');
        
        for (Payment__c p : updatedPayments) {
            System.assertNotEquals(null, p.Payment_Gateway_Response__c, 'Response should be stored');
        }
    }
}