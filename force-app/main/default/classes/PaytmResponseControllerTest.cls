/**
 * @description       : Test Class for PaytmResponseController
 * @author            : 
 * @group             : 
 * @last modified on  : 
 * @last modified by  : 
**/
@isTest
public without sharing class PaytmResponseControllerTest {

    @testSetup
    static void setupTestData() {
        // Create dummy Batch record so the getVeriredAPIKey loop finds data
        Batch__c objBatch = new Batch__c();
        objBatch.Paytm_MID__c = 'Test_Paytm_MID';
        objBatch.Paytm_KEY__c = 'Test_Paytm_KEY';
        objBatch.Paytm_Base_URL__c = 'https://test.com/';
        objBatch.Paytm_Redirect_Url_Page__c = 'https://test.com/redirect';
        objBatch.Paytm_Website_Key__c = 'Test_Web';
        insert objBatch;

        // Create dummy Payment_Initiated__c record matching the ORDERID tested below
        Payment_Initiated__c objInit = new Payment_Initiated__c();
        objInit.Merchant_Track_Id__c = 'TEST_ORDER_12345';
        objInit.Order_Id__c = 'TEST_ORDER_12345';
        objInit.Additional_param1__c = 'dummyRecId_dummyOppId_1000.00_dummyPage_dummyKey';
        objInit.Additional_param2__c = 'dummyUdf2';
        insert objInit;
    }

    @isTest
    static void testPaytmSuccessResponse() {
        Test.startTest();

        // Simulate incoming URL parameters from Paytm
        ApexPages.currentPage().getParameters().put('ORDERID', 'TEST_ORDER_12345');
        ApexPages.currentPage().getParameters().put('TXNID', '20260309211410000237');
        ApexPages.currentPage().getParameters().put('STATUS', 'TXN_SUCCESS');
        ApexPages.currentPage().getParameters().put('PAYMENTMODE', 'NB');
        ApexPages.currentPage().getParameters().put('BANKTXNID', 'BANK_12345');
        ApexPages.currentPage().getParameters().put('RESPCODE', '01');
        ApexPages.currentPage().getParameters().put('CURRENCY', 'INR');
        ApexPages.currentPage().getParameters().put('UDF_1', 'dummyRecId_dummyOppId_1000.00_dummyPage_dummyKey');
        ApexPages.currentPage().getParameters().put('UDF_2', 'dummyUdf2');
        ApexPages.currentPage().getParameters().put('UDF_3', 'dummyUdf3');
        ApexPages.currentPage().getParameters().put('CHECKSUMHASH', 'dummyChecksumHash12345==');

        PaytmResponseController objController = new PaytmResponseController();
        
        // This will attempt to verify the checksum and process the payment wrapper
        objController.StorePaymentInSystem();

        Test.stopTest();
    }

    @isTest
    static void testPaytmFailureAndFallbackMethods() {
        Test.startTest();

        // 1. Test when Order ID is completely blank
        PaytmResponseController objControllerBlank = new PaytmResponseController();

        // 2. Set Parameters for Failure scenario & test camelCase udf
        ApexPages.currentPage().getParameters().put('ORDERID', 'TEST_ORDER_12345');
        ApexPages.currentPage().getParameters().put('TXNID', '20260309211410000237');
        ApexPages.currentPage().getParameters().put('STATUS', 'TXN_FAILURE');
        ApexPages.currentPage().getParameters().put('RESPMSG', 'User Cancelled Transaction');
        ApexPages.currentPage().getParameters().put('udf1', 'dummyRecId_dummyOppId_1000.00_dummyPage_dummyKey'); // Testing camelCase fallback block
        
        PaytmResponseController objControllerFail = new PaytmResponseController();
        objControllerFail.StorePaymentInSystem(); // Will trigger transactionFailed() internally due to bad checksum
        
        // 3. Directly call setPaymentDetails to hit specific else blocks
        Map<String, String> dummyFailMap = new Map<String, String>{
            'STATUS' => 'TXN_FAILURE',
            'RESPMSG' => 'Transaction Failed by Bank',
            'PAYMENTMODE' => 'CC',
            'TXNID' => '12345',
            'ORDERID' => 'TEST_ORDER_12345',
            'udf1' => 'dummyRecId_dummyOppId_1000.00_dummyPage_dummyKey' // Hitting the else-if camelCase udf1 check
        };
        objControllerFail.setPaymentDetails(dummyFailMap);

        // 4. Directly test transactionFailed method
        List<Payment_Initiated__c> lstInit = [SELECT Id, Order_Id__c, Merchant_Track_Id__c, Additional_param1__c, Additional_param2__c FROM Payment_Initiated__c LIMIT 1];
        objControllerFail.transactionFailed(lstInit, 'Testing direct fail call', 'ERR_001');

        Test.stopTest();
    }
}