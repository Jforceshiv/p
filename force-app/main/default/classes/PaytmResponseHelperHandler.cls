/**
 * @description       : Helper handler for Paytm Server-to-Server Status API calls
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-03-2026
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class PaytmResponseHelperHandler {

    /**
    * @description Calls the Paytm V3 Order Status API to fetch transaction details
    * @param orderId 
    * @param gatewayKeyWrapper 
    * @return Map<String, Object> (The 'body' node of the Paytm response)
    **/
    public static Map<String, Object> fetchPaymentStatusAPI(String orderId, GatewayKeyWrapper gatewayKeyWrapper) {
        Map<String, String> bodyMap = new Map<String, String>();
        bodyMap.put('mid', gatewayKeyWrapper.publicKey);
        bodyMap.put('orderId', orderId);

        String bodyJson = JSON.serialize(bodyMap);
        String checkSum = CheckSumServiceHelper.getCheckSumServiceHelper().genrateCheckSum(gatewayKeyWrapper.secretKey, bodyJson);

        Map<String, Object> headMap = new Map<String, Object>();
        headMap.put('signature', checkSum);

        Map<String, Object> finalRequest = new Map<String, Object>();
        finalRequest.put('body', bodyMap);
        finalRequest.put('head', headMap);

        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        
        String endpointUrl = gatewayKeyWrapper.baseUrl + 'v3/order/status';
        req.setEndpoint(endpointUrl);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(finalRequest));
        System.debug('Paytm Status Request ---> ' + req.getBody());

        try {
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Paytm Authentication_API:statusCode = ' + statusCode);
            
            if (statusCode == 200) {
                String result = resp.getBody();
                System.debug('Paytm RESULT ===> ' + result);
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(result);
                
                if (responseMap.containsKey('body')) {
                    return (Map<String, Object>) responseMap.get('body');
                }
            }
            return new Map<String, Object>();
        } catch (Exception e) {
            System.debug('Callout Exception Authentication_API : ' + e.getMessage());
            return new Map<String, Object>();
        }
    }

    /**
    * @description Maps the Paytm V3 API response to PaymentDetailWrapper and saves the record
    * @param objResponse 
    * @param merchantId 
    **/
    public static void setPaymentDetailsFromResponse(Object objResponse, String merchantId) {
        PaymentDetailWrapper objReqWrapper = new PaymentDetailWrapper();
        Map<String, Object> mapOfPayResponse = (Map<String, Object>) objResponse;
        
        if (mapOfPayResponse.containsKey('resultInfo')) {
            Map<String, Object> resultInfo = (Map<String, Object>) mapOfPayResponse.get('resultInfo');
            String resultStatus = (String) resultInfo.get('resultStatus');
            
            if (resultStatus == 'TXN_SUCCESS') {
                objReqWrapper.status = 'CAPTURED';
                objReqWrapper.responseDescription = 'Txn Successful';
            } else {
                objReqWrapper.status = 'FAILED';
                objReqWrapper.responseDescription = (String) resultInfo.get('resultMsg');
            }

            objReqWrapper.modeOfPayment = (String) mapOfPayResponse.get('paymentMode'); 
            objReqWrapper.BankTXNId = (String) mapOfPayResponse.get('bankTxnId');
            objReqWrapper.detailedGatewayResponse = JSON.serialize(mapOfPayResponse);
            objReqWrapper.responseCode = (String) resultInfo.get('resultCode');
            objReqWrapper.transactionId = (String) mapOfPayResponse.get('txnId');
            objReqWrapper.currencyCode = mapOfPayResponse.containsKey('currency') ? (String) mapOfPayResponse.get('currency') : 'INR';
            
            if (mapOfPayResponse.containsKey('udf1') && String.isNotBlank((String)mapOfPayResponse.get('udf1'))) {
                objReqWrapper.udf1 = (String) mapOfPayResponse.get('udf1');
                List<String> udf1Splits = objReqWrapper.udf1.split('_');
                if(udf1Splits.size() >= 4) {
                    objReqWrapper.opportunityId = udf1Splits[1];
                    if(String.isNotBlank(udf1Splits[2]) && udf1Splits[2] != 'NA') {
                        objReqWrapper.depositAmount = Decimal.valueOf(udf1Splits[2]);
                    }
                    objReqWrapper.redirectPaymentPage = udf1Splits[3];
                }
            }
            
            if (mapOfPayResponse.containsKey('udf2')) {
                objReqWrapper.udf2 = (String) mapOfPayResponse.get('udf2');
            }
            if (mapOfPayResponse.containsKey('udf3')) {
                objReqWrapper.udf3 = (String) mapOfPayResponse.get('udf3');
            }

            objReqWrapper.merchantId = merchantId;
            objReqWrapper.feeChrages = 0.00;
            objReqWrapper.tax = 0.00;

            if (objReqWrapper.status == 'CAPTURED') {
                PaymentHandler objPaymentHandler = new PaymentHandler();
                String pageUrl = objPaymentHandler.savePaymentResponse(objReqWrapper);
                System.debug('Paytm record created/updated. Returned URL: ' + pageUrl);
            }
        }
    }
}