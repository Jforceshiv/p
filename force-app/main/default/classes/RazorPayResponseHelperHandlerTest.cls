/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 02-20-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class RazorPayResponseHelperHandlerTest {
    @IsTest
    static void methodName(){
        GatewayKeyWrapper gatewayKeyWrapper = new GatewayKeyWrapper();
        gatewayKeyWrapper.publicKey = 'testPublicKey';
        gatewayKeyWrapper.secretKey = 'testSecretKey';
        gatewayKeyWrapper.baseUrl = 'https://api.razorpay.com/v1/';
        Map<String, Object> mapOfResponseObject = new Map<String, Object>{
            'id' => 'testPaymentId',
            'amount' => 1000,
            'currency' => 'INR'
        };
        Map<String, Object> mapOfPayResponse = new Map<String, Object>{
            'status' => 'captured',
            'method' => 'card',
            'id' => 'testPaymentId',
            'order_id' => 'testOrderId',
            'currency' => 'INR',
            'notes' => new Map<String, Object>{
                'udf1' => 'AccountId' +'_'+'objOpp'+'_'+'1000'+'_'+ 'ApplicationPaymentController'+'_'+'apiKeyName',
                'udf2' => 'testUdf2',
                'udf3' => 'testUdf3'
            },
            'fee' => 100,
            'tax' => 10
        };
        
        Test.startTest();
        RazorPayResponseHelperHandler.fetchOrderAPI('12345',gatewayKeyWrapper);
        RazorPayResponseHelperHandler.captureAuthorizedPayment(mapOfResponseObject, gatewayKeyWrapper, '12345');
        RazorPayResponseHelperHandler.setPaymentDetailsFromResponse(mapOfPayResponse, '12345');
        Test.stopTest();
        
    }
}