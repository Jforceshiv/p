/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-04-2025
 * @last modified by  : @BK
**/
@isTest
public without sharing class BatchClassForPaymentCheckTest {
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 50000, 'Semester 1 & 2');

        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        update new Batch__c(Id = objAccount.Batch__c,  
                            Razorpay_Public_Key__c = '12345', 
                            Razorpay_Secret_Key__c = '123456',
                            Paytm_MID__c = 'Test_Paytm_MID',
                            Paytm_KEY__c = 'Test_Paytm_KEY',
                            Paytm_Base_URL__c = 'https://securestage.paytmpayments.com/');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        Payment_Initiated__c objPayInitiated = new Payment_Initiated__c(Amount__c = 30000, Account__c = objAccount.Id,Payment_Status__c = 'Transaction Failed', Order_Id__c = '1234', Payment_Gateway_Name__c = 'Razorpay GateWay',Opportunity__c = objOpportunity.Id, Merchant_Track_Id__c = '875412145784');
        insert objPayInitiated;

        Account objAccount1 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test1@test.com', '99966999', 'Web', 'MBA', 'VIT');
        update new Batch__c(Id = objAccount.Batch__c);
        Opportunity objOpportunity1 = GenericMethodTest.createOpportunityByAccount(objAccount1, pbEntry1, '1', false, 'Pending Payment');
        Payment_Initiated__c objPayInitiated1 = new Payment_Initiated__c(Amount__c = 30000, Account__c = objAccount1.Id,Payment_Status__c = 'Transaction Failed', Order_Id__c = '1234', Payment_Gateway_Name__c = 'VTOP GateWay',Opportunity__c = objOpportunity1.Id, Merchant_Track_Id__c = '875412145785');
        insert objPayInitiated1;

        // Added Paytm Payment Initiated Record
        Account objAccount2 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test2@test.com', '99966998', 'Web', 'MBA', 'VIT');
        update new Batch__c(Id = objAccount2.Batch__c, Paytm_MID__c = 'Test_Paytm_MID', Paytm_KEY__c = 'Test_Paytm_KEY', Paytm_Base_URL__c = 'https://securestage.paytmpayments.com/');
        Opportunity objOpportunity2 = GenericMethodTest.createOpportunityByAccount(objAccount2, pbEntry1, '1', false, 'Pending Payment');
        Payment_Initiated__c objPayInitiated2 = new Payment_Initiated__c(Amount__c = 30000, Account__c = objAccount2.Id,Payment_Status__c = 'Transaction Failed', Order_Id__c = 'PAYTM1234', Payment_Gateway_Name__c = 'Paytm GateWay',Opportunity__c = objOpportunity2.Id, Merchant_Track_Id__c = 'PAYTM1234');
        insert objPayInitiated2;
    }

    @IsTest
    static void methodName(){
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        RazorpayMockResponse rest = new RazorpayMockResponse();
        rest.udf1 = objOpp.AccountId +'_'+objOpp.Id+'_'+1000+'_'+ 'ApplicationPaymentController'+'_'+'apiKeyName';
        rest.udf2 = 'dummy product';
        Test.setMock(HttpCalloutMock.class, rest);
        
        Test.startTest();
        Database.executeBatch(new BatchClassForPaymentCheck(), 50);
        PaymentInitiatedButtonActionHandler.callPaymentCheckBatchClass([SELECT Id FROM Payment_Initiated__c LIMIT 1].Id);
        Test.stopTest();
        
    }

    @isTest
    static void VTOPPaymentCheck(){
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity WHERE Account.PersonEmail='test1@test.com' LIMIT 1];
        List<Payment_Initiated__c> lst = [SELECT Id,Additional_param1__c,Additional_param2__c FROM Payment_Initiated__c WHERE Payment_Gateway_Name__c='VTOP GateWay' LIMIT 1];
        VTOPMockResponse rest = new VTOPMockResponse();
        lst[0].Additional_param1__c = objOpp.AccountId +'_'+objOpp.Id+'_'+1000+'_'+ 'ApplicationPaymentController'+'_'+'apiKeyName';
        lst[0].Additional_param2__c = 'dummy product';
        update lst;
        Test.setMock(HttpCalloutMock.class, rest);
        
        Test.startTest();
            Database.executeBatch(new BatchClassForPaymentCheck(), 50);
            PaymentInitiatedButtonActionHandler.callPaymentCheckBatchClass(lst[0].Id);
        Test.stopTest();
        
    }
    
    @isTest
    static void PaytmPaymentCheck(){
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity WHERE Account.PersonEmail='test2@test.com' LIMIT 1];
        List<Payment_Initiated__c> lst = [SELECT Id, Additional_param1__c, Additional_param2__c FROM Payment_Initiated__c WHERE Payment_Gateway_Name__c='Paytm GateWay' LIMIT 1];
        
        PaytmMockResponse rest = new PaytmMockResponse();
        rest.udf1 = objOpp.AccountId +'_'+objOpp.Id+'_'+30000+'_'+ 'ApplicationPaymentController'+'_'+'apiKeyName';
        rest.udf2 = 'dummy product';
        
        lst[0].Additional_param1__c = rest.udf1;
        lst[0].Additional_param2__c = rest.udf2;
        update lst;
        
        Test.setMock(HttpCalloutMock.class, rest);
        
        Test.startTest();
            Database.executeBatch(new BatchClassForPaymentCheck(), 50);
            PaymentInitiatedButtonActionHandler.callPaymentCheckBatchClass(lst[0].Id);
        Test.stopTest();
    }

    private class RazorpayMockResponse implements HttpCalloutMock {
        public String udf1 = '';
        public String udf2 = '';
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{"entity":"collection","count":1,"type":"credit","items":[{"id":"5454878787","entity":"payment","amount":100,"currency":"INR","status":"captured","order_id":"1234","invoice_id":null,"international":false,"method":"card","amount_refunded":0,"refund_status":null,"captured":true,"description":"","card_id":"card_Be7AhhLtm1gxzc","bank":null,"wallet":null,"vpa":null,"email":"gaurav.kumar@example.com","contact":"+919999999999","customer_id":"cust_Be6N4O63pXzmqK","token_id":"token_BhNxzjrZvkqLWr","notes":{"udf1": "'+udf1+'","udf2": "'+udf2+'"},"fee":0,"tax":0,"error_code":null,"error_description":null,"error_source":null,"error_step":null,"error_reason":null,"acquirer_data":{"auth_code":null},"created_at":1655212834}]}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    private class VTOPMockResponse implements HttpCalloutMock {
        public String udf1 = '';
        public String udf2 = '';
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '[{"transactionId":"M12345","merchantName":"VL000000123","clientTransactionId":"875412145785","statusCode":2,"paymentStatus":"Success","receiptName":"Arun Kumar","amount":"1200","transactionTimestamp": "2025-04-01 17:13:12.439763"}]';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    private class PaytmMockResponse implements HttpCalloutMock {
        public String udf1 = '';
        public String udf2 = '';
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{"body":{"resultInfo":{"resultStatus":"TXN_SUCCESS","resultCode":"01","resultMsg":"Txn Success"},"txnId":"20260309211410000237851449103229028","bankTxnId":"15181995592","orderId":"PAYTM1234","txnAmount":"30000.00","txnType":"SALE","gatewayName":"HDFC","bankName":"HDFC Bank","mid":"Test_Paytm_MID","paymentMode":"NB","refundAmt":"0.0","txnDate":"2026-03-09 19:39:43.0","udf1":"'+udf1+'","udf2":"'+udf2+'"},"head":{"responseTimestamp":"1773139943287","version":"v1","signature":"dummySignatureHash="}}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }
    
}