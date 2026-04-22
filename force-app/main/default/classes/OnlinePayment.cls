/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-09-2024
 * @last modified by  : Suyog Deshmukh
**/
public class OnlinePayment 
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
    public GatewayKeyWrapper gatewayKeyWrapper {get;set;}
  
    public OnlinePayment()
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
        // TranAmount  = TranAmount.substringBefore('.') + '00.00'; // added 00 because razorpay takes last two digits as paise 
        // System.debug('TranAmount '+TranAmount);
        Integer amount = Integer.valueOf(tranAmount);

        // Transfer payment
        Map<String,Object> mapOfTransfer = new Map<String,Object>();
        mapOfTransfer.put('account', gatewayKeyWrapper.accountKey);
        mapOfTransfer.put('amount', amount * 100);
        mapOfTransfer.put('currency', currencyCode);
        mapOfTransfer.put('on_hold', 1);
        mapOfTransfer.put('on_hold_until', 1671222870);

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
            if(statusCode == 200){
                String result = resp.getBody();
                System.debug('RESULT ===>'+result);
                mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(result);
                mapOfResponseParameters.put('return_url',Label.Site_Url + gatewayKeyWrapper.redirectUrl);
                mapOfResponseParameters.put('udf1',mapOfNotes.get('udf1'));
                mapOfResponseParameters.put('udf2',mapOfNotes.get('udf2'));
                mapOfResponseParameters.put('udf3',mapOfNotes.get('udf3'));
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
        return mapOfResponseParameters;
    }
}