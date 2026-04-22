/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 20-02-2026
 * @last modified by  : @BK
**/
@isTest
public without sharing class RazorPayResponseControllerTest {
    
    @isTest 
    static void testUnit1() {
        Service_Provider_Onboarding__c objSPOnBoarding = GenericMethodTest.createSPOnBoarding('Test', 'Trust', 'test@test.com', 'Mumbai');
        RestMock mock = new RestMock();
        mock.paymentMethod = 'card';
        mock.udf1 = objSPOnBoarding.Id + '_NA_1000_LicenseFeePaymentController_apiKeyName';
        mock.udf2 = 'dummy product';

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            ApexPages.currentPage().getParameters().Put('razorpay_order_id','1234');
            ApexPages.currentPage().getParameters().Put('razorpay_payment_id','5454878787');
            ApexPages.currentPage().getParameters().Put('error[code]','test');
            RazorPayResponseController obj=new RazorPayResponseController();
            obj.StorePaymentInSystem();
            obj.captureAuthorizedPayment('5454878787', 456456, 'INR');
            obj.transactionCancelled(new List<Payment_Initiated__c> {new Payment_Initiated__c(Additional_param1__c=mock.udf1), new Payment_Initiated__c(Additional_param1__c=mock.udf1)});
        Test.stopTest();
    }

    @isTest
   static void testUnit2() {
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1000, 'opportunityId', 'captured', 'merId', 'INR', 'ApplicationPaymentController');
        PaymentHandler paymentHandler = new PaymentHandler();
        paymentHandler.savePaymentResponse(objResponse);
        paymentHandler.makePaymentStatusToApprove(new Set<Id>());
    }

    @isTest
    static void testUnit3() {
        PaymentHandler.makePaymentStatusToApproveInFuture(new Set<Id>());
    }

    @isTest
    static void testUnit4() {

        Service_Provider_Onboarding__c sp =
            GenericMethodTest.createSPOnBoarding(
                'Test', 'Trust', 'test@test.com', 'Mumbai'
            );

        RestMock mock = new RestMock();
        mock.paymentMethod = 'emi';
        mock.udf1 = sp.Id + '_NA_1000_LicenseFeePaymentController_apiKeyName';
        mock.udf2 = 'dummy product';

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            ApexPages.currentPage().getParameters().put('razorpay_order_id', '1234');
            ApexPages.currentPage().getParameters().put('razorpay_payment_id', '5454878787');

            RazorPayResponseController controller =
                new RazorPayResponseController();
            
            controller.objReqWrapper.bankTXNId = '1234567890';
            controller.fetchEMIPaymentDetails(controller.objReqWrapper);

        Test.stopTest();
    }

    @isTest
    static void testUnit5() {
        Service_Provider_Onboarding__c sp =
            GenericMethodTest.createSPOnBoarding(
                'Test', 'Trust', 'test@test.com', 'Mumbai'
            );

        RestMock mock = new RestMock();
        mock.paymentMethod = 'emi';
        mock.udf1 = sp.Id + '_NA_1000_LicenseFeePaymentController_apiKeyName';
        mock.udf2 = 'dummy product';

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            ApexPages.currentPage().getParameters().put('razorpay_order_id', '1234');
            ApexPages.currentPage().getParameters().put('razorpay_payment_id', '5454878787');

            RazorPayResponseController controller =
                new RazorPayResponseController();
            
            controller.objReqWrapper.bankTXNId = '1234567890';
            controller.fetchEMIPaymentDetails(controller.objReqWrapper);

        Test.stopTest();
    }

    @isTest
    static void testStorePayment_Card() {
        RestMock mock = new RestMock();
        mock.paymentMethod = 'emi';
        mock.udf1 = '_NA_1000_LicenseFeePaymentController_apiKeyName';
        mock.udf2 = 'dummy product';

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            RazorPayResponseController controller =
                new RazorPayResponseController();
            controller.StorePaymentInSystem();
        Test.stopTest();
    }

    @isTest
    static void testUnit6() {
        Service_Provider_Onboarding__c sp =
            GenericMethodTest.createSPOnBoarding(
                'Test', 'Trust', 'test@test.com', 'Mumbai'
            );

        RestMock mock = new RestMock();
        mock.paymentMethod = 'emi';
        mock.udf1 = sp.Id + '_NA_1000_LicenseFeePaymentController_apiKeyName';
        mock.udf2 = 'dummy product';

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            ApexPages.currentPage().getParameters().put('razorpay_order_id', '1234');
            ApexPages.currentPage().getParameters().put('razorpay_payment_id', '5454878787');

            RazorPayResponseController controller =
                new RazorPayResponseController();
            
            controller.objReqWrapper.bankTXNId = '1234567890';
            String result = '{"id":"pay_DG4ZdRK8ZnXC3k","entity":"payment","amount":200000,"currency":"INR","status":"authorized","order_id":null,"invoice_id":null,"international":false,"method":"emi","emi":{"issuer":"ICIC","rate":1300,"duration":6},"acquirer_data":{"auth_code":"828553"},"created_at":1568026077}';
            controller.retrieveEMIDetails(result, controller.objReqWrapper);

        Test.stopTest();
    }

    private class RestMock implements HttpCalloutMock {

        public String paymentMethod; // card | emi
        public String udf1;
        public String udf2;

        public HTTPResponse respond(HTTPRequest req) {

            String body;

            if (paymentMethod == 'emi') {
                body = getEmiResponse();
            } else {
                body = getCardResponse();
            }

            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            res.setStatusCode(200);
            return res;
        }

        private String getCardResponse() {
            return
            '{"entity":"collection","count":1,"items":[{' +
                '"id":"5454878787",' +
                '"entity":"payment",' +
                '"amount":100,' +
                '"currency":"INR",' +
                '"status":"captured",' +
                '"method":"card",' +
                '"notes":{"udf1":"' + udf1 + '","udf2":"' + udf2 + '"},' +
                '"acquirer_data":{"auth_code":"123456"},' +
                '"created_at":1655212834' +
            '}]}';
        }

        private String getEmiResponse() {
            return
            '{"entity":"collection","count":1,"items":[{' +
                '"id":"5454878788",' +
                '"entity":"payment",' +
                '"amount":200000,' +
                '"currency":"INR",' +
                '"status":"authorized",' +
                '"method":"emi",' +
                '"notes":{"udf1":"' + udf1 + '","udf2":"' + udf2 + '"},' +
                '"emi":{' +
                    '"issuer":"ICICI",' +
                    '"rate":1300,' +
                    '"duration":6' +
                '},' +
                '"acquirer_data":{"auth_code":"654321"},' +
                '"created_at":1655212834' +
            '}]}';
        }
    }

}