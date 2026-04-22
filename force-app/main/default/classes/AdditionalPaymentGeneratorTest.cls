/**
 * @description       : Test class for AdditionalPaymentGenerator
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 04-20-2026
 * @last modified by  : SHIV GUPTA
 **/
@isTest
public class AdditionalPaymentGeneratorTest {
    
    @TestSetup
    static void makeData() {
        // Create Pricebook
        Pricebook2 pb = new Pricebook2(Name = 'Test Pricebook', IsActive = true);
        insert pb;
        
        // Create Product
        Product2 prod = new Product2(Name = 'Test Product', Family = 'Application Fee', IsActive = true);
        insert prod;
        
        // Create Pricebook Entry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = pb.Id,
        Product2Id = prod.Id,
        UnitPrice = 100.00,
        IsActive = true
            );
        insert pbe;
        
        // Create Batch (assuming Batch__c is a custom object)
        // Note: Adjust this based on your actual Batch__c object structure
        // For this example, assuming Batch__c has a Price_Book__c lookup
        Batch__c batch = new Batch__c(Name = 'Test Batch', Price_Book__c = pb.Id);
        insert batch;
        
        // Create Account
        Account acc = new Account(Name = 'Test Account', Batch__c = batch.Id);
        insert acc;
        
        // Create Opportunity
        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
        AccountId = acc.Id,
        StageName = 'Prospecting',
        CloseDate = Date.today().addDays(30)
            );
        insert opp;
    }
    
    @isTest
    static void testGeneratePaymentSuccess() {
        // Get test data
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        Opportunity testOpp = [SELECT Id FROM Opportunity WHERE AccountId = :testAccount.Id LIMIT 1];
        
        List<AdditionalPaymentGenerator.PaymentRequest> requests = new List<AdditionalPaymentGenerator.PaymentRequest>();
        
        AdditionalPaymentGenerator.PaymentRequest req = new AdditionalPaymentGenerator.PaymentRequest();
        req.recordId = testAccount.Id;
        req.amount = '150.00';
        req.feeType = 'Application Fees'; // This maps to 'Application Fee'
        req.description = 'Test additional payment';
        
        requests.add(req);
        
        // Call the invocable method
        Test.startTest();
        AdditionalPaymentGenerator.generatePayment(requests);
        Test.stopTest();
        
        // Verify the payment was created
        List<Payment__c> payments = [SELECT Id, Account__c, Amount__c, Additional_Payment_Status__c,
                                           Additional_Payment_Name__c, Is_Additional_Payment__c, Opportunity__c
                                    FROM Payment__c WHERE Account__c = :testAccount.Id];
        System.assertEquals(1, payments.size(), 'One payment should be created');
        System.assertEquals(testAccount.Id, payments[0].Account__c, 'Account should match');
        System.assertEquals(150.00, payments[0].Amount__c, 'Amount should match');
        System.assertEquals('Payment Due', payments[0].Additional_Payment_Status__c, 'Status should be Payment Due');
        System.assertEquals('Test additional payment', payments[0].Additional_Payment_Name__c, 'Description should match');
        System.assertEquals(true, payments[0].Is_Additional_Payment__c, 'Should be marked as additional payment');
        System.assertEquals(testOpp.Id, payments[0].Opportunity__c, 'Opportunity should match');
    }
    
    @isTest
    static void testGeneratePaymentWithInvalidData() {
        List<AdditionalPaymentGenerator.PaymentRequest> requests = new List<AdditionalPaymentGenerator.PaymentRequest>();
        
        AdditionalPaymentGenerator.PaymentRequest req = new AdditionalPaymentGenerator.PaymentRequest();
        req.recordId = null; // Invalid data
        req.amount = '100.00';
        req.feeType = 'Application Fees';
        req.description = 'Test payment description';
        
        requests.add(req);
        
        // Call the invocable method
        Test.startTest();
        AdditionalPaymentGenerator.generatePayment(requests);
        Test.stopTest();
        
        // Verify no payment was created due to invalid data
        List<Payment__c> payments = [SELECT Id FROM Payment__c];
        System.assertEquals(0, payments.size(), 'No payment should be created with invalid data');
    }
    
    @isTest
    static void testGeneratePaymentWithInvalidFeeType() {
        // Get test data
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Test Account' LIMIT 1];
        
        List<AdditionalPaymentGenerator.PaymentRequest> requests = new List<AdditionalPaymentGenerator.PaymentRequest>();
        
        AdditionalPaymentGenerator.PaymentRequest req = new AdditionalPaymentGenerator.PaymentRequest();
        req.recordId = testAccount.Id;
        req.amount = '100.00';
        req.feeType = 'Invalid Fee Type'; // This won't map to any product family
        req.description = 'Test payment description';
        
        requests.add(req);
        
        // Call the invocable method
        Test.startTest();
        AdditionalPaymentGenerator.generatePayment(requests);
        Test.stopTest();
        
        // Verify no payment was created due to invalid fee type
        List<Payment__c> payments = [SELECT Id FROM Payment__c WHERE Account__c = :testAccount.Id];
        System.assertEquals(0, payments.size(), 'No payment should be created with invalid fee type');
    }
}