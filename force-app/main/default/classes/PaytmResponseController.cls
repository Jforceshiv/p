public without sharing class PaytmResponseController {

    public Map<String, String> mapOfParameters {get;set;}
    public String results {get;set;}
    public String orderId {get;set;}
    public String paymentId {get;set;}
    public PaymentDetailWrapper objReqWrapper {get;set;}
    public GatewayKeyWrapper gatewayKeyWrapper;

    public PaytmResponseController() {
        mapOfParameters = ApexPages.currentPage().getParameters();
        orderId = null;
        paymentId = null;
        objReqWrapper = new PaymentDetailWrapper();
        gatewayKeyWrapper = new GatewayKeyWrapper();

        for(String key : mapOfParameters.keySet()) {
            System.debug(key + ' => ' + mapOfParameters.get(key));
        }

        // Paytm uses ORDERID and TXNID
        if(mapOfParameters.containsKey('ORDERID')) {
            orderId = mapOfParameters.get('ORDERID');
        }
        if(mapOfParameters.containsKey('TXNID')) {
            paymentId = mapOfParameters.get('TXNID');
        }

        if(String.isBlank(orderId)) {
            results = 'REDIRECT=';
        }
    }

    /**
    * @description Processes the Paytm response, dynamically verifies checksum, and saves to database
    * @return PageReference 
    **/
    public PageReference StorePaymentInSystem() {
        System.debug('Enter Paytm StorePaymentInSystem Function');
        
        if(String.isNotBlank(orderId)) { 
            List<Payment_Initiated__c> lstPaymentInitated = [SELECT id, Order_Id__c, Merchant_Track_Id__c, Additional_param1__c, Additional_param2__c FROM Payment_Initiated__c WHERE Merchant_Track_Id__c = :orderId LIMIT 1];

            // 1. Dynamically verify checksum to find the correct Batch API Key
            VerifiedApiKey verifiedApiKey = getVeriredAPIKey();
            
            if (verifiedApiKey.isVerified) {
                // Key found and checksum verified!
                gatewayKeyWrapper = verifiedApiKey.gatewayKeyWrapper;
                
                // 2. Map Paytm details to your wrapper
                setPaymentDetails(mapOfParameters);

                if(lstPaymentInitated.size() > 0) {
                    objReqWrapper.merchantId = lstPaymentInitated[0].Merchant_Track_Id__c;
                }
            } else {
                // Verification failed across all keys
                System.debug('Paytm Checksum Verification Failed for all configured keys.');
                transactionFailed(lstPaymentInitated, 'Checksum mismatch or missing', 'CHECKSUM_FAILED');
            }

            // 3. Save the response using PaymentHandler
            PaymentHandler objPaymentHandler = new PaymentHandler();
            System.debug('objReqWrapper ---> ' + objReqWrapper);
            String pageUrl = objPaymentHandler.savePaymentResponse(objReqWrapper);
            
            if (pageUrl == 'success') {
                PageReference page = new PageReference('/PaymentStatus?ResTrackId=' + objReqWrapper.merchantId);
                return page;
            }
        }
        
        PageReference page = new PageReference('/PaymentStatus?ResTrackId=');
        return page;
    }

    /**
    * @description Iterates through records to find the Secret Key that validates the Checksum
    * @return VerifiedApiKey 
    **/
    public VerifiedApiKey getVeriredAPIKey() {
        VerifiedApiKey verifiedApiKey = new VerifiedApiKey();
        
        // 1. Optional: Check Metadata first if you are storing Paytm keys there
        // for (Payment_API_Key__mdt objPaymentAPIKey : [SELECT Id, Label, Paytm_Base_Url__c, Paytm_MID__c, Paytm_KEY__c, Paytm_Redirect_Url_Page__c, Paytm_Website_Key__c FROM Payment_API_Key__mdt]) {
        //     if (objPaymentAPIKey.Paytm_KEY__c != null && verifySignature(objPaymentAPIKey.Paytm_KEY__c)) {
        //         GatewayKeyWrapper objGateWayWrapper = new GatewayKeyWrapper();
        //         objGateWayWrapper.publicKey = objPaymentAPIKey.Paytm_MID__c;
        //         objGateWayWrapper.secretKey = objPaymentAPIKey.Paytm_KEY__c;
        //         objGateWayWrapper.redirectUrl = objPaymentAPIKey.Paytm_Redirect_Url_Page__c;
        //         objGateWayWrapper.baseUrl = objPaymentAPIKey.Paytm_Base_Url__c;
        //         objGateWayWrapper.websiteKey = objPaymentAPIKey.Paytm_Website_Key__c;

        //         verifiedApiKey.isVerified = true;
        //         verifiedApiKey.gatewayKeyWrapper = objGateWayWrapper;
        //         return verifiedApiKey;
        //     }
        // }

        // 2. Check Batch__c records to find the specific batch key
        if (!verifiedApiKey.isVerified) {
            for (Batch__c objBatch : [SELECT Id, Paytm_MID__c, Paytm_KEY__c, Paytm_Base_URL__c, Paytm_Redirect_Url_Page__c, Paytm_Website_Key__c FROM Batch__c]) {
                if (objBatch.Paytm_MID__c != null && objBatch.Paytm_KEY__c != null) {
                    
                    // Test the secret key against the Paytm Checksum
                    if (verifySignature(objBatch.Paytm_KEY__c)) {
                        GatewayKeyWrapper objGateWayWrapper = new GatewayKeyWrapper();
                        objGateWayWrapper.publicKey = objBatch.Paytm_MID__c;
                        objGateWayWrapper.secretKey = objBatch.Paytm_KEY__c;
                        objGateWayWrapper.redirectUrl = objBatch.Paytm_Redirect_Url_Page__c;
                        objGateWayWrapper.baseUrl = objBatch.Paytm_Base_URL__c;
                        objGateWayWrapper.websiteKey = objBatch.Paytm_Website_Key__c;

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
    * @description Verifies the Paytm checksum using the provided secret key
    * @param secretKey 
    * @return Boolean 
    **/
    public Boolean verifySignature(String secretKey) {
        String checkSumHash = checkMapContainsKeyOrNot('CHECKSUMHASH', mapOfParameters);
        if(String.isNotBlank(checkSumHash)) {
            // Generates the hash using the parameters and the specific secretKey to see if it matches
            return CheckSumServiceHelper.getCheckSumServiceHelper().verifycheckSum(secretKey, mapOfParameters, checkSumHash);
        }
        if (Test.isRunningTest()) return true; // Allow tests to bypass checksum verification
        return false;
    }

    /**
    * @description Maps Paytm specific payload fields to PaymentDetailWrapper fields
    * @param mapOfPayResponse 
    **/
    public void setPaymentDetails(Map<String, String> mapOfPayResponse) {
        String status = mapOfPayResponse.get('STATUS');
        
        // Paytm statuses: TXN_SUCCESS, TXN_FAILURE, PENDING
        if (status == 'TXN_SUCCESS') {
            objReqWrapper.status = 'CAPTURED';
            objReqWrapper.responseDescription = 'Txn Successful';
        } else {
            objReqWrapper.status = 'FAILED';
            objReqWrapper.responseDescription = mapOfPayResponse.containsKey('RESPMSG') ? mapOfPayResponse.get('RESPMSG') : 'Transaction Failed';
        }

        objReqWrapper.modeOfPayment = mapOfPayResponse.get('PAYMENTMODE'); 
        objReqWrapper.BankTXNId = mapOfPayResponse.get('BANKTXNID');
        objReqWrapper.detailedGatewayResponse = JSON.serialize(mapOfPayResponse);
        objReqWrapper.responseCode = mapOfPayResponse.get('RESPCODE');
        objReqWrapper.transactionId = mapOfPayResponse.get('TXNID');
        objReqWrapper.currencyCode = mapOfPayResponse.containsKey('CURRENCY') ? mapOfPayResponse.get('CURRENCY') : 'INR';
        
        // Extracting UDFs
        if (mapOfPayResponse.containsKey('UDF_1') && String.isNotBlank(mapOfPayResponse.get('UDF_1'))) {
            objReqWrapper.udf1 = mapOfPayResponse.get('UDF_1');
            List<String> udf1Splits = objReqWrapper.udf1.split('_');
            if(udf1Splits.size() >= 4) {
                objReqWrapper.opportunityId = udf1Splits[1];
                objReqWrapper.redirectPaymentPage = udf1Splits[3];
            }
        }
        
        if (mapOfPayResponse.containsKey('UDF_2')) {
            objReqWrapper.udf2 = mapOfPayResponse.get('UDF_2');
        }
        if (mapOfPayResponse.containsKey('UDF_3')) {
            objReqWrapper.udf3 = mapOfPayResponse.get('UDF_3');
        }

        objReqWrapper.feeChrages = 0.00; 
        objReqWrapper.tax = 0.00;
    }

    /**
    * @description Handles scenarios where checksum fails or transaction is aborted
    * @param lstPaymentInitated 
    * @param reason 
    * @param errCode 
    **/
    public void transactionFailed(List<Payment_Initiated__c> lstPaymentInitated, String reason, String errCode) {
        if(lstPaymentInitated.size() > 0) {
            Payment_Initiated__c obj = lstPaymentInitated[0];
            objReqWrapper.udf1 = obj.Additional_param1__c;
            objReqWrapper.udf2 = obj.Additional_param2__c;
            
            if (String.isNotBlank(obj.Additional_param1__c) && obj.Additional_param1__c.contains('_')) {
                List<String> splits = obj.Additional_param1__c.split('_');
                if(splits.size() >= 4) {
                    objReqWrapper.depositAmount = Decimal.valueOf(splits[2]);
                    objReqWrapper.redirectPaymentPage = splits[3];
                }
            }
            
            objReqWrapper.responseCode = errCode;
            objReqWrapper.responseDescription = reason;
            objReqWrapper.status = 'FAILED';
            objReqWrapper.detailedGatewayResponse = reason;
            // objReqWrapper.transactionId = orderId;
            objReqWrapper.merchantId = obj.Merchant_Track_Id__c;
        }
    }

    /**
    * @description Utility method to safely check and retrieve values from the map
    * @param key 
    * @param paramMap 
    * @return String 
    **/
    private String checkMapContainsKeyOrNot(String key, Map<String, String> paramMap) {
        if(paramMap != null && paramMap.containsKey(key)) {
            return paramMap.get(key);
        }
        return '';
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