/**
 * @description       :
 * @author            : Hrithik Gupta
 * @group             :
 * @last modified on  : 04-20-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class AdditionalPaymentController {
    
    public String recordId {get;set;}
    public Map<String, ProductDetailsWrapper> mapOfProductNameVsProductDetails;
    public String jsonMapOfProductNameVsProductDetails {get;set;}
    public List<SelectOption> lstPaymentOptions {get;set;}
    public String productSelected {get;set;}
    public String paymentGateWayName;
    public RecordDetails recordDetails {get;set;}
    public string errorMessage {get;set;}
    public string apiKeyName;
    public string redirectPaymentPage;
    public Boolean isPaymentAlreadyDone {get;set;}
    public Map<String, PaymentWrapper> mapOfPayDetails {get;set;}
    public GatewayKeyWrapper gatewayKeyWrapper;
    
    public AdditionalPaymentController() {
        recordDetails = new recordDetails();
        recordId = ApexPages.currentPage().getParameters().get('id');
        mapOfProductNameVsProductDetails = new Map<String, ProductDetailsWrapper>();
        lstPaymentOptions = new List<SelectOption>();
        mapOfPayDetails = new Map<String, PaymentWrapper>();
        productSelected = null;
        jsonMapOfProductNameVsProductDetails = '';
        paymentGateWayName = 'Razorpay GateWay';
        apiKeyName = 'LicenseFee';
        redirectPaymentPage = 'AdditionalPaymentController';
        errorMessage = '';
        isPaymentAlreadyDone =false;
        gatewayKeyWrapper = new GatewayKeyWrapper();
        if (String.isNotBlank(recordId)) {
            getRecordDetails(recordId);
        }
        if (recordDetails.objSPCR != null) {
            getPaymentDetails(recordId);
            if (mapOfPayDetails.isEmpty()) {
                isPaymentAlreadyDone = false;
                configurePaymentOptions();
            } else {
                isPaymentAlreadyDone = true;
            }
        }
    }
    
    
    
    /**
     * @description Fetches payment details for the given recordId and populates mapOfPayDetails.
     * @author Hrithik Gupta | 01-08-2025
     * @param recordId
     **/
    private void getPaymentDetails(String recordId) {
        Set<String> lstPayStatus = new Set<String>{'Payment Approved', 'Payment Made'};
        for (Payment__c objPay : [SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c, Product__r.Product_Name__c 
                                  FROM Payment__c 
                                  WHERE Service_Provider_Change_Request__c = :recordId 
                                  AND Payment_Status__c IN :lstPayStatus 
                                  AND Merchant_Track_Id__c != null]) {
            PaymentWrapper  PaymentWrapper = mapOfPayDetails.containsKey(objPay.Merchant_Track_Id__c) ? mapOfPayDetails.get(objPay.Merchant_Track_Id__c) : new PaymentWrapper();
            PaymentWrapper.totalAmount += objPay.Amount__c;
            PaymentWrapper.paymentType = String.isNotBlank(PaymentWrapper.paymentType) ? PaymentWrapper.paymentType + ' + ' + objPay.Product__r.Product_Name__c : objPay.Product__r.Product_Name__c;
            PaymentWrapper.merchantId = objPay.Merchant_Track_Id__c;
            PaymentWrapper.paymentStatus = 'PAID';
            PaymentWrapper.paymentDateStr = objPay.Transaction_Date__c.format('MMMMM dd, yyyy');
            mapOfPayDetails.put(objPay.Merchant_Track_Id__c, PaymentWrapper);
        }
    }
    
    /**
     * @description Configures available payment options based on pricebook and type of change.
     * @author Hrithik Gupta | 01-08-2025
     **/
    private void configurePaymentOptions() {
        List<PricebookEntry> getProgramPricebookLst = getLstPriceBookByPriceBookNameAndTypeOfChange(Label.Default_Pricebook_Name,recordDetails.objSPCR.Type_of_Change__c);
        System.debug('getProgramPricebookLst size ==>'+getProgramPricebookLst.size());
        List<String> lstOfFeesLabel = new List<String>();
        for (PricebookEntry objPricebook : getProgramPricebookLst) {
            ProductDetailsWrapper productDetailsWrapper = new ProductDetailsWrapper();
            productDetailsWrapper.productName = objPricebook.Product2.Product_Name__c;
            productDetailsWrapper.productAmount = recordDetails.type == 'Purchase License' ? recordDetails.objSPCR.Applicable_Charges__c : objPricebook.UnitPrice;
            productDetailsWrapper.productId = objPricebook.Product2Id;
            productDetailsWrapper.isGSTIncluded = objPricebook.Product2.Is_GST_applicable__c;
            productDetailsWrapper.gstPercentage = productDetailsWrapper.isGSTIncluded ? objPricebook.Product2.GST__c : 0;
            productDetailsWrapper.productCartLabel =  productDetailsWrapper.productName;
            // if (objPricebook.Product2.Is_GST_applicable__c) {
                //     productDetailsWrapper.productCartLabel =+ productDetailsWrapper.productCartLabel + ' (With '+ objPricebook.Product2.GST__c+'% GST)';
            // }
            lstOfFeesLabel.add(objPricebook.Product2.Product_Name__c);
            mapOfProductNameVsProductDetails.put(objPricebook.Product2.Product_Name__c, productDetailsWrapper);
        }
        jsonMapOfProductNameVsProductDetails = JSON.serialize(mapOfProductNameVsProductDetails);
        
        lstPaymentOptions.add(new SelectOption(String.join(lstOfFeesLabel, '+'), String.join(lstOfFeesLabel, '+')));
        
        if (lstPaymentOptions.size() == 1) {
            productSelected = lstPaymentOptions[0].getValue();
        }
    }
    /**
     * @description Calculates the total payable amount for selected products.
     * @author Hrithik Gupta | 01-08-2025
     * @return Decimal
     **/
    private Decimal getPayableAmount() {
        Decimal payableAmount = 0;
        for(String option: productSelected.split('\\+')) {
            payableAmount += mapOfProductNameVsProductDetails.containsKey(option.trim()) ? mapOfProductNameVsProductDetails.get(option.trim()).productAmount : 0;
        }
        return payableAmount.setScale(2);
    }
    
    /**
     * @description Assigns payment gateway keys from custom metadata to the wrapper.
     * @author Hrithik Gupta | 01-08-2025
     **/
    private void assignGateWayWrapperForPayment() {
        Payment_API_Key__mdt paymentAPIKey = [SELECT Id, Label, Base_Url__c, Public_Key__c, Secret_Key__c, Redirect_Url_Page__c,Account_Key__c FROM Payment_API_Key__mdt WHERE MasterLabel = :apiKeyName LIMIT 1];
        gatewayKeyWrapper.accountKey = paymentAPIKey.Account_Key__c;
        gatewayKeyWrapper.publicKey = paymentAPIKey.Public_Key__c;
        gatewayKeyWrapper.secretKey = paymentAPIKey.Secret_Key__c;
        gatewayKeyWrapper.redirectUrl = paymentAPIKey.Redirect_Url_Page__c;
        gatewayKeyWrapper.baseUrl = paymentAPIKey.Base_Url__c;
    }
    
    /**
     * @description Initiates the online payment process and creates payment request.
     * @author Hrithik Gupta | 01-08-2025
     * @return PageReference
     **/
    public PageReference makeOnlinePayment() {
        system.debug('makeOnlinePayment -->  ');
        assignGateWayWrapperForPayment();
        
        Decimal tranAmount = getPayableAmount();
        String spName = recordDetails.objSPCR.Name.deleteWhitespace(); // sp name
        string strTranTrackid = spName+''+datetime.now().year()+''+datetime.now().month() +''+datetime.now().day()+''+datetime.now().hour()
            +''+datetime.now().minute()+''+datetime.now().millisecond() + '' + integer.valueof(Math.floor(1000 + Math.random()*9000));
        strTranTrackid = strTranTrackid.right(30);
        OnlinePaymentHandler onlinePayment = new OnlinePaymentHandler();
        onlinePayment.tranTrackid = strTranTrackid;
        onlinePayment.tranAmount = String.valueOf(tranAmount);
        onlinePayment.recordId = recordId;
        onlinePayment.depositAmount = tranAmount;
        onlinePayment.paymentType = productSelected.trim();
        onlinePayment.apiKeyName = apiKeyName;
        onlinePayment.redirectPaymentPage = redirectPaymentPage;
        onlinePayment.gatewayKeyWrapper = gatewayKeyWrapper;
        
        return paymentRequestCreator(onlinePayment,strTranTrackid);
    }
    
    /**
     * @description Creates and returns the payment request page reference for the selected gateway.
     * @author Hrithik Gupta | 01-08-2025
     * @param objOnlinePayment
     * @param strTranTrackid
     * @return PageReference
     **/
    public PageReference paymentRequestCreator(OnlinePaymentHandler objOnlinePayment ,String strTranTrackid){
        PaymentRequestParams objParams = new PaymentRequestParams();
        objParams.strTranTrackid = strTranTrackid;
        if(paymentGateWayName =='Razorpay GateWay') {
            Map<String,Object> mapOfParameters = objOnlinePayment.createRazorPayOrderRequest();
            if((mapOfParameters.size() == 0 || mapOfParameters.containsKey('error')) && !Test.isRunningTest()) {
                // strSecToShow = 'PopUpError';
                // errMessages = 'Unable to get payment details.';
                // strSecToShow = 'error';
                system.debug('Error-->');
                return null;
            }
            objParams.msg = JSON.serialize(mapOfParameters);
            objParams.orderId = (String)mapOfParameters.get('id');
            objParams.paymentCurrency = (String)mapOfParameters.get('currency');
            objParams.udf1 = (String)mapOfParameters.get('udf1');
            objParams.udf2 = (String)mapOfParameters.get('udf2');
            objParams.udf3 = (String)mapOfParameters.get('udf3');
            savePaymentBeforeResponse(objParams, objOnlinePayment);
            PageReference pgURL = new PageReference('/apex/SubmitToPayment');
            pgURL.getParameters().put('orderId', (String)mapOfParameters.get('id'));
            pgURL.getParameters().put('amount', String.valueOf(mapOfParameters.get('amount')));
            pgURL.getParameters().put('Name', recordDetails.objSPCR.Service_Provider__r.Company_Name__c);
            pgURL.getParameters().put('email', recordDetails.objSPCR.Service_Provider__r.Email__c);
            pgURL.getParameters().put('contact', recordDetails.objSPCR.Service_Provider__r.Contact_Number__c);
            pgURL.getParameters().put('type', paymentGateWayName);
            pgURL.getParameters().put('callback_url', (String)mapOfParameters.get('return_url'));
            pgUrl.getParameters().put('cancel_url',(String)mapOfParameters.get('return_url')+'?razorpay_order_id='+(String)mapOfParameters.get('id')+'&error[code]=PAYMENT_FAILED');
            pgURL.getParameters().put('currency', (String)mapOfParameters.get('currency'));
            pgURL.getParameters().put('key_id', gatewayKeyWrapper.publicKey);
            pgURL.getParameters().put('razor_pay_url', gatewayKeyWrapper.baseUrl + 'checkout/embedded');
            pgURL.getParameters().put('apiKeyName', apiKeyName);
            
            return pgURL;
        }
        return null;
    }
    
    /*-------------- Creating Payment Records before Payment --------------*/
    private void savePaymentBeforeResponse(PaymentRequestParams objParams, OnlinePaymentHandler objOnlinePayment){
        System.debug('objParams 2 ==>'+objParams);
        //--------- List of payments to insert in System -------------
        list<Payment_Initiated__c> lstPaymentToInsert = new list<Payment_Initiated__c>();
        
        //------- Initializing payment object with common values ---------//
        Payment_Initiated__c objPayment = new Payment_Initiated__c();
        objPayment.Payment_Status__c = 'Payment Initiated';
        objPayment.Mode_Of_Payment__c = 'Online';
        objPayment.Transaction_Date__c = Datetime.now();
        objPayment.Payment_Gateway_Name__c = paymentGateWayName;
        objPayment.Merchant_Track_Id__c = objParams.strTranTrackid;
        objPayment.Additional_param1__c = objParams.udf1;
        objPayment.Additional_param2__c = objParams.udf2;
        objPayment.Service_Provider_Change_Request__c = recordDetails.recordId;
        objPayment.Gateway_Detailed_Request__c = objParams.msg;
        if(String.isNotBlank(objParams.orderId)) {
            objPayment.Order_Id__c = objParams.orderId;
        }
        for(String option: productSelected.split('\\+')) {
            lstPaymentToInsert.add(createPaymentInitiatedRecord( objPayment, mapOfProductNameVsProductDetails.get(option.trim()).productId, mapOfProductNameVsProductDetails.get(option.trim()).productAmount, Decimal.valueOf(objOnlinePayment.tranAmount)));
        }
        
        try{
            //----Inserting Payment records------//
            if( lstPaymentToInsert.size() > 0 ){
                insert lstPaymentToInsert;
            }
        } catch(Exception e) {
            System.debug('------string.valueof(e)--------'+String.valueof(e));
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Payment processing failed: ' + e.getMessage()));
        }
    }
    
    /**
     * @description Creates a Payment_Initiated__c record for each selected product.
     * @author Hrithik Gupta | 01-08-2025
     * @param objPayment
     * @param productId
     * @param amount
     * @param actualAmount
     * @return Payment_Initiated__c
     **/
    private Payment_Initiated__c createPaymentInitiatedRecord(Payment_Initiated__c objPayment, Id productId, Decimal amount, Decimal actualAmount){
        Payment_Initiated__c objPay = objPayment.clone();
        objPay.Product__c = productId;
        objPay.Amount__c = amount;
        objPay.Actual_Payment_Amount__c = actualAmount;
        return objPay;
    }
    
    /**
     * @description Handles the response after payment and inserts Payment__c records.
     * @author Hrithik Gupta | 01-08-2025
     * @param objResponse
     * @return String
     **/
    public String makePaymentAfterResponse(PaymentDetailWrapper objResponse){
        System.debug('strResTranId ->'+objResponse.transactionId);
        System.debug('paymentTransactionMode ->'+objResponse.modeOfPayment);
        System.debug('strPaymentTrackId ->'+objResponse.merchantId);
        System.debug('strPaymentId ->'+objResponse.BankTXNId);
        System.debug('strResResult ->'+objResponse.status);
        System.debug('strErrorText ->'+objResponse.responseDescription);
        System.debug('strErrorCode ->'+objResponse.responseCode);
        System.debug('udf1 ->'+objResponse.udf1);
        System.debug('detailedGatewayResponse ->'+objResponse.detailedGatewayResponse);
        System.debug('udf2 ->'+objResponse.udf2);
        System.debug('currencyOfPayment ->'+objResponse.currencyCode);
        System.debug('feeCharges ->'+objResponse.feeChrages);
        System.debug('tax ->'+objResponse.tax);
        System.debug('recordDetails ->'+ JSON.serialize(recordDetails));
        
        try{
            
            //--------- List of payments to insert in System -------------
            list<Payment_Initiated__c> lstPaymentInitaitedToUpdate = new list<Payment_Initiated__c>();
            list<Payment__c> lstPaymentToInsert = new list<Payment__c>();
            lstPaymentInitaitedToUpdate = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,Additional_param2__c,Service_Provider_Change_Request__c,
                Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c 
                WHERE Merchant_Track_Id__c=:objResponse.merchantId AND Amount__c>0];
            System.debug(lstPaymentInitaitedToUpdate.size());
            if(lstPaymentInitaitedToUpdate.size()<=0) {
                System.debug('Payment Record not found against merchant track Id ==>'+objResponse.merchantId);
                return 'Payment Details not found.';
            }
            
            for(Payment_Initiated__c objpay : lstPaymentInitaitedToUpdate) {
                objpay.Payment_Status__c = objResponse.status.toUpperCase() == 'CAPTURED' ? 'Payment Made' : 'Transaction Failed';
                objpay.Transaction_Id__c = objResponse.transactionId;
                objpay.payment_Transaction_Mode__c = objResponse.modeOfPayment;
                objpay.Online_Payment_Id__c = objResponse.BankTXNId;
                objpay.Payment_Gateway_Response__c = objResponse.status;
                objpay.Online_Response_Error__c = objResponse.responseDescription;
                objpay.Error_Code__c = objResponse.responseCode;
                objpay.Gateway_Detailed_Response__c = objResponse.detailedGatewayResponse;
                lstPaymentToInsert.add(createPaymentRecord(objpay,objResponse));
            }
            
            if(lstPaymentToInsert.size() > 0) {
                insert lstPaymentToInsert;
            }
            
            if(lstPaymentInitaitedToUpdate.size() > 0){
                update lstPaymentInitaitedToUpdate;
            }
            
            if(lstPaymentInitaitedToUpdate.size() > 0 && lstPaymentInitaitedToUpdate[0].Additional_param2__c == 'Purchase License' && lstPaymentInitaitedToUpdate[0].Payment_Status__c == 'Payment Made') {
                PaymentSuccessLicenseHandler.sendNotificationEmail(lstPaymentInitaitedToUpdate[0].Service_Provider_Change_Request__c, lstPaymentInitaitedToUpdate[0].Merchant_Track_Id__c);
            }
            return 'success';
        }catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Payment processing failed: ' + e.getMessage()));
            return 'Failed to insert data in system :: Sumit ::' + String.valueof(e);
        }
    }
    
    
    
    /**
     * @description Creates a Payment__c record from Payment_Initiated__c and gateway response.
     * @author Hrithik Gupta | 01-08-2025
     * @param objpay
     * @param objResponse
     * @return Payment__c
     **/
    private Payment__c createPaymentRecord(Payment_Initiated__c objpay, PaymentDetailWrapper objResponse){
        Payment__c objPayment = new Payment__c();
        objPayment.Service_Provider_Change_Request__c = ID.valueOf(recordDetails.recordId);
        objPayment.Payment_Status__c = objpay.Payment_Status__c;
        objPayment.Payment_Mode__c = objpay.Mode_Of_Payment__c;
        objPayment.Transaction_Date__c = objResponse.transactionDateTime; // making Payment Initation Created Date As Transction Date for Payment Record
        objPayment.Transaction_Id__c = objResponse.transactionId;
        objPayment.payment_Transaction_Mode__c = objpay.payment_Transaction_Mode__c;
        objPayment.Payment_Gateway_Name__c = objpay.Payment_Gateway_Name__c ;
        objPayment.Merchant_Track_Id__c = objpay.Merchant_Track_Id__c;
        objPayment.Online_Payment_Id__c = objpay.Online_Payment_Id__c;
        objPayment.Actual_Payment_Amount__c = objpay.Actual_Payment_Amount__c;
        objPayment.Amount__c = objpay.Amount__c;
        objPayment.Product__c = objpay.Product__c;
        objPayment.Email__c = recordDetails.email;
        objPayment.Regional_Sales_Email__c = recordDetails.regionalSalesEmail;
        objPayment.RecordTypeId = Schema.SObjectType.Payment__c.getRecordTypeInfosByName().get('Service Provider').getRecordTypeId();
        
        objPayment.Payment_Gateway_Response__c = objpay.Payment_Gateway_Response__c;
        objPayment.Online_Response_Error__c = objpay.Online_Response_Error__c;
        objPayment.Error_Code__c = objpay.Error_Code__c;
        objPayment.Fee_Charges__c = objResponse.feeChrages;
        objPayment.Tax__c = objResponse.tax;
        return objPayment;
    }
    
    /**
     * @description Fetches and assigns Service Provider Change Request details for the record.
     * @author Hrithik Gupta | 01-08-2025
     * @param recordId
     **/
    public void getRecordDetails(String recordId) {
        recordDetails.objSPCR = getSPCRDetails(recordId);
        if (recordDetails.objSPCR != null) {
            recordDetails.recordId = recordDetails.objSPCR.Id;
            recordDetails.type = recordDetails.objSPCR.RecordType.Name == 'License Purchase' ? 'Purchase License' : 'Change Request';
            recordDetails.companyName = recordDetails.objSPCR.Service_Provider__r.Company_Name__c;
            recordDetails.email = recordDetails.objSPCR.Service_Provider__r.Email__c;
            recordDetails.regionalSalesEmail = recordDetails.objSPCR.Service_Provider__r.Reports_To__r.Email__c;
        }
        
    }
    
    /**
     * @description Retrieves pricebook entries based on pricebook name and type of change.
     * @author Hrithik Gupta | 01-08-2025
     * @param strPriceBookName
     * @param typeOfChange
     * @return List<PricebookEntry>
     **/
    private List<PricebookEntry> getLstPriceBookByPriceBookNameAndTypeOfChange(String strPriceBookName,String typeOfChange) {
        String productFamily = typeOfChange != 'Purchase License' ? 'Change Request Fee' : typeOfChange;
        return [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Product_Name__c, Pricebook2Id, Product2.Family FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Pricebook2.Name =:strPriceBookName AND Product2.Family = :productFamily];
    }
    
    
    /**
     * @description Fetches Service Provider Change Request details for the given recordId.
     * @author Hrithik Gupta | 01-08-2025
     * @param recordId
     * @return Service_Provider_Change_Request__c
     **/
    private Service_Provider_Change_Request__c getSPCRDetails(String recordId) {
        List<Service_Provider_Change_Request__c> lstSPCR = [SELECT Id,Name,Service_Provider__r.Company_Name__c, Service_Provider__r.Email__c, Service_Provider__r.Contact_Number__c, Type_of_Change__c,
            Service_Provider__r.Reports_To__r.Email__c,RecordTypeId,RecordType.Name,Status__c,Payload_Data__c,Applicable_Charges__c,Number_of_Licenses_Requested__c FROM Service_Provider_Change_Request__c 
            WHERE Id =:recordId];
        return lstSPCR.size() > 0 ? lstSPCR[0]: null;
    }
    
    public class PaymentRequestParams {
        public String strPaymentType {get;set;}
        public String strTranTrackid {get;set;}
        public String msg {get;set;}
        public String orderId {get;set;}
        public String paymentCurrency {get;set;}
        public String udf1 {get;set;}
        public String udf2 {get;set;}
        public String udf3 {get;set;}
        public PaymentRequestParams() {
            this.strPaymentType = null;
            this.strTranTrackid = null;
            this.msg = null;
            this.orderId = null;
            this.paymentCurrency = 'INR';
            this.udf1 = null;
            this.udf2 = null;
            this.udf3 = null;
        }
    }
    
    
    public class RecordDetails {
        public Id recordId {get;set;}
        public Service_Provider_Change_Request__c objSPCR {get;set;}
        public string companyName {get;set;}
        public string productImage {get;set;}
        public string email{get ; set;}
        public string regionalSalesEmail{ get;set; }
        public String type {get;set;}
        public RecordDetails() {
            this.productImage = 'https://png.pngtree.com/element_our/png/20181228/building-vector-icon-png_296032.jpg';
        }
    }
    
    public class PaymentWrapper {
        public String merchantId {get;set;}
        public String paymentDateStr {get;set;}
        public Decimal totalAmount {get;set;}
        public String paymentType {get;set;}
        public String paymentStatus{get;set;}
        public PaymentWrapper() {
            this.totalAmount = 0;
        }
    }
    
    public class ProductDetailsWrapper {
        public string productName;
        public String productCartLabel;
        public Decimal productAmount;
        public Id productId;
        public Boolean isGSTIncluded;
        public Decimal gstPercentage;
        
        public ProductDetailsWrapper() {
            this.productAmount = 0;
            this.isGSTIncluded = false;
            this.gstPercentage = 0;
        }
    }
}