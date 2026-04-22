@isTest
public class PaymentVerificationFromCSVBatchTest {

    @testSetup
    static void setupData() {
        // Create tracking record
        Lead_Recreation_Request__c tracker = new Lead_Recreation_Request__c();
        insert tracker;

        // Create Opportunity (required for Payment usually, adjust fields as per your org)

        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');

        // Create Payments
        List<Payment__c> payments = new List<Payment__c>();
        payments.add(new Payment__c(
            Opportunity__c = opp.Id,
            Merchant_Track_Id__c = 'MERCH-001',
            Amount__c = 150.00
        ));
        payments.add(new Payment__c(
            Opportunity__c = opp.Id,
            Merchant_Track_Id__c = 'MERCH-002',
            Amount__c = 200.00
        ));
        insert payments;
    }

    @isTest
    static void testValidCSVProcessing() {
        Lead_Recreation_Request__c tracker = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];

        // Create a valid CSV string
        // Scenarios covered: Exact match (MERCH-001), Amount mismatch (MERCH-002), 
        // Not found in SF (MERCH-003), "No" flag (MERCH-004), Blank column (row 5)
        String csvBody = 'Merchant Id,Amount,Payment Verification\n' +
                         'MERCH-001,150.00,Yes\n' +
                         'MERCH-002,999.00,Yes\n' +
                         'MERCH-003,50.00,Yes\n' +
                         'MERCH-004,10.00,No\n' +
                         'MERCH-005,,Yes'; 

        createCSVFile(tracker.Id, csvBody, 'Valid_Test_File');

        Test.startTest();
        PaymentVerificationFromCSVBatch batch = new PaymentVerificationFromCSVBatch(tracker.Id);
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }

    @isTest
    static void testInvalidHeaders() {
        Lead_Recreation_Request__c tracker = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];

        // CSV with wrong column names
        String csvBody = 'Wrong Column,Amount,Status\n' +
                         'MERCH-001,150.00,Yes';

        createCSVFile(tracker.Id, csvBody, 'Invalid_Header_File');

        Test.startTest();
        PaymentVerificationFromCSVBatch batch = new PaymentVerificationFromCSVBatch(tracker.Id);
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }

    @isTest
    static void testBlankCSVFile() {
        Lead_Recreation_Request__c tracker = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];

        // CSV with only headers
        String csvBody = 'Merchant Id,Amount,Payment Verification\n';

        createCSVFile(tracker.Id, csvBody, 'Blank_File');

        Test.startTest();
        PaymentVerificationFromCSVBatch batch = new PaymentVerificationFromCSVBatch(tracker.Id);
        Database.executeBatch(batch, 200);
        Test.stopTest();
    }

    @isTest
    static void testInvocableMethod() {
        Lead_Recreation_Request__c tracker = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];

        // Setup a basic file so the batch has something to pick up
        String csvBody = 'Merchant Id,Amount,Payment Verification\n' +
                         'MERCH-001,150.00,Yes';
        createCSVFile(tracker.Id, csvBody, 'Invocable_Test_File');

        Test.startTest();
        List<String> idList = new List<String>{ String.valueOf(tracker.Id) };
        PaymentVerificationFromCSVBatch.callPaymentVerificationFromCSVBatch(idList);
        Test.stopTest();
    }

    // --- Helper Method to Create ContentVersion ---
    private static void createCSVFile(Id parentId, String csvContent, String title) {
        ContentVersion cv = new ContentVersion();
        cv.Title = title;
        cv.PathOnClient = title + '.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.IsMajorVersion = true;
        cv.FirstPublishLocationId = parentId; 
        insert cv;
    }
}