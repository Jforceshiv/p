@isTest
public class CaprionWebhookAPITest {

    // ==========================================
    // Test Data Setup
    // ==========================================
    @TestSetup
    static void setupData() {
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        update new Program__c(Id = objAccount.Program__c, SP_Share_Percentage__c = 35, SP_Number_Of_Share__c = 2, SP_First_Month_Percentage__c = 60);
        insert new OpportunityLineItem(OpportunityId= opp.Id, Quantity = 1, PriceBookEntryId = pbEntry1.Id, UnitPrice = 40000);

        // 4. Create Tenure
        SObject tenure = (SObject)Type.forName('Tenure__c').newInstance();
        tenure.put('Tenure__c', '12');
        tenure.put('Interest_Rate__c', 10);
        tenure.put('Subvention_Rate__c', 0);
        tenure.put('Program__c', objAccount.Program__c);
        tenure.put('Product__c', pbEntry1.Product2Id);
        tenure.put('IsActive__c', true);
        insert tenure;

        // 6. Create Loan Details
        SObject loanDetail = (SObject)Type.forName('Loan_Details__c').newInstance();
        loanDetail.put('Opportunity__c', opp.Id);
        loanDetail.put('Loan_Order_Id__c', 'URN-001');
        loanDetail.put('Loan_Type__c', 'Caprion');
        loanDetail.put('Tenure__c', '12');
        loanDetail.put('Interest_Rate__c', 10);
        loanDetail.put('Subvention_Rate__c', 0);
        loanDetail.put('Product__c', pbEntry1.Product2Id);
        insert loanDetail;

        SObject batch = (SObject)Type.forName('Batch__c').newInstance();
        batch.put('Id', objAccount.Batch__c);
        batch.put('Caprion_Base_Url__c', 'https://api.test.caprion.com/');
        batch.put('Caprion_Create_Lead_WebUI_Url__c', 'https://ui.test.caprion.com/');
        batch.put('Caprion_Dealer_Name__c', 'TestDealer');
        batch.put('Caprion_Secret_Key__c', 'SecretKey1234567890');
        batch.put('Caprion_SID__c', 'SID001');
        update batch;
    }

    // ==========================================
    // Helper to generate valid webhook checksum
    // ==========================================
    private static String generateValidChecksum(String loanId, Decimal amount, String urn, String status, String timestamp, String secretKey) {
        String checksumString = loanId + '|' + String.valueOf(amount) + '|' + urn + '|' + status + '|' + timestamp;
        Blob hmac = Crypto.generateMac('hmacSHA256', Blob.valueOf(checksumString), Blob.valueOf(secretKey));
        return EncodingUtil.convertToHex(hmac);
    }

    // ==========================================
    // Test Methods
    // ==========================================

    @isTest
    static void testMissingPayloadFields() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        // Missing amount, status, etc.
        req.requestBody = Blob.valueOf('{"loan_id": "L-123"}');
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        
        // Missing Loan ID
        req.requestBody = Blob.valueOf('{"amount": 50000, "status": "APPROVED", "urn": "URN-001"}');
        CaprionWebhookAPI.trackCaprionStatus();

        // Missing UTR on Disbursed
        req.requestBody = Blob.valueOf('{"loan_id": "L-123", "amount": 50000, "status": "DISBURSED", "urn": "URN-001"}');
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testInvalidChecksum() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        String payload = '{"loan_id": "L-123", "amount": 50000, "status": "APPROVED", "urn": "URN-001", "checksum": "invalidHexValue"}';
        req.requestBody = Blob.valueOf(payload);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testApprovedStatus() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        String secretKey = 'SecretKey12345';
        String checksum = generateValidChecksum('L-123', 50000, 'URN-001', 'APPROVED', '1234567890', secretKey);
        
        String payload = '{"loan_id": "L-123", "amount": 50000, "status": "APPROVED", "urn": "URN-001", "timestamp": "1234567890", "checksum": "' + checksum + '"}';
        req.requestBody = Blob.valueOf(payload);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testDisbursedStatus() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        String secretKey = 'SecretKey12345';
        String checksum = generateValidChecksum('L-124', 50000, 'URN-001', 'DISBURSED', '1234567890', secretKey);
        
        String payload = '{"loan_id": "L-124", "amount": 50000, "status": "DISBURSED", "urn": "URN-001", "utr": "UTR987654321", "disbursed_amount": 49000, "timestamp": "1234567890", "checksum": "' + checksum + '"}';
        req.requestBody = Blob.valueOf(payload);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testRejectedStatus() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        String secretKey = 'SecretKey12345';
        String checksum = generateValidChecksum('L-125', 50000, 'URN-001', 'REJECTED', '1234567890', secretKey);
        
        String payload = '{"loan_id": "L-125", "amount": 50000, "status": "REJECTED", "urn": "URN-001", "timestamp": "1234567890", "checksum": "' + checksum + '"}';
        req.requestBody = Blob.valueOf(payload);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testRecordNotFound() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/CaprionGatewayAPI/V1.1/';
        req.httpMethod = 'POST';
        
        String payload = '{"loan_id": "L-999", "amount": 50000, "status": "APPROVED", "urn": "INVALID-URN"}';
        req.requestBody = Blob.valueOf(payload);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        CaprionWebhookAPI.trackCaprionStatus();
        Test.stopTest();
    }

    @isTest
    static void testCreateCaprionPayment() {
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];
        Opportunity testOpp = [SELECT Id, Product__c FROM Opportunity LIMIT 1];
        
        Test.startTest();
        try {
            CaprionWebhookAPI.createCaprionPayment(testOpp.Id, 'UTR111', 'Opportunity', 10000, testOpp.Product__c);
            
            // Test Opportunity context
            CaprionWebhookAPI.createCaprionPayment(testOpp.Id, 'UTR222', 'Opportunity', 20000, testOpp.Product__c);
            
            // Test duplicate UTR prevention
            CaprionWebhookAPI.createCaprionPayment(testOpp.Id, 'UTR222', 'Opportunity', 20000, testOpp.Product__c);
            
        } catch (Exception e) {
            system.debug(e.getMessage());
        }
        // Test Lead context
        Test.stopTest();
    }
}