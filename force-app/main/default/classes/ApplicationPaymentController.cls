/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
  * @last modified on  : 04-08-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class ApplicationPaymentController {
    public SessionUser objSessionUser { get; set; }
    public String recordId {get;set;}
    public String oppId {get;set;}
    public School__c objSchool {get;set;}
    public Batch__c objBatch {get;set;}
    public Map<String, ProductDetailsWrapper> mapOfProductNameVsProductDetails;
    public String jsonMapOfProductNameVsProductDetails {get;set;}
    public List<SelectOption> lstPaymentOptions {get;set;}
    public String semester;
    public String productSelected {get;set;}
    public String paymentGateWayName{get;set;}
    public String apiKeyName;
    public String redirectPaymentPage;
    public RecordDetails recordDetails {get;set;}
    public PaymentOptions paymentOptions {get;set;}
    public string jsonPaymentOptions {get;set;}
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    public WarningMessageWrapper warningMessageWrapper {get;set;}
    public GatewayKeyWrapper gatewayKeyWrapper;
    public List<String> lstPaymentGateway {get;set;}
    public InitialAmountWrapper initialAmountWrapper;
    public String installmentAmount {get;set;}
    public String downPaymentAmount {get;set;}
    public InstallmentToPay installmentToPay {get;set;}
    public DownPaymentToPay downPaymentToPay {get;set;}
    public ScholarshipDiscount scholarshipDiscount {get;set;}
    public Map<String, PaymentWrapper> mapOfPayDetails {get;set;}
    public Decimal pendingAmount {get;set;}
    public String singlePaymentGateway {get;set;}
    public Map<Id, Map<String, List<Payment_Option__c>>> mapProductIdMapOfNoOfInstallmentVsLstProductOption;
    public PaymentWindowWrapper paymentWindowWrapper;
    public Boolean showScholarshipNote {get;set;}
    public Map<String, UniversityRebate> mapOfUniversityRebate {get;set;}
    public String paymentType;
    public String errorMessage {get;set;} 
    public String rebateScholarshipName;
   
    // Loan Section
    public List<SelectOption> lstLoanOptions {get;set;}
    public String loanSelected {get;set;}
    public Boolean checkPaymentMade {get;set;} // For checking if payment is made or not

    
    public ApplicationPaymentController() {
        objSessionUser = new SessionUser();
        recordDetails = new RecordDetails();
        if(ApexPages.currentPage() != null) {
            recordId = ApexPages.currentPage().getParameters().get('id');
            oppId = ApexPages.currentPage().getParameters().get('oppId');
            paymentType = ApexPages.currentPage().getParameters().get('type');
        }
        mapOfProductNameVsProductDetails = new Map<String, ProductDetailsWrapper>();
        lstPaymentOptions = new List<SelectOption>();
        lstLoanOptions = new List<SelectOption>();
        semester = '1';
        productSelected = null;
        jsonMapOfProductNameVsProductDetails = '';
        paymentGateWayName = '';
        apiKeyName = 'RazorPay';
        redirectPaymentPage = 'ApplicationPaymentController';
        errorMessageWrapper = new ErrorMessageWrapper();
        warningMessageWrapper = new WarningMessageWrapper();
        paymentOptions = new PaymentOptions();
        jsonPaymentOptions = '';
        gatewayKeyWrapper = new GatewayKeyWrapper();
        lstPaymentGateway = new List<String>();
        initialAmountWrapper = new InitialAmountWrapper();
        installmentAmount ='';
        downPaymentAmount='';
        installmentToPay = new InstallmentToPay();
        downPaymentToPay = new DownPaymentToPay();
        scholarshipDiscount = new scholarshipDiscount();
        mapOfUniversityRebate = new Map<String, UniversityRebate>();
        mapOfPayDetails = new Map<String, PaymentWrapper>();
        mapProductIdMapOfNoOfInstallmentVsLstProductOption = new Map<Id, Map<String, List<Payment_Option__c>>>();
        paymentWindowWrapper = new PaymentWindowWrapper();
        singlePaymentGateway = '';
        checkPaymentMade = false;
        loanSelected = null;
        showScholarshipNote = false;
        errorMessage = 'Thank for submitting your application. The payment link will be enabled shortly.';
        paymentOptions.isReRegistration = paymentType == 'ReReg';
        rebateScholarshipName = 'University Rebate - ';

        if (String.isNotBlank(recordId)) {
            getRecordDetails(recordId);
            getScholarshipDetails();
            getUniversityRebateDetail();
            objSchool = SchoolUtility.getSchoolDetails(recordDetails.schoolId);            
            checkForDueInstallmentAlreadyOpted();
            // System.debug('paymentOptions.isDownPaymentMade--->' + paymentOptions.isDownPaymentMade + JSON.serialize(lstLoanDetails));
        }
        if (objBatch != null) {
            DateTime dt = objBatch.Application_End_Date__c != null ? DateTime.newInstance(objBatch.Application_End_Date__c.year(), objBatch.Application_End_Date__c.month(), objBatch.Application_End_Date__c.day()) : null;
            paymentOptions.batchEndDate = dt != null ? dt.format('dd/MM/yyyy') : 'NA';

            paymentOptions.isRadioButtonDisplay = String.isNotBlank(objBatch.Payment_Display_Type__c) && objBatch.Payment_Display_Type__c == 'Radio Button';
            
            // System.debug(' singlePaymentGateway-->'+singlePaymentGateway);
           
            // configurePaymentOptions();
            
        }
    }

    public void initializePage(){
        System.debug('initializePage called');
        paymentDetails();
        checkForPaymentWindow();
        getListOfLoanOptions();
        checkForLoanDetailForFinancialSupport();
        checkLoanDetails();
        findAlreadyPaidAmount();
        lstPaymentGateway = getLstGatewayavailable(objBatch);
        singlePaymentGateway = lstPaymentGateway.size() == 1 ?   lstPaymentGateway[0] : '' ;
        paymentOptions.isOtherPaymentOptionNotAvailable = getOtherPaymentOptionAvailable();
        configurePaymentOptions(); 
    }

    private void paymentDetails() {
        Set<String> lstPayStatus = new Set<String>{'Payment Initiated','Transaction Failed','Payment Captured'};
        List<Payment__c> lastPaymentList = new List<Payment__c>();
        List<Payment_Initiated__c> lastPaymentListInitiated = new List<Payment_Initiated__c>();
        DateTime thirtyMinutesAgo = System.now().addMinutes(-30);

        if (recordDetails.recordType == 'Lead') {
            lastPaymentList = [
                SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c,
                    Product__r.Product_Name__c, Product__r.Semester__c,Payment_Status__c
                FROM Payment__c
                WHERE Lead__c = :recordId
                AND Transaction_Date__c >= :thirtyMinutesAgo
                ORDER BY Transaction_Date__c DESC
                LIMIT 1
            ];
            if(lastPaymentList.isEmpty()) {
                lastPaymentListInitiated = [
                    SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c,
                        Product__r.Product_Name__c, Product__r.Semester__c,Payment_Status__c
                    FROM Payment_Initiated__c
                    WHERE Lead__c = :recordId
                    AND Transaction_Date__c >= :thirtyMinutesAgo
                    ORDER BY Transaction_Date__c DESC
                    LIMIT 1
                ];
            }
        } 
        else if (recordDetails.recordType == 'Account' && recordDetails.oppId != null) {
            System.debug('Account lastPaymentList----------->');
            lastPaymentList = [
                SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c,
                    Product__r.Product_Name__c, Product__r.Semester__c,Payment_Status__c
                FROM Payment__c
                WHERE Opportunity__r.AccountId = :recordId
                AND Opportunity__c = :recordDetails.oppId
                AND Transaction_Date__c >= :thirtyMinutesAgo
                ORDER BY Transaction_Date__c DESC
                LIMIT 1
            ];
            if(lastPaymentList.isEmpty() || lastPaymentList.size() == 0 || lastPaymentList[0].Payment_Status__c == 'Payment Made') {
                lastPaymentListInitiated = [
                    SELECT Id, Merchant_Track_Id__c,Amount__c, Transaction_Date__c,
                        Product__r.Product_Name__c, Product__r.Semester__c,Payment_Status__c
                    FROM Payment_Initiated__c
                    WHERE Opportunity__r.AccountId = :recordId
                AND Opportunity__c = :recordDetails.oppId
                AND Transaction_Date__c >= :thirtyMinutesAgo
                ORDER BY Transaction_Date__c DESC
                LIMIT 1
                ];
            }
            
            System.debug('Account lastPaymentList1----------->'+lastPaymentList);
            System.debug('Account lastPaymentList2----------->'+lastPaymentListInitiated);
        }
       
        System.debug('lastPaymentList--->' + JSON.serialize(lastPaymentList));
        

        // Do something with paymentList (e.g., assign to a class variable)
        try {
            
        if(!lastPaymentList.isEmpty()){
            checkPaymentMade = (lstPayStatus.contains(lastPaymentList[0].Payment_Status__c)); 
        }
        if(!lastPaymentList.isEmpty() && !lastPaymentListInitiated.isEmpty() && lastPaymentList[0].Transaction_Date__c > lastPaymentListInitiated[0].Transaction_Date__c ){
            checkPaymentMade = false;
        }
        
        if(!lastPaymentListInitiated.isEmpty()){
            System.debug('lastPaymentListInitiated--->' + JSON.serialize(lastPaymentListInitiated));
            checkPaymentMade = (lstPayStatus.contains(lastPaymentListInitiated[0].Payment_Status__c )&& lastPaymentListInitiated[0].Payment_Status__c!='Payment Captured' );
        }
    }
    catch (Exception e) {
        errorMessage = GlobalErrorHandler.handleException(e, 'Application Payment Page', 'ApplicationPaymentController.paymentDetails',recordId);
        errorMessageWrapper.setErrorMessage('Error', 'Error', errorMessage);
        System.debug('Error in paymentDetails method: ' + e.getMessage());   
    }

        
    }
    public void checkForPaymentWindow() {
        List<String> lstAllowedReferenceNumber = String.isNotBlank(objBatch.Allow_Payment__c) ?  objBatch.Allow_Payment__c.split(';') : new List<String>();
        Boolean isPaymentAllowedForSpecialCase = lstAllowedReferenceNumber.contains(recordDetails.referenceNumber);

        Boolean isPaymentWindowOpen = (recordDetails.recordType == 'Lead' && 
            (objBatch.Application_Start_Date__c <= Date.today() && (objBatch.Application_End_Date__c == null || (Date.today() <= objBatch.Application_End_Date__c)))) || 
            recordDetails.recordType == 'Account';
        paymentWindowWrapper.isLastDateToPaymentIsOver = objBatch.Last_Date_For_Fee_Payment__c != null && Date.today() > objBatch.Last_Date_For_Fee_Payment__c;
        paymentWindowWrapper.isPaymentWindowNotClosed = isPaymentWindowOpen;
        paymentWindowWrapper.isPaymentBlocked = objBatch.Block_Payment__c;

        List<String> lstExcludeStatus = String.isNotBlank(System.Label.Exclude_Duplicate_Status) 
                                        ? System.Label.Exclude_Duplicate_Status.split(';') 
                                        : new List<String>();

        if (recordDetails.recordType == 'Lead') {
            List<Account> lstAccount = [SELECT Id 
                                        FROM Account 
                                        WHERE (PersonEmail = :recordDetails.applicantEmail OR PersonMobilePhone = :recordDetails.applicantMobile) 
                                        AND School__c = :recordDetails.schoolId 
                                        AND Admission_Status__c NOT IN :lstExcludeStatus
                                        AND (Batch__r.End_Date__c = null OR Batch__r.End_Date__c >= TODAY ) 
                                        AND Is_Special_Case__c = false
                                        LIMIT 1];
            if(lstAccount.size() > 0) {
                paymentWindowWrapper.isDuplicateAccountFound = true;
            }
        }
        system.debug('paymentWindowWrapper ---> ' +JSON.serialize(paymentWindowWrapper));
        system.debug('isPaymentAllowedForSpecialCase ---> ' +isPaymentAllowedForSpecialCase);
        paymentOptions.isPaymentAllowed = (!paymentWindowWrapper.isPaymentBlocked && !paymentWindowWrapper.isLastDateToPaymentIsOver && !paymentWindowWrapper.isDuplicateAccountFound && paymentWindowWrapper.isPaymentWindowNotClosed && paymentWindowWrapper.isScholarshipProcessCompleted) || (isPaymentAllowedForSpecialCase && !paymentWindowWrapper.isDuplicateAccountFound);
    }

    public List<String> getLstGatewayAvailable(Batch__c objBatch) {
        if(String.isBlank(objBatch.Payment_Gateway__c)){
            errorMessage = GlobalErrorHandler.handleError('Payment_Gateway_Not_Configured','Application Payment Page','ApplicationPaymentController.paymentRequestCreator Razorpay GateWay',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }
        return String.isNotBlank(objBatch.Payment_Gateway__c) ? objBatch.Payment_Gateway__c.split(';')  :new List<String>();
    }

    public void getListOfLoanOptions() {
        // Get restricted providers (split into a list)
        List<String> lstRestrictedLoanProviders = 
            (recordDetails.objOpportunity != null && 
            String.isNotBlank(recordDetails.objOpportunity.Restricted_Loan_Providers__c)) 
            ? recordDetails.objOpportunity.Restricted_Loan_Providers__c.split(';') 
            : new List<String>();

        // Get all available loan options (split into a list)
        paymentOptions.lstLoanOption = 
            (String.isNotBlank(objBatch.Loan_Option__c)) 
            ? objBatch.Loan_Option__c.split(';') 
            : new List<String>();

        // Remove restricted loan options from available options
        if (!lstRestrictedLoanProviders.isEmpty()) {
            List<String> filteredLoanOptions = new List<String>();
            for (String loanOption : paymentOptions.lstLoanOption) {
                if (!lstRestrictedLoanProviders.contains(loanOption)) {
                    filteredLoanOptions.add(loanOption);
                }
            }
            paymentOptions.lstLoanOption = filteredLoanOptions;
        }

        // Add "--None--" as the default option
        lstLoanOptions.add(new SelectOption('', '--None--'));

        // Add remaining loan options to the select list
        for (String loanOption : paymentOptions.lstLoanOption) {
            lstLoanOptions.add(new SelectOption(loanOption, loanOption));
        }
    }

    public void assignGateWayWrapperForPayment(Batch__c objBatch, string paymentGateWayName) {
        if (paymentGateWayName == 'Razorpay GateWay') {
            gatewayKeyWrapper.accountKey = objBatch.Razorpay_Account_Id__c;
            gatewayKeyWrapper.publicKey = objBatch.Razorpay_Public_Key__c;
            gatewayKeyWrapper.secretKey = objBatch.Razorpay_Secret_Key__c;
            gatewayKeyWrapper.redirectUrl = objBatch.Razorpay_Redirect_Url_Page__c;
            gatewayKeyWrapper.baseUrl = objBatch.Razorpay_Base_Url__c;
            system.debug(JSON.serialize(gatewayKeyWrapper));
        } else if (paymentGateWayName == 'Paytm GateWay') {
            gatewayKeyWrapper.publicKey = objBatch.Paytm_MID__c;
            gatewayKeyWrapper.secretKey = objBatch.Paytm_KEY__c;
            gatewayKeyWrapper.redirectUrl = objBatch.Paytm_Redirect_Url_Page__c;
            gatewayKeyWrapper.baseUrl = objBatch.Paytm_Base_URL__c;
            gatewayKeyWrapper.websiteKey = objBatch.Paytm_Website_Key__c;
        }

    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    **/
    public void findAlreadyPaidAmount() {
        List<Payment__c> lstPayment = new List<Payment__c>();
        if (recordDetails.recordType == 'Lead') {
            lstPayment = [SELECT Id, Amount__c, Payment_Status__c, Merchant_Track_Id__c, Product__c, Installment_Option_Selected__c, Transaction_Date__c, Product__r.Product_Name__c, Product__r.Family, Lead__c, Future_Installment_Selected__c FROM Payment__c WHERE Lead__c = :recordId AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus() ORDER By CreatedDate ASC];
        } else if(paymentType == 'InstallmentDue' && recordDetails.recordType == 'Account' && recordDetails.oppId != null) {
            lstPayment = [SELECT Id, Amount__c, Payment_Status__c, Product__c, Merchant_Track_Id__c, Installment_Option_Selected__c, Transaction_Date__c, Product__r.Product_Name__c, Product__r.Family, Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Semester__c, Future_Installment_Selected__c  FROM Payment__c WHERE Opportunity__r.AccountId = :recordId  AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus() ORDER By CreatedDate ASC];
        } else if (recordDetails.recordType == 'Account' && recordDetails.oppId != null) {
            lstPayment = [SELECT Id, Amount__c, Payment_Status__c, Product__c, Merchant_Track_Id__c, Installment_Option_Selected__c, Transaction_Date__c, Product__r.Product_Name__c, Product__r.Family, Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Semester__c, Future_Installment_Selected__c  FROM Payment__c WHERE Opportunity__r.AccountId = :recordId AND Opportunity__c =:recordDetails.oppId  AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus() ORDER By CreatedDate ASC];
        }
        if (!lstPayment.isEmpty()) {
            getAlreadyPaidOptions(lstPayment);
            checkPaymentRemainingAfterLoanApproved();
            checkTutionFeeAlreadyPaid();
        }
    } 

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param lstPayment 
    **/
    private void getAlreadyPaidOptions(List<Payment__c> lstPayment ) {
        for (Payment__c objPay : lstPayment) {
            if (objPay.Product__r.Family == 'Application Fee') {
                paymentOptions.isApplicationFeePaid = true;
            } else if (objPay.Product__r.Family == 'Tuition Fee') {
                paymentOptions.tuitionPaymentMade +=  objPay.Amount__c;
                paymentOptions.isPartialTuitionFeePaid = true;
                paymentOptions.has10000PaymentMade = objPay.Amount__c == 10000;
                paymentOptions.dueInstallmentOptionSelected = paymentOptions.isDueInstallmentOpt && String.isNotBlank(objPay.Installment_Option_Selected__c) ? objPay.Installment_Option_Selected__c : null;
                InstallmentMade installmentMade = new InstallmentMade();
                installmentMade.installmentPaymentAmount = objPay.Amount__c;
                installmentMade.installmentPaymentRecipt =  '/PaymentAcknowledgement?merchantTrackId='+objPay.Merchant_Track_Id__c;
                paymentOptions.lstInstallmentMade.add(installmentMade);
                if (objPay.Future_Installment_Selected__c != null) {
                    List<String> lstOldFutureInstallment = paymentOptions.lstFutureInstallmentSelected;
                    List<String> lstNewFutureInstallment = objPay.Future_Installment_Selected__c.split(';');
                    paymentOptions.lstFutureInstallmentSelected.clear();
                    paymentOptions.lstFutureInstallmentSelected = lstOldFutureInstallment.size() == 0 ? lstNewFutureInstallment : lstOldFutureInstallment.size() < lstNewFutureInstallment.size() ? lstOldFutureInstallment : lstNewFutureInstallment;
                }
            }
        }
    }

    public void checkTutionFeeAlreadyPaid() {
        if (String.isBlank(oppId) ) {
            if (paymentOptions.tuitionPaymentMade > 0) {
                paymentOptions.isTutionFeePaid = true;
                paymentOptions.lstInstallmentMade.clear();
                paymentOptions.lstFutureInstallmentSelected.clear();
            }
        } else {
            for (OpportunityLineItem objOppLineItem : [SELECT Id, UnitPrice, Product2.GST__c, Product2.Is_GST_applicable__c FROM OpportunityLineItem WHERE OpportunityId =:oppId AND Product2.Family  = 'Tuition Fee']) {
                Boolean isGSTIncluded = recordDetails.areYouCitizenOfIndia ? objOppLineItem.Product2.Is_GST_applicable__c : false;
                Decimal gstPercentage = isGSTIncluded && recordDetails.areYouCitizenOfIndia ? objOppLineItem.Product2.GST__c : 0;
                Decimal unitPrice = isGSTIncluded  && recordDetails.areYouCitizenOfIndia ? ((objOppLineItem.UnitPrice * gstPercentage)/100 + objOppLineItem.UnitPrice) : objOppLineItem.UnitPrice;
                paymentOptions.totalTutitionPaymentNeedToBePaid += unitPrice;
            }
            // paymentOptions.totalTutitionPaymentNeedToBePaid = paymentOptions.totalTutitionPaymentNeedToBePaid - paymentOptions.subventionAmount;
            if (paymentOptions.tuitionPaymentMade >= paymentOptions.totalTutitionPaymentNeedToBePaid) {
                paymentOptions.isTutionFeePaid = true;
                paymentOptions.lstInstallmentMade.clear();
                paymentOptions.lstFutureInstallmentSelected.clear();
            }
        }
    }

    public void checkPaymentRemainingAfterLoanApproved() {
        if (paymentOptions.isDownPaymentMade ) {
            List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
            lstLoanDetails = getLoanDetails(true);
            if (LoanApplicationHelper.isStatusContainedForLoanType(lstLoanDetails[0].Loan_Type__c, lstLoanDetails[0].Loan_Order_Status__c, LoanApplicationHelper.getMapOfLoanTypeVsLoanApprovedStatus()) && String.isNotBlank(lstLoanDetails[0].Final_Sanction_Loan_Amount__c)) {
                paymentOptions.tuitionPaymentMade += Decimal.valueOf(lstLoanDetails[0].Final_Sanction_Loan_Amount__c) ;
                paymentOptions.doNotAllowPaymentAfterLoan =  false;
            } else if (LoanApplicationHelper.isStatusContainedForLoanType(lstLoanDetails[0].Loan_Type__c, lstLoanDetails[0].Loan_Order_Status__c, LoanApplicationHelper.getMapOfLoanTypeVsLoanDisbursementStatus())) {
                paymentOptions.doNotAllowPaymentAfterLoan =  false;
                if (recordDetails.recordType == 'Account' && lstLoanDetails[0].Opportunity__r.Subvention_Amount__c != null && lstLoanDetails[0].Opportunity__r.Subvention_Amount__c > 0) {
                    paymentOptions.tuitionPaymentMade += lstLoanDetails[0].Opportunity__r.Subvention_Amount__c;
                }
            }
        }

        if(paymentOptions.doNotAllowPaymentAfterLoan){
            errorMessage = GlobalErrorHandler.handleError('Loan_Disbursement_Pending','Application Payment Page','ApplicationPaymentController.checkPaymentRemainingAfterLoanApproved',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }
    }

    public Decimal getDiscountedScholarshipValue(Decimal productAmount, Boolean isTutionFee){
        if (scholarshipDiscount.isScholarshipDiscountApplicable && isTutionFee) {
            return productAmount * scholarshipDiscount.discountApplicable / 100;
        } else {
            return 0;
        }
    }

    public Boolean checkSpecificSchoolAllowPaymentLogic(School__c objSchool, RecordDetails recordDetails, PricebookEntry objPricebook, PaymentOptions paymentOptions) {
        if (objSchool.Name == 'VIT') {
            return allowOnlyApplicationFeeOnLead(recordDetails, objPricebook, paymentOptions);
        }
        // else if(objSchool.Name == 'BU') {
        //     return allowOnlyApplicationFeeOnLead(recordDetails, objPricebook, paymentOptions) &&
        //             (recordDetails.recordType == 'Lead' ||
        //             (recordDetails.recordType == 'Account' && recordDetails.isDocumentApproved));
        //     return objPricebook.Product2.Family == 'Application Fee' ? true : recordDetails.isFullFormFilled;
        // } 
        else {
            return true;
        }
    }

    public Boolean allowOnlyApplicationFeeOnLead(RecordDetails recordDetails, PricebookEntry objPricebook, PaymentOptions paymentOptions) {
        Boolean isEligibleRecordType = recordDetails.recordType == 'Account' || 
                                  (recordDetails.recordType == 'Lead' && 
                                   (objPricebook.Product2.Family == 'Application Fee' || 
                                    objPricebook.Product2.Semester__c == '1'));
    
        return isEligibleRecordType;
    }

    public Boolean allowPaymentOnlyOnAccountBySchool(School__c objSchool, RecordDetails recordDetails) {
        // if (objSchool.Name == 'VIT' || objSchool.Name == 'BU') {
        if (objSchool.Name == 'VIT') {
            return recordDetails.recordType == 'Account';
        } 
        // else if(objSchool.Name == 'BU') {
        //     return recordDetails.isFullFormFilled;
        // } 
        else {
            return true;
        }
    }



    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    **/
    public void configurePaymentOptions() {
        // paymentOptions.showPayment = recordDetails.isSDNScreeningCleared &&(!paymentOptions.isTutionFeePaid || (recordDetails.recordType == 'Account' && paymentOptions.isApplicationFeePaid && !paymentOptions.isTutionFeePaid)) && paymentOptions.isSPAvailable && (recordDetails.recordType == 'Lead' || (String.isNotBlank(oppId) && recordDetails.recordType == 'Account')) && (objSchool.Name == 'VIT' ||(objSchool.Name == 'UMASS' && recordDetails.gpaPercentage != null && recordDetails.gpaPercentage >= 45)) ; 
        // System.debug('SDNScreeningCleared--->'+recordDetails.isSDNScreeningCleared );
        // System.debug('isSPAvailable-->'+paymentOptions.isSPAvailable);
        paymentOptions.showPayment = paymentOptions.isPaymentAllowed 
            && recordDetails.isSDNScreeningCleared 
            &&(!paymentOptions.isTutionFeePaid || (recordDetails.recordType == 'Account' && paymentOptions.isApplicationFeePaid && !paymentOptions.isTutionFeePaid)) 
            && paymentOptions.isSPAvailable 
            && (recordDetails.recordType == 'Lead' || (String.isNotBlank(oppId) && recordDetails.recordType == 'Account'));
        
        if (!Test.isRunningTest() && label.Application_Payment_Allowed != 'TRUE' ) {
            paymentOptions.showPayment = false;
        }
        system.debug('paymentOptions ---> ' +JSON.serialize(paymentOptions));
        if ( paymentOptions.showPayment) {
            lstPaymentOptions.add(new SelectOption('', '--None--'));
            List<PricebookEntry> getProgramPricebookLst = PricebookHelper.getProgramPricebookLstForNewApplicaition(objBatch.Price_Book__c, objBatch.Program__c);
            system.debug(getProgramPricebookLst.size() + ' ---> size');
            for (PricebookEntry objPricebook : getProgramPricebookLst) {
                if (checkSpecificSchoolAllowPaymentLogic(objSchool, recordDetails, objPricebook, paymentOptions) &&
                    (paymentOptions.isDueInstallmentOpt == false || (paymentOptions.isDueInstallmentOpt && objPricebook.Product2.Id == paymentOptions.dueInstallmentProductId))) {
                // if ((paymentOptions.isDueInstallmentOpt == false || (paymentOptions.isDueInstallmentOpt && objPricebook.Product2.Id == paymentOptions.dueInstallmentProductId))) {
                    
                    List<String> lstProductAvailable = new List<String>();
                    Decimal totalAmount = 0;
                    

                    Map<String, List<Payment_Option__c>> mapOfNoOfInstallmentVsLstPaymentOption = mapProductIdMapOfNoOfInstallmentVsLstProductOption.containsKey(objPricebook.Product2.Id) ? mapProductIdMapOfNoOfInstallmentVsLstProductOption.get(objPricebook.Product2.Id) : new Map<String, List<Payment_Option__c>>();
                    Boolean isGSTIncluded = recordDetails.areYouCitizenOfIndia ? objPricebook.Product2.Is_GST_applicable__c : false;
                    Decimal gstPercentage = isGSTIncluded && recordDetails.areYouCitizenOfIndia ? objPricebook.Product2.GST__c : 0;
                    Decimal unitPrice = objPricebook.UnitPrice * (isGSTIncluded && recordDetails.areYouCitizenOfIndia ? (1 + gstPercentage/100) : 1);
                    Decimal discountApplicable = getDiscountedScholarshipValue(unitPrice, objPricebook.Product2.Family == 'Tuition Fee');
                    // Decimal discountApplicable = getDiscountedScholarshipValue(objPricebook.UnitPrice, objPricebook.Product2.Family == 'Tuition Fee');
                    if ((unitPrice - paymentOptions.tuitionPaymentMade - discountApplicable > 0) && (!paymentOptions.isDownPaymentMade || (paymentOptions.isDownPaymentMade && objPricebook.Product2.Is_Loan_Option_Applicable__c)) ) {
                        system.debug('objPricebook.Product2.Product_Name__c --> ' + objPricebook.Product2.Product_Name__c);
                        
                        ProductDetailsWrapper productDetailsWrapper = new ProductDetailsWrapper();
                        productDetailsWrapper.isGSTIncluded = isGSTIncluded;
                        productDetailsWrapper.gstPercentage = gstPercentage;
                        productDetailsWrapper.productName = objPricebook.Product2.Product_Name__c;
                        productDetailsWrapper.productAmount = unitPrice - paymentOptions.tuitionPaymentMade - discountApplicable;
                        productDetailsWrapper.actualProductAmount = unitPrice - discountApplicable;
                        productDetailsWrapper.actualProductAmountForLoan = productDetailsWrapper.actualProductAmount;
                        productDetailsWrapper.isOnlinePaymentOptionAvailable = !objPricebook.Product2.Do_Not_Allow_Online_Payment__c;
                        string rebateProductName = rebateScholarshipName + objPricebook.Product2.Product_Type__c;
                        if (objPricebook.Product2.Is_University_Rebate_Applicable__c && discountApplicable ==0 && mapOfUniversityRebate.containsKey(rebateProductName)) {
                            UniversityRebate universityRebate = mapOfUniversityRebate.get(rebateProductName);
                            Decimal rebateDiscount = 0;
                            rebateDiscount = universityRebate.discountedType == 'Amount' ? universityRebate.discountedAmount : productDetailsWrapper.actualProductAmount * universityRebate.discountedPercentage/100;
                            productDetailsWrapper.productAmount = productDetailsWrapper.actualProductAmount - rebateDiscount - paymentOptions.tuitionPaymentMade;
                            productDetailsWrapper.actualProductAmount = unitPrice - rebateDiscount;
                            productDetailsWrapper.actualProductAmountForLoan = unitPrice;
                            productDetailsWrapper.isUniversityRebateApplicable = objPricebook.Product2.Is_University_Rebate_Applicable__c;
                            // productDetailsWrapper.isOnlinePaymentOptionAvailable = true;
                        }
                        if (objSchool.Name == 'VIT' && paymentOptions.tuitionPaymentMade == 0 && recordDetails.recordType == 'Account' && productDetailsWrapper.isOnlinePaymentOptionAvailable) {
                            if(objPricebook.Product2.Semester__c == '1') {
                                productDetailsWrapper.productName = 'Partial Program Fee';
                                productDetailsWrapper.productAmount = 10000;
                                recordDetails.feeTerm = '1';
                                recordDetails.feePercentage = '0';
                            } else {
                                productDetailsWrapper.isOnlinePaymentOptionAvailable = false;
                            }
                        }
                        if (discountApplicable > 0 && scholarshipDiscount.isScholarshipDiscountApplicable && objPricebook.Product2.Is_University_Rebate_Applicable__c && objSchool.Name == 'VIT') {
                            productDetailsWrapper.isOnlinePaymentOptionAvailable = false;
                        }
                        productDetailsWrapper.productId = objPricebook.Product2Id;
                        productDetailsWrapper.productCartLabel =  productDetailsWrapper.productName;
                        productDetailsWrapper.isDefaultProductOnLeadConvert = objPricebook.Product2.Is_Default_Product__c;
                        productDetailsWrapper.noOfInstallmentAvailable = recordDetails.objAccount.Number_of_Installments__c!=null && recordDetails.objAccount.Number_of_Installments__c!=0 ? recordDetails.objAccount.Number_of_Installments__c : (objPricebook.Product2.No_Of_Installment_Available__c != null ?  objPricebook.Product2.No_Of_Installment_Available__c : 0);
                        productDetailsWrapper.minimumInstallmentToBePaid = objPricebook.Product2.Minimum_Installment_Amount__c != null ? (productDetailsWrapper.isGSTIncluded ? objPricebook.Product2.Minimum_Installment_Amount__c * (1 + gstPercentage / 100) : objPricebook.Product2.Minimum_Installment_Amount__c) : 0;                        
                        productDetailsWrapper.isInstallmentAmountFixed= objPricebook.Product2.Is_Installment_Amount_Fixed__c;
                        productDetailsWrapper.isInstallmentOptionAvailable = paymentType == 'InstallmentDue' ? false : paymentOptions.isOtherPaymentOptionNotAvailable ? false : objPricebook.Product2.Installment_Option__c != null ?  objPricebook.Product2.Installment_Option__c.contains('Before Start Of Program') && getIsPaymentAllowedOnInitialDocumentApproval() && productDetailsWrapper.isOnlinePaymentOptionAvailable : false;
                        productDetailsWrapper.isDueDateInstallmentOptionAvailable = paymentType == 'InstallmentDue' ? true : paymentOptions.isOtherPaymentOptionNotAvailable ? false : objPricebook.Product2.Installment_Option__c != null ?  objPricebook.Product2.Installment_Option__c.contains('Due Date') : false;
                        productDetailsWrapper.minimumDownPaymentPercentage = objPricebook.Product2.Minimum_Down_Payment_Percentage__c != null ? objPricebook.Product2.Minimum_Down_Payment_Percentage__c : 0;
                        productDetailsWrapper.minimumDownPaymentAmount = objPricebook.Product2.Minimum_Down_Payment_Amount__c != null ? (productDetailsWrapper.isGSTIncluded ? objPricebook.Product2.Minimum_Down_Payment_Amount__c * (1 + gstPercentage / 100) : objPricebook.Product2.Minimum_Down_Payment_Amount__c) : 0; 
                        productDetailsWrapper.minimumDownPaymentAmount = paymentOptions.tuitionPaymentMade >= productDetailsWrapper.minimumDownPaymentAmount ? 0 : productDetailsWrapper.minimumDownPaymentAmount - paymentOptions.tuitionPaymentMade;
                        productDetailsWrapper.minimumDownPaymentPayableAmount = objPricebook.Product2.Minimum_Down_Payment_Amount__c != null ? (productDetailsWrapper.isGSTIncluded ? objPricebook.Product2.Minimum_Down_Payment_Amount__c * (1 + gstPercentage / 100) : objPricebook.Product2.Minimum_Down_Payment_Amount__c) : 0;
                        productDetailsWrapper.minimumDownPaymentSelection = objPricebook.Product2.Minimum_Down_Payment_Selection__c != null ? objPricebook.Product2.Minimum_Down_Payment_Selection__c :'';
                        productDetailsWrapper.isFinancialSupportLoanAvailable = !paymentOptions.lstLoanOption.isEmpty() && recordDetails.areYouCitizenOfIndia && !paymentOptions.isOtherPaymentOptionNotAvailable && objBatch.Loan_Mode__c == 'Financial Support' && objPricebook.Product2.Is_Loan_Option_Applicable__c && discountApplicable == 0 && !paymentOptions.isFinancialSupportLoanOpt && paymentOptions.tuitionPaymentMade == 10000;
                        paymentOptions.isFAOptionApplicable = productDetailsWrapper.isFinancialSupportLoanAvailable ? productDetailsWrapper.isFinancialSupportLoanAvailable : paymentOptions.isFAOptionApplicable;
                        productDetailsWrapper.isLoanOptionAvailable = !recordDetails.areYouCitizenOfIndia || productDetailsWrapper.isFinancialSupportLoanAvailable || paymentOptions.isOtherPaymentOptionNotAvailable || paymentOptions.lstLoanOption.isEmpty() ? false : objBatch.Loan_Mode__c == 'Down Payment' && objPricebook.Product2.Is_Loan_Option_Applicable__c && allowLoanIfLoanAmountIsMoreThan50PercentOfTuitionFee(productDetailsWrapper.productAmount, productDetailsWrapper.actualProductAmountForLoan);
                        // productDetailsWrapper.isGSTIncluded = recordDetails.areYouCitizenOfIndia ? objPricebook.Product2.Is_GST_applicable__c : false;
                        // productDetailsWrapper.gstPercentage = productDetailsWrapper.isGSTIncluded  && recordDetails.areYouCitizenOfIndia ? objPricebook.Product2.GST__c : 0;
                        // productDetailsWrapper.productAmount = productDetailsWrapper.isGSTIncluded ? productDetailsWrapper.productAmount * 1.18 : productDetailsWrapper.productAmount;
                        // productDetailsWrapper.isLoanOptionAvailable =  !recordDetails.areYouCitizenOfIndia || (paymentOptions.isOtherPaymentOptionNotAvailable || paymentOptions.tuitionPaymentMade > 0)  ? false : objPricebook.Product2.Is_Loan_Option_Applicable__c;
                        productDetailsWrapper.isProductTuition = objPricebook.Product2.Family == 'Tuition Fee';
                        productDetailsWrapper.semester = objPricebook.Product2.Semester__c != null ? objPricebook.Product2.Semester__c : null;
                        productDetailsWrapper.isFullFee = objPricebook.Product2.isFullFee__c != null ? objPricebook.Product2.isFullFee__c : false;
                        productDetailsWrapper.showPopupIfOnlyFinancialSupportOptionAvailable = !productDetailsWrapper.isOnlinePaymentOptionAvailable && productDetailsWrapper.isFinancialSupportLoanAvailable;
                        
                        if(discountApplicable > 0 && scholarshipDiscount.isScholarshipDiscountApplicable && productDetailsWrapper.isLoanOptionAvailable) {
                            productDetailsWrapper.isLoanOptionAvailable = false;
                        }

                        productDetailsWrapper.isOptionAvailableForPayment = checkIfAnyPaymentOptionIsAvailable(productDetailsWrapper);
                        productDetailsWrapper.orderNo = String.isNotBlank(objPricebook.Product2.Semester__c) ? objPricebook.Product2.Semester__c.split(';').size() : 0;
                        productDetailsWrapper.productNotes = objSchool.Name != 'VIT' && objSchool.Name != 'BU' ? null : getProductNotes(productDetailsWrapper.orderNo);
                        if (!mapOfNoOfInstallmentVsLstPaymentOption.isEmpty()) {
                            for (String installmentFor : mapOfNoOfInstallmentVsLstPaymentOption.keyset()) {
                                if (paymentOptions.isDueInstallmentOpt == false || (paymentOptions.isDueInstallmentOpt && installmentFor == paymentOptions.dueInstallmentOptionSelected)) {
                                    for (Payment_Option__c objPayOption : mapOfNoOfInstallmentVsLstPaymentOption.get(installmentFor)) {
                                        List<FutureInstallmentOptionWrapper> lstFuturePaymentOption = productDetailsWrapper.mapOfInstallmentForVsLstFutureInstallmentOption.containsKey(installmentFor) ? productDetailsWrapper.mapOfInstallmentForVsLstFutureInstallmentOption.get(installmentFor) : new List<FutureInstallmentOptionWrapper>();
                                        
                                        FutureInstallmentOptionWrapper futureInstallmentOptionWrapper = new FutureInstallmentOptionWrapper();
                                        DateTime dt = DateTime.newInstance(objPayOption.Due_Date__c.year(), objPayOption.Due_Date__c.month(), objPayOption.Due_Date__c.day());
                                        futureInstallmentOptionWrapper.dueDate =dt.format('dd/MM/yyyy');
                                        futureInstallmentOptionWrapper.minimumInstallmentAmount = objPayOption.Minimum_Installment_Amount__c != null ? objPayOption.Minimum_Installment_Amount__c : 0;
                                        futureInstallmentOptionWrapper.installmentFor = installmentFor;
                                        lstFuturePaymentOption.add(futureInstallmentOptionWrapper);
    
                                        productDetailsWrapper.mapOfInstallmentForVsLstFutureInstallmentOption.put(installmentFor,lstFuturePaymentOption);
                                    }
                                }
                            }
                        }
                        

                        lstProductAvailable.add(productDetailsWrapper.productName);
        
                        if (objPricebook.Product2.Is_Partial_Payment_Option_Available__c && productDetailsWrapper.isDefaultProductOnLeadConvert && productDetailsWrapper.minimumInstallmentToBePaid != null &&productDetailsWrapper.minimumInstallmentToBePaid > 0) {
                            initialAmountWrapper.isInitalProductAdded = true;
                            initialAmountWrapper.initialProductName = objSchool.Name == 'BU' ? 'Seat Booking' : 'Partial Program Fee';
                            ProductDetailsWrapper productDetailsWrapperInitialAmount = new ProductDetailsWrapper();
                            productDetailsWrapperInitialAmount.productName = initialAmountWrapper.initialProductName;
                            productDetailsWrapperInitialAmount.isGSTIncluded = recordDetails.areYouCitizenOfIndia ? objPricebook.Product2.Is_GST_applicable__c : false;
                            productDetailsWrapperInitialAmount.productAmount = productDetailsWrapper.minimumInstallmentToBePaid;
                            productDetailsWrapperInitialAmount.productId = objPricebook.Product2Id;
                            productDetailsWrapperInitialAmount.productCartLabel =  productDetailsWrapperInitialAmount.productName;
                            productDetailsWrapperInitialAmount.isOptionAvailableForPayment = false;
                            productDetailsWrapperInitialAmount.actualProductName = productDetailsWrapperInitialAmount.productName ;
                            //productDetailsWrapperInitialAmount.isGSTIncluded = objPricebook.Product2.Is_GST_applicable__c;
                            productDetailsWrapperInitialAmount.gstPercentage = productDetailsWrapperInitialAmount.isGSTIncluded ? objPricebook.Product2.GST__c : 0;
                            mapOfProductNameVsProductDetails.put(productDetailsWrapperInitialAmount.productName, productDetailsWrapperInitialAmount);
                        }

                        productDetailsWrapper.actualProductName = String.join(lstProductAvailable, '+');
                        
                        mapOfProductNameVsProductDetails.put(objPricebook.Product2.Product_Name__c, productDetailsWrapper);
                    }
                }

            }

            
            if (mapOfProductNameVsProductDetails.containsKey('Application Fee') && !paymentOptions.isApplicationFeePaid && !paymentOptions.isReRegistration) {
                string applicationProductKey = initialAmountWrapper.isInitalProductAdded ? 'Application Fee + '+  initialAmountWrapper.initialProductName: 'Application Fee';
                lstPaymentOptions.add(new SelectOption(applicationProductKey, applicationProductKey));
            }
            List<ProductDetailsWrapper> lstProductOrderDetails = mapOfProductNameVsProductDetails.values();
            for (ProductDetailsWrapper productDetailsWrapper : customSortByOrderNo(lstProductOrderDetails)) {
                
                if (productDetailsWrapper.productName != 'Application Fee' && productDetailsWrapper.isOptionAvailableForPayment && 
                    allowPaymentOnlyOnAccountBySchool(objSchool, recordDetails)) {
                    String key = !paymentOptions.isApplicationFeePaid && !paymentOptions.isReRegistration  ? 'Application Fee + ' + productDetailsWrapper.productName : productDetailsWrapper.productName;
                    lstPaymentOptions.add(new SelectOption(key, key));
                }
            }
            jsonMapOfProductNameVsProductDetails = JSON.serialize(mapOfProductNameVsProductDetails);
            jsonPaymentOptions = JSON.serialize(paymentOptions);
            // productSelected = lstPaymentOptions[0].getValue();
        }
        else if(!paymentOptions.showPayment && !recordDetails.isSDNScreeningCleared){
            errorMessage = GlobalErrorHandler.handleError('SDN_Match_Detected','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('info', 'Info', errorMessage);
        }else if(!paymentOptions.showPayment && paymentWindowWrapper.isDuplicateAccountFound){
            errorMessage = GlobalErrorHandler.handleError('Duplicate_Account_Detected','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }else if (!paymentOptions.showPayment && !paymentOptions.isSPAvailable){
            errorMessage = GlobalErrorHandler.handleError('Service_Provider_Not_Assigned','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('info', 'Info', errorMessage); 
        }else if (paymentWindowWrapper.isPaymentBlocked) {
            errorMessage = GlobalErrorHandler.handleError('Payment_Not_Activated_for_this_Batch','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }else if (!paymentWindowWrapper.isPaymentWindowNotClosed || paymentWindowWrapper.isLastDateToPaymentIsOver){
            errorMessage = GlobalErrorHandler.handleError('Payment_Not_Allowed_Deadline_Passed','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage); 
        }else if (!paymentOptions.showPayment && !paymentWindowWrapper.isScholarshipProcessCompleted){
            errorMessage = GlobalErrorHandler.handleError('Scholarship_Approval_Pending','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('info', 'Info', errorMessage); 
        }else if(!paymentOptions.showPayment && objSchool.Name == 'VIT' ||(recordDetails.isDocumentInitalApproved || recordDetails.isDocumentApproved)){
             errorMessage = GlobalErrorHandler.handleError('Document_Verification_Pending','Application Payment Page','ApplicationPaymentController.configurePaymentOptions',recordId);
            errorMessageWrapper.setErrorMessage('info', 'Info', errorMessage); 
        }
        else {
            System.debug('Payment Window is closed else--->');
            errorMessageWrapper.setErrorMessage('error', 'Error', 'Thank for submitting your application. The payment link will be enabled shortly.'); 
        }

        // else if (!paymentOptions.isSPAvailable) {
        //     errorMessageWrapper.setErrorMessage('info', 'Info', 'Payment Page will be available shortly.');   
        // }
    }

    public String getProductNotes(Integer noOfSemesters) {
        return noOfSemesters == 1 ? 'Please note, you have selected ‘Semester-wise Payment’. You will be able to make all future fee payments on a semester basis only' 
            : noOfSemesters == 2 ? 'Please note, you have selected ‘Annual Fee Payment’. You will be able to make all future fee payments on an annual basis only.' 
            : null;
    }

    public Boolean allowLoanIfLoanAmountIsMoreThan50PercentOfTuitionFee(Decimal productAmount, Decimal actualProductAmountForLoan) {
        return objSchool.Name != 'BU' ? true : productAmount == 0 ? true :  ((actualProductAmountForLoan / productAmount) * 100) >= 50;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return Lead 
    **/
    public Lead getLead() {
        List<Lead> lstLead = [SELECT Id, Name, Email, MobilePhone, Program__c, Program__r.Program_Image__c, Reference_Number__c, Program__r.Program_Name__c, Batch__c, School__c,School__r.Name, SDN_Screen_Status__c, Service_Provider__c, Service_Provider__r.RecordType.Name, Undergraduate_Cumulative_Percentage__c,Program__r.Name,Program__r.Program_Name_for_VTOP__c,Are_you_a_citizen_of_India__c, Additional_Field_Filled_Date_Time__c FROM Lead WHERE Id = :recordId];
        return lstLead.size() > 0 ? lstLead[0] : null;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return Account 
    **/
    public Account getAccount() {
        List<Account> lstAccount = [SELECT Id, Name, PersonEmail, PersonMobilePhone, Program__c, Program__r.Program_Image__c, Reference_Number__c, Program__r.Program_Name__c, Batch__c, School__c, SDN_Screen_Status__c, Service_Provider__c, Service_Provider__r.RecordType.Name,Undergraduate_Cumulative_Percentage__c,Program__r.Name,Program__r.Program_Name_for_VTOP__c,Batch__r.Admission_Session_Year__c, Batch__r.Entry_Term__c,Are_you_a_citizen_of_India__c,Number_of_Installments__c,Document_Status__c, Additional_Field_Filled_Date_Time__c  FROM Account WHERE Id = :recordId];
        return lstAccount.size() > 0 ? lstAccount[0] : null;
    }

    public Opportunity getOpportunity() {
        List <Opportunity> lstOpportunity = [SELECT Id, Session_Month__c, Session_Year__c, Semester__c, Restricted_Loan_Providers__c FROM Opportunity WHERE Id =:recordDetails.oppId];
        return lstOpportunity.size() > 0 ? lstOpportunity[0] : null;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param batchId 
    * @return Batch__c 
    **/
    public Batch__c getBatch(Id batchId) {
        List<Batch__c> lstBatch = [SELECT Id, Price_Book__c, Program__c, Application_End_Date__c,Program__r.Total_Semester__c, Is_Application_Fee_Applicable__c, Program__r.Program_Image__c, Application_Start_Date__c, Start_Date__c, Program__r.Program_Name__c, Razorpay_Account_Id__c, Razorpay_Public_Key__c, Razorpay_Secret_Key__c, Razorpay_Base_Url__c, Razorpay_Redirect_Url_Page__c, Payment_Gateway__c, Early_Registration_Date__c, Early_Registration_Discount__c,Propelld__c, Allow_Payment__c, Block_Payment__c, Last_Date_For_Fee_Payment__c, Admission_Session_Year__c, Entry_Term__c, Loan_Option__c, Loan_Mode__c, Payment_Display_Type__c, Paytm_Base_URL__c, Paytm_KEY__c, Paytm_MID__c, Paytm_Redirect_Url_Page__c, Paytm_Website_Key__c, Allow_Multiple_Academic_Cycle__c, Admission_Session_Month__c FROM Batch__c WHERE Id = :batchId];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }

    public ProductDetailsWrapper getSelectedProductDetail() {
        for(String option: productSelected.split('\\+')) {
            if (mapOfProductNameVsProductDetails.containsKey(option.trim()) && mapOfProductNameVsProductDetails.get(option.trim()).isProductTuition) {
                return mapOfProductNameVsProductDetails.get(option.trim());
            }
        }
        return null;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return Decimal 
    **/
    public Decimal getPayabaleAmount() {
        Decimal payableAmount = 0;
        system.debug('productSelected--->'+productSelected.split('\\+'));
        for(String option: productSelected.split('\\+')) {
            payableAmount += getAcutalProductAmount(mapOfProductNameVsProductDetails.get(option.trim()).actualProductName);
        }
        system.debug('payableAmount---2>'+payableAmount);
        return payableAmount.setScale(2);
    }

    public Decimal getAcutalProductAmount(String acutalProduct) {
        Decimal payableAmount = 0;
        for (string paymentOption : acutalProduct.split('\\+')) {
            Decimal productAmount = mapOfProductNameVsProductDetails.containsKey(paymentOption.trim()) ? mapOfProductNameVsProductDetails.get(paymentOption.trim()).productAmount : 0;
            if (mapOfProductNameVsProductDetails.containsKey(paymentOption.trim())) {
                ProductDetailsWrapper productDetailsWrapper = mapOfProductNameVsProductDetails.get(paymentOption.trim());
                if(String.isNotBlank(productDetailsWrapper.semester)) {
                    List<String> lstSemester = productDetailsWrapper.semester.split(';');
                    // recordDetails.feeTerm = productDetailsWrapper.isFullFee ? '0' : '1';
                    recordDetails.feeTerm = lstSemester.size() == 2 ? '0' : '1';
                    recordDetails.feePercentage = getFeePercentage();
                }
                payableAmount += (productDetailsWrapper.isInstallmentOptionAvailable || productDetailsWrapper.isDueDateInstallmentOptionAvailable) && installmentToPay.currentInstallment > 0 
                    ? installmentToPay.currentInstallment 
                    : (downPaymentToPay.isLoanOpt == 'Yes' && productDetailsWrapper.isLoanOptionAvailable && downPaymentToPay.currentDownPayment >= 0  
                        ? downPaymentToPay.currentDownPayment
                        : productDetailsWrapper.productAmount);
                
                System.debug('payableAmount--> checkerrrrrrr'+payableAmount);
            }
        }
        system.debug('payableAmount---3>'+payableAmount);
        return payableAmount;
    }

    public void getPendingAmountForLoan() {
        pendingAmount = getPayabaleAmount();
    }

    public void getScholarshipDetails() {
        List<Scholarship_Application__c> lstScholarshipApplication = new List<Scholarship_Application__c>();
        String schoolName = '';
        if (recordDetails.recordType == 'Lead') {
            lstScholarshipApplication = [SELECT Id, Program_Scholarship__r.Discount__c, Scholarship_Status__c, Lead__c, Account__c,Program_Scholarship__r.Is_University_Rebate__c,Lead__r.School__r.Name FROM Scholarship_Application__c WHERE Lead__c = :recordId];
        } else {
            lstScholarshipApplication = [SELECT Id, Program_Scholarship__r.Discount__c, Scholarship_Status__c, Lead__c, Account__c,Program_Scholarship__r.Is_University_Rebate__c,Account__r.School__r.Name, Opportunity__c FROM Scholarship_Application__c WHERE Account__c = :recordId];
        }

        if (lstScholarshipApplication.size() > 0) {
            for (Scholarship_Application__c objScholarship : lstScholarshipApplication) {
                schoolName = recordDetails.recordType == 'Lead' ? objScholarship.Lead__r.School__r.Name : objScholarship.Account__r.School__r.Name;
                if (objScholarship.Scholarship_Status__c == 'Approved') {
                    scholarshipDiscount.isScholarshipDiscountApplicable = true;
                    scholarshipDiscount.discountApplicable = objScholarship.Program_Scholarship__r.Discount__c;
                    if (recordDetails.recordType == 'Lead') {
                        scholarshipDiscount.isRebate = objScholarship.Program_Scholarship__r.Is_University_Rebate__c;
                    } else if (recordDetails.recordType == 'Account' && recordDetails.oppId != null && objScholarship.Opportunity__c != null && objScholarship.Opportunity__c == recordDetails.oppId) {
                        scholarshipDiscount.isRebate = objScholarship.Program_Scholarship__r.Is_University_Rebate__c;
                    }
                }else if(schoolName == 'BU' && (objScholarship.Scholarship_Status__c == 'Initial Approval Granted' || objScholarship.Scholarship_Status__c == 'Applied' || objScholarship.Scholarship_Status__c == 'Approved')) {
                    scholarshipDiscount.isScholarshipDiscountApplicable = true;
                    showScholarshipNote = true;
                    scholarshipDiscount.discountApplicable = objScholarship.Program_Scholarship__r.Discount__c;
                    paymentWindowWrapper.isScholarshipProcessCompleted = true;
                }else if((objScholarship.Scholarship_Status__c == 'Initial Approval Granted' || objScholarship.Scholarship_Status__c == 'Applied') && objScholarship.Account__c != null && objScholarship.Account__r.School__r.Name != 'BU') {
                    paymentWindowWrapper.isScholarshipProcessCompleted = false;
                }
            }
        }
    }

    public void getUniversityRebateDetail() {
        List<Program_Scholarship__c> lstProgramScholarship = [SELECT Id, Discount__c, Program__c, Scholarship_Name__c, Discount_Amount__c, Discount_Type__c FROM Program_Scholarship__c WHERE Is_University_Rebate__c = true AND Program__c =:recordDetails.programId  AND Is_Enabled__c = true];
        if(!lstProgramScholarship.isEmpty() && !scholarshipDiscount.isScholarshipDiscountApplicable && !lstProgramScholarship.isEmpty()) {
            for (Program_Scholarship__c objProgramScholarship : lstProgramScholarship) {
                UniversityRebate universityRebate = new UniversityRebate();
                universityRebate.discountedType = objProgramScholarship.Discount_Type__c == 'Amount' ? 'Amount' : 'Percentage';
                universityRebate.discountedAmount = objProgramScholarship.Discount_Amount__c;
                universityRebate.discountedPercentage = objProgramScholarship.Discount__c;
                mapOfUniversityRebate.put(objProgramScholarship.Scholarship_Name__c, universityRebate);
            }
        }
    }


    public void setInstallmentAmount() {
        if (String.isNotBlank(installmentAmount)) {
            installmentToPay = (InstallmentToPay) JSON.deserialize(installmentAmount, InstallmentToPay.class);
        }
        system.debug('setInstallmentToPay  --> ' + installmentToPay);
    }
   
    public Boolean setDownPaymentAmount() {
        if (String.isBlank(downPaymentAmount)) return false;
        
        downPaymentToPay = (DownPaymentToPay) JSON.deserialize(downPaymentAmount, DownPaymentToPay.class);
        if (downPaymentToPay.loanType != loanSelected) return false;
        
        // Find the non-Application Fee product
        String productName = '';
        for (String option : productSelected.split('\\+')) {
            if (option.trim() != 'Application Fee') {
                productName = option.trim();
                break;
            }
        }
        
        // Get product and tenure details
        String productId = mapOfProductNameVsProductDetails.get(productName).productId;
        String key = recordDetails.programName +'_'+ productName +'_'+ downPaymentToPay.loanType;
        
        List<Tenure__c> tenures = [SELECT Id, Subvention_rate__c 
                                  FROM Tenure__c 
                                  WHERE key__c = :key 
                                  AND Interest_Rate__c = :Decimal.valueOf(downPaymentToPay.interestRate) 
                                  AND Tenure__c = :downPaymentToPay.tenure 
                                  AND IsActive__c = true 
                                  LIMIT 1];
        
        if (tenures.isEmpty())return false;
        
        // Create loan record
        Loan_Details__c loan = new Loan_Details__c(
            Loan_Amount__c = String.valueOf(downPaymentToPay.totalLoanAmount),
            Tenure__c = downPaymentToPay.tenure,
            Loan_Type__c = downPaymentToPay.loanType,
            Opportunity__c = (recordDetails.recordType == 'Account') ? recordDetails.oppId : null,
            Lead__c = (recordDetails.recordType == 'Lead') ? recordDetails.recordId : null,
            Interest_Rate__c = Integer.valueOf(downPaymentToPay.interestRate),
            EMI__c = downPaymentToPay.EMI,
            Applied_For_Loan__c = true,
            Product__c = productId,
            Subvention_Rate__c = tenures[0].Subvention_rate__c
        );
        
        insert loan;
        return true;
    }

    public PageReference createLoanOnDownPaymentOnZeroAmount() {
        errorMessageWrapper.clearErrorMessage();
        Boolean isSuccess = false;
        try {
            if (setDownPaymentAmount()) {
                List<Loan_Details__c>lstLoanDetails = getLoanDetails(false);
                if (lstLoanDetails.size() > 0) {
                    lstLoanDetails[0].Down_Payment_Made__c = true;
                    update lstLoanDetails;
                    errorMessageWrapper.setErrorMessage('success', 'Success', 'Loan Applied');
                    isSuccess = true;
                }
            }
            if (!isSuccess) {
                errorMessage = GlobalErrorHandler.handleError('SYSTEM_EXCEPTION','Application Payment Page','ApplicationPaymentController.paymentRequestCreatorcreateLoanOnDownPaymentOnZeroAmount',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
            }
        } catch (Exception e) {
            errorMessage = GlobalErrorHandler.handleException(e,'Application Payment Page','ApplicationPaymentController.createLoanOnDownPaymentOnZeroAmount',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }
        return null;
    }


    public PageReference createFinancialSupport() {
        errorMessageWrapper.clearErrorMessage();
        try {
            String productName = '';
            for (String option : productSelected.split('\\+')) {
                if (option.trim() != 'Application Fee') {
                    productName = option.trim();
                    break;
                }
            }
            
            // Get product and tenure details
            ProductDetailsWrapper productDetailsWrapper = mapOfProductNameVsProductDetails.get(productName);

            String productId = productDetailsWrapper.productId;
            set<String> setOfKeys = new Set<String>();
            for (String loanType : paymentOptions.lstLoanOption) {
                setOfKeys.add(recordDetails.programName +'_'+ productName +'_'+ loanType);
            }
            
            Decimal tranAmount = productDetailsWrapper.actualProductAmountForLoan;

            Loan_Details__c loan = new Loan_Details__c(
                Loan_Amount__c = String.valueOf(tranAmount),
                Opportunity__c = (recordDetails.recordType == 'Account') ? recordDetails.oppId : null,
                Lead__c = (recordDetails.recordType == 'Lead') ? recordDetails.recordId : null,
                Account__c = (recordDetails.recordType == 'Account') ? recordDetails.recordId : null,
                Applied_For_Loan__c = true,
                Product__c = productId,
                Is_Applied_For_Financial_Support__c = true,
                Data_Privacy_Consent__c = true,
                Student_Consent_Loan__c = true,
                Student_Consent_Loan_Date__c = Datetime.now()
            );
            List<Loan_Details__c> lstLoanDetails = [SELECT Id FROM Loan_Details__c WHERE Opportunity__c = :recordDetails.oppId AND Is_Applied_For_Financial_Support__c = true AND Loan_Application_Cancelled__c = false LIMIT 1];
            if (!lstLoanDetails.isEmpty()) {
                errorMessage = GlobalErrorHandler.handleError('Loan_Configuration_Incomplete','Application Payment Page','ApplicationPaymentController.createFinancialSupport',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                return null;
            }

            List<Scholarship_Application__c> lstScholarshipApp = [SELECT Id FROM Scholarship_Application__c WHERE Account__c =:recordDetails.recordId AND (Scholarship_Status__c LIKE 'Rejected%' OR Scholarship_Status__c = 'Not Eligible')];
            if (lstScholarshipApp.size() > 0) {
                List<Scholarship_Application__c> lstScholarshipToWithdraw = new List<Scholarship_Application__c>();
                for (Scholarship_Application__c objScholarship : lstScholarshipApp) {
                    objScholarship.Scholarship_Status__c = 'Withdrawn';
                    objScholarship.Reason_for_Scholarship_Withdrawal__c = 'Scholarship Withdrawn as Opt for FA';
                    lstScholarshipToWithdraw.add(objScholarship);
                }
                update lstScholarshipToWithdraw;
            }

            List<Loan_Details__c> lstLoanDetailsToInsert = new List<Loan_Details__c>();
            List<Tenure__c> tenures = [SELECT Id, Subvention_rate__c, Interest_Rate__c, Tenure__c, Loan_Type__c 
                                    FROM Tenure__c 
                                    WHERE key__c IN :setOfKeys
                                    AND IsActive__c = true];
            if (tenures.isEmpty()){
                errorMessage = GlobalErrorHandler.handleError('Loan_Configuration_Incomplete','Application Payment Page','ApplicationPaymentController.createFinancialSupport',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                return null;
            }
            
            for (Tenure__c objTenure : tenures) {
                Loan_Details__c objLoanDetail = loan.clone();
                objLoanDetail.Tenure__c = objTenure.Tenure__c;
                objLoanDetail.Loan_Type__c = objTenure.Loan_Type__c;
                objLoanDetail.Interest_Rate__c = objTenure.Interest_Rate__c;
                objLoanDetail.Subvention_Rate__c = objTenure.Subvention_rate__c;
                lstLoanDetailsToInsert.add(objLoanDetail);
            }
            insert lstLoanDetailsToInsert;
            errorMessageWrapper.setErrorMessage('success', 'Success', 'Thank you for showing your interest in the '+recordDetails.programName+' Program!');
            LoanApplicationHelper.calloutLoanApplicationForFinancialSupport(recordDetails.recordId, recordDetails.oppId, new Map<Id, Loan_Details__c>(lstLoanDetailsToInsert).keySet());
        } catch (Exception e) {
            errorMessage = GlobalErrorHandler.handleException(e,'Application Payment Page','ApplicationPaymentController.paymentRequestCreator',recordId);
            errorMessageWrapper.setErrorMessage('Error', 'Error', errorMessage);
        }
        
        return null;
    }


    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return PageReference 
    **/
    public PageReference makeOnlinePayment() {
        system.debug('makeOnlinePayment -->  ');
       // system.debug('downPaymentAmount -->  ' + downPaymentAmount);
        system.debug('installmentAmount -->  ' + installmentAmount);
        System.debug('downPayment amount--->' + downPaymentAmount);
        if (String.isNotBlank(downPaymentAmount)) {
            downPaymentToPay = (DownPaymentToPay) JSON.deserialize(downPaymentAmount, DownPaymentToPay.class);
        }
        assignGateWayWrapperForPayment(objBatch, paymentGateWayName);
        setInstallmentAmount();
        ProductDetailsWrapper selectedProductDetails = getSelectedProductDetail();
        Decimal tranAmount = getPayabaleAmount();
        System.debug('tranAmount--->' + tranAmount);
        String studentNo = recordDetails.referenceNumber; // lead -- registration , account -- studentno
        string strTranTrackid = studentNo+''+datetime.now().year()+''+datetime.now().month() +''+datetime.now().day()+''+datetime.now().hour() 
                    +''+datetime.now().minute()+''+datetime.now().millisecond() + '' + integer.valueof(Math.floor(1000 + Math.random()*9000));
        strTranTrackid = strTranTrackid.right(30);
        OnlinePaymentHandler onlinePayment = new OnlinePaymentHandler();
        onlinePayment.tranTrackid = strTranTrackid;
        onlinePayment.tranAmount = String.valueOf(tranAmount);
        onlinePayment.recordId = recordId;
        onlinePayment.opportunityId = recordDetails.oppId;
        onlinePayment.redirectPaymentPage = redirectPaymentPage;
        onlinePayment.depositAmount = tranAmount;
        onlinePayment.apiKeyName = apiKeyName;
        onlinePayment.paymentType = productSelected.trim();
        onlinePayment.gatewayKeyWrapper = gatewayKeyWrapper;
        onlinePayment.paymentMethod = downPaymentToPay.isLoanOpt == 'Yes' ? 'Downpayment' : installmentToPay.isDuePaymentInstallment ? 'InstallmentDue' : paymentOptions.lstInstallmentMade.size() > 0 && selectedProductDetails != null && selectedProductDetails.isInstallmentAmountFixed ? 'FixedInstallment' : '';
        onlinePayment.actualProductAmount = selectedProductDetails != null ? selectedProductDetails.actualProductAmount : 0;
        return paymentRequestCreator(onlinePayment,strTranTrackid); 

    }

    /*-----------------------Payment Request Creator----------------------------------*/
    // Save Payment Reuest before Making Online Payment 
    // Based Upon selected Payment GateWay Option Create Secure Hash code for Online Payment
    public PageReference paymentRequestCreator(OnlinePaymentHandler objOnlinePayment ,String strTranTrackid){
        ProductDetailsWrapper selectedProductDetails = getSelectedProductDetail();
        if (selectedProductDetails != null && selectedProductDetails.isUniversityRebateApplicable) {
            recordDetails.feeYear = '0';
            recordDetails.feeTerm = '3';
            UniversityRebate universityRebate = mapOfUniversityRebate.containsKey('University Rebate - Full Fee') ? mapOfUniversityRebate.get('University Rebate - Full Fee') : null;
            recordDetails.feePercentage = universityRebate != null && universityRebate.discountedPercentage != 0 ? getStringFeePercentage(universityRebate.discountedPercentage) : recordDetails.feePercentage;
        }
        PaymentRequestParams objParams = new PaymentRequestParams();
        objParams.strTranTrackid = strTranTrackid;
        if(paymentGateWayName =='Razorpay GateWay') {
            Map<String,Object> mapOfParameters = objOnlinePayment.createRazorPayOrderRequest();
            if((mapOfParameters.size() == 0 || mapOfParameters.containsKey('error')) && !Test.isRunningTest()) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Gateway_Not_Configured','Application Payment Page','ApplicationPaymentController.paymentRequestCreator Razorpay GateWay',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                system.debug('Error-->');
                return null;
            }
            objParams.msg = JSON.serialize(mapOfParameters);
            objParams.orderId = (String)mapOfParameters.get('id');
            objParams.paymentCurrency = (String)mapOfParameters.get('currency');
            objParams.udf1 = (String)mapOfParameters.get('udf1');
            objParams.udf2 = (String)mapOfParameters.get('udf2');
            objParams.udf3 = (String)mapOfParameters.get('udf3');
            Boolean isPaymentInitiatedRecordCreated = savePaymentBeforeResponse(objParams, objOnlinePayment);
            if (!isPaymentInitiatedRecordCreated) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Transaction_Failed','Application Payment Page','ApplicationPaymentController.paymentRequestCreator Razorpay GateWay',recordId);
                errorMessageWrapper.setErrorMessage('Error', 'Error', errorMessage);
                system.debug('Error-->');
                return null;
            }
            PageReference pgURL = new PageReference('/apex/SubmitToPayment');
            pgURL.getParameters().put('orderId', (String)mapOfParameters.get('id'));
            pgURL.getParameters().put('amount', String.valueOf(mapOfParameters.get('amount')));
            pgURL.getParameters().put('Name', recordDetails.applicantName);
            pgURL.getParameters().put('email', recordDetails.applicantEmail);
            pgURL.getParameters().put('contact', recordDetails.applicantMobile);
            pgURL.getParameters().put('type', paymentGateWayName);
            pgURL.getParameters().put('callback_url', (String)mapOfParameters.get('return_url'));
            pgUrl.getParameters().put('cancel_url',(String)mapOfParameters.get('return_url')+'?razorpay_order_id='+(String)mapOfParameters.get('id')+'&error[code]=PAYMENT_FAILED');
            pgURL.getParameters().put('currency', (String)mapOfParameters.get('currency'));
            pgURL.getParameters().put('key_id', gatewayKeyWrapper.publicKey);
            pgURL.getParameters().put('razor_pay_url', gatewayKeyWrapper.baseUrl + 'checkout/embedded');

            return pgURL;
        } else if(paymentGateWayName =='VTOP GateWay') {
            Map<String,String> mapOfPaymentDetails = new Map<String,String> {
                'registerNumber' => recordDetails.referenceNumber,
                'programme' => recordDetails.vtopProgramName,
                'recipientName' => recordDetails.applicantName,
                'emailId' => recordDetails.applicantEmail,
                'admissionYear' => recordDetails.vtopPaymentAdmissionYear,
                'feeYear' => recordDetails.feeYear,
                'feeTerm' => recordDetails.feeTerm,
                'feePercentage' => recordDetails.feePercentage,
                'feeDeductionType' => scholarshipDiscount.isScholarshipDiscountApplicable ? '1' : selectedProductDetails != null && selectedProductDetails.isUniversityRebateApplicable ? '1' : '0'
            };
            Map<String,Object> mapOfParameters = objOnlinePayment.createVTOPRequest(mapOfPaymentDetails);
            if((mapOfParameters==null || mapOfParameters.isEmpty() || mapOfParameters.containsKey('error')) && !Test.isRunningTest()) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Transaction_Failed','Application Payment Page','ApplicationPaymentController.paymentRequestCreator VTOP',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                System.debug('Error-->');
                return null;
            }
            objParams.msg = JSON.serialize(mapOfParameters);
            objParams.orderId = (String)mapOfParameters.get('orderId');
            objParams.udf1 = (String)mapOfParameters.get('udf1');
            objParams.udf2 = (String)mapOfParameters.get('udf2');
            objParams.udf3 = (String)mapOfParameters.get('udf3');
            Boolean isPaymentInitiatedRecordCreated = savePaymentBeforeResponse(objParams, objOnlinePayment);
            if (!isPaymentInitiatedRecordCreated) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Transaction_Failed','Application Payment Page','ApplicationPaymentController.paymentRequestCreator VTOP',recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                system.debug('Error-->');
                return null;
            }
            PageReference pgURL = new PageReference('/apex/SubmitToPayment');
            String feeTerm = String.isBlank((String)mapOfParameters.get('feeTerm')) ? 'null' : (String)mapOfParameters.get('feeTerm');
            String feePercentage = String.isBlank((String)mapOfParameters.get('feePercentage')) ? 'null' : (String)mapOfParameters.get('feePercentage');
            String feeYear = String.isBlank((String)mapOfParameters.get('feeYear')) ? 'null' : (String)mapOfParameters.get('feeYear');
            String feeDeductionType = String.isBlank((String)mapOfParameters.get('feeDeductionType')) ? 'null' : (String)mapOfParameters.get('feeDeductionType');

            pgURL.getParameters().put('orderId', (String)mapOfParameters.get('orderId'));
            pgURL.getParameters().put('amount', String.valueOf(Integer.valueOf(mapOfParameters.get('amount'))));
            pgURL.getParameters().put('receiptantName', recordDetails.applicantName);
            pgURL.getParameters().put('emailId', recordDetails.applicantEmail);
            pgURL.getParameters().put('registerNumber', recordDetails.referenceNumber);
            pgURL.getParameters().put('programme', recordDetails.vtopProgramName);
            pgURL.getParameters().put('feeType', (String)mapOfParameters.get('feeType'));
            pgURL.getParameters().put('admissionYear', (String)mapOfParameters.get('admissionYear'));
            pgURL.getParameters().put('feeYear', feeYear);
            pgURL.getParameters().put('feeTerm', feeTerm);
            pgURL.getParameters().put('feePercentage', feePercentage);
            pgURL.getParameters().put('hashValue', (String)mapOfParameters.get('hashValue'));
            pgURL.getParameters().put('type', paymentGateWayName);
            pgURL.getParameters().put('feeDeductionType', feeDeductionType);
            pgURL.getParameters().put('gateway_url', System.Label.VTOP_Gateway_Domain + '/webapi/webapi/finance/getVitolPaymentRequest');
            return pgURL;
        } else if(paymentGateWayName == 'Paytm GateWay') {
            Map<String,String> mapOfPaymentDetails = new Map<String,String> {
                'emailId' => recordDetails.applicantEmail,
                'mobileNo' => recordDetails.applicantMobile
            };
            Map<String,Object> mapOfParameters = objOnlinePayment.createPaytmOrderRequest(mapOfPaymentDetails);
            if ((mapOfParameters.size() == 0 || !mapOfParameters.containsKey('txnToken')) && !Test.isRunningTest()) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Gateway_Not_Configured', 'Application Payment Page', 'ApplicationPaymentController.paymentRequestCreator Paytm GateWay', recordId);
                errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                return null;
            }
            
            objParams.msg = JSON.serialize(mapOfParameters);
            objParams.orderId = (String)mapOfParameters.get('orderId');
            objParams.paymentCurrency = (String)mapOfParameters.get('currency');
            objParams.udf1 = (String)mapOfParameters.get('udf1');
            objParams.udf2 = (String)mapOfParameters.get('udf2');
            objParams.udf3 = (String)mapOfParameters.get('udf3');
            Boolean isPaymentInitiatedRecordCreated = savePaymentBeforeResponse(objParams, objOnlinePayment);
            if (!isPaymentInitiatedRecordCreated) {
                errorMessage = GlobalErrorHandler.handleError('Payment_Transaction_Failed', 'Application Payment Page', 'ApplicationPaymentController.paymentRequestCreator Paytm GateWay', recordId);
                errorMessageWrapper.setErrorMessage('Error', 'Error', errorMessage);
                return null;
            }
            PageReference pgURL = new PageReference('/apex/SubmitToPayment');
            pgURL.getParameters().put('type', paymentGateWayName);
            pgURL.getParameters().put('mid', gatewayKeyWrapper.publicKey);
            pgURL.getParameters().put('orderId', (String)mapOfParameters.get('orderId'));
            pgURL.getParameters().put('txnToken', (String)mapOfParameters.get('txnToken'));
            pgURL.getParameters().put('paytm_gateway_url', gatewayKeyWrapper.baseUrl + 'theia/api/v1/showPaymentPage?mid=' + gatewayKeyWrapper.publicKey + '&orderId=' + (String)mapOfParameters.get('orderId'));

            return pgURL;
        }
        return null;
    }

     /*-------------- Creating Payment Records before Payment --------------*/
    public Boolean savePaymentBeforeResponse(PaymentRequestParams objParams, OnlinePaymentHandler objOnlinePayment){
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
        if (recordDetails.recordType == 'Lead') {
            objPayment.Lead__c = recordDetails.recordId;
        } else if (recordDetails.recordType == 'Account') {
            objPayment.Opportunity__c = recordDetails.oppId;
            objPayment.Account__c = recordDetails.recordId;
        }
        objPayment.Gateway_Detailed_Request__c = objParams.msg;
        if(String.isNotBlank(objParams.orderId)) {
            objPayment.Order_Id__c = objParams.orderId;
        }
        
        Decimal amount = Decimal.valueOf(objOnlinePayment.tranAmount);
        for(String option: productSelected.split('\\+')) {
            ProductDetailsWrapper productDetailsWrapper = mapOfProductNameVsProductDetails.get(option.trim());

             if (installmentToPay.currentInstallment  > 0 && installmentToPay.futureInstallment.size()>0) {
                objPayment.Future_Installment_Selected__c = String.join(installmentToPay.futureInstallment, ';');
            }
            if (installmentToPay.currentInstallment > 0 && installmentToPay.futureInstallment.size()>0 && installmentToPay.isDuePaymentInstallment && String.isNotBlank(installmentToPay.installmentOption) ) {
                objPayment.Installment_Option_Selected__c = installmentToPay.installmentOption;
            }
            System.debug('option--->' + option);
            Decimal PaymentAmount = getAcutalProductAmount(mapOfProductNameVsProductDetails.get(option.trim()).actualProductName);
            // if(option == 'Application Fee') {
                lstPaymentToInsert.add(createPaymentInitiatedRecord( objPayment, mapOfProductNameVsProductDetails.get(option.trim()).productId, PaymentAmount, Decimal.valueOf(objOnlinePayment.tranAmount)));
            // } else {
            //     PaymentAmount =  amount - PaymentAmount;
            //     amount = amount - PaymentAmount;
            //     System.debug('PaymentAmount--->' + PaymentAmount);
            //     System.debug('amount--->' + amount);
            //     lstPaymentToInsert.add(createPaymentInitiatedRecord( objPayment, mapOfProductNameVsProductDetails.get(option.trim()).productId, PaymentAmount, Decimal.valueOf(objOnlinePayment.tranAmount)));
            // }
             // if (String.isBlank(downPaymentAmount)) {
                
            // }
            // else if (String.isNotBlank(downPaymentAmount)) {
            //     PaymentAmount =  amount - PaymentAmount;
            //     amount = amount - PaymentAmount;
            //     System.debug('PaymentAmount--->' + PaymentAmount);
            //     System.debug('amount--->' + amount);
            //     lstPaymentToInsert.add(createPaymentInitiatedRecord( objPayment, mapOfProductNameVsProductDetails.get(option.trim()).productId, PaymentAmount, Decimal.valueOf(objOnlinePayment.tranAmount)));
            // }
        }

        try{
            //----Inserting Payment records------//
            if( lstPaymentToInsert.size() > 0 ){
                if (String.isNotBlank(downPaymentAmount) && !setDownPaymentAmount()) {
                    return false;
                }
                System.debug('lstPaymentToInsert---->' + JSON.serialize(lstPaymentToInsert));
                insert lstPaymentToInsert;
                return true;
            }
        }catch(Exception e){
            errorMessage = GlobalErrorHandler.handleException(e,'Application Payment Page','ApplicationPaymentController.savePaymentBeforeResponse',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
            system.debug('------string.valueof(e)--------'+string.valueof(e));
        }
        return false;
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
        System.debug('udf3 ->' + objResponse.udf3);
    
        try{
    
            //--------- List of payments to insert in System -------------
            list<Payment_Initiated__c> lstPaymentInitaitedToUpdate = new list<Payment_Initiated__c>();
            list<Payment__c> lstPaymentToInsert = new list<Payment__c>();
            lstPaymentInitaitedToUpdate = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,VTOP_Gateway_Name__c,Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Lead__r.School__r.Name,Account__r.School__r.Name,
                Merchant_Track_Id__c, Product__c, Future_Installment_Selected__c, Installment_Option_Selected__c, Product__r.Family, Product__r.Is_University_Rebate_Applicable__c, Product__r.Product_Type__c, Lead__c, Lead__r.IsConverted, Lead__r.ConvertedOpportunityId, Lead__r.ConvertedAccountId  FROM Payment_Initiated__c 
                WHERE Merchant_Track_Id__c=:objResponse.merchantId AND Amount__c>0];
            System.debug(lstPaymentInitaitedToUpdate.size());
            List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
            List<Payment__c> lstFutureInstallmentPayment = new List<Payment__c>();
            if (recordDetails.recordType == 'Lead') {
                lstFutureInstallmentPayment = [SELECT Id FROM Payment__c WHERE Payment_Status__c = 'Installment Due' AND Lead__c = :recordId];
            } else if(recordDetails.recordType == 'Account') {
                lstFutureInstallmentPayment = [SELECT Id FROM Payment__c WHERE Payment_Status__c = 'Installment Due' AND Opportunity__c = :oppId];
            }
            Boolean isLoanOpted = false;
            Boolean isDueInstalmentOpted = false;
            String installmentOptionTaken;
            Boolean isRebateApplicable = false;
            Id rebateProductId = null;
            string rebateProductName = null;

            if (String.isNotBlank(objResponse.udf3)) {
                isLoanOpted = objResponse.udf3 == 'Downpayment';
                isDueInstalmentOpted = objResponse.udf3 == 'InstallmentDue';
            }
            if (isLoanOpted) {
               lstLoanDetails = getLoanDetails(false);
            }
            
            if(lstPaymentInitaitedToUpdate.isEmpty()) {
                System.debug('Payment Record not found against merchant track Id ==>'+objResponse.merchantId);
                return 'Payment Details not found.';
            }

            Decimal totalAmount = 0;
    
            for(Payment_Initiated__c objpay : lstPaymentInitaitedToUpdate) {
                objpay.Payment_Status__c = objResponse.status.toUpperCase() == 'CAPTURED' ? 'Payment Captured' : 'Transaction Failed';
                objpay.Transaction_ID__c = objResponse.transactionId;
                objpay.payment_Transaction_Mode__c = objResponse.modeOfPayment;
                objpay.Online_Payment_Id__c = objResponse.BankTXNId;
                objpay.Payment_Gateway_Response__c = objResponse.status;
                objpay.Online_Response_Error__c = objResponse.responseDescription;
                objpay.Error_Code__c = objResponse.responseCode;
                objpay.VTOP_Gateway_Name__c = objResponse.paymentGateway;
                objpay.Gateway_Detailed_Response__c = objResponse.detailedGatewayResponse;
                //Check for Rebate
                if (objResponse.status.toUpperCase() == 'CAPTURED' && objpay.Product__r.Is_University_Rebate_Applicable__c) {
                    isRebateApplicable = true;
                    rebateProductId = objpay.Product__c;
                    rebateProductName = rebateScholarshipName + objpay.Product__r.Product_Type__c;
                }
                if (objpay.Lead__c != null && objpay.Lead__r.IsConverted && objpay.Lead__r.ConvertedOpportunityId != null && objpay.Lead__r.ConvertedAccountId != null) {
                    objpay.Lead__c = null;
                    objpay.Opportunity__c = objpay.Lead__r.ConvertedOpportunityId;
                    objpay.Account__c = objpay.Lead__r.ConvertedAccountId;
                }
                lstPaymentToInsert.add(createPaymentRecord(objpay,objResponse, lstFutureInstallmentPayment));
                lstPaymentToInsert.addAll(createLstPaymentRecordsForFutureInstallmentOption(objpay,objResponse, lstFutureInstallmentPayment));
                totalAmount += objpay.Amount__c;
            }

            if (isRebateApplicable && rebateProductId != null) {
                createUniversityRebate(recordDetails.oppId, recordDetails.programId, recordDetails.recordId, rebateProductId, rebateProductName, recordDetails.recordType);
            }

            if(lstPaymentToInsert.size() > 0) {
                upsertPaymentRecordsBasedOnMerchantNumber(lstPaymentToInsert);
            }
            
            if(lstPaymentInitaitedToUpdate.size() > 0){
                update lstPaymentInitaitedToUpdate;
            }
            if (recordDetails.recordType == 'Lead' && objResponse.status.toUpperCase() == 'CAPTURED') {
                update new Lead(Id = recordId, Status = 'Application Fee Paid', Installment_Due__c = isDueInstalmentOpted);
            }
            if (recordDetails.recordType == 'Account' && objResponse.status.toUpperCase() == 'CAPTURED' && isDueInstalmentOpted) {
                update new Opportunity(Id = oppId, Installment_Due__c = true);
            }
            if (lstLoanDetails.size() > 0) {
                lstLoanDetails[0].Down_Payment_Made__c = true;
                update lstLoanDetails;
            }
            return 'success';
        }catch(Exception e){
            errorMessage = GlobalErrorHandler.handleException(e,'Application Payment Page','ApplicationPaymentController.makePaymentAfterResponse',recordId);
            errorMessageWrapper.setErrorMessage('Error', 'Error', errorMessage);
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
    public Payment__c createPaymentRecord(Payment_Initiated__c objpay, PaymentDetailWrapper objResponse, List<Payment__c> lstFutureInstallmentPayment){
        Payment__c objPayment = new Payment__c();
        if (recordDetails.recordType == 'Lead') {
            objPayment.Lead__c = ID.valueOf(recordDetails.recordId);
        } else if (recordDetails.recordType == 'Account') {
            objPayment.Opportunity__c = ID.valueOf(recordDetails.oppId);
            objPayment.Account__c = ID.valueOf(recordDetails.recordId);
        }
        if (objPayment.Lead__c != null && objpay.Lead__r.IsConverted && objpay.Lead__r.ConvertedOpportunityId != null && objpay.Lead__r.ConvertedAccountId != null) {
            objPayment.Lead__c = null;
            objPayment.Opportunity__c = objpay.Lead__r.ConvertedOpportunityId;
            objPayment.Account__c = objpay.Lead__r.ConvertedAccountId;
        }
        if (lstFutureInstallmentPayment.size() > 0) {
            objPayment.Id = lstFutureInstallmentPayment[0].Id;
        }
        objPayment.Email__c = recordDetails.email;
        objPayment.Payment_Status__c = objpay.Payment_Status__c;
        objPayment.Transaction_Id__c = objResponse.transactionId;
        String schoolName = objpay.Account__c != null ? objpay.Account__r.School__r.Name  : objpay.Lead__r.School__r.Name;
        if(String.isNotBlank(schoolName) && schoolName == 'VIT' && objpay.Mode_Of_Payment__c == 'Online') {
            objPayment.VIT_Transaction_ID__c = objResponse.transactionId;
        }
        objPayment.Payment_Mode__c = objpay.Mode_Of_Payment__c;
        objPayment.Transaction_Date__c = objResponse.transactionDateTime; // making Payment Initation Created Date As Transction Date for Payment Record
        objPayment.payment_Transaction_Mode__c = objpay.payment_Transaction_Mode__c;
        objPayment.Payment_Gateway_Name__c = objpay.Payment_Gateway_Name__c ;
        objPayment.Merchant_Track_Id__c = objpay.Merchant_Track_Id__c;
        objPayment.Online_Payment_Id__c = objpay.Online_Payment_Id__c;
        objPayment.Actual_Payment_Amount__c = objpay.Actual_Payment_Amount__c;
        objPayment.Amount__c = objpay.Amount__c;
        objPayment.Product__c = objpay.Product__c;
        objPayment.Future_Installment_Selected__c = objpay.Future_Installment_Selected__c;
        objPayment.Installment_Option_Selected__c = objpay.Installment_Option_Selected__c;
        objPayment.Payment_Gateway_Response__c = objResponse.detailedGatewayResponse;
        objPayment.Online_Response_Error__c = objpay.Online_Response_Error__c;
        objPayment.Error_Code__c = objpay.Error_Code__c;
        objPayment.VTOP_Gateway_Name__c = objpay.VTOP_Gateway_Name__c;
        Decimal ratio = objpay.Amount__c / objpay.Actual_Payment_Amount__c;
        objPayment.Fee_Charges__c = (objResponse.feeChrages * ratio).setScale(2, System.RoundingMode.HALF_UP);
        objPayment.Tax__c = (objResponse.tax * ratio).setScale(2, System.RoundingMode.HALF_UP);
        // Razorpay Additional Details
        objPayment.Cardholder_Name__c = objResponse.cardHolderName;
        objPayment.Card_Last_4_Digits__c = objResponse.cardLast4Digits;
        objPayment.Card_Network__c = objResponse.cardNetwork;
        objPayment.Card_Sub_Type__c = objResponse.cardSubType;
        objPayment.Card_Type__c = objResponse.cardType;
        objPayment.Is_International_Card__c = objResponse.isInternationalCard;
        objPayment.Card_Issuer_Code__c = objResponse.cardIssuerCode;
        objPayment.Is_EMI_Applied__c = objResponse.isEMIApplied;
        objPayment.EMI_Duration__c = objResponse.emiTenure;
        objPayment.EMI_Interest_Rate__c = objResponse.emiRate;
        objPayment.EMI_Issuer__c = objResponse.emiIssuerBank;
        return objPayment;
    }

    public List<Payment__c> createLstPaymentRecordsForFutureInstallmentOption(Payment_Initiated__c objpay, PaymentDetailWrapper objResponse, List<Payment__c> lstFutureInstallmentPayment) {
        List<Payment__c> lstFutureDueDatePayment = new List<Payment__c>();
        if (String.isNotBlank(objpay.Future_Installment_Selected__c) && objResponse.status.toUpperCase() == 'CAPTURED' && String.isNotBlank(objpay.Installment_Option_Selected__c) && mapProductIdMapOfNoOfInstallmentVsLstProductOption.containsKey(objpay.Product__c)  ) {
            Map<String, List<Payment_Option__c>> mapOfNoOfInstallmentVsLstPaymentOption = mapProductIdMapOfNoOfInstallmentVsLstProductOption.get(objpay.Product__c);
            List<String> lstFutureOptionPayment = objpay.Future_Installment_Selected__c.split(';');
            List<Payment_Option__c> lstPayOption = mapOfNoOfInstallmentVsLstPaymentOption.containsKey(objpay.Installment_Option_Selected__c) ? mapOfNoOfInstallmentVsLstPaymentOption.get(objpay.Installment_Option_Selected__c) : new List<Payment_Option__c>();
            Integer i = 0;
            for (Payment_Option__c paymentOption: lstPayOption) {
                if(paymentOption.Due_Date__c >= system.today() && lstFutureOptionPayment.size() > i) {
                    Payment__c objPayment = new Payment__c();
                    objPayment.Id = lstFutureInstallmentPayment.size() > (i+1) ? lstFutureInstallmentPayment[i+1].Id : null;
                    objPayment.Installment_Due_Date__c = paymentOption.Due_Date__c;
                    objPayment.Amount__c = Decimal.valueOf(lstFutureOptionPayment[i]);
                    objPayment.Payment_Status__c = 'Installment Due';
                    objPayment.Email__c = recordDetails.email;
                    objPayment.Product__c = objpay.Product__c;
                    objPayment.Future_Installment_Selected__c = objpay.Future_Installment_Selected__c;
                    objPayment.Installment_Option_Selected__c = objpay.Installment_Option_Selected__c;
                    if (recordDetails.recordType == 'Lead') {
                        objPayment.Lead__c = ID.valueOf(recordDetails.recordId);
                    } else if (recordDetails.recordType == 'Account') {
                        objPayment.Opportunity__c = ID.valueOf(recordDetails.oppId);
                        objPayment.Account__c = ID.valueOf(recordDetails.recordId);
                    }
                    lstFutureDueDatePayment.add(objPayment);
                    i++;
                }
            }
        }
        return lstFutureDueDatePayment;
    }

    public Boolean checkIfScholarshipIsTaken(Id recordId, Id oppId, String recordType) {
        Set<String> setOfScholarshipStatus = new Set<String>{'Applied', 'Approved', 'Initial Approval Granted'};
        Boolean isScholarshipTaken = false;
        if (recordType == 'Account') {
            List<Scholarship_Application__c> lstScholarshipApp = [SELECT Id, Is_University_Rebate__c, Scholarship_Status__c, Opportunity__c FROM Scholarship_Application__c WHERE Account__c = :recordId AND Scholarship_Status__c IN :setOfScholarshipStatus];
            for (Scholarship_Application__c objScholarApp : lstScholarshipApp) {
                if(objScholarApp.Is_University_Rebate__c && objScholarApp.Opportunity__c == oppId) {
                    return true;
                } else if(!objScholarApp.Is_University_Rebate__c) {
                    return true;
                }
            }
        } else if (recordType == 'Lead') {
            List<Scholarship_Application__c> lstScholarshipApp = [SELECT Id FROM Scholarship_Application__c WHERE Lead__c = :recordId AND Scholarship_Status__c IN :setOfScholarshipStatus LIMIT 1];
            return !lstScholarshipApp.isEmpty();
        }
        return false;
    }

    public void createUniversityRebate(Id opportunityId, Id programId, Id recordId, Id productId, String rebateProductName, String recordType) {
        try {
            List<Program_Scholarship__c> lstProgramScholarship = [SELECT Id, Discount__c, Program__c, Scholarship_Name__c, Discount_Amount__c, Discount_Type__c FROM Program_Scholarship__c WHERE Program__c = :programId AND Scholarship_Name__c = :rebateProductName AND Is_University_Rebate__c = true  AND Is_Enabled__c = true LIMIT 1];
            if (lstProgramScholarship.isEmpty()) return;
            Boolean isScholarshipTaken = checkIfScholarshipIsTaken(recordId, opportunityId, recordType);
            if (isScholarshipTaken) return;
            
            if (recordType == 'Account' && opportunityId != null && isScholarshipTaken == false) {
                Scholarship_Application__c objScholarshipApp = new Scholarship_Application__c(
                    Account__c = recordId,
                    Opportunity__c = opportunityId,
                    Scholarship_Status__c = 'Approved',
                    Program_Scholarship__c = lstProgramScholarship[0].Id
                );
                
                insert objScholarshipApp;
                update new Account(Id= objScholarshipApp.Account__c, Scholarship_Application__c = objScholarshipApp.Id);
                update new Opportunity(Id= objScholarshipApp.Opportunity__c, Scholarship_Application__c = objScholarshipApp.Id);
    
                List<OpportunityLineItem> lineItems= [SELECT Id, UnitPrice,ListPrice, OpportunityId FROM OpportunityLineItem WHERE UnitPrice > 0 AND Product2Id=:productId AND OpportunityId=:opportunityId LIMIT 1];
                if (lineItems.isEmpty()) return;
                Decimal discountedAmount = lstProgramScholarship[0].Discount_Type__c == 'Amount' ? lstProgramScholarship[0].Discount_Amount__c : lineItems[0].ListPrice * lstProgramScholarship[0].Discount__c/100;
                discountedAmount = discountedAmount.setScale(0);
                update new OpportunityLineItem(Id = lineItems[0].Id, UnitPrice = lineItems[0].ListPrice - discountedAmount);
            } else if (recordType == 'Lead'&& isScholarshipTaken == false) {
                Scholarship_Application__c objScholarshipApp = new Scholarship_Application__c(
                    Lead__c = recordId,
                    Scholarship_Status__c = 'Approved',
                    Program_Scholarship__c = lstProgramScholarship[0].Id
                );
                insert objScholarshipApp;
                update new Lead(Id= objScholarshipApp.Lead__c, Scholarship_Application__c = objScholarshipApp.Id);
            }


            
            return;
        } catch (Exception error) {
            System.debug('Error on => createUniversityRebate');
            System.debug('Error Messgae =>'+error.getMessage());
            System.debug('Error Line Number =>'+error.getLineNumber());
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param recordId 
    **/
    public void getRecordDetails(String recordId) {
        recordDetails.objLead = getLead();
        if (recordDetails.objLead !=null) {
            recordDetails.recordId = recordId;
            recordDetails.schoolId = recordDetails.objLead.School__c;
            recordDetails.recordType = 'Lead';
            recordDetails.applicantEmail = recordDetails.objLead.Email;
            recordDetails.applicantMobile= recordDetails.objLead.MobilePhone;
            recordDetails.applicantName = recordDetails.objLead.Name;
            recordDetails.email = recordDetails.objLead.Email;
            recordDetails.programName = recordDetails.objLead.Program__r.Name;
            recordDetails.programId = recordDetails.objLead.Program__c;
            recordDetails.vtopProgramName = recordDetails.objLead.Program__r.Program_Name_for_VTOP__c;
            recordDetails.referenceNumber = recordDetails.objLead.Reference_Number__c;
            paymentOptions.isSPAvailable = recordDetails.objLead.Service_Provider__c != null ? recordDetails.objLead.Service_Provider__r.RecordType.Name == 'Service Provider' ? true : false : false;
            //paymentOptions.isSPAvailable = recordDetails.objLead.Service_Provider__c != null ? recordDetails.objLead.School__r.Name == 'VIT'?  true : recordDetails.objLead.Service_Provider__r.RecordType.Name == 'Service Provider' ? true : false : false;
            recordDetails.isSDNScreeningCleared = String.isBlank(recordDetails.objLead.SDN_Screen_Status__c) || recordDetails.objLead.SDN_Screen_Status__c == 'Clear' ? true : false;
            recordDetails.gpaPercentage = recordDetails.objLead.Undergraduate_Cumulative_Percentage__c;
            recordDetails.areYouCitizenOfIndia = recordDetails.objLead.Are_you_a_citizen_of_India__c == 'No' ? false : true;
            objBatch = getBatch(recordDetails.objLead.Batch__c);
            recordDetails.admissionYear = objBatch.Admission_Session_Year__c;
            recordDetails.vtopPaymentAdmissionYear = objBatch.Entry_Term__c;
            recordDetails.isFullFormFilled = recordDetails.objLead.Additional_Field_Filled_Date_Time__c != null;
            System.debug('objBatch--->' + JSON.serialize(objBatch));
            System.debug('test--->' + objBatch.Propelld__c);
        } else {
            recordDetails.objAccount = getAccount();
            if (recordDetails.objAccount !=null) {
                recordDetails.recordId = recordId;
                recordDetails.oppId = oppId;
                recordDetails.schoolId = recordDetails.objAccount.School__c;
                recordDetails.recordType = 'Account';
                recordDetails.applicantEmail = recordDetails.objAccount.PersonEmail;
                recordDetails.applicantMobile= recordDetails.objAccount.PersonMobilePhone;
                recordDetails.applicantName = recordDetails.objAccount.Name;
                recordDetails.referenceNumber = recordDetails.objAccount.Reference_Number__c;
                recordDetails.email = recordDetails.objAccount.PersonEmail;
                recordDetails.admissionYear = recordDetails.objAccount.Batch__r.Admission_Session_Year__c;
                recordDetails.vtopPaymentAdmissionYear = recordDetails.objAccount.Batch__r.Entry_Term__c;
                recordDetails.feeYear = '1';
                
                recordDetails.programName = recordDetails.objAccount.Program__r.Name;
                recordDetails.programId = recordDetails.objAccount.Program__c;
                recordDetails.vtopProgramName = recordDetails.objAccount.Program__r.Program_Name_for_VTOP__c;
                recordDetails.isSDNScreeningCleared = String.isBlank(recordDetails.objAccount.SDN_Screen_Status__c) || recordDetails.objAccount.SDN_Screen_Status__c == 'Clear' ? true : false;
                paymentOptions.isSPAvailable = recordDetails.objAccount.Service_Provider__c != null ? recordDetails.objAccount.Service_Provider__r.RecordType.Name == 'Service Provider' ? true : false : false;
                recordDetails.gpaPercentage = recordDetails.objAccount.Undergraduate_Cumulative_Percentage__c;
                recordDetails.areYouCitizenOfIndia = recordDetails.objAccount.Are_you_a_citizen_of_India__c == 'No' ? false : true;
                recordDetails.isDocumentInitalApproved = recordDetails.objAccount.Document_Status__c == 'Initial Approval Granted';
                recordDetails.isDocumentApproved = recordDetails.objAccount.Document_Status__c == 'Approved';
                objBatch = getBatch(recordDetails.objAccount.Batch__c);
                recordDetails.objOpportunity = getOpportunity();
                recordDetails.isFullFormFilled = recordDetails.objAccount.Additional_Field_Filled_Date_Time__c != null;
                System.debug('objBatch--->' + JSON.serialize(objBatch));
                System.debug('test--->' + objBatch.Propelld__c);            
            }
        }
        if (objBatch != null) {
            mapProductIdMapOfNoOfInstallmentVsLstProductOption = PricebookHelper.getMapProductIdMapOfNoOfInstallmentVsLstProductOption(objBatch.Id);
        }
        if (Test.isRunningTest()) {
            paymentOptions.isSPAvailable = true;
        }
       
    }

    public List<Loan_Details__c> getLoanDetails(Boolean checkDownPayment) {
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>(); 
        if (recordDetails.recordType == 'Lead') {
            lstLoanDetails = [SELECT Id,Lead__c,Applied_For_Loan__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c,Is_Applied_For_Financial_Support__c,Loan_Disbursement_Approval__c FROM Loan_Details__c WHERE Lead__c=:recordDetails.recordId AND Applied_For_Loan__c=true AND Down_Payment_Made__c=:checkDownPayment ORDER BY CreatedDate DESC LIMIT 1];
        }
        else if (recordDetails.recordType == 'Account') {
            lstLoanDetails = [SELECT Id,Lead__c,Applied_For_Loan__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c, Opportunity__r.Subvention_Amount__c,Is_Applied_For_Financial_Support__c,Loan_Disbursement_Approval__c FROM Loan_Details__c WHERE Opportunity__c=:recordDetails.oppId AND Applied_For_Loan__c=true AND Down_Payment_Made__c=:checkDownPayment ORDER BY CreatedDate DESC LIMIT 1];
        }
        return lstLoanDetails;
    }

    public List<Loan_Details__c> getAllLoanDetails() {
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>(); 
        if (recordDetails.recordType == 'Lead') {
            lstLoanDetails = [SELECT Id,Lead__c,Is_Applied_For_Financial_Support__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c,Loan_Disbursement_Approval__c FROM Loan_Details__c WHERE Lead__c=:recordDetails.recordId AND Applied_For_Loan__c=true AND Loan_Application_Cancelled__c = false ORDER BY CreatedDate DESC LIMIT 1];
        }
        else if (recordDetails.recordType == 'Account') {
            lstLoanDetails = [SELECT Id,Lead__c,Is_Applied_For_Financial_Support__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c, Opportunity__r.Subvention_Amount__c,Loan_Disbursement_Approval__c FROM Loan_Details__c WHERE Opportunity__c=:recordDetails.oppId AND Applied_For_Loan__c=true AND Loan_Application_Cancelled__c = false ORDER BY CreatedDate DESC];
        }
        return lstLoanDetails;
    }

    private void checkLoanDetails(){
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
        lstLoanDetails = getAllLoanDetails();
        for(Loan_Details__c objLoanDetail : lstLoanDetails){
            if(objLoanDetail.Down_Payment_Made__c){
                paymentOptions.isDownPaymentMade = true;
            }
            if(!objLoanDetail.Is_Applied_For_Financial_Support__c && objLoanDetail.Down_Payment_Made__c){
                paymentOptions.doNotAllowPaymentAfterLoan = true;
            }
            if(objLoanDetail.Is_Applied_For_Financial_Support__c && objLoanDetail.Loan_Disbursement_Approval__c){
                paymentOptions.isFinancialSupportApproveByAdmission = true;
            }
        }
        
        
        if(paymentOptions.isFinancialSupportApproveByAdmission){
            errorMessage = GlobalErrorHandler.handleError('Financial_Assistance_Under_Disbursement','Application Payment Page','ApplicationPaymentController.checkLoanDetails',recordId);
            errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
        }
    }

    public void checkForLoanDetailForFinancialSupport() {
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>(); 
        if (recordDetails.recordType == 'Lead') {
            lstLoanDetails = [SELECT Id,Lead__c,Applied_For_Loan__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c, Is_Applied_For_Financial_Support__c FROM Loan_Details__c WHERE Lead__c=:recordDetails.recordId AND Applied_For_Loan__c=true AND Is_Applied_For_Financial_Support__c= true AND Loan_Application_Cancelled__c = false ORDER BY CreatedDate DESC LIMIT 1];
        }
        else if (recordDetails.recordType == 'Account') {
            lstLoanDetails = [SELECT Id,Lead__c,Applied_For_Loan__c,Down_Payment_Made__c,CreatedDate, Loan_Type__c, Final_Sanction_Loan_Amount__c, Loan_Order_Status__c, Opportunity__r.Subvention_Amount__c, Is_Applied_For_Financial_Support__c FROM Loan_Details__c WHERE Opportunity__c=:recordDetails.oppId AND Applied_For_Loan__c=true AND Is_Applied_For_Financial_Support__c=true AND Loan_Application_Cancelled__c = false ORDER BY CreatedDate DESC LIMIT 1];
        }
        if (lstLoanDetails.size() > 0) {
            paymentOptions.isFinancialSupportLoanOpt = true;
            // String warningMessage = GlobalErrorHandler.handleError('Full_Payment_Disabled','Application Payment Page','ApplicationPaymentController.checkForLoanDetailForFinancialSupport',recordId);
            // warningMessageWrapper.setWarningMessage(warningMessage);
        }
    }

    public void checkForDueInstallmentAlreadyOpted() {
        if (recordDetails.recordType == 'Lead') {
            List<Lead> lstLead = [SELECT Id, Installment_Due__c FROM Lead WHERE Id =:recordDetails.recordId AND Installment_Due__c = true LIMIT 1];
            paymentOptions.isDueInstallmentOpt = lstLead.size() > 0 && lstLead[0].Installment_Due__c ?  lstLead[0].Installment_Due__c : false;
        }
        else if (recordDetails.recordType == 'Account') {
            List<Opportunity> lstOpp= [SELECT Id, Installment_Due__c, Product__c FROM Opportunity WHERE Id =:recordDetails.oppId AND Installment_Due__c = true LIMIT 1];
            paymentOptions.isDueInstallmentOpt = lstOpp.size() > 0 && lstOpp[0].Installment_Due__c ?  lstOpp[0].Installment_Due__c : false;
            paymentOptions.dueInstallmentProductId = paymentOptions.isDueInstallmentOpt ? lstOpp[0].Product__c : null;
        }
    }

    // Don't Allow payment options if installment ,due date installment or loan option is taken
    public Boolean getOtherPaymentOptionAvailable() {
        return paymentOptions.isDownPaymentMade ? true : false;
    }

    public Boolean checkIfAnyPaymentOptionIsAvailable(ProductDetailsWrapper productDetailsWrapper) {
        if (productDetailsWrapper.isOnlinePaymentOptionAvailable || productDetailsWrapper.isLoanOptionAvailable || productDetailsWrapper.isFinancialSupportLoanAvailable || productDetailsWrapper.showPopupIfOnlyFinancialSupportOptionAvailable || productDetailsWrapper.isInstallmentOptionAvailable || productDetailsWrapper.isDueDateInstallmentOptionAvailable) {
            return true;
        }
        return false;
    }

    public Boolean getIsPaymentAllowedOnInitialDocumentApproval() {
        if(objSchool.Name != 'VIT' || recordDetails.recordType == 'Lead') {
            return true;
        }
        if (recordDetails.isDocumentApproved) {
            return true;
        }
        if (!paymentOptions.has10000PaymentMade) {
            return true;
        }
        return false;
    }

    public static List<ProductDetailsWrapper> customSortByOrderNo(List<ProductDetailsWrapper> inputList) {
        if (inputList == null || inputList.size() <= 1) {
            return inputList;
        }
    
        // Implement a simple bubble sort (for small lists)
        Integer n = inputList.size();
        for (Integer i = 0; i < n-1; i++) {
            for (Integer j = 0; j < n-i-1; j++) {
                // Get order numbers (handle nulls by treating them as 0)
                Integer orderNo1 = inputList[j].orderNo != null ? inputList[j].orderNo : 0;
                Integer orderNo2 = inputList[j+1].orderNo != null ? inputList[j+1].orderNo : 0;
                
                // Swap if needed (for ascending order)
                if (orderNo1 > orderNo2) {
                    // Swap elements
                    ProductDetailsWrapper temp = inputList[j];
                    inputList[j] = inputList[j+1];
                    inputList[j+1] = temp;
                }
            }
        }
        
        return inputList;
    }

    public String getFeePercentage() {
        if(!scholarshipDiscount.isScholarshipDiscountApplicable) {
            return '0';
        } 
        try {
            Decimal val = scholarshipDiscount.discountApplicable;
            if (val != val.setScale(0, RoundingMode.DOWN)) { 
                return String.valueOf(val.stripTrailingZeros());
            } else {
                return String.valueOf(Integer.valueOf(val));
            }
        } catch (Exception error) {
            return '0';
        }
    }

    public String getStringFeePercentage(Decimal percentage) {
        try {
            Decimal val = percentage;
            if (val != val.setScale(0, RoundingMode.DOWN)) { 
                return String.valueOf(val.stripTrailingZeros());
            } else {
                return String.valueOf(Integer.valueOf(val));
            }
        } catch (Exception error) {
            return '0';
        }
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
        public string recordType {get;set;}
        public String referenceNumber {get;set;}
        public String applicantName {get;set;}
        public String applicantEmail {get;set;}
        public String applicantMobile {get;set;}
        public String email{get ; set;}
        public Lead objLead {get;set;}
        public Account objAccount {get;set;}
        public Opportunity objOpportunity {get;set;}
        public Id oppId {get;set;}
        public Id schoolId {get;set;}
        public Id programId {get;set;}
        public Boolean isSDNScreeningCleared {get;set;}
        public Decimal gpaPercentage {get;set;}
        public String programName{get;set;}
        public String vtopProgramName {get;set;}
        public String admissionYear {get;set;}
        public String vtopPaymentAdmissionYear {get;set;}
        public String feeYear {get;set;}
        public String feeTerm {get;set;}
        public String feePercentage {get;set;}
        public Boolean areYouCitizenOfIndia {get;set;}
        public Boolean isDocumentInitalApproved {get;set;}
        public Boolean isDocumentApproved {get;set;}
        public Boolean isFullFormFilled {get;set;}
        
        public RecordDetails() {
            this.isSDNScreeningCleared = true;
            this.gpaPercentage = 0;
            this.vtopProgramName = '';
            this.admissionYear = null;
            this.vtopPaymentAdmissionYear = null;
            this.feeYear = null;
            this.feeTerm = null;
            this.feePercentage = null;
            this.isDocumentInitalApproved = false;
            this.isDocumentApproved = false;
            this.isFullFormFilled = false;
        }

    }

    public class PaymentOptions {
        public Boolean isApplicationFeePaid;
        public Boolean isTutionFeePaid;
        public Decimal tuitionPaymentMade;
        public Decimal totalTutitionPaymentNeedToBePaid;
        public List<InstallmentMade> lstInstallmentMade;
        public List<String> lstFutureInstallmentSelected;
        public string batchEndDate;
        public Boolean showPaymentAknowledgment {get;set;}
        public Boolean showPayment {get;set;}
        public Boolean isSPAvailable;
        public Boolean isDueInstallmentOpt{get;set;}
        public Boolean isPartialTuitionFeePaid{get;set;}
        public String dueInstallmentOptionSelected;
        public Id dueInstallmentProductId;
        public Boolean isFinancialSupportApproveByAdmission {get;set;}
        public Boolean isDownPaymentMade{get;set;}
        public Boolean doNotAllowPaymentAfterLoan {get;set;}
        public Boolean isOtherPaymentOptionNotAvailable {get;set;}
        public Boolean isPaymentAllowed {get;set;}
        public Boolean isFinancialSupportLoanOpt {get;set;}
        public Boolean isFAOptionApplicable {get;set;}
        public Boolean has10000PaymentMade {get;set;}
        public List<String> lstLoanOption {get;set;}
        public Boolean isReRegistration {get;set;}
        public Boolean isRadioButtonDisplay {get;set;}
        

        public PaymentOptions() {
            this.isApplicationFeePaid = false;
            this.isTutionFeePaid = false;
            this.tuitionPaymentMade = 0;
            this.totalTutitionPaymentNeedToBePaid = 0;
            this.lstInstallmentMade = new List<InstallmentMade>();
            this.lstFutureInstallmentSelected = new List<string>();
            this.showPaymentAknowledgment = false;
            this.showPayment = false;
            this.isSPAvailable = false;
            this.isFinancialSupportApproveByAdmission = false;
            this.isDueInstallmentOpt = false;
            this.isPartialTuitionFeePaid = false;
            this.isDownPaymentMade = false;
            this.doNotAllowPaymentAfterLoan = false;
            this.isOtherPaymentOptionNotAvailable = false;
            this.isPaymentAllowed = false;
            this.isFinancialSupportLoanOpt = false;
            this.has10000PaymentMade = false;
            this.isFAOptionApplicable = false;
            this.lstLoanOption = new List<String>();
            this.isReRegistration = false;
            this.isRadioButtonDisplay = false;
        }
    }

    public class InstallmentMade {
        public Decimal installmentPaymentAmount;
        public String installmentPaymentRecipt;
        public InstallmentMade() {
            this.installmentPaymentAmount = 0;
        }
    }

    public class ProductDetailsWrapper {
        public string productName;
        public String actualProductName; // product name with combination
        public String productCartLabel;
        public Decimal productAmount;
        public Decimal actualProductAmount;
        public Decimal actualProductAmountForLoan;
        public Id productId;
        public Decimal minimumDownPaymentPercentage;
        public Decimal minimumDownPaymentAmount;
        public Decimal minimumDownPaymentPayableAmount;
        public String  minimumDownPaymentSelection;
        public Boolean isOptionAvailableForPayment;
        public Boolean isDefaultProductOnLeadConvert;
        public Decimal noOfInstallmentAvailable;
        public Decimal minimumInstallmentToBePaid;
        public Boolean isInstallmentOptionAvailable;
        public Boolean isDueDateInstallmentOptionAvailable;
        public Boolean isGSTIncluded;
        public Decimal gstPercentage;
        public Boolean isLoanOptionAvailable;
        public Boolean isFinancialSupportLoanAvailable;
        public Boolean isProductTuition;
        public String semester;
        public Boolean isFullFee;
        public Boolean isOnlinePaymentOptionAvailable;
        public Boolean showPopupIfOnlyFinancialSupportOptionAvailable;
        public Integer orderNo;
        public Boolean isInstallmentAmountFixed;
        public Boolean isUniversityRebateApplicable;
        public Map<String, List<FutureInstallmentOptionWrapper>> mapOfInstallmentForVsLstFutureInstallmentOption;
        public String productNotes;
        public ProductDetailsWrapper() {
            this.productAmount = 0;
            this.actualProductAmount = 0;
            this.actualProductAmountForLoan = 0;
            this.isOptionAvailableForPayment = false;
            this.isDefaultProductOnLeadConvert = false;
            this.minimumDownPaymentPayableAmount = 0;
            this.noOfInstallmentAvailable = 0;
            this.minimumInstallmentToBePaid = 0;
            this.isInstallmentOptionAvailable = false;
            this.isDueDateInstallmentOptionAvailable = false;
            this.isGSTIncluded  = false;
            this.gstPercentage  = 0;
            this.isLoanOptionAvailable = false;
            this.isProductTuition = false;
            this.mapOfInstallmentForVsLstFutureInstallmentOption = new Map<String, List<FutureInstallmentOptionWrapper>>();
            this.semester = '';
            this.isFullFee = false;
            this.isOnlinePaymentOptionAvailable = true;
            this.showPopupIfOnlyFinancialSupportOptionAvailable = false;
            this.orderNo = 0;
            this.isInstallmentAmountFixed =false;
            this.isUniversityRebateApplicable = false;
        }
    }

    public class InitialAmountWrapper {
        public Boolean isInitalProductAdded;
        public String initialProductName;
        public InitialAmountWrapper() {
            this.isInitalProductAdded = false;
            this.initialProductName = '';
        }
    }

    public class InstallmentToPay {
        public Decimal currentInstallment;
        public List<String> futureInstallment;
        public Boolean isDuePaymentInstallment;
        public string installmentOption;
        public InstallmentToPay() {
            this.currentInstallment = 0;
            this.futureInstallment = new List<String>();
            this.isDuePaymentInstallment = false;
            this.installmentOption = '';
        }
    }

    public class FutureInstallmentOptionWrapper {
        public String dueDate;
        public Decimal minimumInstallmentAmount;
        public String installmentFor;
        public FutureInstallmentOptionWrapper() {
            this.minimumInstallmentAmount = 0;
        }
    }

    public class DownPaymentToPay {
        public Decimal currentDownPayment {get;set;}
        public String tenure {get;set;}
        public String loanType {get;set;}
        public Decimal totalLoanAmount {get;set;}
        public Decimal totalAmount {get;set;}
        public Decimal EMI {get;set;}
        public String interestRate {get;set;}
        public String isLoanOpt {get;set;}
        
        public DownPaymentToPay() {
            this.currentDownPayment = 0;
            this.tenure = '';
            this.loanType = '';
            this.totalLoanAmount = 0;
            this.totalAmount = 0;
            this.EMI = 0;
            this.interestRate = '';
            this.isLoanOpt = '';
        }
    }

    public class ScholarshipDiscount {
        public Boolean isScholarshipDiscountApplicable;
        public Decimal discountApplicable;
        public Boolean isRebate;
        public string scholarshipName;
        public ScholarshipDiscount() {
            this.isScholarshipDiscountApplicable = false;
            this.discountApplicable = 0;
            this.isRebate = false;
        }
    }

    public class UniversityRebate {
        public String productName;
        public Decimal discountedAmount;
        public Decimal discountedPercentage;
        public String discountedType;
        public UniversityRebate() {
            this.productName = '';
            this.discountedAmount = 0;
            this.discountedPercentage = 0;
            this.discountedType = 'percentage';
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

    public class PaymentWindowWrapper {
        public Boolean isPaymentWindowNotClosed {get;set;} // Do not Allow Payment on leads if application end date is over
        public Boolean isPaymentBlocked {get;set;} // Do not allow Payment if block payment flag is true on batch
        public Boolean isLastDateToPaymentIsOver {get;set;} // Do not allow Payment if today is greater than last date of payment on batch
        public Boolean isDuplicateAccountFound {get;set;} // Do not allow Payment if the email or mobile matches, the school matches, the status is not 'Alumni', and the batch end date is less than or equal to today.
        public Boolean isScholarshipProcessCompleted {get;set;}
        public PaymentWindowWrapper() {
            this.isPaymentWindowNotClosed = true;
            this.isPaymentBlocked = false;
            this.isLastDateToPaymentIsOver = false;
            this.isDuplicateAccountFound = false;
            this.isScholarshipProcessCompleted = true;
        }
    }

    public class WarningMessageWrapper{
        public String warningMessage {get;set;}
        public String warningInJSON {get;set;}

        public WarningMessageWrapper() {
            this.warningMessage = '';
            this.warningInJSON = '';
        }

        public void clearWarningMessage() {
            this.warningMessage = '';
            this.warningInJSON = '';
        }

        public void setWarningMessage(String message) {
            this.warningMessage = message;
            setWarningInJSON();
        }

        public void setWarningInJSON(){
            Map<String, string> mapOfWarning = new Map<String, String>{
                'warningMessage' => this.warningMessage
            };
            this.warningInJSON = JSON.serialize(mapOfWarning);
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