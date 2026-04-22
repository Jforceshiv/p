/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 04-10-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class LicenseFeePaymentController {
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
    public Map<String, PayentWrapper> mapOfPayDetails {get;set;}
    public GatewayKeyWrapper gatewayKeyWrapper;
    public Decimal totalAmountToBeCollected;
    public Decimal amountPaid;
    public Boolean isOnlyDepositPaymentCollected;
    public Boolean showPaymentReceipt {get;set;}
    public Final String REGISTRATION_FEES_PRODUCT_NAME = 'Service Provider Onboarding Registration Fees';


    
    public LicenseFeePaymentController() {
        recordDetails = new recordDetails();
        recordId = ApexPages.currentPage().getParameters().get('id');
        mapOfProductNameVsProductDetails = new Map<String, ProductDetailsWrapper>();
        lstPaymentOptions = new List<SelectOption>();
        mapOfPayDetails = new Map<String, PayentWrapper>();
        productSelected = null;
        jsonMapOfProductNameVsProductDetails = '';
        paymentGateWayName = 'Razorpay GateWay';
        apiKeyName = 'LicenseFee';
        redirectPaymentPage = 'LicenseFeePaymentController';
        errorMessage = '';
        isPaymentAlreadyDone =false;
        gatewayKeyWrapper = new GatewayKeyWrapper();
        totalAmountToBeCollected = 0;
        isOnlyDepositPaymentCollected = false;
        amountPaid = 0;
        showPaymentReceipt = false;
        if (String.isNotBlank(recordId)) {
            getRecordDetails(recordId);
        }
        if (recordDetails.objSPOnBoarding != null) {
            getPatmentDetails(recordId);
            totalAmountToBeCollected = getTotalAmountToBeCollected();
            showPaymentReceipt = mapOfPayDetails.isEmpty() ? false : true;
            isPaymentAlreadyDone = amountPaid >= totalAmountToBeCollected;
            if (!isPaymentAlreadyDone) {
                configurePaymentOptions();
            }
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param recordId 
    **/
    public void getPatmentDetails(String recordId) {
        set<String> lstPayStatus = new Set<String>{'Payment Approved', 'Payment Made'};
        for (Payment__c objPay : [SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c, Product__r.Product_Name__c, Product__r.Semester__c FROM Payment__c 
                WHERE Service_Provider_Onboarding__c = :recordId AND Payment_Status__c IN :lstPayStatus AND Merchant_Track_Id__c != null]) {
            PayentWrapper payentWrapper = mapOfPayDetails.containsKey(objPay.Merchant_Track_Id__c) ? mapOfPayDetails.get(objPay.Merchant_Track_Id__c) : new PayentWrapper();
            payentWrapper.totalAmount += objPay.Amount__c;
            payentWrapper.paymentType = String.isNotBlank(payentWrapper.paymentType) ? payentWrapper.paymentType + ' + ' + objPay.Product__r.Product_Name__c : objPay.Product__r.Product_Name__c;
            payentWrapper.merchantId = objPay.Merchant_Track_Id__c;
            payentWrapper.paymentStatus = 'PAID';
            payentWrapper.paymentDateStr = objPay.Transaction_Date__c.format('MMMMM dd, yyyy');
            isOnlyDepositPaymentCollected = objPay.Product__r.Product_Name__c == 'Service Provider Onboarding Deposit' ? true : isOnlyDepositPaymentCollected;
            amountPaid += objPay.Amount__c;
            mapOfPayDetails.put(objPay.Merchant_Track_Id__c, payentWrapper);
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    **/
    public void configurePaymentOptions() {
        
        // List<PricebookEntry> getProgramPricebookLst = PricebookHelper.getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(Label.Default_Pricebook_Name, recordDetails.objSPOnBoarding.Only_Deposit_No_License_Fees__c);
        List<PricebookEntry> getProgramPricebookLst = getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(Label.Default_Pricebook_Name, isOnlyDepositPaymentCollected ? false : recordDetails.objSPOnBoarding.Only_Deposit_No_License_Fees__c);
        List<String> lstOfFeesLabel = new List<String>();
        for (PricebookEntry objPricebook : getProgramPricebookLst) {
            ProductDetailsWrapper productDetailsWrapper = new ProductDetailsWrapper();
            productDetailsWrapper.productName = objPricebook.Product2.Product_Name__c;
            Decimal unitPrice = objPricebook.UnitPrice;
            unitPrice = recordDetails.objSPOnBoarding.Is_Discount_Applicable__c && productDetailsWrapper.productName == REGISTRATION_FEES_PRODUCT_NAME ? getDiscountedPrice(unitPrice) : unitPrice;
            productDetailsWrapper.productAmount = isOnlyDepositPaymentCollected && productDetailsWrapper.productName == REGISTRATION_FEES_PRODUCT_NAME ? unitPrice - amountPaid : unitPrice;
            productDetailsWrapper.productId = objPricebook.Product2Id;
            productDetailsWrapper.productCartLabel =  productDetailsWrapper.productName;
            if (objPricebook.Product2.Is_GST_applicable__c) {
                productDetailsWrapper.productCartLabel =+ productDetailsWrapper.productCartLabel + ' (With '+ objPricebook.Product2.GST__c+'% GST)';
            }
            lstOfFeesLabel.add(objPricebook.Product2.Product_Name__c);
            mapOfProductNameVsProductDetails.put(objPricebook.Product2.Product_Name__c, productDetailsWrapper);
        }
        jsonMapOfProductNameVsProductDetails = JSON.serialize(mapOfProductNameVsProductDetails);

        lstPaymentOptions.add(new SelectOption(String.join(lstOfFeesLabel, '+'), String.join(lstOfFeesLabel, '+')));

        if (lstPaymentOptions.size() == 1) {
            productSelected = lstPaymentOptions[0].getValue();
        }
    }

    public Decimal getDiscountedPrice(Decimal unitPrice) {
        Decimal discountPercentage = Decimal.valueOf(Label.SP_License_Discount);
        return unitPrice - (unitPrice * discountPercentage / 100);
    }

    public Decimal getTotalAmountToBeCollected() {
        Decimal totalAmount = 0;
        List<PricebookEntry> getProgramPricebookLst = getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(Label.Default_Pricebook_Name, false);
        for (PricebookEntry objPricebook : getProgramPricebookLst) {
            totalAmount += objPricebook.UnitPrice;
        }
        return totalAmount;
    }
    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return Decimal 
    **/
    public Decimal getPayabaleAmount() {
        Decimal payableAmount = 0;
        for(String option: productSelected.split('\\+')) {
            payableAmount += mapOfProductNameVsProductDetails.containsKey(option.trim()) ? mapOfProductNameVsProductDetails.get(option.trim()).productAmount : 0;
        }
        return payableAmount.setScale(2);
    }

    public void assignGateWayWrapperForPayment() {
        Payment_API_Key__mdt paymentAPIKey = [SELECT Id, Label, Base_Url__c, Public_Key__c, Secret_Key__c, Redirect_Url_Page__c,Account_Key__c FROM Payment_API_Key__mdt WHERE MasterLabel = :apiKeyName LIMIT 1];
        gatewayKeyWrapper.accountKey = paymentAPIKey.Account_Key__c;
        gatewayKeyWrapper.publicKey = paymentAPIKey.Public_Key__c;
        gatewayKeyWrapper.secretKey = paymentAPIKey.Secret_Key__c;
        gatewayKeyWrapper.redirectUrl = paymentAPIKey.Redirect_Url_Page__c;
        gatewayKeyWrapper.baseUrl = paymentAPIKey.Base_Url__c;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return PageReference 
    **/
    public PageReference makeOnlinePayment() {
        system.debug('makeOnlinePayment -->  ');
        assignGateWayWrapperForPayment();

        Decimal tranAmount = getPayabaleAmount();
        String spName = recordDetails.objSPOnBoarding.Name.deleteWhitespace(); // sp name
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

    /*-----------------------Payment Request Creator----------------------------------*/
    // Save Payment Reuest before Making Online Payment 
    // Based Upon selected Payment GateWay Option Create Secure Hash code for Online Payment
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
            pgURL.getParameters().put('Name', recordDetails.objSPOnBoarding.Company_Name__c);
            pgURL.getParameters().put('email', recordDetails.objSPOnBoarding.Email__c);
            pgURL.getParameters().put('contact', recordDetails.objSPOnBoarding.Contact_Number__c);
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
    public void savePaymentBeforeResponse(PaymentRequestParams objParams, OnlinePaymentHandler objOnlinePayment){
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
        objPayment.Service_Provider_Onboarding__c = recordDetails.recordId;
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
        }catch(Exception e){
            system.debug('------string.valueof(e)--------'+string.valueof(e));
        }
    }

    /*----------------Create Payment Initiation Record ------------------------------------------------*/
    // Method to Create Payment Initiation Record
    public Payment_Initiated__c createPaymentInitiatedRecord(Payment_Initiated__c objPayment, Id productId, Decimal amount, Decimal actualAmount){
        Payment_Initiated__c objPay = objPayment.clone();
        objPay.Product__c = productId;
        objPay.Amount__c = amount;
        objPay.Actual_Payment_Amount__c = actualAmount;
        return objPay;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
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
            lstPaymentInitaitedToUpdate = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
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
            return 'success';
        }catch(Exception e){
            return 'Failed to insert data in system :: Sumit ::' + String.valueof(e); 
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param objpay 
    * @param objResponse 
    * @return Payment__c 
    **/
    public Payment__c createPaymentRecord(Payment_Initiated__c objpay, PaymentDetailWrapper objResponse){
        Payment__c objPayment = new Payment__c();
        objPayment.Service_Provider_Onboarding__c = ID.valueOf(recordDetails.recordId);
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
        
        objPayment.Payment_Gateway_Response__c = objpay.Payment_Gateway_Response__c;
        objPayment.Online_Response_Error__c = objpay.Online_Response_Error__c;
        objPayment.Error_Code__c = objpay.Error_Code__c;
        Decimal ratio = objpay.Amount__c / objpay.Actual_Payment_Amount__c;
        objPayment.Fee_Charges__c = (objResponse.feeChrages * ratio).setScale(2, System.RoundingMode.HALF_UP);
        objPayment.Tax__c = (objResponse.tax * ratio).setScale(2, System.RoundingMode.HALF_UP);
        return objPayment;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param recordId 
    **/
    public void getRecordDetails(String recordId) {
        recordDetails.objSPOnBoarding = getSPOnBoarding(recordId);
        if (recordDetails.objSPOnBoarding != null) {
            recordDetails.recordId = recordDetails.objSPOnBoarding.Id;
            recordDetails.companyName = recordDetails.objSPOnBoarding.Company_Name__c;
            recordDetails.email = recordDetails.objSPOnBoarding.Email__c;
            recordDetails.regionalSalesEmail = recordDetails.objSPOnBoarding.Regional_Sales_Email__c;
        }

    }

    public List<PricebookEntry> getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(String strPriceBookName, Boolean isOnlyDeposite) {
        return [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Product_Name__c, Pricebook2Id, Product2.Family FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Pricebook2.Name =:strPriceBookName AND Product2.Only_Deposit_No_License_Fees__c = :isOnlyDeposite AND Product2.Family = 'License Fee'];
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 08-08-2024 
    * @param recordId 
    * @return Service_Provider_Onboarding__c 
    **/
    public Service_Provider_Onboarding__c getSPOnBoarding(String recordId) {
        List<Service_Provider_Onboarding__c> lstSPOnboarding = [SELECT Id, Company_Name__c, Name, Email__c, Contact_Number__c, Only_Deposit_No_License_Fees__c,Regional_Sales_Email__c, Is_Discount_Applicable__c FROM Service_Provider_Onboarding__c WHERE Id =:recordId];
        return lstSPOnboarding.size() > 0 ? lstSPOnboarding[0]: null;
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
        public Service_Provider_Onboarding__c objSPOnBoarding {get;set;}
        public string companyName {get;set;}
        public string productImage {get;set;}
        public string email{get ; set;}
        public string regionalSalesEmail{ get;set; }
            public RecordDetails() {
                this.productImage = 'https://png.pngtree.com/element_our/png/20181228/building-vector-icon-png_296032.jpg';
            }
    }

    public class PayentWrapper {
        public String merchantId {get;set;} 
        public String paymentDateStr {get;set;} 
        public Decimal totalAmount {get;set;} 
        public String paymentType {get;set;}
        public String paymentStatus{get;set;}
            public PayentWrapper() {
                this.totalAmount = 0;
            }
    }

    public class ProductDetailsWrapper {
        public string productName;
        public String productCartLabel;
        public Decimal productAmount;
        public Id productId;
        public ProductDetailsWrapper() {
            this.productAmount = 0;
        }
    }
    


}