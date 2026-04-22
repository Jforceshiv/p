/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-06-2025
 * @last modified by  : @BK
**/
public without sharing class VTOPResponseController {

    public Map<String,Object> mapOfParameters {get;set;}
    public String clientStatus {get;set;}
    public String clientTransactionId {get;set;}
    public String transactionId {get;set;}
    public String hashKey {get;set;}
    public String message {get;set;}
    public String responseMsg {get;set;}
    public String paymentMode {get;set;}
    public String responseCode {get;set;}
    public String gateWayTransactionId {get;set;}
    public PaymentDetailWrapper objReqWrapper {get;set;}
    public String gateWayName {get;set;}

    public VTOPResponseController() {
        mapOfParameters = ApexPages.currentPage().getParameters();
        objReqWrapper = new PaymentDetailWrapper();
        System.debug('mapOfParameters ==>'+mapOfParameters);
        if(mapOfParameters!=null && mapOfParameters.containsKey('clientStatus')){
            clientStatus = (String)mapOfParameters.get('clientStatus');
            clientTransactionId = (String)mapOfParameters.get('clientTransactionId');
            transactionId = (String)mapOfParameters.get('transactionId');
            message = (String)mapOfParameters.get('message');
            responseMsg = (String)mapOfParameters.get('responseMsg');
            paymentMode = (String)mapOfParameters.get('paymentMode');
            responseCode = (String)mapOfParameters.get('responseCode');
            gateWayTransactionId = (String)mapOfParameters.get('gateWayTransactionId');
            gateWayName = (String)mapOfParameters.get('gateWayName');
            hashKey = (String)mapOfParameters.get('hashKey');
        }
    }

    public PageReference storePaymentInSystem() {
        System.debug('EnterPaymentFunction');
        System.debug('clientTransactionId ==>'+clientTransactionId);
        if(String.isNotBlank(clientTransactionId) && String.isNotBlank(hashKey)) { 
            List<Payment_Initiated__c> lstPaymentInitated = [SELECT id,Merchant_Track_Id__c,Additional_param1__c,Additional_param2__c,Actual_Payment_Amount__c FROM Payment_Initiated__c WHERE Merchant_Track_Id__c=:clientTransactionId LIMIT 1];
            if(!lstPaymentInitated.isEmpty()) {
                String hashResponseKey = VTOPWebService.getPaymentHashForValidation(convertMap(mapOfParameters));
                if(hashResponseKey == hashKey) {
                    fetchPaymentStatus(lstPaymentInitated);
                } else {
                    transactionCancelled(lstPaymentInitated);
                }

                objReqWrapper.merchantId = lstPaymentInitated.size() > 0 ? lstPaymentInitated[0].Merchant_Track_Id__c : null;
                System.debug(objReqWrapper);

                PaymentHandler objPaymentHandler = new PaymentHandler();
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
    * @author @BK | 12-03-2025 
    * @param lstPaymentInitated 
    **/
    private void fetchPaymentStatus(List<Payment_Initiated__c> lstPaymentInitated) {
        //to fetch the Payment.
        PaymentHandler objPaymentHandler = new PaymentHandler();
        objReqWrapper.merchantId = lstPaymentInitated[0].Merchant_Track_Id__c;
        objReqWrapper.depositAmount = lstPaymentInitated[0].Actual_Payment_Amount__c;
        objReqWrapper.status = getStatus() == 'Success' ? 'CAPTURED' : getStatus();
        objReqWrapper.responseDescription = objReqWrapper.status == 'CAPTURED' ? 'Txn Successful' : (String.isNotBlank(responseMsg) ? responseMsg : objReqWrapper.status);
        objReqWrapper.transactionDateTime = System.now();
        objReqWrapper.currencyCode = 'INR';
        objReqWrapper.feeChrages = 0;
        objReqWrapper.tax = 0;
        objReqWrapper.detailedGatewayResponse = JSON.serialize(mapOfParameters);
        objReqWrapper.udf1 = lstPaymentInitated[0].Additional_param1__c;
        objReqWrapper.udf2 = lstPaymentInitated[0].Additional_param2__c;
        objReqWrapper.redirectPaymentPage = objReqWrapper.udf1.split('_')[3];
        objReqWrapper.opportunityId = objReqWrapper.udf1.split('_')[1];
        objReqWrapper.transactionId = transactionId;
        objReqWrapper.paymentGateway = gateWayName;
        objReqWrapper.bankTxnId = String.isNotBlank(gateWayTransactionId) ? gateWayTransactionId : '';
        objReqWrapper.modeOfPayment = String.isNotBlank(paymentMode) && paymentMode!='null' ? paymentMode : '';
        objReqWrapper.responseCode = (String)mapOfParameters.get('responseCode');
    }

    /**
    * @description 
    * @author @BK | 12-03-2025 
    * @param lstPaymentInitated 
    **/
    public void transactionCancelled(List<Payment_Initiated__c> lstPaymentInitated) {
        if(lstPaymentInitated.size() > 0) {
            Payment_Initiated__c obj = lstPaymentInitated[0];
            objReqWrapper.udf1 = obj.Additional_param1__c;
            objReqWrapper.udf2 = obj.Additional_param2__c;
            objReqWrapper.redirectPaymentPage = obj.Additional_param1__c.split('_')[3];
            objReqWrapper.opportunityId = objReqWrapper.udf1.split('_')[1];
            objReqWrapper.depositAmount = Decimal.valueOf(obj.Additional_param1__c.split('_')[2]);
            objReqWrapper.responseCode = (String)mapOfParameters.get('responseCode');
            objReqWrapper.responseDescription = String.isNotBlank(responseMsg) ? responseMsg : 'Transaction Failed';
            objReqWrapper.status = 'failed';
            objReqWrapper.detailedGatewayResponse = objReqWrapper.responseDescription;
            objReqWrapper.transactionId = transactionId;
            objReqWrapper.paymentGateway = gateWayName;
            objReqWrapper.bankTxnId = String.isNotBlank(gateWayTransactionId) ? gateWayTransactionId : '';
            objReqWrapper.modeOfPayment = String.isNotBlank(paymentMode) && paymentMode!='null' ? paymentMode : '';
        }
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @return String 
    **/
    public String getStatus() {
        Map<String,String> mapOfStatusVsMsg = new Map<String,String>{
            '1' => 'Failed',
            '2' => 'Success',
            '3' => 'Cancelled by user',
            '4' => 'Payment failed',
            '5' => 'Payment failed',
            '6' => 'Payment already successful'
        };
        return mapOfStatusVsMsg.containsKey(clientStatus) ? mapOfStatusVsMsg.get(clientStatus) : '';
    }

    /**
    * @description 
    * @author @BK | 27-03-2025 
    * @param inputMap 
    * @return Map<String, String> 
    **/
    private Map<String, String> convertMap(Map<String, Object> inputMap) {
        Map<String, String> outputMap = new Map<String, String>();

        for (String key : inputMap.keySet()) {
            if (inputMap.get(key) != null) {
                outputMap.put(key, String.valueOf(inputMap.get(key)));
            } else {
                outputMap.put(key, null);
            }
        }
        return outputMap;
    }

    /**
    * @description 
    * @author @BK | 14-04-2025 
    * @return String 
    **/
    private String getBankTxnId() {
        String bankTXNId = '';
        List<VTOPPaymentResponseWrapper> responses = VTOPWebService.getPaymentStatus(clientTransactionId);
        if(!responses.isEmpty()) {
            for (VTOPPaymentResponseWrapper objResponse : responses) {
                if(objResponse.clientTransactionId == clientTransactionId) {
                    bankTXNId = objResponse.bankTxnId;
                    break;
                }
            }
        }
        return bankTXNId;
    }
}