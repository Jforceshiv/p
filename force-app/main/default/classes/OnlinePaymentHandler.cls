/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-13-2025
 * @last modified by  : Suyog Deshmukh
**/
public class OnlinePaymentHandler
{
    //Properties to get values from page, will be different for different transactions. 
    public String tranTrackid{get;set;}
    public String tranAmount{get;set;}
    public String recordId{get;set;}
    public String opportunityId{get;set;}
    public decimal depositAmount {get;set;}
    public String postPaymentPage {get;set;}
    public String redirectPaymentPage {get;set;}
    public String paymentType {get;set;}
    public string apiKeyName {get;set;}
    public String paymentMethod {get;set;}
    public Decimal actualProductAmount {get;set;}

    public GatewayKeyWrapper gatewayKeyWrapper {get;set;}
  
    public OnlinePaymentHandler()
    {
        tranTrackid = '';
        tranAmount = '';
        recordId = '';
        opportunityId = '';
        depositAmount = 0;
        postPaymentPage = '';
        redirectPaymentPage = 'NA';
        paymentType = '';
        apiKeyName = '';
        GatewayKeyWrapper = new GatewayKeyWrapper();
        paymentMethod = ''; // Downpayment, InstallmentDue, FixedInstallment
        actualProductAmount = 0;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @return Map<String, Object> 
    **/
    public Map<String,Object> createRazorPayOrderRequest() {
        if(String.isBlank(postPaymentPage)){
            postPaymentPage = 'NA';
        }
        if (String.isBlank(opportunityId)) {
            opportunityId = 'NA';
        }
        if (String.isBlank(apiKeyName)) {
            apiKeyName = 'NA';
        }
        // String CurrencyCode = isInternational ? 'USD' : 'INR';
        String currencyCode = 'INR'; 
        System.debug('CurrencyCode ==>'+CurrencyCode);
        Map<String,Object> mapOfResponseParameters = new Map<String,Object>();
        /* 
        Note : json object Key-value pair that can be used to store additional information about the entity. 
        Maximum 15 key-value pairs, 256 characters (maximum) each. 
        For example, "note_key": "Beam me up Scotty” 
        */
        Map<String,String> mapOfNotes = new Map<String,String>();
        // udf1 = recordId_opportunityId_depositAmount_redirectPaymentPage_apiKeyName;
        mapOfNotes.put('udf1',recordId +'_'+opportunityId+'_'+depositAmount+'_'+redirectPaymentPage+'_'+apiKeyName);
        mapOfNotes.put('udf2',paymentType);
        mapOfNotes.put('udf3',paymentMethod);
        // TranAmount  = TranAmount.substringBefore('.') + '00.00'; // added 00 because razorpay takes last two digits as paise 
        // System.debug('TranAmount '+TranAmount);
        Decimal amount = Decimal.valueOf(tranAmount);

        // Transfer payment
        Map<String,Object> mapOfTransfer = new Map<String,Object>();
        mapOfTransfer.put('account', gatewayKeyWrapper.accountKey);
        mapOfTransfer.put('amount', amount* 100);
        mapOfTransfer.put('currency', currencyCode);
        mapOfTransfer.put('on_hold', 0);

        Map<String,Object> mapOfParametersToPass = new Map<String,Object>();
        mapOfParametersToPass.put('amount',amount * 100); // Dollar subunits 100 cents = 1 Dollar
        mapOfParametersToPass.put('currency',currencyCode);
        mapOfParametersToPass.put('receipt',tranTrackid);
        mapOfParametersToPass.put('notes',mapOfNotes);
        if (gatewayKeyWrapper.accountKey != null) {
            mapOfParametersToPass.put('transfers',new List<Object>{mapOfTransfer});

        }
        String jsonBodyParam = JSON.serialize(mapOfParametersToPass);
        System.debug('Before mapOfParametersToPass = '+jsonBodyParam);

        Blob headerValue = Blob.valueOf(gatewayKeyWrapper.publicKey +':'+gatewayKeyWrapper.secretKey);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        String RazorpayOrderUrl = gatewayKeyWrapper.baseUrl + 'orders';
        if(Test.isRunningTest()) { 
            RazorpayOrderUrl = Label.Site_Url;
        }

        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();

        req.setEndpoint(RazorpayOrderUrl);
        req.setMethod('POST');
        req.setHeader('Authorization',authorizationHeader);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(jsonBodyParam);
        System.debug('Request --->'+req.getBody());
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Response --->'+resp);
            System.debug('Authentication_API:statusCode = '+statusCode);
            String result = resp.getBody();
            System.debug('RESULT ===>'+result);
            if(statusCode == 200){
                mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(result);
                mapOfResponseParameters.put('return_url',gatewayKeyWrapper.redirectUrl);
                mapOfResponseParameters.put('udf1',mapOfNotes.get('udf1'));
                mapOfResponseParameters.put('udf2',mapOfNotes.get('udf2'));
                mapOfResponseParameters.put('udf3',mapOfNotes.get('udf3'));
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
        return mapOfResponseParameters;
    }

    /**
    * @description 
    * @author @BK | 11-03-2025 
    * @return Map<String, Object> 
    **/
    public Map<String,Object> createVTOPRequest(Map<String,String> mapOfPaymentDetails) {
        if(String.isBlank(postPaymentPage)){
            postPaymentPage = 'NA';
        }
        if (String.isBlank(opportunityId)) {
            opportunityId = 'NA';
        }
        apiKeyName = 'NA';

        try {
            String feeType = paymentType == 'Application Fee' ? '1' : '2';
            feeType = depositAmount == 11200 ? '4' : depositAmount == 10000 ? '3' : feeType; // 3 for Installment
            String feeDeductionType = feeType == '2' ? mapOfPaymentDetails.get('feeDeductionType') : null;

            Map<String,String> mapOfParameters = new Map<String,String>{
                'clientTransactionId' => tranTrackid,
                'registerNumber' => mapOfPaymentDetails.get('registerNumber'),
                'paymentAmount' => paymentMethod == 'FixedInstallment' ? String.valueOf(Integer.valueOf(actualProductAmount)) : String.valueOf(Integer.valueOf(depositAmount)),
                'programme' => mapOfPaymentDetails.get('programme'),
                'feeType' => feeType,
                'recipientName' => mapOfPaymentDetails.get('recipientName'),
                'emailId' => mapOfPaymentDetails.get('emailId'),
                'admissionYear' => mapOfPaymentDetails.get('admissionYear'),
                'feeYear' => mapOfPaymentDetails.get('feeYear'),
                'feeTerm' => mapOfPaymentDetails.get('feeTerm'),
                'feePercentage' => mapOfPaymentDetails.get('feePercentage'),
                'feeDeductionType' => feeDeductionType
            };
            for (String mapKey : mapOfParameters.keySet()) {
                System.debug(mapKey + '=>' + mapOfParameters.get(mapKey));
            }
            String hashValue = VTOPWebService.generatePaymentHash(mapOfParameters);
    
            if(String.isBlank(hashValue)){
                return new Map<String,Object>{
                    'error' => 'hashValue is blank'
                };
            }
    
            String udf1 = recordId +'_'+opportunityId+'_'+depositAmount+'_'+redirectPaymentPage+'_'+apiKeyName;
            Map<String,Object> mapOfResponseParameters = new Map<String,Object>{
                'amount' => paymentMethod == 'FixedInstallment' ? String.valueOf(Integer.valueOf(actualProductAmount)) : String.valueOf(Integer.valueOf(depositAmount)),
                'currency' => 'INR', 
                'orderId' => tranTrackid,
                'udf1' => udf1,
                'udf2' => paymentType,
                'udf3' => paymentMethod,
                'hashValue'=> hashValue,
                'feeType' => feeType,
                'admissionYear' => mapOfPaymentDetails.get('admissionYear'),
                'feeYear' => mapOfPaymentDetails.get('feeYear'),
                'feeTerm' => mapOfPaymentDetails.get('feeTerm'),
                'feePercentage' => mapOfPaymentDetails.get('feePercentage'),
                'feeDeductionType' => feeDeductionType
            };
    
            return mapOfResponseParameters;
        } catch (Exception error) {
            System.debug('Error ==> ' + error.getMessage());
        } 
        
        return null;
    }

    public Map<String, Object> createPaytmOrderRequest(Map<String, String> mapOfPaymentDetail) {
        if(String.isBlank(postPaymentPage)){
            postPaymentPage = 'NA';
        }
        if (String.isBlank(opportunityId)) {
            opportunityId = 'NA';
        }
        apiKeyName = 'Paytm';

        String custId = String.isBlank(opportunityId) ? recordId : opportunityId;

        Map<String, Object> txnAmount = new Map<String, Object>();
        txnAmount.put('value', tranAmount); 
        txnAmount.put('currency', 'INR');

        Map<String, Object> userInfo = new Map<String, Object>();
        userInfo.put('custId', custId);
        userInfo.put('mobileNo', mapOfPaymentDetail.get('mobileNo'));
        userInfo.put('email', mapOfPaymentDetail.get('emailId'));

        Map<String, Object> body = new Map<String, Object>();
        body.put('requestType', 'Payment');
        body.put('mid', gatewayKeyWrapper.publicKey);
        body.put('websiteName', gatewayKeyWrapper.websiteKey);
        body.put('orderId', tranTrackid);
        body.put('callbackUrl', gatewayKeyWrapper.redirectUrl);
        body.put('txnAmount', txnAmount);
        body.put('userInfo', userInfo);
        
        // Adding UDFs to body if needed (Paytm allows these in the body)
        body.put('extendInfo', new Map<String, String>{
            'udf1' => recordId +'_'+opportunityId+'_'+depositAmount+'_'+redirectPaymentPage+'_'+apiKeyName,
            'udf2' => paymentType,
            'udf3' => paymentMethod
        });

        // 3. Generate Checksum (Signature)
        // Note: Paytm V1 API requires checksum of the "body" string
        String bodyJson = JSON.serialize(body);
        system.debug('Body JSON for Checksum ==>'+bodyJson);
        String checkSum = CheckSumServiceHelper.getCheckSumServiceHelper().genrateCheckSum(gatewayKeyWrapper.secretKey, bodyJson);

        // 4. Prepare Final JSON Structure
        Map<String, Object> head = new Map<String, Object>();
        head.put('signature', checkSum);

        Map<String, Object> finalRequestMap = new Map<String, Object>();
        finalRequestMap.put('body', body);
        finalRequestMap.put('head', head);

        String finalJsonBody = JSON.serialize(finalRequestMap);

        // 5. HTTP Callout
        String paytmUrl = gatewayKeyWrapper.baseUrl+'theia/api/v1/initiateTransaction?mid=' + 
                        gatewayKeyWrapper.publicKey + '&orderId=' + tranTrackid;

        HttpRequest req = new HttpRequest();
        req.setEndpoint(paytmUrl);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(finalJsonBody);

        Map<String, Object> mapOfResponseParameters = new Map<String, Object>();
        try {
            Http http = new Http();
            HttpResponse resp = http.send(req);
            
            if (resp.getStatusCode() == 200) {
                Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());
                // Paytm returns a 'body' containing a 'txnToken'
                Map<String, Object> respBody = (Map<String, Object>) responseBody.get('body');
                Map<String, String> mapOfExtendedInfo = (Map<String, String>) body.get('extendInfo');
                mapOfResponseParameters = respBody;
                mapOfResponseParameters.put('reqBody', bodyJson);
                mapOfResponseParameters.put('txnToken', respBody.get('txnToken'));
                mapOfResponseParameters.put('orderId', tranTrackid);
                mapOfResponseParameters.put('return_url',gatewayKeyWrapper.redirectUrl);
                mapOfResponseParameters.put('udf1',mapOfExtendedInfo.get('udf1'));
                mapOfResponseParameters.put('udf2',mapOfExtendedInfo.get('udf2'));
                mapOfResponseParameters.put('udf3',mapOfExtendedInfo.get('udf3'));
            }
        } catch (Exception e) {
            System.debug('Paytm Callout Error: ' + e.getMessage());
        }

        return mapOfResponseParameters;
    }
}