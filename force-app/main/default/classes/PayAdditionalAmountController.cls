/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 04-21-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class PayAdditionalAmountController {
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
    public GatewayKeyWrapper gatewayKeyWrapper;
    public School__c objSchool {get;set;}
    public Batch__c objBatch {get;set;}
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    
    
    
    public PayAdditionalAmountController() {
        recordDetails = new recordDetails();
        recordId = ApexPages.currentPage().getParameters().get('id');
        mapOfProductNameVsProductDetails = new Map<String, ProductDetailsWrapper>();
        lstPaymentOptions = new List<SelectOption>();
        productSelected = null;
        jsonMapOfProductNameVsProductDetails = '';
        paymentGateWayName = 'Razorpay GateWay';
        apiKeyName = 'RazorPay';
        redirectPaymentPage = 'PayAdditionalAmountController';
        errorMessage = '';
        gatewayKeyWrapper = new GatewayKeyWrapper();
        errorMessageWrapper = new ErrorMessageWrapper();
        
        if (String.isNotBlank(recordId)) {
            getRecordDetails(recordId);
            getPatmentDetails(recordId);
            objSchool = SchoolUtility.getSchoolDetails(recordDetails.objAccount.School__c);
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 08-08-2024
     * @param recordId
     **/
    public void getPatmentDetails(String recordId) {
        lstPaymentOptions.add(new SelectOption('', '--None--'));
        for (Payment__c objPay : [SELECT Id, Additional_Payment_Name__c, Additional_Payment_Status__c, Is_Additional_Payment__c, Amount__c, Opportunity__c, Account__c,Product__c FROM Payment__c 
                WHERE Account__c = :recordId AND Additional_Payment_Status__c = 'Payment Due']) {
            ProductDetailsWrapper productDetailsWrapper = new ProductDetailsWrapper();
            productDetailsWrapper.productAmount = objPay.Amount__c;
            productDetailsWrapper.productName = objPay.Additional_Payment_Name__c;
            productDetailsWrapper.productId = objPay.Product__c;
            productDetailsWrapper.productCartLabel = objPay.Additional_Payment_Name__c;
            productDetailsWrapper.accountId = objPay.Account__c;
            productDetailsWrapper.oppId = objPay.Opportunity__c;
            productDetailsWrapper.paymentId = objPay.Id;
            mapOfProductNameVsProductDetails.put(productDetailsWrapper.productName, productDetailsWrapper);
            lstPaymentOptions.add(new SelectOption(productDetailsWrapper.productName, productDetailsWrapper.productName));
        }
        
        jsonMapOfProductNameVsProductDetails = JSON.serialize(mapOfProductNameVsProductDetails);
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
    
    public void assignGateWayWrapperForPayment(Batch__c objBatch, string paymentGateWayName) {
        if (paymentGateWayName == 'Razorpay GateWay') {
            gatewayKeyWrapper.accountKey = objBatch.Razorpay_Account_Id__c;
            gatewayKeyWrapper.publicKey = objBatch.Razorpay_Public_Key__c;
            gatewayKeyWrapper.secretKey = objBatch.Razorpay_Secret_Key__c;
            gatewayKeyWrapper.redirectUrl = objBatch.Razorpay_Redirect_Url_Page__c;
            gatewayKeyWrapper.baseUrl = objBatch.Razorpay_Base_Url__c;
            system.debug(JSON.serialize(gatewayKeyWrapper));
        }
        
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @return PageReference
     **/
    public PageReference makeOnlinePayment() {
        system.debug('makeOnlinePayment -->  ');
        assignGateWayWrapperForPayment(objBatch, 'Razorpay GateWay');
        
        Decimal tranAmount = getPayabaleAmount();
        String studentNo = recordDetails.referenceNo; // lead -- registration , account -- studentno
        string strTranTrackid = studentNo+''+datetime.now().year()+''+datetime.now().month() +''+datetime.now().day()+''+datetime.now().hour()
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
            pgURL.getParameters().put('Name', recordDetails.studentName);
            pgURL.getParameters().put('email', recordDetails.email);
            pgURL.getParameters().put('contact', recordDetails.mobile);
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
        objPayment.Account__c = recordDetails.recordId;
        objPayment.Payment_Status__c = 'Payment Initiated';
        objPayment.Mode_Of_Payment__c = 'Online';
        objPayment.Transaction_Date__c = Datetime.now();
        objPayment.Payment_Gateway_Name__c = paymentGateWayName;
        objPayment.Merchant_Track_Id__c = objParams.strTranTrackid;
        objPayment.Additional_param1__c = objParams.udf1;
        objPayment.Additional_param2__c = objParams.udf2;
        objPayment.Gateway_Detailed_Request__c = objParams.msg;
        if(String.isNotBlank(objParams.orderId)) {
            objPayment.Order_Id__c = objParams.orderId;
        }
        for(String option: productSelected.split('\\+')) {
            lstPaymentToInsert.add(createPaymentInitiatedRecord( objPayment, mapOfProductNameVsProductDetails.get(option.trim()).productId, mapOfProductNameVsProductDetails.get(option.trim()).productAmount, Decimal.valueOf(objOnlinePayment.tranAmount), mapOfProductNameVsProductDetails.get(option.trim())));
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
    public Payment_Initiated__c createPaymentInitiatedRecord(Payment_Initiated__c objPayment, Id productId, Decimal amount, Decimal actualAmount, ProductDetailsWrapper productDetailsWrapper){
        Payment_Initiated__c objPay = objPayment.clone();
        objPay.Product__c = productId;
        objPay.Amount__c = amount;
        objPay.Actual_Payment_Amount__c = actualAmount;
        objPayment.Opportunity__c = productDetailsWrapper.oppId;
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
            
            ProductDetailsWrapper productDetailsWrapper = mapOfProductNameVsProductDetails.get(objResponse.udf2);
            
            for(Payment_Initiated__c objpay : lstPaymentInitaitedToUpdate) {
                objpay.Payment_Status__c = objResponse.status.toUpperCase() == 'CAPTURED' ? 'Payment Made' : 'Transaction Failed';
                objpay.Transaction_Id__c = objResponse.transactionId;
                objpay.payment_Transaction_Mode__c = objResponse.modeOfPayment;
                objpay.Online_Payment_Id__c = objResponse.BankTXNId;
                objpay.Payment_Gateway_Response__c = objResponse.status;
                objpay.Online_Response_Error__c = objResponse.responseDescription;
                objpay.Error_Code__c = objResponse.responseCode;
                objpay.Gateway_Detailed_Response__c = objResponse.detailedGatewayResponse;
                lstPaymentToInsert.add(createPaymentRecord(objpay,objResponse, productDetailsWrapper));
            }
            
            if(lstPaymentToInsert.size() > 0) {
                upsertPaymentRecordsBasedOnMerchantNumber(lstPaymentToInsert);
            }
            
            if(lstPaymentInitaitedToUpdate.size() > 0){
                update lstPaymentInitaitedToUpdate;
            }
            return 'success';
        }catch(Exception e){
            return 'Failed to insert data in system :: Sumit ::' + String.valueof(e);
        }
    }
    
    public void upsertPaymentRecordsBasedOnMerchantNumber(List<Payment__c> lstPayment) {
        try {
            List<Payment__c> lstPaymentToInsert = new List<Payment__c>();
            Map<Id, Payment__c> mapOfPayIdVsPaymentToUpdate = new Map<Id, Payment__c>();
            Set<String> merchantRefNumberIds = new Set<String>();
            
            // Separate existing and new payments
            for (Payment__c objPayment : lstPayment) {
                if (objPayment.Id != null) {
                    mapOfPayIdVsPaymentToUpdate.put(objPayment.Id, objPayment);
                } else if (objPayment.Merchant_Track_Id__c != null) {
                    merchantRefNumberIds.add(objPayment.Merchant_Track_Id__c);
                }
            }
            
            // Query existing payments based on Merchant_Track_Id__c
            Map<String, List<Payment__c>> merchantIdVsLstPayment = new Map<String, List<Payment__c>>();
            for (Payment__c payment : [SELECT Id, Merchant_Track_Id__c, Payment_Status__c, Product__c FROM Payment__c WHERE Merchant_Track_Id__c IN :merchantRefNumberIds]) {
                if (!merchantIdVsLstPayment.containsKey(payment.Merchant_Track_Id__c)) {
                    merchantIdVsLstPayment.put(payment.Merchant_Track_Id__c, new List<Payment__c>());
                }
                merchantIdVsLstPayment.get(payment.Merchant_Track_Id__c).add(payment);
            }
            
            // Determine if payment should be inserted or updated
            for (Payment__c payment : lstPayment) {
                if (merchantIdVsLstPayment.containsKey(payment.Merchant_Track_Id__c)) {
                    for (Payment__c existingPayment : merchantIdVsLstPayment.get(payment.Merchant_Track_Id__c)) {
                        if (existingPayment.Payment_Status__c != null && !ProductHelper.getSetOfPaymentForApprovedStatusForPaymentObject().contains(existingPayment.Payment_Status__c) && payment.Product__c == existingPayment.Product__c) {
                            payment.Id = existingPayment.Id;
                            mapOfPayIdVsPaymentToUpdate.put(payment.Id, payment);
                        }
                    }
                } else if(payment.Id == null) {
                    lstPaymentToInsert.add(payment);
                }
            }
            
            // Insert new payments and update existing ones
            if (!lstPaymentToInsert.isEmpty()) {
                insert lstPaymentToInsert;
                PaymentHandler paymentHandler = new PaymentHandler();
                paymentHandler.makePaymentStatusToApprove(new Map<Id, Payment__c>(lstPaymentToInsert).keySet());
            }
            if (!mapOfPayIdVsPaymentToUpdate.isEmpty()) {
                update mapOfPayIdVsPaymentToUpdate.values();
                PaymentHandler paymentHandler = new PaymentHandler();
                paymentHandler.makePaymentStatusToApprove(mapOfPayIdVsPaymentToUpdate.keySet());
            }
        } catch (Exception error) {
            GlobalErrorHandler.handleException(error, 'Application Payment Page', 'ApplicationPaymentController.upsertPaymentRecordsBasedOnMerchantNumber', recordId);
            System.debug('Error in upsertPaymentRecordsBasedOnMerchantNumber: ' + error.getMessage());
            errorMessageWrapper.setErrorMessage('Error', 'Error', 'Unable to process payment records.');
        }
        
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param objpay
     * @param objResponse
     * @return Payment__c
     **/
    public Payment__c createPaymentRecord(Payment_Initiated__c objpay, PaymentDetailWrapper objResponse, ProductDetailsWrapper productDetailsWrapper){
        Payment__c objPayment = new Payment__c();
        objPayment.Id = productDetailsWrapper.paymentId;
        objPayment.Account__c = ID.valueOf(recordDetails.recordId);
        objPayment.Opportunity__c = productDetailsWrapper.oppId;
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
        
        objPayment.Payment_Gateway_Response__c = objpay.Payment_Gateway_Response__c;
        objPayment.Online_Response_Error__c = objpay.Online_Response_Error__c;
        objPayment.Error_Code__c = objpay.Error_Code__c;
        objPayment.Fee_Charges__c = objResponse.feeChrages;
        objPayment.Tax__c = objResponse.tax;
        if (objResponse.status.toUpperCase() == 'CAPTURED') {
            objPayment.Additional_Payment_Status__c = 'Payment Completed';
        }
        return objPayment;
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param recordId
     **/
    public void getRecordDetails(String recordId) {
        recordDetails.objAccount = getAccount();
        if (recordDetails.objAccount != null) {
            recordDetails.recordId = recordDetails.objAccount.Id;
            recordDetails.referenceNo = recordDetails.objAccount.Reference_Number__c;
            recordDetails.productImage = recordDetails.objAccount.Program__r.Program_Image__c;
            recordDetails.email = recordDetails.objAccount.PersonEmail;
            recordDetails.mobile = recordDetails.objAccount.PersonMobilePhone;
            recordDetails.studentName = recordDetails.objAccount.Name;
            objBatch = getBatch(recordDetails.objAccount.batch__c);
        }
        
    }
    
    public Account getAccount() {
        List<Account> lstAccount = [SELECT Id, Name, PersonEmail, PersonMobilePhone, Program__c, Program__r.Program_Image__c, Reference_Number__c, Program__r.Program_Name__c, Batch__c, School__c, SDN_Screen_Status__c, Service_Provider__c, Service_Provider__r.RecordType.Name,Undergraduate_Cumulative_Percentage__c,Program__r.Name,Program__r.Program_Name_for_VTOP__c,Batch__r.Admission_Session_Year__c, Batch__r.Entry_Term__c,Are_you_a_citizen_of_India__c,Number_of_Installments__c,Document_Status__c  FROM Account WHERE Id = :recordId];
        return lstAccount.size() > 0 ? lstAccount[0] : null;
    }
    
    public Batch__c getBatch(Id batchId) {
        List<Batch__c> lstBatch = [SELECT Id, Price_Book__c, Program__c, Application_End_Date__c,Program__r.Total_Semester__c, Is_Application_Fee_Applicable__c, Program__r.Program_Image__c, Application_Start_Date__c, Start_Date__c, Program__r.Program_Name__c, Razorpay_Account_Id__c, Razorpay_Public_Key__c, Razorpay_Secret_Key__c, Razorpay_Base_Url__c, Razorpay_Redirect_Url_Page__c, Payment_Gateway__c, Early_Registration_Date__c, Early_Registration_Discount__c,Propelld__c, Allow_Payment__c, Block_Payment__c, Last_Date_For_Fee_Payment__c, Admission_Session_Year__c, Entry_Term__c, Loan_Option__c, Loan_Mode__c  FROM Batch__c WHERE Id = :batchId];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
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
        public Id oppId {get;set;}
        public Account objAccount {get;set;}
        public string referenceNo {get;set;}
        public string productImage {get;set;}
        public string email {get;set;}
        public string mobile {get;set;}
        public string studentName {get;set;}
    }
    
    public class ProductDetailsWrapper {
        public string productName;
        public String productCartLabel;
        public Decimal productAmount;
        public Id productId;
        public Id oppId;
        public Id paymentId;
        public Id accountId;
        public ProductDetailsWrapper() {
            this.productAmount = 0;
        }
    }
    
    public class ErrorMessageWrapper {
        public String errorMessage {get;set;}
        public String errorTitle {get;set;}
        public String errorIcon {get;set;}
        public String errorInJSON {get;set;}
        public ErrorMessageWrapper() {
            this.errorMessage = '';
            this.errorTitle = '';
            this.errorIcon = '';
            this.errorInJSON = '';
        }
        
        public void clearErrorMessage() {
            this.errorMessage = '';
            this.errorTitle = '';
            this.errorIcon = '';
            this.errorInJSON = '';
        }
        
        public void setErrorMessage(String icon, String title, String message) {
            this.errorMessage = message;
            this.errorTitle = title;
            this.errorIcon = icon;
            setErrorInJSON();
        }
        
        public void setErrorInJSON(){
            Map<String, string> mapOfError = new Map<String, String>{
                'errorMessage' => this.errorMessage,
                'errorTitle' => this.errorTitle,
                'errorIcon' => this.errorIcon
            };
            this.errorInJSON = JSON.serialize(mapOfError);
        }
        
    }
    
    
    
}