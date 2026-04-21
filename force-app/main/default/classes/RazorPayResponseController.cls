/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 17-03-2026
 * @last modified by  : @BK
**/
public without sharing class RazorPayResponseController {

    public Map<String,String> mapOfParameters {get;set;}
    public String results {get;set;}
    public String orderId {get;set;}
    public String paymentId {get;set;}
    public PaymentDetailWrapper objReqWrapper {get;set;}
    public GatewayKeyWrapper gatewayKeyWrapper;


    public RazorPayResponseController() {

        mapOfParameters = ApexPages.currentPage().getParameters();
        orderId = null;
        objReqWrapper = new PaymentDetailWrapper();
        gatewayKeyWrapper = new GatewayKeyWrapper();
        for(String key :mapOfParameters.keySet()) {
            System.debug(key + '=>' + mapOfParameters.get(key));
        }
        if(mapOfParameters.containsKey('razorpay_order_id')) {
            orderId = mapOfParameters.get('razorpay_order_id');
            paymentId = mapOfParameters.get('razorpay_payment_id');
        } else if(mapOfParameters.containsKey('error[metadata]')) {
            Map<String,Object> mapOfKeys = (Map<String,Object>)JSON.deserializeUntyped(mapOfParameters.get('error[metadata]'));
            orderId = (String)mapOfKeys.get('order_id');
            paymentId = (String)mapOfKeys.get('payment_id');
        }
        
        if(String.isBlank(orderId)) {
            results = 'REDIRECT=';
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @return PageReference 
    **/
    public PageReference StorePaymentInSystem() {
        System.debug('EnterPaymentFunction');
        if(String.isNotBlank(orderId)) { 
            VerifiedApiKey verifiedApiKey = getVeriredAPIKey();
            if (verifiedApiKey.isVerified) {
                gatewayKeyWrapper = verifiedApiKey.gatewayKeyWrapper;
                List<Payment_Initiated__c> lstPaymentInitated = [SELECT id,Order_Id__c,Merchant_Track_Id__c,Additional_param1__c,Additional_param2__c FROM Payment_Initiated__c WHERE Order_Id__c=:orderId LIMIT 1];
                if(mapOfParameters.containsKey('error[code]') && mapOfParameters.get('error[code]') == 'PAYMENT_FAILED') {
                    //user cancelled the tramsaction.
                    transactionCancelled(lstPaymentInitated);
                } else {
                    //to fetch the Payment.
                    fetchOrder(lstPaymentInitated);
                }
                
                // to fetch the card details
                if(objReqWrapper.modeOfPayment == 'card' && objReqWrapper.status == 'CAPTURED') {
                    objReqWrapper = fetchCardDetails(objReqWrapper);
                } else if(objReqWrapper.modeOfPayment == 'emi' && objReqWrapper.status == 'CAPTURED') {
                    objReqWrapper = fetchEMIPaymentDetails(objReqWrapper);
                }
    
                PaymentHandler objPaymentHandler = new PaymentHandler();
                // objReqWrapper.paymentResponseUrl = nmCommon.getConfigSettings('nm_PaymentErrorResponseURL__c');
                objReqWrapper.merchantId = lstPaymentInitated.size() > 0 ? lstPaymentInitated[0].Merchant_Track_Id__c : null;
    
                System.debug(objReqWrapper);
                String pageUrl = objPaymentHandler.savePaymentResponse(objReqWrapper);
                if (pageUrl == 'success') {
                    PageReference page = new PageReference('/PaymentStatus?ResTrackId=' + objReqWrapper.merchantId);
                    return page;
                }
            }
            
        }
        PageReference page = new PageReference('/PaymentStatus?ResTrackId=');
        return page;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @return VerifiedApiKey 
    **/
    public VerifiedApiKey getVeriredAPIKey() {
        VerifiedApiKey verifiedApiKey = new VerifiedApiKey();
        for (Payment_API_Key__mdt objPaymentAPIKey : [SELECT Id, Label, Base_Url__c, Public_Key__c, Secret_Key__c, Redirect_Url_Page__c, Account_Key__c FROM Payment_API_Key__mdt] ) {
            if (verifySignature(objPaymentAPIKey.Secret_Key__c)) {
                GatewayKeyWrapper objGateWayWrapper = new GatewayKeyWrapper();
                objGateWayWrapper.accountKey = objPaymentAPIKey.Account_Key__c;
                objGateWayWrapper.publicKey = objPaymentAPIKey.Public_Key__c;
                objGateWayWrapper.secretKey = objPaymentAPIKey.Secret_Key__c;
                objGateWayWrapper.redirectUrl = objPaymentAPIKey.Redirect_Url_Page__c;
                objGateWayWrapper.baseUrl = objPaymentAPIKey.Base_Url__c;

                verifiedApiKey.isVerified = true;
                verifiedApiKey.gatewayKeyWrapper = objGateWayWrapper;
                return verifiedApiKey;
            }
        }
        if (!verifiedApiKey.isVerified) {
            for (Batch__c objBatch : [SELECT Id, Razorpay_Account_Id__c, Razorpay_Public_Key__c, Razorpay_Secret_Key__c, Razorpay_Base_Url__c, Razorpay_Redirect_Url_Page__c FROM Batch__c]) {
                if (objBatch.Razorpay_Public_Key__c != null && objBatch.Razorpay_Secret_Key__c != null) {
                    if (verifySignature(objBatch.Razorpay_Secret_Key__c)) {
                        GatewayKeyWrapper objGateWayWrapper = new GatewayKeyWrapper();
                        objGateWayWrapper.accountKey = objBatch.Razorpay_Account_Id__c;
                        objGateWayWrapper.publicKey = objBatch.Razorpay_Public_Key__c;
                        objGateWayWrapper.secretKey = objBatch.Razorpay_Secret_Key__c;
                        objGateWayWrapper.redirectUrl = objBatch.Razorpay_Redirect_Url_Page__c;
                        objGateWayWrapper.baseUrl = objBatch.Razorpay_Base_Url__c;

                        verifiedApiKey.isVerified = true;
                        verifiedApiKey.gatewayKeyWrapper = objGateWayWrapper;
                        return verifiedApiKey;
                    }
                }
            }
        }
        return verifiedApiKey;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param secretKey 
    * @return Boolean 
    **/
    public Boolean verifySignature(String secretKey) {
        if(mapOfParameters.containsKey('razorpay_signature')) {
            String salt = String.valueOf(orderId +'|'+ paymentId);
            Blob data = crypto.generateMac('HmacSHA256',Blob.valueOf(salt), Blob.valueOf(secretKey));
            String generatedSignature = EncodingUtil.convertToHex(data);
            if(mapOfParameters.get('razorpay_signature') == generatedSignature) {
                return true;
            } else {
                return false;
            }
        } else if(mapOfParameters.containsKey('error[code]')) {
            return true;
        } 
        return false;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param lstPaymentInitated 
    **/
    public void fetchOrder(List<Payment_Initiated__c> lstPaymentInitated) {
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
                system.debug('paymentId ---> ' + paymentId);
                // fetchPaymentDetails(paymentId);
                Map<String,Object> mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(result);
                List<Object> lstPaymentItems = (List<Object>)mapOfResponseParameters.get('items');
                System.debug(lstPaymentItems);
                if (lstPaymentItems.size()>0) {
                    Map<String,Object> mapOfAutoResponse = (Map<String,Object>)lstPaymentItems[0];

                    Boolean isPaymentAlreadyCaptured = (String)mapOfAutoResponse.get('status') == 'captured' ? true : false;
                    if(!isPaymentAlreadyCaptured) {
                        captureAuthorizedPayment(paymentId, (Decimal)mapOfAutoResponse.get('amount'), (String)mapOfAutoResponse.get('currency'));
                    } else {
                        if(lstPaymentItems.size() > 1) {
                            Boolean paymentSuccess = false;
                            for (Object objResponse : lstPaymentItems) {
                                if(setPaymentDetails(objResponse,false)) {
                                    paymentSuccess = true;
                                }
                            }
                            if(!paymentSuccess) {
                                setPaymentDetails(lstPaymentItems[0],true);
                            }
                        } else if(lstPaymentItems.size() == 1) {
                            setPaymentDetails(lstPaymentItems[0],true);
                        }
                    }
                } else {
                    transactionCancelled(lstPaymentInitated);
                }
                
                
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param objResponse 
    * @param skipSuccess 
    * @return Boolean 
    **/
    public Boolean setPaymentDetails(Object objResponse, Boolean skipSuccess) {
        Map<String,Object> mapOfPayResponse = (Map<String,Object>)objResponse;
        if((mapOfPayResponse.containskey('status') && mapOfPayResponse.get('status') == 'captured') || skipSuccess ) {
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
        }
        return objReqWrapper.status == 'CAPTURED' ? true : false;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param lstPaymentInitated 
    **/
    public void transactionCancelled(List<Payment_Initiated__c> lstPaymentInitated) {
        if(lstPaymentInitated.size() > 0) {
            Payment_Initiated__c obj = lstPaymentInitated[0];
            objReqWrapper.udf1 = obj.Additional_param1__c;
            objReqWrapper.udf2 = obj.Additional_param2__c;
            objReqWrapper.redirectPaymentPage = obj.Additional_param1__c.split('_')[3];
            objReqWrapper.depositAmount = Decimal.valueOf(obj.Additional_param1__c.split('_')[2]);
            objReqWrapper.responseCode = (String)mapOfParameters.get('error[code]');
            objReqWrapper.responseDescription = 'User cancelled the transaction';
            objReqWrapper.status = 'failed';
            objReqWrapper.detailedGatewayResponse = objReqWrapper.responseDescription;
            objReqWrapper.transactionId = (String)mapOfParameters.get('razorpay_order_id');
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param objReqWrapper 
    * @return PaymentDetailWrapper 
    **/
    public PaymentDetailWrapper fetchCardDetails(PaymentDetailWrapper objReqWrapper) {
        String paymentId = objReqWrapper.BankTXNId;
        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        String paymentUri = gatewayKeyWrapper.baseUrl + 'payments/';
        req.setEndpoint(paymentUri+paymentId+'/card');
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
                objReqWrapper.cardholderName = (String)mapOfResponseParameters.get('name');
                objReqWrapper.cardLast4Digits = (String)mapOfResponseParameters.get('last4');
                objReqWrapper.cardType = (String)mapOfResponseParameters.get('type');
                objReqWrapper.cardNetwork = (String)mapOfResponseParameters.get('network');
                objReqWrapper.cardSubType = (String)mapOfResponseParameters.get('sub_type');
                objReqWrapper.cardIssuerCode = (String)mapOfResponseParameters.get('issuer');
                objReqWrapper.isInternationalCard = Boolean.valueOf(mapOfResponseParameters.get('international'));
                objReqWrapper.isEMIApplied = Boolean.valueOf(mapOfResponseParameters.get('emi'));
                objReqWrapper.modeOfPayment = (String)mapOfResponseParameters.get('type') + ' card';
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
            objReqWrapper.modeOfPayment = 'card';
        }
        return objReqWrapper;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param paymentId 
    **/
    public void captureAuthorizedPayment(String paymentId, Decimal amount, String currencyCode) {
        Map<String, Object> mapOfstr = new Map<String, Object>();
        mapOfstr.put('amount', amount);
        mapOfstr.put('currency', currencyCode);
        Boolean isPaymentCaptured = false;
        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        String paymentUri = gatewayKeyWrapper.baseUrl + 'payments/';
        req.setEndpoint(paymentUri+paymentId+'/capture');
        req.setMethod('POST');
        req.setHeader('Authorization',authorizationHeader);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(mapOfstr));
        System.debug('Request --->'+req.getBody());
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Authentication_API:statusCode = '+statusCode);
            if(statusCode == 200){
                String result = resp.getBody();
                System.debug('RESULT ===>'+result);
                setPaymentDetails(Json.deserializeuntyped(result),true);
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
    }

    public PaymentDetailWrapper fetchEMIPaymentDetails(PaymentDetailWrapper objReqWrapper) {
        String paymentId = objReqWrapper.BankTXNId;
        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        String paymentUri = gatewayKeyWrapper.baseUrl + 'payments/';
        req.setEndpoint(paymentUri + paymentId + '?expand[]=emi');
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
                return retrieveEMIDetails(result, objReqWrapper);
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
        return objReqWrapper;
    }

    public PaymentDetailWrapper retrieveEMIDetails(String result, PaymentDetailWrapper objReqWrapper) {
        System.debug('RESULT ===> ' + result);

        // Deserialize JSON
        Map<String, Object> paymentMap =
            (Map<String, Object>) JSON.deserializeUntyped(result);

        // Optional: ensure this is an EMI payment
        if (paymentMap.containsKey('method')
            && paymentMap.get('method') == 'emi') {

            // Check if EMI object exists
            if (paymentMap.containsKey('emi') && paymentMap.get('emi') != null) {

                Map<String, Object> emiMap =
                    (Map<String, Object>) paymentMap.get('emi');

                // Safe field extraction
                objReqWrapper.emiIssuerBank =
                    emiMap.containsKey('issuer') && emiMap.get('issuer') != null
                    ? (String) emiMap.get('issuer')
                    : null;

                objReqWrapper.emiRate =
                    emiMap.containsKey('rate') && emiMap.get('rate') != null
                    ? Decimal.valueOf(String.valueOf(emiMap.get('rate'))) / 100
                    : null;


                objReqWrapper.emiTenure =
                    emiMap.containsKey('duration') && emiMap.get('duration') != null
                    ? Integer.valueOf(String.valueOf(emiMap.get('duration')))
                    : null;
            }
        }
        return objReqWrapper;
    }

    public class VerifiedApiKey {
        public Boolean isVerified;
        public GatewayKeyWrapper gatewayKeyWrapper;
            public VerifiedApiKey() {
                this.isVerified = false;
                this.gatewayKeyWrapper = new GatewayKeyWrapper();
            }
    }
}