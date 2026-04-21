/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 02-14-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class RazorPayResponseHelperHandler {

    public static List<Object> fetchOrderAPI(String orderId, GatewayKeyWrapper gatewayKeyWrapper) {
        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        String paymentUri = gatewayKeyWrapper.baseUrl + 'orders';
        req.setEndpoint(paymentUri+'/'+orderId+'/payments');
        req.setMethod('GET');
        req.setHeader('Authorization',authorizationHeader);
        System.debug('Request --->'+req.getBody());
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Response --->'+resp);
            System.debug('Authentication_API:statusCode = '+statusCode);
            if(statusCode == 200){
                String result = resp.getBody();
                System.debug('RESULT ===>'+result);
                Map<String,Object> mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(result);
                return (List<Object>)mapOfResponseParameters.get('items');
            }
            return new List<Object>();
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
            return new List<Object>();
        }
    }

    public static void captureAuthorizedPayment(Map<String, Object> mapOfResponseObject, GatewayKeyWrapper gatewayKeyWrapper, String merchantId) {
        Map<String, Object> mapOfStr = new Map<String, Object>();
        mapOfStr.put('amount', (Decimal)mapOfResponseObject.get('amount'));
        mapOfStr.put('currency', (String)mapOfResponseObject.get('currency'));
        Boolean isPaymentCaptured = false;
        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        String paymentUri = gatewayKeyWrapper.baseUrl + 'payments/';
        req.setEndpoint(paymentUri+ (String)mapOfResponseObject.get('id') + '/capture');
        req.setMethod('POST');
        req.setHeader('Authorization',authorizationHeader);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(mapOfStr));
        System.debug('Request --->'+req.getBody());
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Authentication_API:statusCode = '+statusCode);
            if(statusCode == 200){
                String result = resp.getBody();
                System.debug('RESULT ===>'+result);
                setPaymentDetailsFromResponse(Json.deserializeuntyped(result),merchantId);
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
    }

    public static void setPaymentDetailsFromResponse(Object objResponse, String merchantId) {
        PaymentDetailWrapper objReqWrapper = new PaymentDetailWrapper();
        Map<String,Object> mapOfPayResponse = (Map<String,Object>)objResponse;
        if((mapOfPayResponse.containskey('status') && mapOfPayResponse.get('status') == 'captured') ) {
            objReqWrapper.status = (String)mapOfPayResponse.get('status');
            objReqWrapper.modeOfPayment = (String)mapOfPayResponse.get('method');
            objReqWrapper.BankTXNId = (String)mapOfPayResponse.get('id');
            objReqWrapper.status = objReqWrapper.status == 'captured' ? 'CAPTURED' : objReqWrapper.status;
            objReqWrapper.responseDescription = objReqWrapper.status == 'CAPTURED' ? 'Txn Successful' : (String)mapOfPayResponse.get('error_description');
            objReqWrapper.detailedGatewayResponse = JSON.serialize(mapOfPayResponse);
            objReqWrapper.responseCode = (String)mapOfPayResponse.get('error_code');
            objReqWrapper.transactionId = (String)mapOfPayResponse.get('order_id');
            objReqWrapper.currencyCode = (String)mapOfPayResponse.get('currency');
            Map<String,Object> mapOfOrderTags = (Map<String,Object>)mapOfPayResponse.get('notes');
            objReqWrapper.udf1 = (String)mapOfOrderTags.get('udf1');
            objReqWrapper.udf2 = (String)mapOfOrderTags.get('udf2');
            objReqWrapper.udf3 = (String)mapOfOrderTags.get('udf3');
            objReqWrapper.redirectPaymentPage = objReqWrapper.udf1.split('_')[3];
            objReqWrapper.opportunityId = objReqWrapper.udf1.split('_')[1];
            objReqWrapper.feeChrages = (Decimal)mapOfPayResponse.get('fee') / 100;
            objReqWrapper.tax = (Decimal)mapOfPayResponse.get('tax') / 100;
            objReqWrapper.merchantId = merchantId;
            PaymentHandler objPaymentHandler = new PaymentHandler();
            String pageUrl = objPaymentHandler.savePaymentResponse(objReqWrapper);
            system.debug(pageUrl);
        }
    }

    
    
}