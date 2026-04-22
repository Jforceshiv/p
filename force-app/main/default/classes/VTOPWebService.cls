/**
 * @description       : To cover this class, please run the following test classes: VTOPWebServiceTest and BatchClassForPaymentCheckTest.
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-06-2025
 * @last modified by  : @BK
**/
public without sharing class VTOPWebService {

    private static final String VTOP_GATEWAY_DOMAIN = System.Label.VTOP_Gateway_Domain;
    private static final String VTOP_GATEWAY_PASSWORD = System.Label.VTOPGatewayPassword;
    private static final String VTOP_GATEWAY_MERCHANT_NAME = System.Label.VTOPGatewayMerchantName;

    /**
    * @description 
    * @author @BK | 12-03-2025 
    * @param clientTransactionId 
    * @return List<VTOPPaymentResponseWrapper> 
    **/
    public static List<VTOPPaymentResponseWrapper> getPaymentStatus(String clientTransactionId) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(VTOP_GATEWAY_DOMAIN + '/webapi/webapi/finance/getExternalTransactionStatus');
        req.setMethod('POST');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');
        req.setBody('clientTransactionId=' + clientTransactionId +'&password='+VTOP_GATEWAY_PASSWORD+'&merchantName='+VTOP_GATEWAY_MERCHANT_NAME);
        return handlePaymentStatus(req);
    }

    /**
    * @description 
    * @author @BK | 12-03-2025 
    * @param req 
    * @return VTOPPaymentResponseWrapper 
    **/
    private static List<VTOPPaymentResponseWrapper> handlePaymentStatus(HttpRequest req) {
        Http http = new Http();
        HttpResponse resp;
        List<VTOPPaymentResponseWrapper> response = new List<VTOPPaymentResponseWrapper>();

        try {
            resp = http.send(req);
            if (resp.getStatusCode() == 200) {
                response = VTOPPaymentResponseWrapper.parseList(resp.getBody());
                return response;
            } 
        } catch (Exception e) {
            System.debug(e.getMessage() + ' -- ' + e.getLineNumber());
        }
        return null;
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @param mapOfParameters 
    * @return String 
    **/
    public static String generatePaymentHash(Map<String,String> mapOfParameters) {
        
        String clientTransactionId = mapOfParameters.get('clientTransactionId');
        String emailId = mapOfParameters.get('emailId');
        String registerNumber = mapOfParameters.get('registerNumber');
        Integer paymentAmount = Integer.valueOf(mapOfParameters.get('paymentAmount'));
        String programme = mapOfParameters.get('programme');
        Integer feeType = Integer.valueOf(mapOfParameters.get('feeType'));
        String recipientName = mapOfParameters.get('recipientName');
        Integer admissionYear = getIntegerFromString(mapOfParameters.get('admissionYear'));
        Integer feeYear = getIntegerFromString(mapOfParameters.get('feeYear'));
        Integer feeTerm = getIntegerFromString(mapOfParameters.get('feeTerm'));
        String feePercentage = mapOfParameters.get('feePercentage');
        Integer feeDeductionType = getIntegerFromString(mapOfParameters.get('feeDeductionType'));

        String reqBody = 'clientTransactionId=' + clientTransactionId +'&password=' + VTOP_GATEWAY_PASSWORD + '&merchantName=' + VTOP_GATEWAY_MERCHANT_NAME + '&emailId=' + emailId + '&registerNumber=' + registerNumber + '&paymentAmount=' + paymentAmount + '&programme=' + programme + '&feeType=' + feeType + '&receiptantName=' + recipientName + '&admissionYear=' + admissionYear + '&feeYear=' + feeYear + '&feeTerm=' + feeTerm + '&feePercentage=' + feePercentage + '&feeDeductionType=' + feeDeductionType;
        System.debug('reqBody : ' + reqBody); 

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:VTOPGateway/onlinestudent/generatePaymentHash'); // API path
        req.setMethod('POST');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');
        req.setBody(reqBody);

        return handleResponse(req);
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @param mapOfParameters 
    * @return String 
    **/
    public static String getPaymentHashForValidation(Map<String,String> mapOfParameters) {
        
        String clientTransactionId = mapOfParameters.get('clientTransactionId');
        String transactionId = mapOfParameters.get('transactionId');
        String clientStatus = mapOfParameters.get('clientStatus');
        String message = mapOfParameters.get('message');
        String responseMsg = mapOfParameters.get('responseMsg');
        String responseCode = mapOfParameters.get('responseCode');
        String gateWayTransactionId = mapOfParameters.get('gateWayTransactionId');
        String paymentMode = mapOfParameters.get('paymentMode');
        String gateWayName = mapOfParameters.get('gateWayName');

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:VTOPGateway/onlinestudent/getPaymentHashForValidation'); // API path
        req.setMethod('POST');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');
        req.setBody('clientTransactionId=' + clientTransactionId +'&password=' + VTOP_GATEWAY_PASSWORD + '&merchantName=' + VTOP_GATEWAY_MERCHANT_NAME + '&transactionId=' + transactionId + '&clientStatus=' + clientStatus + '&message=' + message + '&responseMsg=' + responseMsg + '&responseCode=' + responseCode + '&gateWayTransactionId=' + gateWayTransactionId + '&paymentMode=' + paymentMode + '&gateWayName=' + gateWayName);
        System.debug('reqBody : ' + req.getBody());

        return handleResponse(req);
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @param clientTransactionId 
    * @return String 
    **/
    public static String getPaymentReciept(String clientTransactionId) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(VTOP_GATEWAY_DOMAIN + '/webapi/webapi/finance/externalReceipt'); // API path
        req.setMethod('POST');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');
        req.setBody('clientTransactionId=' + clientTransactionId +'&password=' + VTOP_GATEWAY_PASSWORD + '&merchantName=' + VTOP_GATEWAY_MERCHANT_NAME);

        return handleResponse(req);
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @param req 
    * @return String 
    **/
    private static String handleResponse(HttpRequest req) {
        Http http = new Http();
        HttpResponse resp;

        try {
            resp = http.send(req);
            System.debug('statusCode ==>'+resp.getStatusCode());
            System.debug('body ==>'+resp.getBody());
            if (resp.getStatusCode() == 200) {
                return (String)resp.getBody();
            } 
        } catch (Exception e) {
            System.debug(e.getMessage() + ' -- ' + e.getLineNumber());
        }
        return null;
    }

    /**
    * @description 
    * @author @BK | 08-04-2025 
    * @param statusCode 
    * @return String 
    **/
    public static String getStatus(String statusCode) {
        Map<String,String> mapOfStatusVsMsg = new Map<String,String>{
            '1' => 'Failed',
            '2' => 'Success',
            '3' => 'Cancelled by user',
            '4' => 'Payment failed',
            '5' => 'Payment failed',
            '6' => 'Payment already successful'
        };
        return mapOfStatusVsMsg.containsKey(statusCode) ? mapOfStatusVsMsg.get(statusCode) : '';
    }

    public static void setPaymentDetailsFromResponse(VTOPPaymentResponseWrapper response, Payment_Initiated__c payment) {
        PaymentDetailWrapper objReqWrapper = new PaymentDetailWrapper();

        objReqWrapper.merchantId = response.clientTransactionId;
        objReqWrapper.depositAmount = Decimal.valueOf(response.amount);
        objReqWrapper.status = getStatus(response.statusCode) == 'Success' ? 'CAPTURED' : getStatus(response.statusCode);
        objReqWrapper.responseDescription = objReqWrapper.status == 'CAPTURED' ? 'Txn Successful' : (String.isNotBlank(response.responseMsg) ? response.responseMsg : objReqWrapper.status);
        objReqWrapper.transactionDateTime = getDateTimeFromString(response.transactionTimestamp);
        objReqWrapper.currencyCode = 'INR';
        objReqWrapper.feeChrages = 0;
        objReqWrapper.tax = 0;
        objReqWrapper.detailedGatewayResponse = JSON.serialize(response);
        objReqWrapper.BankTXNId = response.bankTxnId;
        objReqWrapper.transactionId = response.transactionId;
        objReqWrapper.modeOfPayment = response.paymentMode;
        objReqWrapper.responseCode = response.errorCode;
        objReqWrapper.paymentGateway = response.gateWayName;

        objReqWrapper.udf1 = payment.Additional_param1__c;
        objReqWrapper.udf2 = payment.Additional_param2__c;
        objReqWrapper.redirectPaymentPage = objReqWrapper.udf1.split('_')[3];
        objReqWrapper.opportunityId = objReqWrapper.udf1.split('_')[1];

        PaymentHandler objPaymentHandler = new PaymentHandler();
        String pageUrl = objPaymentHandler.savePaymentResponse(objReqWrapper);
        System.debug(pageUrl);

    }

    /**
    * @description 
    * @author @BK | 08-04-2025 
    * @param rawTimestamp 
    * @return DateTime //2025-04-08 12:00:04.37406
    **/
    private static DateTime getDateTimeFromString(String rawTimestamp) {
        // Truncate to 3 decimal places (milliseconds)
        if (rawTimestamp.contains('.')) {
            Integer dotIndex = rawTimestamp.indexOf('.');
            String beforeMillis = rawTimestamp.substring(0, dotIndex);
            String millis = rawTimestamp.substring(dotIndex + 1);
            millis = millis.length() > 3 ? millis.substring(0, 3) : millis;
            rawTimestamp = beforeMillis + '.' + millis;
        }

        // Now parse using DateTime.valueOf()
        DateTime dt = DateTime.valueOf(rawTimestamp);
        System.debug('Parsed DateTime: ' + dt);
        return dt;
    }

    private static Integer getIntegerFromString(String str) {
        try {
            return Integer.valueOf(str);
        } catch (Exception e) {
            System.debug('Error parsing integer: ' + e.getMessage());
            return null;
        }
    }

    private static Decimal getDecimalFromString(String str) {
        try {
            Decimal dec = Decimal.valueOf(str);
            // Convert to string and back to remove trailing zeros
            return Decimal.valueOf(String.valueOf(dec));
        } catch (Exception e) {
            System.debug('Error parsing decimal: ' + e.getMessage());
            return null;
        }
    }
}