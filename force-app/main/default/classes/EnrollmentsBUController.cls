/**
 * @description       :
 * @author            : Hrithik Gupta
 * @group             :
 * @last modified on  : 04-13-2026
 * @last modified by  : Hrithik Gupta
 **/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class EnrollmentsBUController {
    
    public SessionUser objSessionUser { get; set; }
    public School__c objSchool {get;set;}
    public String recordId {get;set;}
    public String redirectURL;
    public Boolean isStudentHaveWk {get;set;}
    public List<WorkExpWrapper> lstWkWrapper {get;set;}
    public Map<String, PayentWrapper> mapOfPayDetails {get;set;}
    public Map<Id, DocumentDetails> mapOfDocLinkIdVsDocRelated {get;set;}
    public Map<Id, DocumentDetails> mapOfScholarshipNameVsDocRelated {get;set;}
    public string uplodadedDocumentString {get;set;}
    public CandidateApplicationWrapper objCandidateApplication {get;set;}
    public Boolean showPayment {get;set;}
    public string oppId{get;set;}
    public ApplicationPayment applicationPayment {get;set;}
    public Boolean isAccountAlreadyConfirmed {get;set;}
    public string scholarshipTypeSelected {get;set;}
    public Boolean showMathemathicalBackgroundField {get;set;}
    public Boolean isBachelorProgram {get;set;}
    public Id studentDocumentRecordTypeId;
    public DEBVerification debVerification {get;set;}
    public string jsonDEBVerification {get;set;}
    public Account objAccountDeb {get;set;}
    public Account objAccountAbcId {get;set;}
    public Boolean isLastForDocumentSubmissionOver {get;set;}
    public Batch__c objBatch {get;set;}
    public Boolean showReRegistrationSection {get;set;}
    public List<SelectOption> getDocumentType {get;set;}
    public string documentSelected {get;set;}
    public Boolean showProgramAwarnessVerification {get;set;}
    public Boolean showVideoVerificationSection {get;set;}
    public Boolean isThisLastDoc{get;set;}
    public LoanApplicationHelper.LoanWrapper objLoanWrapper {get;set;}
    public Boolean isWelcomeLetterAvailable {get;set;}
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    public WarningMessageWrapper warningMessageWrapper {get;set;}
    public Boolean allowScholarshipToWithdraw {get;set;}
    public String reasonForScholarshipWithdrawal {get;set;}
    public Boolean isAnyRequiredFieldMissing  {get;set;}
    public Account objAccount {get;set;}
    public List<WorkExperienceField> lstWorkExperienceField {get;set;}
    public Set<Id> removedWorkExperience {get;set;}
    public List<SelectOption> getWorkExperienceSalary{get; set;}
    public List<SelectOption> getWorkExperienceJobFunction {get; set;}
    public string sectionName {get;set;}
    public String errorMessage {get; set;}
    public string scholarshipSelected {get;set;}
    public List<SelectOption> lstSelectOptionForScholarship {get;set;}
    public String documentUploadedOption {get; set;}
    public OTPFieldsWrapper objOTP {get;set;}
    public Boolean showProgramApproved {get;set;}

    // Academic Cycle Variables
    public Boolean showBatchSelection {get;set;}
    public List<SelectOption> lstBatchOptions {get;set;}
    public String selectedBatchId {get;set;}
    public String selectedBatchText {get;set;}
    public String formId {get;set;}
    public Boolean showEntranceExamSection {get;set;}

    
    /**
     * @description
     * @author Suyog Deshmukh | 07-19-2024
     **/
    public EnrollmentsBUController() {
        objSessionUser = new SessionUser();
        recordId = null;
        // recordId = ApexPages.currentPage().getParameters().get('id');
        redirectURL = null;
        isStudentHaveWk = false;
        lstWkWrapper = new List<WorkExpWrapper>();
        mapOfPayDetails = new Map<String, PayentWrapper>();
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocumentDetails>();
        mapOfScholarshipNameVsDocRelated = new Map<Id, DocumentDetails>();
        uplodadedDocumentString = '';
        objCandidateApplication = new CandidateApplicationWrapper();
        showPayment = false;
        applicationPayment = new ApplicationPayment();
        isAccountAlreadyConfirmed = false;
        isAnyRequiredFieldMissing = true;
        scholarshipTypeSelected = '';
        documentSelected= '';
        showMathemathicalBackgroundField = false;
        isBachelorProgram = false;
        studentDocumentRecordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Student_Document' AND sObjectType = 'Document__c'].Id;
        debVerification = new debVerification();
        jsonDEBVerification = '';
        objAccountDeb = new Account();
        objAccountAbcId = new Account();
        isLastForDocumentSubmissionOver = false;
        showReRegistrationSection = false;
        showVideoVerificationSection = false;
        showProgramAwarnessVerification=false;
        isWelcomeLetterAvailable = false;
        isThisLastDoc = false;
        objLoanWrapper = new LoanApplicationHelper.LoanWrapper();
        errorMessageWrapper = new ErrorMessageWrapper();
        errorMessage = '';
        warningMessageWrapper = new WarningMessageWrapper();
        allowScholarshipToWithdraw = false;
        reasonForScholarshipWithdrawal ='';
        sectionName = '';
        scholarshipSelected = '';
        documentUploadedOption = '';
        lstWorkExperienceField = new List<WorkExperienceField>();
        objAccount = new Account();
        lstSelectOptionForScholarship = new List<SelectOption>();
        objOTP = new OTPFieldsWrapper();
        showProgramApproved = false;
        validateSession();
        // if(ApexPages.currentPage() != null) {
        //     recordId = ApexPages.currentPage().getParameters().get('id');
        // }
        // formId = 'a1MC20000025FF1MAM';
        // showEntranceExamSection = true;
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
                //showVideoVerificationSection = objBatch.Student_Confirmation_Requirements__c != null ? objBatch.Student_Confirmation_Requirements__c.split(';').contains('Video Call Verification') : false;
                showProgramAwarnessVerification = objBatch.Student_Confirmation_Requirements__c != null ? objBatch.Student_Confirmation_Requirements__c.split(';').contains('Program Awareness Verification') : false;
                showProgramApproved = objBatch.Student_Confirmation_Requirements__c != null ? objBatch.Student_Confirmation_Requirements__c.split(';').contains('Payment Verification') : false;
                showReRegistrationSection = objCandidateApplication.accountStatus == 'Confirmed' && objBatch.Is_Re_registration_Applicable__c;
                loadBatchOptions();
            }
        }
        if(objSchool!= null && String.isNotBlank(objSchool.Login_Options__c)){
            objOTP.feedId = objSchool.SMS_API_Code_Feed_Id__c;
            objOTP.schoolName = objSchool.Name;
        }
        if (objCandidateApplication.recordId == null && String.isBlank(redirectURL)) {
            redirectURL = '/PageNotFound';
        }
        redirectOnFailed();
        checkPendingMandatoryDocument();
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param batchId
     * @return Batch__c
     **/
    public Batch__c getBatchDetails(Id batchId) {
        List<Batch__c> lstBatch = [SELECT Id, Allow_Document_Submission__c, Last_Date_For_Document_Submission__c, Video_Call_Verification__c,Document_Disclaimer__c,Is_Re_registration_Applicable__c,Student_Confirmation_Requirements__c,Terms_Disclaimer__c,Programme_Awareness_Verification__c, Admission_Session_Month__c, Admission_Session_Year__c, Allow_Multiple_Academic_Cycle__c FROM Batch__c WHERE Id = :batchId];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }

    public void loadBatchOptions() {
        showBatchSelection = false;
        lstBatchOptions = new List<SelectOption>();
        
        if (objBatch != null && objBatch.Allow_Multiple_Academic_Cycle__c == true && !applicationPayment.isApplicationPaymentDone) {
            selectedBatchId = objBatch.Id;
            selectedBatchText = objBatch.Admission_Session_Month__c + ' ' + objBatch.Admission_Session_Year__c + ' Cycle';

            List<Batch__c> availableBatches = [
                SELECT Id, Admission_Session_Month__c, Admission_Session_Year__c 
                FROM Batch__c 
                WHERE Program__c = :objCandidateApplication.programId 
                AND Allow_Multiple_Academic_Cycle__c = true 
                AND Application_Start_Date__c <= TODAY 
                AND (Application_End_Date__c = null OR Application_End_Date__c >= TODAY)
                ORDER BY Start_Date__c ASC
            ];

            showBatchSelection = availableBatches.size() > 1; // Show selection only if more than 1 batch is available

            for (Batch__c b : availableBatches) {
                String cycleName = b.Admission_Session_Month__c + ' ' + b.Admission_Session_Year__c + ' Cycle';
                lstBatchOptions.add(new SelectOption(b.Id, cycleName));
            }
        }
    }

    public PageReference changeAcademicCycle() {
        if (String.isNotBlank(selectedBatchId) && selectedBatchId != objBatch.Id) {
            try {
                Batch__c newBatch = [SELECT Id, Name, Admission_Session_Month__c, Admission_Session_Year__c FROM Batch__c WHERE Id = :selectedBatchId LIMIT 1];
                Account objAccount = [SELECT Id, Batch_Change_History__c FROM Account WHERE Id = :recordId LIMIT 1];
                List<Batch_Option__c> lstbatchOption = [SELECT Id FROM Batch_Option__c WHERE Batch__c = :newBatch.Id LIMIT 1]; 

                // Only Account level logic as requested
                if (objCandidateApplication.objectType == 'Account') {
                    String newBatchName = newBatch.Name + ' - ' + + DateTime.now().format();
                    update new Account(Id = recordId, Batch__c = selectedBatchId, BatchOption__c = lstbatchOption.size() > 0 ? lstbatchOption[0].Id : null,
                        Batch_Change_History__c = objAccount.Batch_Change_History__c != null ? objAccount.Batch_Change_History__c + '\n' + newBatchName : newBatchName);
                    
                    // Update the active Opportunity session details
                    List<Opportunity> oppsToUpdate = [SELECT Id FROM Opportunity WHERE Semester__c = '1' AND AccountId = :recordId AND StageName NOT IN ('Closed Lost', 'Closed Won') LIMIT 1];
                    if (!oppsToUpdate.isEmpty()) {
                        oppsToUpdate[0].Batch__c = selectedBatchId;
                        oppsToUpdate[0].Session_Month__c = newBatch.Admission_Session_Month__c;
                        oppsToUpdate[0].Session_Year__c = newBatch.Admission_Session_Year__c;
                        update oppsToUpdate;
                    }
                }
                
                // PageReference pg = ApexPages.currentPage();
                // pg.setRedirect(true);
                // return pg;
            } catch (Exception e) {
                errorMessageWrapper.setErrorMessage('error', 'Error', 'Failed to update academic cycle: ' + e.getMessage());
            }
        }
        return null;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void checkDocumentSubmissionWindow() {
        isLastForDocumentSubmissionOver = objBatch.Last_Date_For_Document_Submission__c != null && Date.today() > objBatch.Last_Date_For_Document_Submission__c;
        List<String> lstAllowedDocumentSubmission = objBatch.Allow_Document_Submission__c != null ? objBatch.Allow_Document_Submission__c.split(';') : new List<String>();
        if (lstAllowedDocumentSubmission.contains(objCandidateApplication.referenceNumber)) {
            isLastForDocumentSubmissionOver = false;
        }
    }
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @return PageReference
     **/
    public PageReference callLoanApplicationRequest() {
        String responseString = LoanApplicationHelper.getLoanApplication(objCandidateApplication, objLoanWrapper);
        if (String.isNotBlank(responseString)) {
            PageReference pg = new PageReference(responseString);
            pg.setRedirect(true);
            return pg;
        }
        return null;
    }
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @return List<SelectOption>
     **/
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
    
    public List<SelectOption> getWorkExperienceSalary(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Work_Experience__c.Salary__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','---- None -----'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }
    
    
    public List<SelectOption> getWorkExperienceJobFunction(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Work_Experience__c.Job_Function__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','---- None -----'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @return PageReference
     **/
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
     * @author Hrithik Gupta | 09-01-2025
     * @param recordId
     **/
    public void getRecordDetails(String recordId) {
        string leadQuery = CandidateApplicationHandler.getLeadQueryForCandidateApplication();
        leadQuery = leadQuery+' WHERE Id = :recordId AND isConverted=FALSE  LIMIT 1';
        List<Lead> lstLead = Database.query(leadQuery);
        if (lstLead.isEmpty()) {
            String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
            accountQuery = accountQuery+' WHERE Id = :recordId LIMIT 1';
            List<Account> lstAccount = DataBase.query(accountQuery);
            if (!lstAccount.isEmpty()) {
                objAccount = lstAccount.size() > 0 ? lstAccount[0].clone() : null;
                System.debug('getRecordDetails objAccount-->'+ objAccount);
                objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
                isAccountAlreadyConfirmed = objCandidateApplication.applicationId != 'Application In Progress' ||  objCandidateApplication.accountStatus == 'Confirmed' ? true : false;
                isAnyRequiredFieldMissing = objCandidateApplication.isApplicationFormFilled != 'Yes' ? true : false ;
                checkPaymentOptionAvailable(objCandidateApplication.recordId);
                objAccountDeb.DEB_Id__c = objCandidateApplication.debId;
                // objAccountDeb.Is_DEB_Verified__c = objCandidateApplication.isDebVerified == 'Yes' ? true : false;
                getDEBIDVerifiedDetails();
                isWelcomeLetterAvailable = verifyWelcomeLetterAvailable(objCandidateApplication.recordId);
                if (String.isNotBlank(applicationPayment.paymentForOpportunity) ) {
                    objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], applicationPayment.paymentForOpportunity);
                }
                
            }
            String countryCode = objAccount.Country_Dialing_Code__c != null ? objAccount.Country_Dialing_Code__c : '';
            objOTP.mobileNo = countryCode + objAccount.PersonMobilePhone;
            objOTP.EmailId = objAccount.PersonEmail;
            objOTP.PersonContactId = objAccount.PersonContactId;
            objOTP.recordObject = 'Account';
            objOTP.recordId = recordId;
            objOTP.isEmailVerified = objAccount.Is_Email_Verified__c;
            objOTP.isMobileVerified = objAccount.Is_Mobile_Verified__c;
        } else {
            Lead objLead = lstLead[0];
            String countryCode = objLead.Country_Dialing_Code__c != null ? objLead.Country_Dialing_Code__c : '';
            objOTP.mobileNo = countryCode + objLead.MobilePhone;
            objOTP.EmailId = objLead.Email;
            objOTP.recordObject = 'Lead';
            objOTP.recordId = recordId;
            objOTP.isEmailVerified = objLead.Is_Email_Verified__c;
            objOTP.isMobileVerified = objLead.Is_Mobile_Verified__c;
            objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForLead(lstLead[0]);
        }
        if (String.isNotBlank(objCandidateApplication.objectType)) {
            getWorkExperienceDetails(objCandidateApplication.recordId);
            getPaymentDetails(objCandidateApplication.recordId);
            getDocumentDetails(objCandidateApplication.programId);
            getDocumentList();
            if(isAnyRequiredFieldMissing){
                getScholarshipDetails(objCandidateApplication.programId);
            }
            getScholarshipApplication();
            
            if (String.isNotBlank(objCandidateApplication.programShortName)) {
                Set<String> setOfProgramName = new Set<String>(label.Show_Mathematical_Background_Field.split(';'));
                showMathemathicalBackgroundField = setOfProgramName.contains(objCandidateApplication.programShortName);
            }
            if (String.isNotBlank(objCandidateApplication.programShortName)) {
                Set<String> setOfProgramName = new Set<String>(label.Bachelor_Program.split(';'));
                isBachelorProgram = setOfProgramName.contains(objCandidateApplication.programShortName);
            }
        }
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param accId
     **/
    public void checkPaymentOptionAvailable(Id accId) {
        Set<String> setOfOpportunityStatus = new Set<String>{'Closed Lost', 'Closed Won'};
        Set<String> setOfDocumentStatus = new Set<String>{'Approved', 'Initial Approval Granted'};
        // List<Opportunity> lstOpp = [SELECT Id, Product__c, Account.Document_Status__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null AND Account.Admission_Status__c != 'Confirmed' AND
        // Account.Document_Status__c IN :setOfDocumentStatus AND (Account.Scholarship_Approved_Status__c = null OR (Account.Scholarship_Approved_Status__c != null AND Account.Scholarship_Approved_Status__c IN :ProductHelper.getSetOfScholarshipStatusForApprovedStatus() ))];
        List<Opportunity> lstOpp = [SELECT Id, Product__c, Account.Document_Status__c,Account.Scholarship_Approved_Status__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND 
                                    Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) 
                                    FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null 
                                    // AND Account.Document_Status__c = 'Approved'
                                     AND Account.Admission_Status__c != 'Confirmed'];
        
        applicationPayment.totalAvailablePayment = 0;
        applicationPayment.totalPaymentDone = 0;
        // Boolean has10000Payment = false;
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
                }
            }
        }
        
        // if(lstOpp!=null && lstOpp.size() > 0 && documentStatus != null && !setOfDocumentStatus.contains(documentStatus)){
            //     applicationPayment.isApplicationPaymentDone = true;
            //     warningMessage = GlobalErrorHandler.handleError('Document_Verification_Pending','Enrollment Page','EnrollmentsController.checkPaymentOptionAvailable',recordId);
        // }
        // if(lstOpp!=null && lstOpp.size() > 0 && String.isBlank(warningMessage) &&  scholarshipStatus != null && !ProductHelper.getSetOfScholarshipStatusForApprovedStatus().contains(scholarshipStatus)) {
            //     warningMessage = GlobalErrorHandler.handleError('Scholarship_Approval_Pending','Enrollment Page','EnrollmentsController.checkPaymentOptionAvailable',recordId);
            //     applicationPayment.isApplicationPaymentDone = true;
        // }
        if(String.isNotBlank(warningMessage)) {
            warningMessageWrapper.setWarningMessage(warningMessage);
            return;
        }
        
        applicationPayment.isApplicationPaymentDone = applicationPayment.totalPaymentDone >= applicationPayment.totalAvailablePayment
            ? true : false;
        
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
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @return PageReference
     **/
    public PageReference redirectToApplicationFormPage() {
        
        String redirectTo = objSchool.Name!=null ? objSchool.Name == 'UMASS' ? 'ApplicationFormUMass' : objSchool.Name == 'BU' ?'ApplicationFormBU':'ApplicationForm':'apply';
        PageReference pgURL = new PageReference('/' + redirectTo);
        pgURL.setRedirect(true);
        system.debug(pgURL);
        return pgURL;
    }
    
    public PageReference redirectToApplicationFormPagePage(){
    String redirectTo = objSchool.Name!=null ? objSchool.Name == 'UMASS' ? 'ApplicationFormUMass' : objSchool.Name == 'BU' ?'ApplicationFormBU':'ApplicationForm':'apply';
        PageReference pgURL = new PageReference('/' + redirectTo);
        pgURL.setRedirect(true);
        system.debug(pgURL);
        return pgURL;
    }
    

    // public List<SelectOption> getDocumentUploadOption(){
    //     List<SelectOption> options = new List<SelectOption>();
    //     options.add(new SelectOption('','---- None ----'));
    //     options.add(new SelectOption('Gazetted/Notarised','Gazetted/Notarised'));
    //     options.add(new SelectOption('Self-attested','Self-attested'));
    //     return options;
    // }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param recordId
     **/
    public void getWorkExperienceDetails(String recordId) {
        lstWorkExperienceField.clear();
        String wkQuery = 'SELECT Id, Currently_Working__c, Job_Function__c, Job_Title__c, Company_Name__c, Salary__c, Work_Experience_In_Month__c FROM Work_Experience__c';
        if (objCandidateApplication.objectType == 'Lead') {
            wkQuery = wkQuery + ' WHERE Lead__c = :recordId';
        } else {
            wkQuery = wkQuery + ' WHERE Account__c = :recordId';
        }
        Integer noOfWk = 0;
        for (Work_Experience__c objWk : Database.query(wkQuery)) {
            isStudentHaveWk = true;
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
            WorkExperienceField workExperienceField = new WorkExperienceField();
            workExperienceField.workExperienceId = objWk.Id;
            workExperienceField.companyName = objWk.Company_Name__c;
            workExperienceField.jobTitle = objWk.Job_Title__c;
            workExperienceField.jobFunction = objWk.Job_Function__c;
            workExperienceField.salary = objWk.Salary__c;
            workExperienceField.workExperienceMonth = objWk.Work_Experience_In_Month__c;
            lstWorkExperienceField.add(workExperienceField);
        }
        addExperience();
    }
    
    public void addExperience() {
        WorkExperienceField objWE = new WorkExperienceField();
        lstWorkExperienceField.add(objWE);
    }
    
    public void removeExperience() {
        Integer strRowNo = lstWorkExperienceField.size();
        if(strRowNo != null && strRowNo > 1){
            Integer IndexVal = integer.valueOf(strRowNo) - 1;
            Id removeExperienceId = lstWorkExperienceField[IndexVal].workExperienceId;
            if(removeExperienceId != null){
                removedWorkExperience.add(RemoveExperienceId);
            }
            lstWorkExperienceField.remove(IndexVal);
        }
    }
    
    public Boolean updateWorkExperience() {
        if(isStudentHaveWk == false){
            lstWorkExperienceField.clear();
            delete [SELECT id FROM Work_Experience__c WHERE Account__c =:recordId];
        }
        try {
            List<Work_Experience__c> lstWorkExperience = new List<Work_Experience__c>();
            if(lstWorkExperienceField.size() > 0) {
                for(Integer i = 0; i < lstWorkExperienceField.size(); i++) {
                    Work_Experience__c workExperience = new Work_Experience__c();
                    if(i == 0){
                        workExperience.Currently_Working__c = true;
                    }
                    workExperience.Id = lstWorkExperienceField[i].workExperienceId;
                    workExperience.Company_Name__c = lstWorkExperienceField[i].companyName;
                    workExperience.Job_Title__c = lstWorkExperienceField[i].jobTitle;
                    workExperience.Job_Function__c = lstWorkExperienceField[i].jobFunction;
                    workExperience.Salary__c = lstWorkExperienceField[i].salary;
                    workExperience.Work_Experience_In_Month__c = lstWorkExperienceField[i].workExperienceMonth;
                    workExperience.Account__c = recordId;
                    lstWorkExperience.add(workExperience);
                    System.debug('workExperience---> ' + workExperience);
                }
                upsert lstWorkExperience; //NOPMD
            }
            
            if(removedWorkExperience.size() > 0) {
                delete [SELECT id FROM Work_Experience__c WHERE Id IN :removedWorkExperience];
            }
            
        } catch (Exception error) {
            GlobalErrorHandler.handleException(error,'Application Form Page','ApplicationFormController.formSubmit', recordId);
            System.debug('Error on Work Experience function : ' + error.getMessage());
            System.debug('Error on Work Experience function : ' +error.getLineNumber());
            return false;
        }
        return true;
    }
    
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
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
     * @author Hrithik Gupta | 09-01-2025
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
    
    public Boolean verifyWelcomeLetterAvailable(String accId) {
        List<opportunity> lstOpp = [SELECT Id, AccountId FROM Opportunity 
                WHERE Is_Re_Registered__c=false AND School__r.Sync_with_Canvas_LMS__c=true AND 
                Account.Admission_Status__c='Confirmed' AND Account.Application_Confirmation_Number__c!=null AND Student_Synced__c=true AND Account.LMS_Password__c != null AND AccountId =: accId LIMIT 1];
        return lstOpp.size() > 0 ? true : false;
    }
    
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param programId
     **/
    public void getDocumentDetails(Id programId) {
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Max_File_Size__c, Accepted_Format__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Eligible_Documents__r.Document_Description__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId     ]) {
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
            mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, documentDetails);
        }
    }
    
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void getDocumentList() {
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved', 'Document Initial Approval Granted', 'Document Final Approval Granted','On Hold'};
        String documentQuery = 'SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Status__c, Reason__c, Type_of_Document__c, Document_Source__c FROM Document__c';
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
                documentDetails.status = isAccountAlreadyConfirmed ? 'Document Submitted' : String.isBlank(objDoc.Status__c) ? 'Document Created' :  setOfDocStatusApproved.contains(objDoc.Status__c) ? 'Document Submitted' : objDoc.Status__c;
                documentDetails.isSelfDocumentAllowReUpload = objCandidateApplication.areYouACitizenOfIndia != 'No' && String.isNotBlank(objDoc.Document_Source__c) && objDoc.Document_Source__c == 'Self-attested' &&
                                                                String.isNotBlank(objDoc.Status__c) && objDoc.Status__c == 'Document Initial Approval Granted' ? true : false;
                if(documentDetails.isSelfDocumentAllowReUpload) {
                    documentDetails.defaultOptions = 'Gazetted/Notarised';
                }
                
                                                                
                mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, documentDetails);
            }
        }
    }
    
    public void getScholarshipDetails(Id programId) {
        lstSelectOptionForScholarship.add(new SelectOption('', '--None--'));
        //lstSelectOptionForDivyang.add(new SelectOption('', '--None--'));
        for (Program_Scholarship__c objScholarship : [SELECT Id, Discount__c, Scholarship_Description__c, Scholarship_Disclaimer__c, Scholarship_Name__c, Accepted_Format__c FROM Program_Scholarship__c WHERE Program__c = :programId AND Is_Active__c = true ORDER BY Display_Order__c]) {
            lstSelectOptionForScholarship.add(new SelectOption(objScholarship.Id , objScholarship.Scholarship_Name__c));
            //lstSelectOptionForDivyang.add(new SelectOption(objScholarship.Id , objScholarship.Disability_Options__c));
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objScholarship.Id;
            Integer discount = objScholarship.Discount__c != null ? Integer.valueOf(objScholarship.Discount__c) : 0;
            documentDetails.documentTitle = objScholarship.Scholarship_Name__c + ' ('+discount+'% scholarship)';
            documentDetails.documentDescription = objScholarship.Scholarship_Disclaimer__c;
            documentDetails.acceptedFormat = String.isNotBlank(objScholarship.Accepted_Format__c) ? objScholarship.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
            //documentDetails.DivyangSelectedOption=DivyangSelected;
            FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(null);
            documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
            documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
            // DocRelated docRelated = new DocRelated();
            // docRelated.documentDetails = documentDetails;
            documentDetails.docName = objScholarship.Scholarship_Name__c;
            mapOfScholarshipNameVsDocRelated.put(objScholarship.Id, documentDetails);
        }
    }
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void getScholarshipApplication() {
        allowScholarshipToWithdraw = !isAccountAlreadyConfirmed && String.isNotBlank(objCandidateApplication.scholarshipStatus) && objCandidateApplication.objectType == 'Account' && ScholarshipApplicationHandler.setOfScholarshipStatusOnWhichItCanWithdraw.contains(objCandidateApplication.scholarshipStatus);
        String schApplicationQuery = 'SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__r.Accepted_Format__c, Program_Scholarship__r.Document_Required__c ,Program_Scholarship__c, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Program_Scholarship__r.Scholarship_Description__c, Program_Scholarship__r.Scholarship_Disclaimer__c, Program_Scholarship__r.Scholarship_Name__c, Reason__c   FROM Scholarship_Application__c WHERE Scholarship_Status__c != \'Withdrawn\' AND Program_Scholarship__r.Is_University_Rebate__c = false';
        if (objCandidateApplication.objectType == 'Lead') {
            schApplicationQuery = schApplicationQuery + ' AND Lead__c = :recordId';
        } else {
            schApplicationQuery = schApplicationQuery + ' AND Account__c = :recordId';
        }
        for (Scholarship_Application__c objSchApplication : Database.query(schApplicationQuery)) {
            System.debug('schApplicationQuery --> ' + schApplicationQuery   );
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objSchApplication.Program_Scholarship__c;
            Integer discount = objSchApplication.Program_Scholarship__r.Discount__c != null ? Integer.valueOf(objSchApplication.Program_Scholarship__r.Discount__c) : 0;
            documentDetails.documentTitle = objSchApplication.Program_Scholarship__r.Scholarship_Name__c + ' ('+discount+'% scholarship)';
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
            scholarshipSelected = String.isNotBlank(scholarshipSelected) ? scholarshipSelected : objSchApplication.Scholarship_Status__c != null && ScholarshipApplicationHandler.setOfSchAppApprovedStatus.contains(objSchApplication.Scholarship_Status__c) ? objSchApplication.Program_Scholarship__c:   null;
            mapOfScholarshipNameVsDocRelated.put(objSchApplication.Program_Scholarship__c, documentDetails);
        }
    }
    
    public void withdrawOnNoScholarship() {
        // system.debug('withdrawOnNoScholarship called --> ' + scholarshipSelected);
        List<Scholarship_Application__c> lsScholarshipAppToUpdate = new List<Scholarship_Application__c>();
        for (DocumentDetails docDetails: mapOfScholarshipNameVsDocRelated.values()) {
            // system.debug('docDetails.documentLinkId--->'+docDetails.documentLinkId +' -----' + scholarshipSelected );
            // system.debug(String.isNotBlank(docDetails.docId) && docDetails.documentLinkId != scholarshipSelected);
            if (String.isNotBlank(docDetails.docId) && docDetails.documentLinkId != scholarshipSelected) {
                lsScholarshipAppToUpdate.add(new Scholarship_Application__c(Id = docDetails.docId, Scholarship_Status__c = 'Withdrawn'));
                docDetails.status = 'Withdrawn';
                docDetails.docId = null;
                docDetails.docUrl = null;
                mapOfScholarshipNameVsDocRelated.put(docDetails.documentLinkId, docDetails);
            }
        }
        if (lsScholarshipAppToUpdate.size() > 0) {
            update lsScholarshipAppToUpdate;
            updateScholarshipApplication(null, lsScholarshipAppToUpdate[0].Scholarship_Status__c);
            getScholarshipApplication();
            // system.debug(lsScholarshipAppToUpdate);
        }
    }
    
    public void updateScholarshipApplication(Id scholarshipId,String status) {
        objAccount.Scholarship_Approved_Status__c = status;
        update new Account(Id = recordId, Scholarship_Application__c = scholarshipId,Scholarship_Approved_Status__c = status);
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void getDEBIDVerifiedDetails() {
        debVerification.nameEnteredByStudent = objCandidateApplication.firstName + ' ' + objCandidateApplication.lastName;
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
            List<DEB_Detail__c> lstDebDetails = [SELECT Id, ABCID__c, DEB_Unique_ID__c, Date_of_Birth__c, Student_Name__c FROM DEB_Detail__c WHERE DEB_Unique_ID__c = :objAccountDeb.DEB_Id__c AND Account__c = :recordId LIMIT 1];
            if (lstDebDetails.size() > 0) {
                debVerification.dobAsPerDEBId = lstDebDetails[0].Date_of_Birth__c != null ? InfoGeneratorHandler.convertDateToDateTime(lstDebDetails[0].Date_of_Birth__c).format('MMMMM dd, yyyy') : '';
                debVerification.nameAsPerDEBId = lstDebDetails[0].Student_Name__c;
                debVerification.debVerifiedByStudent = lstDebDetails[0].DEB_Unique_ID__c;
                objAccountDeb.ABC_ID__c = lstDebDetails[0].ABCID__c;
                objAccountDeb.Full_Name_as_per_DEB__c = lstDEBDetails[0].Student_Name__c;
                if (debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent) {
                    debVerification.isDobMatched = true;
                    objAccountDeb.DEB_Status__c = 'Initial Approved';
                }
                if (debVerification.dobAsPerDEBId != null && debVerification.nameAsPerDEBId != null && debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent && debVerification.nameEnteredByStudent.containsIgnoreCase(debVerification.nameAsPerDEBId)) {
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
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void verifyDEBID() {
        system.debug('objAccountDeb.DEB_Id__c --> ' + objAccountDeb.DEB_Id__c);
        if(String.isBlank(objAccountDeb.DEB_Id__c)) {
            return;
        }
        calloutVerifyDEBId(objAccountDeb.DEB_Id__c, objAccountDeb.Date_of_Birth__c, recordId);
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void saveAbcId() {
        system.debug('objAccountAbcId.ABC_ID__c --> ' + objAccountAbcId.ABC_ID__c);
        if(String.isBlank(objAccountAbcId.ABC_ID__c)) {
            return;
        }
        objAccountAbcId.Id = recordId;
        update objAccountAbcId;
        objAccountAbcId.Id = null;
    }
    
    public void nextPage(){
        try {
            System.debug('objAccount-->'+objAccount);
            errorMessage = '';
            objAccount.Id = recordId;
            update objAccount; //NOPMD
            objAccount.Id = null;
            system.debug('sectionName --> ' + sectionName);
            if (sectionName == 'Work Experience') {
                updateWorkExperience();
                getWorkExperienceDetails(recordId);
            }
            if (sectionName == 'Document Upload' && String.isNotBlank(uplodadedDocumentString)) {
                getDocumentList();
            }
            
            
            uplodadedDocumentString = '';
            jsonDEBVerification = JSON.serialize(debVerification);
        }catch(Exception e){
            // errorMessage = 'Something went wrong. Please try again.';
            errorMessage = GlobalErrorHandler.handleException(e,'Application Form Page','ApplicationFormController.nextPage', recordId);
            System.debug('Error-->' + String.valueof(e));
        }
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 03-02-2026
     * @return PageReference
     **/
    public PageReference submitMyApplication(){
        try {
            errorMessage = '';
            objAccount.Id = recordId;
            objAccount.Additional_Field_Filled_Date_Time__c = System.now();
            update objAccount; //NOPMD
            objAccount.Id = null;
        }catch(Exception e){
            errorMessage = GlobalErrorHandler.handleException(e,'Application Form Page','ApplicationFormController.nextPage', recordId);
            System.debug('Error-->' + String.valueof(e));
        }
        return null;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void saveDEBId() {
        system.debug('objAccountDeb.DEB_Id__c --> ' + objAccountDeb.DEB_Id__c);
        if(String.isBlank(objAccountDeb.DEB_Id__c)) {
            return;
        }
        objAccountDeb.Id = recordId;
        update objAccountDeb;
        objAccountDeb.Id = null;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param debId
     * @param dateOfBirth
     * @param recordId
     **/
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
            GlobalErrorHandler.handleException(error,'Enrollments Page BU ','EnrollmentsBUController.calloutVerifyDEBId', recordId);
            System.debug('Error on => verifyDEBID');
            System.debug('Error Messgae =>'+error.getMessage());
            System.debug('Error Line Number =>'+error.getLineNumber());
            return;
        }
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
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
     * @author Hrithik Gupta | 09-01-2025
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
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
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
     * @author Hrithik Gupta | 09-01-2025
     **/
    public void uploadImageToBackend() {
        system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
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
                        objDoc.Document_Source__c = null;
                        objDoc.Status__c = docRelated.status == 'Document Created' ? 'Document Submitted' :  documentStatus;
                        if(docRelated.documentTitle=='Photo ID Proof'){
                            if(documentSelected!=null || documentSelected!=''){
                                objDoc.Type_of_Document__c=documentSelected;
                            }
                            
                        }
                        objDoc.Document_Source__c = documentUploadedOption ;
                        objDoc.Is_Photo_Captured__c = false;
                        upsert objDoc;
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        docRelated.status = 'Document Submitted';
                        docRelated.isSelfDocumentAllowReUpload = false;
                        mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                        checkPendingMandatoryDocument();
                    }else{
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollments Page', 'EnrollmentsBUController.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                        System.debug('errorMessageWrapper --> ' + JSON.serialize(errorMessageWrapper));
                    }
                } else if(mapOfScholarshipNameVsDocRelated.containsKey(docLinkId)) {
                    String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                    FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                    DocumentDetails docRelated = mapOfScholarshipNameVsDocRelated.get(docLinkId);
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
                    system.debug(url);
                    if (url != 'NOT OK') {
                        Scholarship_Application__c schApp = new  Scholarship_Application__c(Id= documentId, Document_Url__c = url, Scholarship_Status__c = 'Applied',Document_Source__c = documentUploadedOption,
                        Account__c = recordId, Program_Scholarship__c= docLinkId);
                        upsert schApp;
                        updateScholarshipApplication(schApp.Id, 'Applied');
                        docRelated.docId = schApp.Id;
                        docRelated.docUrl = url;
                        docRelated.status = 'Applied';
                        mapOfScholarshipNameVsDocRelated.put(docLinkId, docRelated);
                        System.debug('mapOfScholarshipNameVsDocRelated --> ' + JSON.serialize(mapOfScholarshipNameVsDocRelated));
                    }else{
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollments Page', 'EnrollmentsBUController.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                    }
                }
            }
        }
        documentUploadedOption = '';
        uplodadedDocumentString = '';
        
        system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     **/
    public PageReference validateSession() {
        SessionManager obj = new SessionManager();
        objSessionUser = obj.isSessionAvailable();
        system.debug('objSessionUser --> ' + JSON.serialize(objSessionUser));
        if(objSessionUser.isVerified == null || !objSessionUser.isVerified) {
            redirectURL = '/apply';
            return redirectOnFailed();
        } else {
            recordId = objSessionUser.recordId;
            return null;
        }
    }
    
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @return PageReference
     **/
    public PageReference redirectOnFailed() {
        System.debug('redirectURL --> ' + redirectURL);
        if (String.isNotBlank(redirectURL)) {
            SessionManager obj = new SessionManager();
            obj.clearSession(null, null);
            PageReference pgURL = new PageReference(redirectURL);
            pgURL.setRedirect(true);
            return pgURL;
        }
        return null;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
     * @param fileSizeInKb
     * @return FileSizeAllowed
     **/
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

    public void sentOTP(){
        errorMessageWrapper.clearErrorMessage();
        if(!sendOTP()) {
            // objRequest.errorMsg = 'OTP couldn\'t be able to send';
            errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP couldn\'t be able to send');
        }else{
            errorMessageWrapper.setErrorMessage('success', 'Success', 'OTP sent successfully');
        }
    }


    public Boolean sendOTP() {
        errorMessageWrapper.clearErrorMessage();
        System.debug('OtpMode --> ' + objOTP.OtpMode);
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
        System.debug('isOTPSent ==>'+objOTP.isOTPSent);
        return objOTP.isOTPSent;
    }
    
    
    public void reSendOTP() {
        errorMessageWrapper.clearErrorMessage();
        if(!sendOTP()) {
            // objRequest.errorMsg = 'OTP couldn\'t be able to send';
            errorMessageWrapper.setErrorMessage('error', 'Error', 'OTP couldn\'t be able to send');
        }else{
            errorMessageWrapper.setErrorMessage('success', 'Success', 'OTP sent successfully');
        }
    }

    public void verifyOTP() {
        errorMessageWrapper.clearErrorMessage();
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.verifyOTP(objOTP);
        System.debug('isSuccess ==>'+objOTP.isSuccess);
        // System.debug('errorMsg ==>'+objOTP.errorMsg);
        if(objOTP.isSuccess) {
            errorMessageWrapper.setErrorMessage('success', 'Success', 'OTP verified successfully');
        } else {
            errorMessageWrapper.setErrorMessage('error', 'Error', objOTP.errorMsg);
        }
    }
    
    
    /**
     * @description
     * @author Hrithik Gupta | 09-01-2025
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
    
    public class WorkExperienceField{
        public Id workExperienceId {get;set;}
        public String companyName {get; set;}
        public String jobTitle {get; set; }
        public String jobFunction {get; set;}
        public String salary {get; set;}
        public Decimal workExperienceMonth {get; set;}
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
        public Boolean isSelfDocumentAllowReUpload {get;set;}
        public String defaultOptions {get;set;}
        public DocumentDetails() {
            this.isMandatory = false;
            this.isIfNeeded = false;
            this.status = 'Document Created';
            this.confirmStatus = '';
            this.minimumSizeAllowed = '';
            this.maximumSizeAllowed = '';
            this.isSelfDocumentAllowReUpload = false;
            this.defaultOptions = 'Gazetted/Notarised|Self-attested';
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