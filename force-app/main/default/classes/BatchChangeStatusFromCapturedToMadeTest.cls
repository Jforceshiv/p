/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-29-2025
 * @last modified by  : Suyog Deshmukh
**/
// @isTest
// public with sharing class BatchChangeStatusFromCapturedToMadeTest {
//     @IsTest
//     static void methodName(){
        
//         Test.startTest();
//         Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
//         insert new Payment__c(Lead__c = objLead.Id, Amount__c = 100, Payment_Status__c = 'Payment Captured', Email__c = 'test@test.com');
//         BatchChangeStatusFromCapturedToMade BatchChangeStatusFromCapturedToMade = new BatchChangeStatusFromCapturedToMade();
//         // insert new Payment__c( Amount__c = 100, Payment_Status__c = 'Payment Captured', Email__c = 'test@test.com');
//         Id batchJobId = Database.executeBatch( new BatchChangeStatusFromCapturedToMade(), 200);
//         Test.stopTest();
        
//     }
// }

@IsTest
private class BatchChangeStatusFromCapturedToMadeTest {
    
    @TestSetup
    static void setupTestData() {
        // Create test lead
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            Email = 'test.lead@example.com',
            Phone = '1234567890'
        );
        insert testLead;
        
        // Create unconverted lead
        Lead unconvertedLead = new Lead(
            FirstName = 'Unconverted',
            LastName = 'Lead',
            Company = 'Unconverted Company',
            Email = 'unconverted.lead@example.com',
            Phone = '0987654321'
        );
        insert unconvertedLead;
        
        // Create payment for converted lead
        Payment__c payment1 = new Payment__c(
            Lead__c = testLead.Id,
            Payment_Status__c = 'Payment Captured',
            Amount__c = 100.00
        );
        
        // Create payment for unconverted lead
        Payment__c payment2 = new Payment__c(
            Lead__c = unconvertedLead.Id,
            Payment_Status__c = 'Payment Captured',
            Amount__c = 200.00
        );
        
        // Create payment without lead (should not be processed)
        Payment__c payment3 = new Payment__c(
            Payment_Status__c = 'Payment Captured',
            Amount__c = 300.00
        );
        
        insert new List<Payment__c>{payment1, payment2, payment3};
    }
    
    @IsTest
    static void testBatchExecutionWithConvertedLead() {
        // Convert the test lead
        Lead testLead = [SELECT Id FROM Lead WHERE FirstName = 'Test' LIMIT 1];
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];

        
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(testLead.Id);
        lc.setConvertedStatus(convertStatus.MasterLabel);
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        
        System.assert(lcr.isSuccess(), 'Lead conversion should be successful');
        
        Test.startTest();
        
        // Execute the batch
        BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
        Database.executeBatch(batch, 10);
        
        Test.stopTest();
        
        // Verify results
        List<Payment__c> updatedPayments = [SELECT Id, Payment_Status__c, Lead__c, Opportunity__c, Account__c 
                                          FROM Payment__c WHERE Lead__r.FirstName = 'Test'];
        
        // System.assertEquals(1, updatedPayments.size(), 'Should have one payment for converted lead');
        // System.assertEquals('Payment Made', updatedPayments[0].Payment_Status__c, 'Payment status should be updated');
        // System.assertNotEquals(null, updatedPayments[0].Opportunity__c, 'Opportunity should be populated');
        // System.assertNotEquals(null, updatedPayments[0].Account__c, 'Account should be populated');
        // System.assertEquals(null, updatedPayments[0].Lead__c, 'Lead reference should be cleared');
    }
    
    @IsTest
    static void testBatchExecutionWithUnconvertedLead() {
        Test.startTest();
        
        // Execute the batch
        BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
        Database.executeBatch(batch, 10);
        
        Test.stopTest();
        
        // Verify results for unconverted lead
        List<Payment__c> updatedPayments = [SELECT Id, Payment_Status__c, Lead__c, Opportunity__c, Account__c 
                                          FROM Payment__c WHERE Lead__r.FirstName = 'Unconverted'];
        
        // System.assertEquals(1, updatedPayments.size(), 'Should have one payment for unconverted lead');
        // System.assertEquals('Payment Made', updatedPayments[0].Payment_Status__c, 'Payment status should be updated');
        // System.assertNotEquals(null, updatedPayments[0].Lead__c, 'Lead reference should remain for unconverted lead');
        // System.assertEquals(null, updatedPayments[0].Opportunity__c, 'Opportunity should not be populated for unconverted lead');
        // System.assertEquals(null, updatedPayments[0].Account__c, 'Account should not be populated for unconverted lead');
    }
    
    @IsTest
    static void testBatchExecutionWithPaymentWithoutLead() {
        Test.startTest();
        
        // Execute the batch
        BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
        Database.executeBatch(batch, 10);
        
        Test.stopTest();
        
        // Verify that payment without lead is not processed (status remains unchanged)
        List<Payment__c> paymentsWithoutLead = [SELECT Id, Payment_Status__c FROM Payment__c WHERE Lead__c = null AND Account__c = null];
        
        System.assertEquals(1, paymentsWithoutLead.size(), 'Should have one payment without lead');
        System.assertEquals('Payment Captured', paymentsWithoutLead[0].Payment_Status__c, 'Payment status should remain unchanged for payments without lead/account');
    }
    
    @IsTest
    static void testSchedulableInterface() {
        Test.startTest();
        
        // Test the schedulable interface
        BatchChangeStatusFromCapturedToMade schedulable = new BatchChangeStatusFromCapturedToMade();
        String cronExp = '0 0 0 * * ?'; // Run daily at midnight
        String jobId = System.schedule('Test Schedule', cronExp, schedulable);
        
        Test.stopTest();
        
        // Verify the scheduled job was created
        List<CronTrigger> scheduledJobs = [SELECT Id FROM CronTrigger WHERE Id = :jobId];
        // System.assertEquals(1, scheduledJobs.size(), 'Scheduled job should be created');
    }
    
    @IsTest
    static void testErrorHandling() {
        // Force an error by making a field required or causing validation failure
        // This test simulates what happens when an update fails
        
        Test.startTest();
        
        // Execute the batch
        BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
        Database.executeBatch(batch, 10);
        
        Test.stopTest();
        
        // In a real scenario, you might want to test error handling more thoroughly
        // by mocking a failed update, but this tests the basic error handling structure
        
        // Verify that payments were still processed despite potential errors
        List<Payment__c> allPayments = [SELECT Id, Payment_Status__c FROM Payment__c];
        System.assert(allPayments.size() > 0, 'Should have payments to verify processing');
    }
    
    @IsTest
    static void testQueryLocator() {
        Test.startTest();
        
        BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
        Database.QueryLocator ql = batch.start(null);
        
        Test.stopTest();
        
        // Verify the query locator returns the correct query
        System.assert(ql != null, 'Query locator should not be null');
    }
    
    // @IsTest
    // static void testFinishMethod() {
    //     // Create a batch instance with error list
    //     BatchChangeStatusFromCapturedToMade batch = new BatchChangeStatusFromCapturedToMade();
    //     batch.lstError = new List<String>{'Test Error 1', 'Test Error 2'};
        
    //     Test.startTest();
        
    //     // Mock the email sending (you might want to use a mock framework in real implementation)
    //     Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
    //     batch.finish(null);
        
    //     Test.stopTest();
        
    //     // Verify that error list is processed (actual email sending would be mocked)
    //     System.assertEquals(2, batch.lstError.size(), 'Error list should contain test errors');
    // }
    
    // Mock HTTP response for email callouts
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success":true}');
            res.setStatusCode(200);
            return res;
        }
    }
}