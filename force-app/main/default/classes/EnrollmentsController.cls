/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 04-09-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class EnrollmentsController {
    public SessionUser objSessionUser { get; set; }
    public School__c objSchool {get;set;}
    public String recordId {get;set;}
    public String redirectURL;
    public List<WorkExpWrapper> lstWkWrapper {get;set;}
    public Map<String, PayentWrapper> mapOfPayDetails {get;set;}
    public Map<Id, DocumentDetails> mapOfDocLinkIdVsDocRelated {get;set;}
    public Map<Id, DocumentDetails> mapOfMismatchDebVsDocRelated {get;set;}
    public Map<Id, DocumentDetails> mapOfScholrshipNameVsDocRelated {get;set;}
    public string uplodadedDocumentString {get;set;}
    public CandidateApplicationWrapper objCandidateApplication {get;set;}
    public Boolean showPayment {get;set;}
    public string oppId{get;set;}
    public ApplicationPayment applicationPayment {get;set;}
    public Boolean isAccountAlreadyConfirmed {get;set;}
    public string scholarshipTypeSelected {get;set;}
    public Boolean showMathemathicalBackgroundField {get;set;}
    public Id studentDocumentRecordTypeId; 
    public DEBVerification debVerification {get;set;}
    public string jsonDEBVerification {get;set;}
    public Account objAccountDeb {get;set;}
    public Account objAccountAbcId {get;set;}
    public Account objAccountAcademicTrack {get;set;}
    public Account objAccountReasonForMismatchDeb {get;set;}
    public Boolean isLastForDocumentSubmissionOver {get;set;}
    public Batch__c objBatch {get;set;}
    public Boolean showReRegistrationSection {get;set;}
    public List<SelectOption> getDocumentType {get;set;}
    public string documentSelected {get;set;}
    public Boolean showVideoVerificationSection {get;set;}
    public Boolean isThisLastDoc{get;set;}
    public LoanApplicationHelper.LoanWrapper objLoanWrapper {get;set;}
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    public WarningMessageWrapper warningMessageWrapper {get;set;} 
    public Boolean allowScholarshipToWithdraw {get;set;}
    public String reasonForScholarshipWithdrawal {get;set;}
    public OTPFieldsWrapper objOTP {get;set;}
    public Boolean allowAdditonalFormSection {get;set;}
    public Boolean isAdditionalPaymentPending {get;set;}
    public Boolean isAccountDocumentApproved {get;set;}
    

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    **/
    public EnrollmentsController() {
        objSessionUser = new SessionUser();
        recordId = null;
        // recordId = ApexPages.currentPage().getParameters().get('id');
        redirectURL = null;
        lstWkWrapper = new List<WorkExpWrapper>();
        mapOfPayDetails = new Map<String, PayentWrapper>();
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocumentDetails>();
        mapOfMismatchDebVsDocRelated = new Map<Id, DocumentDetails>();
        mapOfScholrshipNameVsDocRelated = new Map<Id, DocumentDetails>();
        uplodadedDocumentString = '';
        objCandidateApplication = new CandidateApplicationWrapper();
        showPayment = false;
        applicationPayment = new ApplicationPayment();
        isAccountAlreadyConfirmed = false;
        scholarshipTypeSelected = '';
        documentSelected= '';
        showMathemathicalBackgroundField = false;
        studentDocumentRecordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Student_Document' AND sObjectType = 'Document__c'].Id;
        debVerification = new debVerification();
        jsonDEBVerification = '';
        objAccountDeb = new Account();
        objAccountReasonForMismatchDeb = new Account();
        objAccountAbcId = new Account();
        objAccountAcademicTrack = new Account();
        isLastForDocumentSubmissionOver = false;
        showReRegistrationSection = false;
        showVideoVerificationSection = false;
        isThisLastDoc = false;
        objLoanWrapper = new LoanApplicationHelper.LoanWrapper();
        errorMessageWrapper = new ErrorMessageWrapper();
        warningMessageWrapper = new WarningMessageWrapper();
        allowScholarshipToWithdraw = false;
        reasonForScholarshipWithdrawal ='';
        objOTP = new OTPFieldsWrapper();
        allowAdditonalFormSection = false;
        isAdditionalPaymentPending = false;
        isAccountDocumentApproved = false;
        validateSession();
    }
    
    
    public void initializePage(){
        
        System.debug('recordId --> ' + recordId);
        if (String.isNotBlank(recordId) ) {
            getRecordDetails(recordId);
        }
        if (objCandidateApplication.schoolId != null) {
            objSchool = SchoolUtility.getSchoolDetails(objCandidateApplication.schoolId);
            objBatch = getBatchDetails(objCandidateApplication.batchId);
            if (objBatch != null) {
                checkDocumentSubmissionWindow();
                showVideoVerificationSection = objBatch.Video_Call_Verification__c;
                showReRegistrationSection = objCandidateApplication.accountStatus == 'Confirmed' && objBatch.Is_Re_registration_Applicable__c;
                allowAdditonalFormSection = allowAdditonalFormToBeFilled(objBatch);
                isAdditionalPaymentPending = checkAdditionalPaymentPending();
                Set<String> setOfApprovedDocumentStatus = new Set<String>{'Approved', 'Initial Approval Granted'};
                isAccountDocumentApproved = objCandidateApplication.documentStatus != null && setOfApprovedDocumentStatus.contains(objCandidateApplication.documentStatus) ? true : false;
            }
        }
        if (objCandidateApplication.recordId == null && String.isBlank(redirectURL)) {
            redirectURL = '/PageNotFound';
        }
        redirectOnFailed();
        checkPendingMandatoryDocument();
    }

    public Batch__c getBatchDetails(Id batchId) {
        List<Batch__c> lstBatch = [SELECT Id, Allow_Document_Submission__c, Last_Date_For_Document_Submission__c, Video_Call_Verification__c,Document_Disclaimer__c, Is_Re_Registration_Applicable__c, Academic_Track_Disclaimer__c, Admission_Session_Month__c, Admission_Session_Year__c FROM Batch__c WHERE Id = :batchId];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }

    public Boolean allowAdditonalFormToBeFilled(Batch__c objBatch) {
        return objBatch.Admission_Session_Year__c == '2026' && objBatch.Admission_Session_Month__c == 'January';
    }

    public Boolean checkAdditionalPaymentPending() {
        return [SELECT Id, Additional_Payment_Name__c, Additional_Payment_Status__c, Is_Additional_Payment__c, Amount__c, Opportunity__c, Account__c FROM Payment__c 
                WHERE Account__c = :recordId AND Additional_Payment_Status__c = 'Payment Due'].size() > 0;
    }

    public void checkDocumentSubmissionWindow() {
        isLastForDocumentSubmissionOver = objBatch.Last_Date_For_Document_Submission__c != null && Date.today() > objBatch.Last_Date_For_Document_Submission__c;
        List<String> lstAllowedDocumentSubmission = objBatch.Allow_Document_Submission__c != null ? objBatch.Allow_Document_Submission__c.split(';') : new List<String>();
        if (lstAllowedDocumentSubmission.contains(objCandidateApplication.referenceNumber)) {
            isLastForDocumentSubmissionOver = false;
        }
    }
    public PageReference callLoanApplicationRequest() {
        String responseString = LoanApplicationHelper.getLoanApplication(objCandidateApplication, objLoanWrapper);
        if (String.isNotBlank(responseString)) {
            PageReference pg = new PageReference(responseString);
            pg.setRedirect(true);
            return pg;
        }
        return null;
    }
    public List<SelectOption> getDocumentType(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Document__c.Type_of_Document__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','---- None -----'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    public PageReference callLoanCancellationApplicationRequest() {
        if (LoanApplicationHelper.cancelLoanApplication(objLoanWrapper)) {
            errorMessageWrapper.setErrorMessage('success', 'Loan cancelled', 'Loan cancelled.');
        } else {
            errorMessageWrapper.setErrorMessage('error', 'Error', 'Something went wrong kindly try again.');
        }
        return null;
    }

    public PageReference callScholarshipWithdrawnRequest() {
        try {
            List<Scholarship_Application__c> lstScholarshipApp = [SELECT Id FROM Scholarship_Application__c WHERE Account__c=:recordId AND Account__r.Admission_Status__c != 'Confirmed'  AND Scholarship_Status__c IN :ScholarshipApplicationHandler.setOfScholarshipStatusOnWhichItCanWithdraw];
            if (lstScholarshipApp.size() > 0 && String.isNotBlank(reasonForScholarshipWithdrawal)) {
                for (Scholarship_Application__c objSchApp : lstScholarshipApp) {
                    objSchApp.Scholarship_Status__c = 'Withdrawn';
                    objSchApp.Reason_for_Scholarship_Withdrawal__c = reasonForScholarshipWithdrawal;
                }
                update lstScholarshipApp;
                errorMessageWrapper.setErrorMessage('success', 'Scholarship Withdrawn', 'Scholarship Withdrawn.');
            } else {
                errorMessageWrapper.setErrorMessage('error', 'Error', 'Something went wrong kindly try again.');
            }
        } catch (Exception e) {
            errorMessageWrapper.setErrorMessage('error', 'Error', 'Something went wrong kindly try again.');
        }
        return null;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @param recordId 
    **/
    public void getRecordDetails(String recordId) {
        string leadQuery = CandidateApplicationHandler.getLeadQueryForCandidateApplication();
        leadQuery = leadQuery+' WHERE Id = :recordId AND isConverted=FALSE  LIMIT 1';
        system.debug(leadQuery);
        system.debug(JSON.serialize(leadQuery));
        List<Lead> lstLead = Database.query(leadQuery);
        if (lstLead.isEmpty()) {
            String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
            accountQuery = accountQuery+' WHERE Id = :recordId LIMIT 1';
            system.debug(accountQuery);
            system.debug(JSON.serialize(accountQuery));
            List<Account> lstAccount = DataBase.query(accountQuery);
            if (!lstAccount.isEmpty()) {
                objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
                isAccountAlreadyConfirmed = objCandidateApplication.applicationId != 'Application In Progress' ||  objCandidateApplication.accountStatus == 'Confirmed' ? true : false;
                checkPaymentOptionAvailable(objCandidateApplication.recordId);
                objAccountDeb.DEB_Id__c = objCandidateApplication.debId;
                // objAccountDeb.Is_DEB_Verified__c = objCandidateApplication.isDebVerified == 'Yes' ? true : false;
                getDEBIDVerifiedDetails();
                if (String.isNotBlank(applicationPayment.paymentForOpportunity) ) {
                    objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], applicationPayment.paymentForOpportunity);
                }
                objOTP.mobileNo = objCandidateApplication.mobile;
                objOTP.EmailId = objCandidateApplication.email;
                objOTP.recordObject = 'Account';
                objOTP.recordId = recordId;
            }
        } else {
            objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForLead(lstLead[0]);
            objOTP.mobileNo = objCandidateApplication.mobile;
            objOTP.EmailId = objCandidateApplication.email;
            objOTP.recordObject = 'Lead';
            objOTP.recordId = recordId;
        }
        if (String.isNotBlank(objCandidateApplication.objectType)) {
            getWorkExperienceDetails(objCandidateApplication.recordId);
            getPaymentDetails(objCandidateApplication.recordId);
            getDocumentDetails(objCandidateApplication.programId);
            getDocumentList();
            getScholarshipApplication();
            if (String.isNotBlank(objCandidateApplication.programShortName)) {
                Set<String> setOfProgramName = new Set<String>(label.Show_Mathematical_Background_Field.split(';'));
                showMathemathicalBackgroundField = setOfProgramName.contains(objCandidateApplication.programShortName);
            }
        }
    }

    public void checkPaymentOptionAvailable(Id accId) {
        Set<String> setOfOpportunityStatus = new Set<String>{'Closed Lost', 'Closed Won'};
        Set<String> setOfDocumentStatus = new Set<String>{'Approved', 'Initial Approval Granted'};
        // List<Opportunity> lstOpp = [SELECT Id, Product__c, Account.Document_Status__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null AND Account.Admission_Status__c != 'Confirmed' AND
        // Account.Document_Status__c IN :setOfDocumentStatus AND (Account.Scholarship_Approved_Status__c = null OR (Account.Scholarship_Approved_Status__c != null AND Account.Scholarship_Approved_Status__c IN :ProductHelper.getSetOfScholarshipStatusForApprovedStatus() ))];
        List<Opportunity> lstOpp = [SELECT Id, Product__c, Account.Document_Status__c,Account.Scholarship_Approved_Status__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND 
                                    Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) 
                                    FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null 
                                    AND Account.Admission_Status__c != 'Confirmed'];

        applicationPayment.totalAvailablePayment = 0;
        applicationPayment.totalPaymentDone = 0;
        Boolean has10000Payment = false;
        String documentStatus = '';
        String scholarshipStatus = '';
        String warningMessage = '';

        for (Opportunity objOpp : lstOpp) {
            
            applicationPayment.productSelected = objOpp.Product__c;
            applicationPayment.paymentForOpportunity = objOpp.Id;
            documentStatus = objOpp.Account.Document_Status__c;
            scholarshipStatus = objOpp.Account.Scholarship_Approved_Status__c;
            
            


            if (objOpp.OpportunityLineItems != null) {
                for (OpportunityLineItem objOppLineItem : objOpp.OpportunityLineItems) {
                    applicationPayment.totalAvailablePayment += objOppLineItem.UnitPrice;
                }
            }

            if (objOpp.Payments__r != null && !objOpp.Payments__r.isEmpty()) {
                for (Payment__c objPay : objOpp.Payments__r) {
                    applicationPayment.totalPaymentDone += objPay.Amount__c;
                    if(objPay.Amount__c == 10000) {
                        has10000Payment = true;
                    }
                }
            }
        }

        // if(lstOpp!=null && lstOpp.size() > 0 && documentStatus != null && !setOfDocumentStatus.contains(documentStatus)){
        //     applicationPayment.isApplicationPaymentDone = true;
        //     warningMessage = GlobalErrorHandler.handleError('Document_Verification_Pending','Enrollment Page','EnrollmentsController.checkPaymentOptionAvailable',recordId);
        // }
        if(lstOpp!=null && lstOpp.size() > 0 && String.isBlank(warningMessage) &&  scholarshipStatus != null && !ProductHelper.getSetOfScholarshipStatusForApprovedStatus().contains(scholarshipStatus)) {
            warningMessage = GlobalErrorHandler.handleError('Scholarship_Approval_Pending','Enrollment Page','EnrollmentsController.checkPaymentOptionAvailable',recordId);
            applicationPayment.isApplicationPaymentDone = true;    
        }
        if(String.isNotBlank(warningMessage)) {
            warningMessageWrapper.setWarningMessage(warningMessage);
            return;
        }

        applicationPayment.isApplicationPaymentDone = applicationPayment.totalPaymentDone >= applicationPayment.totalAvailablePayment 
                                                    ? true
                                                    : false;
        // applicationPayment.isApplicationPaymentDone = applicationPayment.totalPaymentDone >= applicationPayment.totalAvailablePayment 
        //                                             ? true
        //                                             : (documentStatus == 'Initial Approval Granted' ? has10000Payment : false);

        System.debug('applicationPayment --> ' + JSON.serialize(applicationPayment));
        System.debug('applicationPayment.isApplicationPaymentDone ==>'+applicationPayment.isApplicationPaymentDone);
    }

    public PageReference redirectToPaymentPage() {
        if (applicationPayment.paymentForOpportunity != null) {
            PageReference pgURL = new PageReference('/ApplicationPayment?Id='+recordId+'&oppId='+applicationPayment.paymentForOpportunity);
            pgURL.setRedirect(true);
            return pgURL;
        }
        return null;
    }

    public PageReference redirectToApplicationFormPagePage() {

        String redirectTo = objSchool.Name!=null ? objSchool.Name == 'UMASS' ? 'ApplicationFormUMass' : objSchool.Name == 'UWA' ?'ApplicationFormUWA':'ApplicationForm':'apply';
        PageReference pgURL = new PageReference('/' + redirectTo);
        pgURL.setRedirect(true);
        system.debug(pgURL);
        return pgURL;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @param recordId 
    **/
    public void getWorkExperienceDetails(String recordId) {
        String wkQuery = 'SELECT Id, Currently_Working__c, Job_Function__c, Job_Title__c, Company_Name__c, Salary__c, Work_Experience_In_Month__c FROM Work_Experience__c';
        if (objCandidateApplication.objectType == 'Lead') {
            wkQuery = wkQuery + ' WHERE Lead__c = :recordId';
        } else {
            wkQuery = wkQuery + ' WHERE Account__c = :recordId';
        }
        Integer noOfWk = 0;
        for (Work_Experience__c objWk : Database.query(wkQuery)) {
            String currentlyWorking = objWk.Currently_Working__c ? 'Current' : 'Past';
            if (currentlyWorking == 'Past') {
                noOfWk ++;
                currentlyWorking =currentlyWorking + '-'+ noOfWk;
            }
            lstWkWrapper.add(getWkWrapper('Job Function (' + currentlyWorking+')' ,objWk.Job_Function__c));
            lstWkWrapper.add(getWkWrapper('Job Title (' + currentlyWorking+')' ,objWk.Job_Title__c));
            lstWkWrapper.add(getWkWrapper('Company Name (' + currentlyWorking+')' ,objWk.Company_Name__c));
            lstWkWrapper.add(getWkWrapper('Salary (' + currentlyWorking+')' ,objWk.Salary__c));
            lstWkWrapper.add(getWkWrapper('Work Experience in month (' + currentlyWorking+')' ,String.valueOf(objWk.Work_Experience_In_Month__c)));
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @param recordId 
    **/
    public void getPaymentDetails(String recordId) {
        set<String> lstPayStatus = new Set<String>{'Payment Approved', 'Payment Made'};
        String paymentQuery = 'SELECT Id, Merchant_Track_Id__c, Amount__c, Transaction_Date__c, Product__r.Product_Name__c, Product__r.Semester__c FROM Payment__c';
        if (objCandidateApplication.objectType == 'Lead') {
            paymentQuery = paymentQuery + ' WHERE Lead__c = :recordId AND Payment_Status__c IN :lstPayStatus AND Merchant_Track_Id__c != null';
        } else {
            paymentQuery = paymentQuery + ' WHERE Opportunity__r.AccountId = :recordId AND Payment_Status__c IN :lstPayStatus AND Merchant_Track_Id__c != null';
        }
        for (Payment__c objPay : Database.query(paymentQuery)) {
            PayentWrapper payentWrapper = mapOfPayDetails.containsKey(objPay.Merchant_Track_Id__c) ? mapOfPayDetails.get(objPay.Merchant_Track_Id__c) : new PayentWrapper();
            payentWrapper.totalAmount += objPay.Amount__c;
            String paymentType = '';
            if (String.isNotBlank(objPay.Product__r.Semester__c)) {
                List<String> lstSemester = objPay.Product__r.Semester__c.split(';');
                lstSemester.sort();
                paymentType = 'Semester - ' +String.join(lstSemester, ' & ');
            } else if (objPay.Product__r.Product_Name__c.contains('Application Fee')) {
                paymentType = 'Application Fee';
            }
            payentWrapper.paymentType = String.isNotBlank(payentWrapper.paymentType) ? payentWrapper.paymentType + ' + ' + paymentType : paymentType;
            payentWrapper.merchantId = objPay.Merchant_Track_Id__c;
            payentWrapper.paymentStatus = 'PAID';
            payentWrapper.paymentDateStr = objPay.Transaction_Date__c.format('MMMMM dd, yyyy');
            mapOfPayDetails.put(objPay.Merchant_Track_Id__c, payentWrapper);
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @param title 
    * @param value 
    * @return WorkExpWrapper 
    **/
    public WorkExpWrapper getWkWrapper(String title, String value) {
        WorkExpWrapper workExpWrapper = new WorkExpWrapper();
        workExpWrapper.title = title;
        workExpWrapper.value = value;
        return workExpWrapper;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @param programId 
    **/
    public void getDocumentDetails(Id programId) {
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Max_File_Size__c, Accepted_Format__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Eligible_Documents__r.Document_Description__c, Provisional_Document_Disclaimer__c, Is_Provisional_Option_Available__c, Is_Additional_Document__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId 	]) {
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objDocPro.Id;
            documentDetails.isMandatory = objDocPro.isMandatory__c;
            documentDetails.isIfNeeded = objDocPro.Is_If_Needed__c;
            documentDetails.documentTitle = objDocPro.Eligible_Documents__r.Document_Name__c;
            documentDetails.documentDescription = objDocPro.Eligible_Documents__r.Document_Description__c;
            documentDetails.acceptedFormat = String.isNotBlank(objDocPro.Accepted_Format__c) ? objDocPro.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
            FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(objDocPro.Max_File_Size__c);
            documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
            documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
            documentDetails.isProvisionalApplicable = objDocPro.Is_Provisional_Option_Available__c;
            documentDetails.provisionalDisclaimer = objDocPro.Provisional_Document_Disclaimer__c;
            if (objDocPro.Is_Additional_Document__c && documentDetails.documentTitle.contains(Label.DEB_Additional_Document_Name)) {
                mapOfMismatchDebVsDocRelated.put(objDocPro.Id, documentDetails);
            } else if(!objDocPro.Is_Additional_Document__c) {
                mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, documentDetails);
            }
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    **/
    public void getDocumentList() {
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved', 'Document Initial Approval Granted', 'Document Final Approval Granted','On Hold'};
        String documentQuery = 'SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Status__c, Reason__c, Is_Provisional__c, Provisional_Status__c FROM Document__c';
        if (objCandidateApplication.objectType == 'Lead') {
            documentQuery = documentQuery + ' WHERE Lead__c = :recordId';
        } else {
            documentQuery = documentQuery + ' WHERE Account__c = :recordId';
        }
        for (Document__c objDoc : Database.query(documentQuery)) {
            if (mapOfDocLinkIdVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                DocumentDetails documentDetails = mapOfDocLinkIdVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                documentDetails.docId = objDoc.Id;
                documentDetails.docUrl = objDoc.Document_Url__c;
                documentDetails.reason = objDoc.Reason__c;
                documentDetails.confirmStatus = objDoc.Status__c;
                documentDetails.isProvisionalTaken = objDoc.Provisional_Status__c == 'Provisional Document Uploaded';
                documentDetails.isProvisional = objDoc.Is_Provisional__c;
                documentDetails.status = isAccountAlreadyConfirmed ? 'Document Submitted' : String.isBlank(objDoc.Status__c) ? 'Document Created' :  setOfDocStatusApproved.contains(objDoc.Status__c) ? 'Document Submitted' : objDoc.Status__c;
                mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, documentDetails);
            } else if (mapOfMismatchDebVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
               DocumentDetails documentDetails = mapOfMismatchDebVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                documentDetails.docId = objDoc.Id;
                documentDetails.docUrl = objDoc.Document_Url__c;
                mapOfMismatchDebVsDocRelated.put(objDoc.Program_Eligible_Documents__c, documentDetails);
                
            }
        }
    }

    public void getScholarshipApplication() {
        allowScholarshipToWithdraw = !isAccountAlreadyConfirmed && String.isNotBlank(objCandidateApplication.scholarshipStatus) && objCandidateApplication.objectType == 'Account' && ScholarshipApplicationHandler.setOfScholarshipStatusOnWhichItCanWithdraw.contains(objCandidateApplication.scholarshipStatus);
        String schApplicationQuery = 'SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__r.Accepted_Format__c, Program_Scholarship__r.Document_Required__c ,Program_Scholarship__c, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Program_Scholarship__r.Scholarship_Description__c, Program_Scholarship__r.Scholarship_Disclaimer__c, Program_Scholarship__r.Scholarship_Name__c, Reason__c   FROM Scholarship_Application__c WHERE Scholarship_Status__c != \'Withdrawn\' AND Program_Scholarship__r.Is_University_Rebate__c = false';
        if (objCandidateApplication.objectType == 'Lead') {
            schApplicationQuery = schApplicationQuery + ' AND Lead__c = :recordId';
        } else {
            schApplicationQuery = schApplicationQuery + ' AND Account__c = :recordId';
        }
        for (Scholarship_Application__c objSchApplication : Database.query(schApplicationQuery)) {
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objSchApplication.Program_Scholarship__c;
            documentDetails.documentTitle = objSchApplication.Program_Scholarship__r.Scholarship_Name__c + ' ('+objSchApplication.Program_Scholarship__r.Discount__c+'% scholarship)';
            scholarshipTypeSelected = documentDetails.documentTitle;
            documentDetails.documentDescription = objSchApplication.Program_Scholarship__r.Scholarship_Disclaimer__c;
            documentDetails.docName = objSchApplication.Scholarship_Name__c;
            documentDetails.docId = objSchApplication.Id;
            documentDetails.docUrl = objSchApplication.Document_Url__c;
            documentDetails.isMandatory = true;
            documentDetails.reason = objSchApplication.Reason__c;
            documentDetails.acceptedFormat = String.isNotBlank(objSchApplication.Program_Scholarship__r.Accepted_Format__c) ? objSchApplication.Program_Scholarship__r.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
            FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(null);
            documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
            documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
            documentDetails.status = isAccountAlreadyConfirmed ? 'Applied' : String.isBlank(objSchApplication.Scholarship_Status__c) ? 'Created' : ScholarshipApplicationHandler.setOfSchAppApprovedStatus.contains(objSchApplication.Scholarship_Status__c) ? 'Applied' : objSchApplication.Scholarship_Status__c;
            mapOfScholrshipNameVsDocRelated.put(objSchApplication.Program_Scholarship__c, documentDetails);
        }
    }

    public void getDEBIDVerifiedDetails() {
        //debVerification.nameEnteredByStudent = objCandidateApplication.firstName + ' ' + objCandidateApplication.lastName;
        debVerification.nameEnteredByStudent = objCandidateApplication.studentVerifiedName;
        debVerification.dobEnteredByStudent = objCandidateApplication.dateofBirth;
        debVerification.dobAsPerDEBId = '';
        debVerification.nameAsPerDEBId = '';
        debVerification.isDobMatched = false;
        debVerification.debError ='Please enter values on field Full Name as per UG Certificate and Date of birth to verify DEB Id';
        
        if (String.isNotBlank(objAccountDeb.DEB_Id__c) ) {
            debVerification.debError ='The DEB ID entered is invalid as per details available with UGC. Please enter correct DEB ID.';
            if (debVerification.isVerified && debVerification.debVerifiedByStudent == objAccountDeb.DEB_Id__c) {
                debVerification.debError ='';
                return;
            }
            List<DEB_Detail__c> lstDebDetails = [SELECT Id, ABCID__c, DEB_Unique_ID__c, Date_of_Birth__c, Student_Name__c, Account__r.Reason_For_Mismatch_Name_on_DEB__c FROM DEB_Detail__c WHERE DEB_Unique_ID__c = :objAccountDeb.DEB_Id__c AND Account__c = :recordId LIMIT 1];
            if (lstDebDetails.size() > 0) {
                debVerification.dobAsPerDEBId = lstDebDetails[0].Date_of_Birth__c == null ? '' : InfoGeneratorHandler.convertDateToDateTime(lstDebDetails[0].Date_of_Birth__c).format('MMMMM dd, yyyy');
                debVerification.nameAsPerDEBId = lstDebDetails[0].Student_Name__c;
                debVerification.debVerifiedByStudent = lstDebDetails[0].DEB_Unique_ID__c;
                objAccountDeb.ABC_ID__c = lstDebDetails[0].ABCID__c;
                objAccountDeb.Full_Name_as_per_DEB__c = lstDebDetails[0].Student_Name__c;
                objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c = lstDebDetails[0].Account__r.Reason_For_Mismatch_Name_on_DEB__c;
               
                if (debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent) {
                    debVerification.isDobMatched = true;
                    objAccountDeb.DEB_Status__c = 'Initial Approved';
                }
                
                if (debVerification.dobAsPerDEBId != null && debVerification.nameEnteredByStudent != null && debVerification.nameAsPerDEBId != null && debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent && debVerification.nameEnteredByStudent.containsIgnoreCase(debVerification.nameAsPerDEBId)) {
                    debVerification.isVerified = true;
                    objAccountDeb.Is_DEB_Verified__c = true;
                    objAccountDeb.DEB_Status__c = 'DEB Verified';
                    debVerification.debError ='';
                } else {
                    debVerification.isVerified = false;
                    objAccountDeb.Is_DEB_Verified__c = false;
                    debVerification.debError = 'DEB Details fetched from UGC records are not matching with Details Entered on Form.Mismatch found as below.';
                }
            }
        }
        jsonDEBVerification = JSON.serialize(debVerification);
    }

    public void clearDEBVerification() {
        debVerification.dobAsPerDEBId = '';
        debVerification.nameAsPerDEBId = '';
    }

    public void verifyDEBID() {
        system.debug('objAccountDeb.DEB_Id__c -->' + objAccountDeb.DEB_Id__c);
        if(String.isBlank(objAccountDeb.DEB_Id__c)) {
            return;
        }
        calloutVerifyDEBId(objAccountDeb.DEB_Id__c, objAccountDeb.Date_of_Birth__c, recordId);
    }

    public void saveAbcId() {
        system.debug('objAccountAbcId.ABC_ID__c --> ' + objAccountAbcId.ABC_ID__c);
        if(String.isBlank(objAccountAbcId.ABC_ID__c)) {
            return;
        }
        objAccountAbcId.Id = recordId;
        update objAccountAbcId;
        objAccountAbcId.Id = null;
    }
    
    public void saveAcademicTrack() {
        system.debug('objAccountAcademicTrack.Academic_Track__c --> ' + objAccountAcademicTrack.Academic_Track__c);
        if(String.isBlank(objAccountAcademicTrack.Academic_Track__c) && String.isBlank(objAccountAcademicTrack.Reason_for_Academic_Track_Change_Request__c)) {
            return;
        }
        String academicTrackChangeReason = objAccountAcademicTrack.Academic_Track__c + ' - ' + objAccountAcademicTrack.Reason_for_Academic_Track_Change_Request__c + Datetime.now().format('MMMM dd, yyyy hh:mm a');
        objAccountAcademicTrack.Id = recordId;
        objAccountAcademicTrack.Reason_for_Academic_Track_Change_Request__c = String.isNotBlank(objCandidateApplication.academicTrackChangeReason) 
            ? objCandidateApplication.academicTrackChangeReason + '\r\n' + academicTrackChangeReason : academicTrackChangeReason;
        objAccountAcademicTrack.Academic_Track_Consent_Date_Time__c = Datetime.now();
        update objAccountAcademicTrack;
        objAccountAcademicTrack.Id = null;
    }

    public void saveDEBId() {
        system.debug('objAccountDeb.DEB_Id__c --> ' + objAccountDeb.DEB_Id__c);
        if(String.isBlank(objAccountDeb.DEB_Id__c)) {
            return;
        }
        objAccountDeb.Id = recordId;
        update objAccountDeb;
        objAccountDeb.Id = null;
    }

    public void saveReasonForMismatchDeb() {
        // 1. Get the reason from the component (we will pass this from JS)
        String reasonFromPage = ApexPages.currentPage().getParameters().get('reasonParam');
        
        if(String.isNotBlank(reasonFromPage)) {
            objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c = reasonFromPage;
        }

        System.debug('Reason Received: ' + objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c);

        if(String.isBlank(objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c)) {
            return;
        }
        
        objAccountReasonForMismatchDeb.Id = recordId;
        update objAccountReasonForMismatchDeb;
        objAccountReasonForMismatchDeb.Id = null;
    }

    public void calloutVerifyDEBId(String debId, Date dateOfBirth, String recordId) {
        try {
            List<DEB_Detail__c> lstDebDetails = [SELECT Id FROM DEB_Detail__c WHERE DEB_Unique_ID__c = :debId AND Account__c = :recordId];
            if (lstDebDetails.size() > 0) {
          
                getDEBIDVerifiedDetails();
                updateAccountForDebChange();
                return;
            }
            // to set the request
            DEBVerificationHandler.Request objRequest = new DEBVerificationHandler.Request();
            objRequest.recordId = recordId;
            objRequest.objType = 'Account';
            objRequest.debId = debId;
            objRequest.dob = dateOfBirth;
            objRequest.schoolName = objSchool.Name;

            // After calling the function saving response
            DEBVerificationHandler.Response objResponse = DEBVerificationHandler.verifyDEBID(objRequest);
            System.debug('isSuccess ==>'+objResponse.isSuccess);
            if (objResponse.isSuccess) {
                getDEBIDVerifiedDetails();
                updateAccountForDebChange();
            }
            
        } catch (Exception error) {
            GlobalErrorHandler.handleException(error,'Enrollments Page','EnrollmentsController.calloutVerifyDEBId', recordId);
            System.debug('Error on => verifyDEBID');
            System.debug('Error Messgae =>'+error.getMessage());
            System.debug('Error Line Number =>'+error.getLineNumber());
            return;
        }
    }

    public void updateAccountForDebChange() {
        // if ( objAccountDeb.Is_DEB_Verified__c) {
            system.debug('inside --> ' );
            objCandidateApplication.isDebVerified = objAccountDeb.Is_DEB_Verified__c ? 'Yes' : 'No';
            objAccountDeb.Id = recordId;
            update objAccountDeb;
            objAccountDeb.Id = null;
        // }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 04-18-2025 
    **/
    public void checkPendingMandatoryDocument(){
        List<Document__c> lstobjDoc = new List<Document__c>();
        if (objCandidateApplication.objectType == 'Lead') {
            lstobjDoc = [SELECT Id FROM Document__c WHERE Lead__c=: recordId AND (Status__c ='Document Rejected' OR (Is_Mandatory__c = true AND Document_Url__c = null))];
        } else {
            lstobjDoc = [SELECT Id FROM Document__c WHERE Account__c=: recordId AND (Status__c ='Document Rejected' OR (Is_Mandatory__c = true AND Document_Url__c = null))];
        }
        System.debug('lstobjDoc size'+lstobjDoc.size());
        if(lstobjDoc.size() <= 1){
            isThisLastDoc = true;
        }
    }

    public void saveDocumentDeclaration(){
        if (objCandidateApplication.objectType == 'Lead') {
            Lead objLead = new Lead();
            objLead.Id = recordId;
            objLead.Document_Disclaimer_Accepted__c = true;
            objLead.Document_Disclaimer_Accepted_Date_Time__c = System.now();
            update objLead;

        } else {
            Account objAccount = new Account();
            objAccount.Id = recordId;
            objAccount.Document_Disclaimer_Accepted__c = true;
            objAccount.Document_Disclaimer_Accepted_Date_Time__c = System.now();
            update objAccount;
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-20-2024 
    **/
    public void uploadImageToBackend() {
        system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
        system.debug('objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c --> ' + objAccountReasonForMismatchDeb.Reason_For_Mismatch_Name_on_DEB__c);
        if (!isLastForDocumentSubmissionOver) {
            Map<String, Object> mapOfUploadedDocument = (Map<String, Object>)JSON.deserializeUntyped(uplodadedDocumentString);
            for (String docLinkId : mapOfUploadedDocument.keySet()) {
                if (mapOfDocLinkIdVsDocRelated.containsKey(docLinkId)) {
                    String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                    FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                    DocumentDetails docRelated = mapOfDocLinkIdVsDocRelated.get(docLinkId);
                    String documentId;
                    String documentStatus = 'Document Submitted';
                    Document__c objDoc;
                    if (docRelated.docId == null) {
                        objDoc = new  Document__c(Lead__c = objCandidateApplication.leadId, Account__c = objCandidateApplication.accountId, Program_Eligible_Documents__c= docLinkId, Document_Name__c = docRelated.documentTitle.left(60), RecordTypeId = studentDocumentRecordTypeId);
                        // insert objDoc;
                        // documentId = objDoc.Id;
                        // documentStatus = 'Document Submitted';
                        
                    } else {
                        documentStatus = 'Document Re-Submitted';
                        documentId = docRelated.docId;
                        objDoc = new  Document__c(Id= documentId);
                    }
                    fileUpload.recordId = documentId;
                    fileUpload.folderName = objSchool.Folder_Name__c;
                    fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                    fileUpload.referenceNumber = String.isNotBlank(objCandidateApplication.referenceNumber) ? objCandidateApplication.referenceNumber : objCandidateApplication.applicationId;
                    // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                    // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                    String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                    system.debug(url);
                    if (url != 'NOT OK') {
                        objDoc.Document_Url__c = url;
                        objDoc.Status__c = docRelated.status == 'Document Created' ? 'Document Submitted' :  documentStatus;
                        if(docRelated.documentTitle=='Photo ID Proof'){
                            if(documentSelected!=null || documentSelected!=''){
                                objDoc.Type_of_Document__c=documentSelected;
                            }
                    
                        }
                        if (fileUpload.checkIfDocumentIsMarkedAsProvisional && docRelated.isProvisionalApplicable) {
                            objDoc.Is_Provisional__c = true;
                            objDoc.Provisional_Consent__c = true;
                            objDoc.Provisional_Consent_Date_Time__c	= Datetime.now();
                            objDoc.Provisional_Status__c = 'Provisional Document Uploaded';
                            docRelated.isProvisionalTaken = true;
                        } else if(docRelated.isProvisionalApplicable) {
                            objDoc.Provisional_Status__c = 'Original Document Uploaded';
                            docRelated.isProvisionalTaken = false;
                            if (isAccountAlreadyConfirmed == false) {
                                objDoc.Is_Provisional__c = false;
                            }
                        }
                        objDoc.Is_Photo_Captured__c = false;
                        objDoc.Document_Source__c = null;
                        upsert objDoc;
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        docRelated.status = 'Document Submitted';
                        mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                        checkPendingMandatoryDocument();
                    }else{
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollments Page', 'EnrollmentsController.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                        System.debug('errorMessageWrapper --> ' + JSON.serialize(errorMessageWrapper));
                    }
                } else if(mapOfScholrshipNameVsDocRelated.containsKey(docLinkId)) {
                    String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                    FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                    DocumentDetails docRelated = mapOfScholrshipNameVsDocRelated.get(docLinkId);
                    String documentId;
                    String documentStatus = '';
                    if (docRelated.docId == null) {
                        // Scholarship_Application__c objSchApp = new  Scholarship_Application__c(Lead__c = objCandidateApplication.leadId, Account__c = objCandidateApplication.accountId, Program_Scholarship__c= docLinkId);
                        // insert objSchApp;
                        // documentId = objSchApp.Id;
                    } else {
                        documentId = docRelated.docId;
                    }
                    fileUpload.recordId = documentId;
                    fileUpload.folderName = objSchool.Folder_Name__c;
                    fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                    fileUpload.referenceNumber = String.isNotBlank(objCandidateApplication.referenceNumber) ? objCandidateApplication.referenceNumber : objCandidateApplication.applicationId;
                    // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                    // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                    String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                    upsert new Scholarship_Application__c(Id= documentId, Document_Url__c = url, Scholarship_Status__c = 'Applied');
                    system.debug(url);
                    if (url != 'NOT OK') {
                        docRelated.docId = documentId;
                        docRelated.docUrl = url;
                        docRelated.status = 'Applied';
                        mapOfScholrshipNameVsDocRelated.put(docLinkId, docRelated);
                    }else{
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollments Page', 'EnrollmentsController.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                    }
                } else if (mapOfMismatchDebVsDocRelated.containsKey(docLinkId)) {
                    String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                    FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                    DocumentDetails docRelated = mapOfMismatchDebVsDocRelated.get(docLinkId);
                    String documentId;
                    Document__c objDoc;
                    String documentStatus = 'Document Submitted';
                    if (docRelated.docId == null) {
                        objDoc = new  Document__c(Lead__c = objCandidateApplication.leadId, Account__c = objCandidateApplication.accountId, Program_Eligible_Documents__c= docLinkId, Document_Name__c = docRelated.documentTitle.left(60), RecordTypeId=studentDocumentRecordTypeId);
                        // insert objDoc;
                        // documentId = objDoc.Id;
                    } else {
                        documentId = docRelated.docId;
                        objDoc = new  Document__c(Id=documentId);
                    }
                    fileUpload.recordId = documentId;
                    fileUpload.folderName = objSchool.Folder_Name__c;
                    fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                    fileUpload.referenceNumber = String.isNotBlank(objCandidateApplication.referenceNumber) ? objCandidateApplication.referenceNumber : objCandidateApplication.applicationId;                    // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                    // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                    String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                    
                    if (url != 'NOT OK') {
                        // update new Document__c(Id= fileUpload.recordId, Document_Url__c = url, Status__c = 'Document Submitted');
                        
                        objDoc.Document_Url__c = url;
                        objDoc.Status__c = documentStatus;
                        objDoc.Document_Source__c = null;
                        upsert objDoc;
                        saveReasonForMismatchDeb();
                        documentSelected='';
                        system.debug(url);
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        mapOfMismatchDebVsDocRelated.put(docLinkId, docRelated);
                    } else {
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollments Page', 'EnrollmentsController.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                    }
                }
            }
        }
        uplodadedDocumentString = '';
        
        system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    **/
    public void validateSession() {
        SessionManager obj = new SessionManager();
        objSessionUser = obj.isSessionAvailable();
        system.debug('objSessionUser --> ' + JSON.serialize(objSessionUser));
        if(objSessionUser.isVerified == null || !objSessionUser.isVerified) {
            redirectURL = '/apply';
        } else {
            recordId = objSessionUser.recordId;
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @return PageReference 
    **/
    public PageReference redirectOnFailed() {
        if (String.isNotBlank(redirectURL)) {
            SessionManager obj = new SessionManager();
            obj.clearSession(null, null);
            PageReference pgURL = new PageReference(redirectURL);
            pgURL.setRedirect(true);
            return pgURL;
        }
        return null;
    }

    public FileSizeAllowed getFileSizeAllowed(String fileSizeInKb){
        FileSizeAllowed FileSizeAllowed = new FileSizeAllowed();
        if (String.isNotBlank(fileSizeInKb)) {
            List<String> lsFilSize = fileSizeInKb.split('-');
            if (lsFilSize.size() == 2) {
                FileSizeAllowed.maximumSizeAllowed = lsFilSize[0].trim();
                FileSizeAllowed.minimumSizeAllowed = lsFilSize[1].trim();
            } else {
                FileSizeAllowed.maximumSizeAllowed = lsFilSize[0].trim();
            }
        }

        return FileSizeAllowed;
    }

    // public PageReference signInViaEmail() {
    //     if(!validateSignInRequest()) {
    //         return null;
    //     }
    //     objOTP.OtpMode = 'E';
    //     if(!sendOTP()) {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP couldn\'t be able to send');
    //         return null;
    //     }
    //     return null;
    // }

    // public PageReference signInViaNumber() {
    //     if(!validateSignInRequest()) {
    //         return null;
    //     }
    //     objOTP.OtpMode = 'M';
    //     if(!sendOTP()) {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP couldn\'t be able to send');
    //         return null;
    //     }
    //     return null;
    // }
    // private Boolean validateSignInRequest() {        
    //     if (!checkEmailMobile()) {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', 'Email Id Or Mobile Number is Missing.');
    //         return false;
    //     }
        
    //     if (objOTP.otpStatus == 'OTP Verified') {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP Already Verified');
    //         return false;
    //     }
    //     return true;
    // }

    // public Boolean checkEmailMobile() {
    //     System.debug('OtpMode ==>'+objOTP.OtpMode);
    //     System.debug('mobileNo ==>'+objOTP.mobileNo);
    //     System.debug('emailId ==>'+objOTP.EmailId);
    //     if(String.isBlank(objOTP.EmailId) || String.isBlank(objOTP.mobileNo)|| objOTP.OtpMode == 'N') {
    //         return false;
    //     }
    //     return true;
    // }

      
    // public Boolean sendOTP() {
    //     System.debug('OtpMode --> ' + objOTP.OtpMode);
    //     OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
    //     objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
    //     System.debug('isOTPSent ==>'+objOTP.isOTPSent);
    //     return objOTP.isOTPSent;
    // }

    // public void reSendOTP() {
    //     if(!sendOTP()) {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP couldn\'t be able to send');
    //     }
    // }

    //  public Boolean VerifyOTP() {
    //     OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
    //     objOTP = objVerifyHandler.verifyOTP(objOTP);
    //     System.debug('isSuccess ==>'+objOTP.isSuccess);
    //     if(objOTP.isSuccess) {
    //         return true;
    //     } else {
    //         errorMessageWrapper.setErrorMessage('error', 'Error', objOTP.errorMsg);
    //     }
    //     return false;
    // }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    * @return PageReference 
    **/
    public PageReference logOut() {
        SessionManager obj = new SessionManager();
        obj.clearSession(null, null);
        PageReference pgURL = new PageReference('/apply');
        pgURL.setRedirect(true);
        return pgURL;
    }
    
    public class WorkExpWrapper {
        public String title {get;set;}
        public String value {get;set;}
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

    public class DocumentDetails {
        public Id documentLinkId {get;set;}
        public string documentTitle {get;set;}
        public string documentDescription {get;set;}
        public Boolean isMandatory {get;set;}
        public Boolean isIfNeeded {get;set;}
        public string reason {get;set;}
        public string status {get;set;}
        public string confirmStatus {get;set;}
        public Id docId {get;set;}
        public String docUrl {get;set;}
        public String docName {get;set;}
        public String acceptedFormat {get;set;}
        public string minimumSizeAllowed {get;set;}
        public string maximumSizeAllowed {get;set;}
        public Boolean isProvisionalApplicable {get;set;}
        public string provisionalDisclaimer {get;set;}
        public Boolean isProvisionalTaken {get;set;}
        public Boolean isProvisional {get;set;}
        public DocumentDetails() {
            this.isMandatory = false;
            this.isIfNeeded = false;
            this.status = 'Document Created';
            this.confirmStatus = '';
            this.minimumSizeAllowed = '';
            this.maximumSizeAllowed = '';
            this.isProvisionalApplicable = false;
            this.provisionalDisclaimer = '';
            this.isProvisionalTaken = false;
            this.isProvisional = false;
        }
    }

    public class ApplicationPayment {
        public Boolean isApplicationPaymentDone {get;set;}
        public Decimal totalAvailablePayment {get;set;}
        public Decimal totalPaymentDone {get;set;}
        public String productSelected {get;set;}
        public Id paymentForOpportunity {get;set;}
        public ApplicationPayment() {
            this.isApplicationPaymentDone = false;
            this.totalAvailablePayment = 0;
            this.totalPaymentDone = 0;
        }
    }

    public class DEBVerification {
        public Boolean isVerified {get;set;}
        public String nameEnteredByStudent {get;set;}
        public String nameAsPerDEBId {get;set;}
        public String dobEnteredByStudent {get;set;}
        public String dobAsPerDEBId {get;set;}
        public String debVerifiedByStudent {get;set;}
        public String debError {get;set;}
        public Boolean isDobMatched {get;set;}
        public DEBVerification() {
            this.isVerified = false;
            this.isDobMatched = false;
        }
    }

    public class FileSizeAllowed {
        public string minimumSizeAllowed = '0';
        public string maximumSizeAllowed = String.valueOf(Integer.valueOf(label.Max_File_Size_Limit_In_MB) * 1024) ;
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

}