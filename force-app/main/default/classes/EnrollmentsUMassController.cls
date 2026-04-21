/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-18-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class EnrollmentsUMassController {
    public SessionUser objSessionUser { get; set; }
    public School__c objSchool {get;set;}
    public String recordId {get;set;}
    public String redirectURL;
    public List<WorkExpWrapper> lstWkWrapper {get;set;}
    public Map<String, PayentWrapper> mapOfPayDetails {get;set;}
    public Map<Id, DocumentDetails> mapOfDocLinkIdVsDocRelated {get;set;}
    public Map<Id, DocumentDetails> mapOfScholrshipNameVsDocRelated {get;set;}
    public string uplodadedDocumentString {get;set;}
    public CandidateApplicationWrapper objCandidateApplication {get;set;}
    public Boolean showPayment {get;set;}
    public string oppId{get;set;}
    public ApplicationPayment applicationPayment {get;set;}
    public Boolean isAccountAlreadyConfirmed {get;set;}
    public string scholarshipTypeSelected {get;set;}
    public Id studentDocumentRecordTypeId;
    public string documentSelected {get;set;}
    public Boolean isLastForDocumentSubmissionOver {get;set;}
    public Batch__c objBatch {get;set;}
    public LoanApplicationHelper.LoanWrapper objLoanWrapper {get;set;}
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    public Boolean allowDueDatePayment {get;set;}
    public Boolean isAdditionalPaymentPending {get;set;}
    public Decimal additionalAmount {get;set;}
    public String feeTypeSelected {get;set;}
    public String comments {get;set;}
    /**
     * @description
     * @author Suyog Deshmukh | 07-19-2024
     **/
    public EnrollmentsUMassController() {
        objSessionUser = new SessionUser();
        recordId = null;
        // recordId = ApexPages.currentPage().getParameters().get('id');
        redirectURL = null;
        lstWkWrapper = new List<WorkExpWrapper>();
        mapOfPayDetails = new Map<String, PayentWrapper>();
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocumentDetails>();
        mapOfScholrshipNameVsDocRelated = new Map<Id, DocumentDetails>();
        uplodadedDocumentString = '';
        objCandidateApplication = new CandidateApplicationWrapper();
        showPayment = false;
        applicationPayment = new ApplicationPayment();
        isAccountAlreadyConfirmed = false;
        scholarshipTypeSelected = '';
        documentSelected= '';
        studentDocumentRecordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Student_Document' AND sObjectType = 'Document__c'].Id;
        isLastForDocumentSubmissionOver = false;
        objLoanWrapper = new LoanApplicationHelper.LoanWrapper();
        errorMessageWrapper = new ErrorMessageWrapper();
        allowDueDatePayment = false;
        isAdditionalPaymentPending = false;
        validateSession();
        if (String.isNotBlank(recordId) ) {
            
            getRecordDetails(recordId);
        }
        if (objCandidateApplication.schoolId != null) {
            objSchool = SchoolUtility.getSchoolDetails(objCandidateApplication.schoolId);
            objBatch = getBatchDetails(objCandidateApplication.batchId);
            if (objBatch != null) {
                checkDocumentSubmissionWindow();
                isAdditionalPaymentPending = checkAdditionalPaymentPending();
            }
        }
        if (objCandidateApplication.recordId == null && String.isBlank(redirectURL)) {
            redirectURL = '/PageNotFound';
        }
    }
    
    public Batch__c getBatchDetails(Id batchId) {
        List<Batch__c> lstBatch = [SELECT Id, Allow_Document_Submission__c, Last_Date_For_Document_Submission__c FROM Batch__c WHERE Id = :batchId];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }
    
    public Boolean checkAdditionalPaymentPending() {
        return [SELECT Id, Additional_Payment_Name__c, Additional_Payment_Status__c, Is_Additional_Payment__c, Amount__c, Opportunity__c, Account__c FROM Payment__c 
                WHERE Account__c = :recordId AND Additional_Payment_Status__c = 'Payment Due'].size() > 0;
        
    }
    public void UpdateAdditionalPaymentStatus() {
        List<Payment__c> lstPaymentToUpdate = [SELECT Id, Additional_Payment_Status__c,Amount__c FROM Payment__c 
                WHERE Account__c = :recordId AND Additional_Payment_Status__c = 'Payment Due'];
        lstPaymentToUpdate[0].Amount__c = additionalAmount;
        // for(Payment__c objPay : lstPaymentToUpdate) {
            //     objPay.Additional_Payment_Status__c = 'Payment Made';
        // }
        // update lstPaymentToUpdate;
        // isAdditionalPaymentPending = false;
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
    public List<SelectOption> getFeeTypeOption() {
        List<SelectOption> options = new List<SelectOption>();
        
        options.add(new SelectOption('', '---- None -----'));
        options.add(new SelectOption('Tuition Fees', 'Tuition Fees'));
        options.add(new SelectOption('Retake Fees', 'Retake Fees'));
        options.add(new SelectOption('Application Fees', 'Application Fees'));
        
        
        return options;
    }
    public PageReference callLoanCancellationApplicationRequest() {
        errorMessageWrapper.clearErrorMessage();
        if (LoanApplicationHelper.cancelLoanApplication(objLoanWrapper)) {
            errorMessageWrapper.setErrorMessage('success', 'Loan cancelled', 'Loan cancelled.');
        } else {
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
        List<Lead> lstLead = Database.query(leadQuery);
        if (lstLead.isEmpty()) {
            String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
            accountQuery = accountQuery+' WHERE Id = :recordId LIMIT 1';
            List<Account> lstAccount = DataBase.query(accountQuery);
            if (!lstAccount.isEmpty()) {
                objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
                isAccountAlreadyConfirmed = objCandidateApplication.applicationId != 'Application In Progress' ||  objCandidateApplication.accountStatus == 'Confirmed' ? true : false;
                checkPaymentOptionAvailable(objCandidateApplication.recordId);
                checkForInstallmentDue(objCandidateApplication.recordId);
                if (String.isNotBlank(applicationPayment.paymentForOpportunity) ) {
                    objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], applicationPayment.paymentForOpportunity);
                }
            }
        } else {
            objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForLead(lstLead[0]);
        }
        if (String.isNotBlank(objCandidateApplication.objectType)) {
            getWorkExperienceDetails(objCandidateApplication.recordId);
            getPatmentDetails(objCandidateApplication.recordId);
            getDocumentDetails(objCandidateApplication.programId);
            getDocumentList();
        }
    }
    
    public void checkPaymentOptionAvailable(Id accId) {
        Set<String> setOfOpportunityStatus = new Set<String>{'Closed Lost', 'Closed Won'};
        // List<Opportunity> lstOpp = [SELECT Id, Product__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null AND Account.Admission_Status__c != 'Confirmed' AND Account.Document_Status__c = 'Approved'];
        List<Opportunity> lstOpp = [SELECT Id, Product__c, Account.Are_you_a_citizen_of_India__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice, Product2.GST__c, Product2.Is_GST_applicable__c FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) FROM Opportunity WHERE AccountId=:accId AND Semester__c = '1' AND StageName Not IN :setOfOpportunityStatus AND Account.Application_Confirmation_Number__c = null AND Account.Admission_Status__c != 'Confirmed'];
        for (Opportunity objOpp : lstOpp) {
            applicationPayment.productSelected = objOpp.Product__c;
            applicationPayment.paymentForOpportunity = objOpp.Id;
            for (OpportunityLineItem objOppLineItem : objOpp.OpportunityLineItems) {
                Boolean areYouCitizenOfIndia = objOpp.Account.Are_you_a_citizen_of_India__c == 'No' ? false : true;
                Boolean isGSTIncluded = areYouCitizenOfIndia ? objOppLineItem.Product2.Is_GST_applicable__c : false;
                Decimal gstPercentage = isGSTIncluded && areYouCitizenOfIndia ? objOppLineItem.Product2.GST__c : 0;
                Decimal unitPrice = isGSTIncluded  && areYouCitizenOfIndia ? ((objOppLineItem.UnitPrice * gstPercentage)/100 + objOppLineItem.UnitPrice) : objOppLineItem.UnitPrice;
                applicationPayment.totalAvailablePayment += unitPrice;
            }
            
            if (objOpp.Payments__r.size() > 0) {
                for (Payment__c objPay : objOpp.Payments__r) {
                    applicationPayment.totalPaymentDone +=  objPay.Amount__c;
                }
            }
        }
        applicationPayment.isApplicationPaymentDone = applicationPayment.totalPaymentDone >= applicationPayment.totalAvailablePayment;
        system.debug(JSON.serialize('applicationPayment --> ' +applicationPayment));
    }
    
    public void checkForInstallmentDue(Id accId) {
        Decimal totalPaymentNeedToBePaid = 0;
        Decimal totalPaymentPaid = 0;
        List<Opportunity> lstOpp = [SELECT Id, Product__c, Semester__c, Account.Are_you_a_citizen_of_India__c, (SELECT Id, Payment_Status__c, Amount__c FROM Payments__r WHERE Payment_Type__c = 'Tuition Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()), (SELECT Id, UnitPrice, Product2.GST__c, Product2.Is_GST_applicable__c FROM OpportunityLineItems WHERE Product2.Family = 'Tuition Fee'  ) FROM Opportunity WHERE AccountId=:accId AND Account.Application_Confirmation_Number__c != null AND Account.Admission_Status__c = 'Confirmed' AND Account.Admission_Payment_Status__c = 'Installment Due'];
        for (Opportunity objOpp : lstOpp) {
            if (objOpp.Semester__c == '1') {
                for (OpportunityLineItem objOppLineItem : objOpp.OpportunityLineItems) {
                    Boolean areYouCitizenOfIndia = objOpp.Account.Are_you_a_citizen_of_India__c == 'No' ? false : true;
                    Boolean isGSTIncluded = areYouCitizenOfIndia ? objOppLineItem.Product2.Is_GST_applicable__c : false;
                    Decimal gstPercentage = isGSTIncluded && areYouCitizenOfIndia ? objOppLineItem.Product2.GST__c : 0;
                    Decimal unitPrice = isGSTIncluded  && areYouCitizenOfIndia ? ((objOppLineItem.UnitPrice * gstPercentage)/100 + objOppLineItem.UnitPrice) : objOppLineItem.UnitPrice;
                    applicationPayment.productSelected = objOpp.Product__c;
                    applicationPayment.paymentForOpportunity = objOpp.Id;
                    totalPaymentNeedToBePaid += unitPrice;
                }
            }
            
            if (objOpp.Payments__r.size() > 0) {
                for (Payment__c objPay : objOpp.Payments__r) {
                    totalPaymentPaid +=  objPay.Amount__c;
                }
            }
        }
        allowDueDatePayment = applicationPayment.isApplicationPaymentDone && lstOpp.size() > 0 && totalPaymentNeedToBePaid >= totalPaymentPaid;
    }
    
    public PageReference redirectToPaymentPageForInstalmentDue() {
        if (applicationPayment.paymentForOpportunity != null) {
            PageReference pgURL = new PageReference('/ApplicationPayment?Id='+recordId+'&oppId='+applicationPayment.paymentForOpportunity+'&type=InstallmentDue');
            pgURL.setRedirect(true);
            return pgURL;
        }
        return null;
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
        
        String redirectTo = objSchool.Name == 'UMASS' ? 'ApplicationFormUMass' : 'ApplicationForm';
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
    public void getPatmentDetails(String recordId) {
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
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Max_File_Size__c, Accepted_Format__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Eligible_Documents__r.Document_Description__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId 	]) {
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
     * @author Suyog Deshmukh | 07-19-2024
     **/
    public void getDocumentList() {
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved', 'Document Initial Approval Granted', 'Document Final Approval Granted','On Hold'};
        String documentQuery = 'SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Status__c, Reason__c FROM Document__c';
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
                mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, documentDetails);
            }
        }
    }
    
    // public void getScholarshipApplication() {
        //     String schApplicationQuery = 'SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__r.Accepted_Format__c, Program_Scholarship__r.Document_Required__c ,Program_Scholarship__c, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Program_Scholarship__r.Scholarship_Description__c, Program_Scholarship__r.Scholarship_Disclaimer__c, Program_Scholarship__r.Scholarship_Name__c, Reason__c   FROM Scholarship_Application__c WHERE Scholarship_Status__c != \'Withdrawn\'';
        //     if (objCandidateApplication.objectType == 'Lead') {
            //         schApplicationQuery = schApplicationQuery + ' AND Lead__c = :recordId';
        //     } else {
            //         schApplicationQuery = schApplicationQuery + ' AND Account__c = :recordId';
        //     }
        //     for (Scholarship_Application__c objSchApplication : Database.query(schApplicationQuery)) {
            //         DocumentDetails documentDetails = new DocumentDetails();
            //         documentDetails.documentLinkId = objSchApplication.Program_Scholarship__c;
            //         documentDetails.documentTitle = objSchApplication.Program_Scholarship__r.Scholarship_Name__c + ' ('+objSchApplication.Program_Scholarship__r.Discount__c+'% scholarship)';
            //         scholarshipTypeSelected = documentDetails.documentTitle;
            //         documentDetails.documentDescription = objSchApplication.Program_Scholarship__r.Scholarship_Disclaimer__c;
            //         documentDetails.docName = objSchApplication.Scholarship_Name__c;
            //         documentDetails.docId = objSchApplication.Id;
            //         documentDetails.docUrl = objSchApplication.Document_Url__c;
            //         documentDetails.isMandatory = true;
            //         documentDetails.reason = objSchApplication.Reason__c;
            //         documentDetails.acceptedFormat = String.isNotBlank(objSchApplication.Program_Scholarship__r.Accepted_Format__c) ? objSchApplication.Program_Scholarship__r.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
            //         FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(null);
            //         documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
            //         documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
            //         documentDetails.status = isAccountAlreadyConfirmed ? 'Applied' : String.isBlank(objSchApplication.Scholarship_Status__c) ? 'Created' : ScholarshipApplicationHandler.setOfSchAppApprovedStatus.contains(objSchApplication.Scholarship_Status__c) ? 'Applied' : objSchApplication.Scholarship_Status__c;
            //         mapOfScholrshipNameVsDocRelated.put(objSchApplication.Program_Scholarship__c, documentDetails);
        //     }
    // }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-20-2024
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
                        objDoc.Status__c = documentStatus;
                        upsert objDoc;
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        docRelated.status = 'Document Submitted';
                        mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                    }else{
                        System.debug('uploadImageToBackend: Error while uploading image to backend');
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollment Page UMass', 'EnrollmentsControllerUMAss.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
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
                        String errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Enrollment Page UMass', 'EnrollmentsControllerUMass.uploadImageToBackend', recordId);
                        errorMessageWrapper.setErrorMessage('error', 'Error', errorMessage);
                    }
                }
            }
        }
        uplodadedDocumentString = '';
        
        system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
    }
    //pay additional Payment
    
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
        public Id docId {get;set;}
        public String docUrl {get;set;}
        public String docName {get;set;}
        public String acceptedFormat {get;set;}
        public string minimumSizeAllowed {get;set;}
        public string maximumSizeAllowed {get;set;}
        public String confirmStatus {get;set;}
        public DocumentDetails() {
            this.isMandatory = false;
            this.isIfNeeded = false;
            this.status = 'Document Created';
            this.minimumSizeAllowed = '';
            this.maximumSizeAllowed = '';
            this.confirmStatus = '';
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
            setErrorInJSON();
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