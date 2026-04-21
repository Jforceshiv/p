/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 24-06-2025
 * @last modified by  : @BK
**/
public without sharing class PaymentCheckHandler {
    private Map<String, Payment_Initiated__c> paymentMap = new Map<String, Payment_Initiated__c>();
    private Map<String, GatewayKeyWrapper> gatewayKeyMap = new Map<String, GatewayKeyWrapper>();
    private Map<String, PaymentResponse> paymentResponseMap = new Map<String, PaymentResponse>();
    
    public static final String RAZORPAY_GATEWAY = 'Razorpay GateWay';
    public static final String VTOP_GATEWAY = 'VTOP GateWay';
    public static final String PAYTM_GATEWAY = 'Paytm GateWay';
    
    /**
    * @description Main method to process payments
    * @author Suyog Deshmukh | 02-17-2025 
    * @param paymentMap 
    **/
    public void processPayments(Map<String, Payment_Initiated__c> paymentMap) {
        this.paymentMap = paymentMap;
        checkPaymentStatus();
        fetchGatewayKeys();
        callPaymentGatewayAPIs();
        updatePaymentStatus();
    }

    /**
    * @description Check if payments are already captured
    * @author Suyog Deshmukh | 02-17-2025 
    **/
    private void checkPaymentStatus() {
        for (Payment__c payment : [SELECT Id, Payment_Status__c, Merchant_Track_Id__c 
                                    FROM Payment__c 
                                    WHERE Merchant_Track_Id__c IN :paymentMap.keySet() 
                                    AND Payment_Status__c IN :ProductHelper.getSetOfPaymentForApprovedStatusForPaymentObject()]) {
            if (paymentMap.containsKey(payment.Merchant_Track_Id__c)) {
                paymentMap.remove(payment.Merchant_Track_Id__c);
                // statusUpdateMap.put(payment.Merchant_Track_Id__c, 'Payment Captured');
                paymentResponseMap.put(payment.Merchant_Track_Id__c, new PaymentResponse('Payment Captured', null, null, null));
            }
        }
    }


    /**
    * @description Fetch gateway keys for processing
    * @author Suyog Deshmukh | 02-17-2025 
    **/
    private void fetchGatewayKeys() {
        for (Batch__c batch : [SELECT Id, Razorpay_Account_Id__c, Razorpay_Public_Key__c, Razorpay_Secret_Key__c, 
                               Razorpay_Base_Url__c, Razorpay_Redirect_Url_Page__c,
                               Paytm_MID__c, Paytm_KEY__c, Paytm_Base_URL__c, Paytm_Redirect_Url_Page__c, Paytm_Website_Key__c 
                               FROM Batch__c ]) {
            
            
            if (batch.Razorpay_Secret_Key__c != null) {
                GatewayKeyWrapper wrapper = new GatewayKeyWrapper();
                wrapper.accountKey = batch.Razorpay_Account_Id__c;
                wrapper.publicKey = batch.Razorpay_Public_Key__c;
                wrapper.secretKey = batch.Razorpay_Secret_Key__c;
                wrapper.redirectUrl = batch.Razorpay_Redirect_Url_Page__c;
                wrapper.baseUrl = batch.Razorpay_Base_Url__c;
                gatewayKeyMap.put(batch.Id + '_RazorPay', wrapper);
            }
            if (batch.Paytm_KEY__c != null) {
                GatewayKeyWrapper pWrapper = new GatewayKeyWrapper();
                pWrapper.publicKey = batch.Paytm_MID__c;
                pWrapper.secretKey = batch.Paytm_KEY__c;
                pWrapper.redirectUrl = batch.Paytm_Redirect_Url_Page__c;
                pWrapper.baseUrl = batch.Paytm_Base_URL__c;
                pWrapper.websiteKey = batch.Paytm_Website_Key__c;
                gatewayKeyMap.put(batch.Id + '_Paytm', pWrapper);
            }
        }
    }


    /**
    * @description Call Razorpay API to check payment status
    * @author Suyog Deshmukh | 02-17-2025 
    **/
    private void callPaymentGatewayAPIs() {
        Map<String, List<VTOPPaymentResponseWrapper>> mapOfResponse = new Map<String, List<VTOPPaymentResponseWrapper>>();
        for (String merchantId : paymentMap.keySet()) {
            Payment_Initiated__c payment = paymentMap.get(merchantId);

            if( payment.Payment_Gateway_Name__c == RAZORPAY_GATEWAY ) {
                String gatewayKey = getGatewayKey(payment);
                if (String.isNotBlank(gatewayKey) && gatewayKeyMap.containsKey(gatewayKey)) {
                    callRazorpayAPI(payment.Order_Id__c, merchantId, gatewayKeyMap.get(gatewayKey), payment);
                }
            } else if(payment.Payment_Gateway_Name__c == VTOP_GATEWAY) {
                // Implement VTOP API call logic here
                List<VTOPPaymentResponseWrapper> responses = VTOPWebService.getPaymentStatus(merchantId);
                if(responses != null && !responses.isEmpty()) {
                    mapOfResponse.put(merchantId, responses);
                }
                
                if(responses == null || responses.isEmpty()) {
                    paymentResponseMap.put(merchantId, new PaymentResponse('Payment Failed', null, null, null));
                }
            } else if(payment.Payment_Gateway_Name__c == PAYTM_GATEWAY) {
                String gatewayKey = getGatewayKey(payment);
                if (String.isNotBlank(gatewayKey) && gatewayKeyMap.containsKey(gatewayKey)) {
                    callPaytmAPI(merchantId, merchantId, gatewayKeyMap.get(gatewayKey), payment);
                }
            }
        }

        if(!mapOfResponse.isEmpty()) {
            for (String merchantId : mapOfResponse.keySet()) {
                callVITAPI(merchantId, paymentMap.get(merchantId), mapOfResponse.get(merchantId));
            }
        }
    }

    /**
    * @description Helper method to get gateway key
    * @author Suyog Deshmukh | 02-17-2025 
    * @param payment 
    * @return String 
    **/
    private String getGatewayKey(Payment_Initiated__c payment) {
        // Lead__r.Batch__r.Paytm_KEY__c, Lead__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Paytm_KEY__c 
        String suffix = payment.Payment_Gateway_Name__c == PAYTM_GATEWAY ? '_Paytm' : '_RazorPay';

        if (payment.Lead__c != null && payment.Lead__r.Batch__c != null) {
            return payment.Lead__r.Batch__c + suffix;
        }
        if (payment.Account__c != null && payment.Account__r.Batch__c != null) {
            return payment.Account__r.Batch__c + suffix;
        }
        return null;
    }


    /**
    * @description Call Razorpay API and update status
    * @author Suyog Deshmukh | 02-17-2025 
    * @param orderId 
    * @param merchantId 
    * @param gatewayKeyWrapper 
    * @param payment 
    **/
    private void callRazorpayAPI(String orderId, String merchantId, GatewayKeyWrapper gatewayKeyWrapper, Payment_Initiated__c payment) {
        List<Object> response = RazorPayResponseHelperHandler.fetchOrderAPI(orderId, gatewayKeyWrapper);
        if (response != null) {
            for (Object obj : response) {
                Map<String, Object> responseMap = (Map<String, Object>) obj;
                String status = (String) responseMap.get('status');
                String responseOrderId = (String) responseMap.get('order_id');
                if (responseOrderId == orderId) {
                    if (status == 'authorized' || status == 'captured' || status == 'failed') {
                        if (status == 'authorized') {
                            RazorPayResponseHelperHandler.captureAuthorizedPayment(responseMap, gatewayKeyWrapper, payment.Merchant_Track_Id__c);
                        } else if (status == 'captured' ||status == 'failed' ) {
                            RazorPayResponseHelperHandler.setPaymentDetailsFromResponse(obj, payment.Merchant_Track_Id__c);
                        }
                    } else {
                        paymentResponseMap.put(merchantId, new PaymentResponse(status, null, null, null));
                    }
                }
            }
        } else {
            paymentResponseMap.put(merchantId, new PaymentResponse('failed', null, null, null));
        }
    }

    private void callVITAPI(String merchantId, Payment_Initiated__c payment, List<VTOPPaymentResponseWrapper> responses) {
        if(responses==null || responses.isEmpty()) {
            return;
        }

        for(VTOPPaymentResponseWrapper response : responses) {
            String status = VTOPWebService.getStatus(response.statusCode);
            if (status == 'Success' || status == 'Payment already successful') {
                VTOPWebService.setPaymentDetailsFromResponse(response, payment);
            } else if (status == 'Failed') {
                paymentResponseMap.put(merchantId, new PaymentResponse(status, response.responseMsg, response.errorCode, response.gateWayName));
            } else {
                paymentResponseMap.put(merchantId, new PaymentResponse(status, response.responseMsg, response.errorCode, response.gateWayName));
            }
        }
    }

    private void callPaytmAPI(String orderId, String merchantId, GatewayKeyWrapper gatewayKeyWrapper, Payment_Initiated__c payment) {
        // 1. Fetch Paytm Status
        Map<String, Object> responseBody = PaytmResponseHelperHandler.fetchPaymentStatusAPI(orderId, gatewayKeyWrapper);
                    
        if (responseBody != null && !responseBody.isEmpty()) {
            Map<String, Object> resultInfo = (Map<String, Object>) responseBody.get('resultInfo');
            String status = (String) resultInfo.get('resultStatus');
                        
            // 2. Map and Save Paytm Status
            if (status == 'TXN_SUCCESS') {
                PaytmResponseHelperHandler.setPaymentDetailsFromResponse(responseBody, merchantId);
                paymentResponseMap.put(merchantId, new PaymentResponse('Payment Captured', (String)resultInfo.get('resultMsg'), (String)resultInfo.get('resultCode'), 'Paytm'));
            } else if (status == 'PENDING') {
                // Do nothing, leave it as pending in Salesforce
            } else {
                paymentResponseMap.put(merchantId, new PaymentResponse(status, (String)resultInfo.get('resultMsg'), (String)resultInfo.get('resultCode'), 'Paytm'));
            }
        } else {
            paymentResponseMap.put(merchantId, new PaymentResponse('failed', 'No response from Paytm API', null, 'Paytm'));
        }
    }

    /**
    * @description Update payment status in the database
    * @author Suyog Deshmukh | 02-17-2025 
    **/
    private void updatePaymentStatus() {
        List<Payment_Initiated__c> paymentsToUpdate = new List<Payment_Initiated__c>();
        for (Payment_Initiated__c payment : [SELECT Id, Payment_Status__c, Merchant_Track_Id__c, Gateway_Detailed_Response__c, Is_Verified__c, Online_Response_Error__c, Error_Code__c, VTOP_Gateway_Name__c
                                             FROM Payment_Initiated__c
                                             WHERE Merchant_Track_Id__c IN :paymentResponseMap.keySet()]) {
            payment.Is_Verified__c = true;
            if (paymentResponseMap.containsKey(payment.Merchant_Track_Id__c)) {
                if(paymentResponseMap.get(payment.Merchant_Track_Id__c).status == 'Payment Captured') {
                    payment.Payment_Status__c = 'Payment Captured';
                } else {
                    payment.Payment_Status__c = paymentResponseMap.get(payment.Merchant_Track_Id__c).failedStatus;
                    payment.Gateway_Detailed_Response__c = paymentResponseMap.get(payment.Merchant_Track_Id__c).status;
                    payment.Online_Response_Error__c = paymentResponseMap.get(payment.Merchant_Track_Id__c).errorMessage;
                    payment.Error_Code__c = paymentResponseMap.get(payment.Merchant_Track_Id__c).errorCode;
                }
                payment.VTOP_Gateway_Name__c = paymentResponseMap.get(payment.Merchant_Track_Id__c).gateWayName;
            }
            paymentsToUpdate.add(payment);
        }

        if (!paymentsToUpdate.isEmpty()) {
            update paymentsToUpdate;
        }
    }

    public class PaymentResponse {
        public String status {get;set;}
        public String failedStatus {get;set;}
        public String errorMessage {get;set;}
        public String errorCode {get;set;}
        public String gateWayName {get;set;}

        public PaymentResponse(String status, String errorMessage, String errorCode, String gateWayName) {
            this.failedStatus = 'Transaction Failed';
            this.status = status;
            this.errorMessage = errorMessage;
            this.errorCode = errorCode;
            this.gateWayName = gateWayName;
        }
    }
}