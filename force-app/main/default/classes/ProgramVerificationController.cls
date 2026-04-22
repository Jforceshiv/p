/**
     * @description       :
     * @author            : SHIV GUPTA
     * @group             :
     * @last modified on  : 03-11-2026
     * @last modified by  : SHIV GUPTA
     **/
    
    /**
     * @description       :
     * @author            : SHIV GUPTA
     * @group             :
     * @last modified on  : 03-11-2026
     * @last modified by  : SHIV GUPTA
     **/
    public without sharing class ProgramVerificationController {
        
        // Values store from frontend
        public String photoMatchVal { get; set; }
        
        /** DOB **/
        public String dobVal { get; set; }
        public Boolean IsReasonDob {get;set;}
        public String NoReasonDobVal{get; set;}
        
        /*Enrolled */
        public String enrolledVal { get; set; }
        public Boolean IsReasonEnrolled {get;set;}
        public String NoReasonEnrolledVal {get;set;}
        
        /**Duration */
        public String durationVal {get; set;}
        public Boolean IsReasonDuration {get;set;}
        public String NoReasonDurationVal {get;set;}
        
        /** End Date */
        public String endDateVal {get; set;}
        public Boolean IsReasonEndDate {get;set;}
        public String NoReasonEndDateVal {get;set;}
        
        /** Exams */
        public String examsVal {get; set;}
        public Boolean IsReasonExams {get;set;}
        public String NoReasonExamsVal {get;set;}
        
        /** UGC Guideline */
        public String ugcGuidelineVal {get; set;}
        public Boolean IsReasonUgcGuideline {get;set;}
        public String NoReasonUgcGuidelineVal {get;set;}
        
        /** Passing Criteria */
        public String passingCriteriaVal {get; set;}
        public Boolean IsReasonPassingCriteria {get;set;}
        public String NoReasonPassingCriteriaVal {get;set;}
        
        /** Fail Criteria */
        public String failCriteriaVal {get; set;}
        public Boolean IsReasonFailCriteria {get;set;}
        public String NoReasonFailCriteriaVal {get;set;}
        
        /** End Term Examination */
        public String endTermExaminationVal {get; set;}
        public Boolean IsReasonEndTermExamination {get;set;}
        public String NoReasonEndTermExaminationVal {get;set;}
        
        /** Refund Policy */
        public String refundPolicyVal {get; set;}
        public Boolean IsReasonRefundPolicy {get;set;}
        public String NoReasonRefundPolicyVal {get;set;}
        
        /** Placement Promises */
        public String placementPromisesVal {get; set;}
        public Boolean IsReasonPlacementPromises {get;set;}
        public String NoReasonPlacementPromisesVal {get;set;}
        
        /**Loan Info  */
        public String loanInfoVal {get;set;}
        public Boolean IsLoanInfo {get;set;}
        public String NoLoanInfoVal{get;set;}
        
        public Boolean displayQuestionProcess{get;set;}
        public String docId{get;set;}
        public String docImageURL {get;set;}
        public Boolean isPhotoVerified {get;set;}
        public Decimal photoMatchPercentage {get;set;}
        
        //public String loanInfoVal {get; set;}
        
        //it is use for label and query fetch data
        public String objectId;
        public Boolean isDataFetch { get; set; }
        public OTPFieldsWrapper objOTP {get;set;}
        //public Boolean isVerified { get; set; }
        public String callDate {get;set;}
        public String callTime {get;set;}
        public String dobValb {get;set;}
        
        public String programName { get; set; }
        
        public String specialization { get; set; }
        public String duration { get; set; }
        public String batchOfEndDate { get; set; }
        public String validityEndDate {get; set;}
        public String schoolName { get; set; }
        public String BrochureLink { get; set; }
        public String errorMsg {get;set;}
        public String salution {get; set;}
        public String appFeeAmount { get; set; }
        public Boolean isEligibleForPDV {get; set;}
        public String studentVerifiedName { get; set; }
        public String studentImageUrl { get; set; }
        public String schoolColor { get; set; }
        public Boolean isBlankQuestion{get; set;}
        public Boolean isVerified{get; set;}
        public String vvcJunctionId {get;set;}
        public String countryDialingCode {get;set;}
        public String schoolSmsApiCodeFeedId {get;set;}
        public List<Program_Details_Verification__c> lstVVCTranscript {get;set;}
        public String  validationErrorsJson { get; set; }
        //public Boolean isBlankQuestion { get; set; }
        List<PAV_Map_Question__c> programWiseQuestion;
        List<Payment__c> lstPayment;
        public Id studentDocumentRecordTypeId;
        //public Map<Id,List<PAV_Student_Response__c>> mapOfIdAndQuestion {get;set;}
        public Map<Id,List<PAV_Student_Response__c>> mapOfIdAndQuestion {get;set;}
        public List<PAV_Student_Response__c> lstQuestion {get;set;}
        public List<Loan_Details__c> lstLoanDetails {get;set;}
        public Boolean isQuestionProcessCompleted{get;set;}
        public String MobilePhone{get;set;}
        // --- Boolean flags to show questions dynamically ---
        public Boolean question2 { get; set; }
        public Boolean question3 { get; set; }
        public Boolean question4 { get; set; }
        public Boolean question5 { get; set; }
        public Boolean question6 { get; set; }
        public Boolean question7 { get; set; }
        public Boolean question8 { get; set; }
        public Boolean question9 { get; set; }
        public Boolean question10 { get; set; }
        public Boolean question11 { get; set; }
        public Boolean question12 { get; set; }
        
        public ProgramVerificationController(){
            System.debug('Inside Constructor');
            callDate = '';
            callTime = '';
            errorMsg = '';
            dobValb = '';
            photoMatchPercentage=-1;
            isVerified=false;
            this.isDataFetch = false;
            this.isBlankQuestion=false;
            this.isQuestionProcessCompleted=false;
            this.isPhotoVerified=false;
            this.question2 = false;
            this.question3=false;
            this.question4=false;
            this.question5=false;
            this.question6=false;
            this.question7=false;
            this.question8=false;
            this.question9=false;
            this.question10=false;
            this.question11=false;
            vvcJunctionId = '';
            mapOfIdAndQuestion = new Map<Id,List<PAV_Student_Response__c>>();
            objOTP = new OTPFieldsWrapper();
            lstVVCTranscript = new List<Program_Details_Verification__c>();
            lstQuestion = new List<PAV_Student_Response__c>();
            lstLoanDetails = new List<Loan_Details__c>();
            this.validationErrorsJson = '[]';
            
            studentDocumentRecordTypeId = Schema.SObjectType.Document__c.getRecordTypeInfosByName().get('Student Document').getRecordTypeId();
            
            
            
        }
        
        /**
         * @description  Validates all questions and reasons.
         *               Sets isBlankQuestion flag and builds a list of validation messages
         *               so the user knows exactly which question or reason is missing.
         *
         * @author       [Your Name]
         * @date         2026-02-22
         */
        public void checkFieldValue() {
            
            List<String> errors = new List<String>();
            
            // ── Step 1: Check main questions answered ─────────────────────────────────
            if (String.isBlank(dobVal))                { errors.add('Question 1  : Date of Birth answer is required.'); }
            if (String.isBlank(enrolledVal))           { errors.add('Question 2  : Enrolled answer is required.'); }
            if (String.isBlank(durationVal))           { errors.add('Question 3  : Duration answer is required.'); }
            if (String.isBlank(endDateVal))            { errors.add('Question 4  : End Date answer is required.'); }
            if (String.isBlank(examsVal))              { errors.add('Question 5  : Exams answer is required.'); }
            if (String.isBlank(ugcGuidelineVal))       { errors.add('Question 6  : UGC Guideline answer is required.'); }
            if (String.isBlank(passingCriteriaVal))    { errors.add('Question 7  : Passing Criteria answer is required.'); }
            if (String.isBlank(failCriteriaVal))       { errors.add('Question 8  : Fail Criteria answer is required.'); }
            if (String.isBlank(endTermExaminationVal)) { errors.add('Question 9 : End Term Examination answer is required.'); }
            if (String.isBlank(refundPolicyVal))       { errors.add('Question 10 : Refund Policy answer is required.'); }
            if (String.isBlank(placementPromisesVal))  { errors.add('Question 11 : Placement Promises answer is required.'); }
            if (String.isBlank(loanInfoVal) && !lstLoanDetails.isEmpty())  { errors.add('Question 12 : Loan answer is required.'); }
            
            
            // ── Step 2: Check reason filled if answer is "No" ─────────────────────────
            if (dobVal                == 'No, it does not match'                               && String.isBlank(NoReasonDobVal))               { errors.add('Question 1  : Date of Birth reason is required.'); }
            if (enrolledVal           == 'No, incorrect'                                       && String.isBlank(NoReasonEnrolledVal))           { errors.add('Question 2  : Enrolled reason is required.'); }
            if (durationVal           == 'No, I was unaware and do not wish to continue'       && String.isBlank(NoReasonDurationVal))           { errors.add('Question 3  : Duration reason is required.'); }
            if (endDateVal            == 'No, I was unaware and disagree'                      && String.isBlank(NoReasonEndDateVal))            { errors.add('Question 4  : End Date reason is required.'); }
            if (examsVal              == 'No, I was unaware and I disagree'                    && String.isBlank(NoReasonExamsVal))              { errors.add('Question 5  : Exams reason is required.'); }
            if (ugcGuidelineVal       == 'No, I had the wrong information and do not agree'    && String.isBlank(NoReasonUgcGuidelineVal))       { errors.add('Question 6  : UGC Guideline reason is required.'); }
            if (passingCriteriaVal    == 'No, I was unaware and disagree'                      && String.isBlank(NoReasonPassingCriteriaVal))    { errors.add('Question 7  : Passing Criteria reason is required.'); }
            if (failCriteriaVal       == 'No, I was unaware and disagree'                      && String.isBlank(NoReasonFailCriteriaVal))       { errors.add('Question 8  : Fail Criteria reason is required.'); }
            if (endTermExaminationVal == 'No, I do not agree'                                  && String.isBlank(NoReasonEndTermExaminationVal)) { errors.add('Question 9 : End Term Examination reason is required.'); }
            if (refundPolicyVal       == 'No, I was unaware and do not agree'                  && String.isBlank(NoReasonRefundPolicyVal))       { errors.add('Question 10 : Refund Policy reason is required.'); }
            if (placementPromisesVal  == 'No, I had the wrong information and do not wish to continue' && String.isBlank(NoReasonPlacementPromisesVal)) { errors.add('Question 11 : Placement Promises reason is required.'); }
            if (loanInfoVal  == 'No, I do not agree' && String.isBlank(NoLoanInfoVal)) { errors.add('Question 12 : Loan Question reason is required.'); }
            
            // ── Step 3: Set flag and convert List to JSON String ──────────────────────
            if (!errors.isEmpty()) {
                this.isBlankQuestion      = true;
                this.validationErrorsJson = JSON.serialize(errors); // Salesforce built-in JSON class
            } else {
                this.isBlankQuestion      = false;
                this.validationErrorsJson = '[]';
            }
        }
        //get video and question
        public void getPDVQuestion() {
            // System.debug('objAccount.Id-->'+objAccount.Id);
            mapOfIdAndQuestion.clear();
            List<PAV_Student_Response__c>  lstQuestion = [SELECT Id,Answer__c,Question__c,Program_Details_Verification__c,reason_For_Unawareness__c,Display_to_Student__c FROM PAV_Student_Response__c WHERE Program_Details_Verification__r.Account__c=: objectId And Display_to_Student__c=true  order by CreatedDate ASC];
            System.debug('lstQuestion-->'+lstQuestion);
            System.debug('Program_Details_Verification__c-->'+lstQuestion[0].Program_Details_Verification__c);
            System.debug('lstQuestion.size()-->'+lstQuestion.size());
            if (lstQuestion.size() > 0) {
                System.debug('LST Question is stared');
                for (PAV_Student_Response__c obj : lstQuestion) {
                    if (obj.Display_to_Student__c) {
                        List<PAV_Student_Response__c> lst = mapOfIdAndQuestion.containsKey(obj.Program_Details_Verification__c) ? mapOfIdAndQuestion.get(obj.Program_Details_Verification__c) : new List<PAV_Student_Response__c>();
                        lst.add(obj);
                        System.debug('lst-->'+lst);
                        mapOfIdAndQuestion.put(obj.Program_Details_Verification__c,lst);
                    }
                    
                }
            }
        }
        
        public void getDetailsTranscript() {
            System.debug('vvcJunctionId-->' + vvcJunctionId);
            if (String.isNotBlank(vvcJunctionId)) {
                System.debug('LST Question is stared');
                lstQuestion = mapOfIdAndQuestion.containsKey(vvcJunctionId) ? mapOfIdAndQuestion.get(vvcJunctionId) : new List<PAV_Student_Response__c>();
                
                System.debug('lstQuestion-->'+lstQuestion);
            }
            else {
                lstQuestion = null;
            }
        }
        public Account updateAccountRecord(Boolean notNegativeResponse) {
            
            if (!notNegativeResponse || objectId == null) {
                return null;
            }
            
            Account acc = new Account(
                Id = objectId,
            Is_Programme_Awareness_Verified__c = true,
            Programme_Awarness_DateTime__c = System.now()
                );
            
            update acc;
            
            return acc;
        }
        public PageReference saveDetail() {
            try {
                List<QuestionWrapper> questions = buildQuestionAnswerList();
                
                // Check if any answer contains "No"
                Boolean hasNotNegativeResponse = containsNegativeOrBlankResponse(questions);
                
                Program_Details_Verification__c pdvRecord = upsertProgramDetailsVerification();
                
                
                if (pdvRecord == null) {
                    System.debug('Error: Failed to create or update Program Awareness Verification record');
                    return null;
                }
                
                List<PAV_Student_Response__c> lstResponse = buildVVCStoreRecords(questions, pdvRecord.Id);
                
                if (!lstResponse.isEmpty()) {
                    Upsert lstResponse;
                }
                update new Program_Details_Verification__c(
                    Id = pdvRecord.Id,
                Is_Program_Details_Verified__c = hasNotNegativeResponse
                    );
                Account updatedAccount = updateAccountRecord(hasNotNegativeResponse);
                //System.debug('Saved Question Answer Map --> ' + questionAnswerMap);
                System.debug('Has Negative Response --> ' + hasNotNegativeResponse);
                this.isQuestionProcessCompleted = true;
                System.debug('Question process completed. isQuestionProcessCompleted set to true.'+ this.isQuestionProcessCompleted);
                this.isVerified = hasNotNegativeResponse;
                updateDocumentImage(photoMatchPercentage,false);
                getPDVTranscript();
                getPDVQuestion();
                
            } catch (Exception e) {
                System.debug('Error in saveDetail: ' + e.getMessage());
                System.debug('Stack trace: ' + e.getStackTraceString());
            }
            return null; // stays on same page
        }
        
        /**
         * @description Build question-answer map from form values
         */
        private List<QuestionWrapper> buildQuestionAnswerList() {
            List<QuestionWrapper> questions = new List<QuestionWrapper>();
            
            questions.add(new QuestionWrapper(getDobLabel(),                dobVal,                NoReasonDobVal));
            questions.add(new QuestionWrapper(getEnrolledProgramLabel(),    enrolledVal,           NoReasonEnrolledVal));
            questions.add(new QuestionWrapper(getProgrammeDurationLabel(),  durationVal,           NoReasonDurationVal));
            questions.add(new QuestionWrapper(getProgrammeEndDateLabel(),   endDateVal,            NoReasonEndDateVal));
            questions.add(new QuestionWrapper(getProgrammeExamsLabel(),     examsVal,              NoReasonExamsVal));
            questions.add(new QuestionWrapper(getUGCGuideLineLabel(),       ugcGuidelineVal,       NoReasonUgcGuidelineVal));
            questions.add(new QuestionWrapper(getPassingCriteriaLabel(),    passingCriteriaVal,    NoReasonPassingCriteriaVal));
            questions.add(new QuestionWrapper(getFailCriteriaLabel(),       failCriteriaVal,       NoReasonFailCriteriaVal));
            questions.add(new QuestionWrapper(getEndTermExaminationLabel(), endTermExaminationVal, NoReasonEndTermExaminationVal));
            questions.add(new QuestionWrapper(getRefundPolicyLabel(),       refundPolicyVal,       NoReasonRefundPolicyVal));
            questions.add(new QuestionWrapper(getPlacementPromisesLabel(),  placementPromisesVal,  NoReasonPlacementPromisesVal));
            if(lstLoanDetails!=null && !lstLoanDetails.isEmpty()){
                questions.add(new QuestionWrapper(getloanInfoLabel(),  loanInfoVal,  NoLoanInfoVal));
            }
            return questions;
        }
        /**
         * @description Create or update Program Awareness Verification record
         * @param hasNotNegativeResponse - true if any answer contains "No"
         */
        private Program_Details_Verification__c upsertProgramDetailsVerification() {
            List<Program_Details_Verification__c> lstPDV = getProgramDetailVerificationRecord();
            Program_Details_Verification__c pdvRecord;
            System.debug('isVerified ' + isVerified);
            // Determine verification status based on responses
            //Boolean isVerified = hasNotNegativeResponse;
            
            if (!lstPDV.isEmpty() && lstPDV[0].Status__c == 'In Progress') {
                pdvRecord = lstPDV[0];
                pdvRecord.Status__c = 'Completed';
                //pdvRecord.Is_Program_Details_Verified__c = isVerified;
                pdvRecord.Verification_Completed_Date__c = DateTime.now();
                update pdvRecord;
            } else {
                pdvRecord = new Program_Details_Verification__c();
                pdvRecord.Account__c = objectId;
                pdvRecord.Status__c = 'Completed';
                //pdvRecord.Is_Program_Details_Verified__c = isVerified;
                pdvRecord.Verification_Completed_Date__c = DateTime.now();
                insert pdvRecord;
            }
            
            return pdvRecord;
        }
        
        /**
         * @description Build VVC Store records from question-answer map
         */
        private List<PAV_Student_Response__c> buildVVCStoreRecords(List<QuestionWrapper> questions, Id pdvRecordId) {
            
            List<PAV_Student_Response__c> lstResponse = new List<PAV_Student_Response__c>();
            
            
            
            for (QuestionWrapper qw : questions) {
                System.debug('Processing question: ' + qw.questionLabel + ' with answer: ' + qw.answer + ' and reason: ' + qw.reason);
                // Skip hidden questions
                //if (!qw.isVisible) { continue; }
                
                // Skip if answer is blank
                if (String.isBlank(qw.answer)) { continue; }
                
                PAV_Student_Response__c objQuest                        = new PAV_Student_Response__c();
                objQuest.Question__c                         = qw.questionLabel;
                objQuest.Answer__c                           = qw.answer;
                objQuest.reason_For_Unawareness__c           = qw.reason;        // ← add reason
                objQuest.Account__c                          = objectId;
                objQuest.Program_Details_Verification__c     = pdvRecordId;
                objQuest.Display_to_Student__c               = true;
                //objQuest.Program_Details_Verification__r.Is_Program_Details_Verified__c=isVerified;
                
                lstResponse.add(objQuest);
            }
            
            return lstResponse;
        }
        
        
        
        private Boolean containsNegativeOrBlankResponse(List<QuestionWrapper> questions) {
            
            for (QuestionWrapper qw : questions) {
                System.debug('Checking question: ' + qw.questionLabel + ' with answer: ' + qw.answer + ' and reason: ' + qw.reason);
                // Skip questions that are not visible yet
                //if (!qw.isVisible) { continue; }
                
                // ❌ Blank answer found
                if (String.isBlank(qw.answer)) {
                    System.debug('Found blank answer for: ' + qw.questionLabel);
                    return false;
                }
                
                // ❌ Negative answer found but reason is blank
                if (qw.answer.startsWith('No') && String.isBlank(qw.reason)) {
                    System.debug('Found negative answer without reason for: ' + qw.questionLabel);
                    return false;
                }
                // ❌ Negative answer found
                if (qw.answer.startsWith('No') && String.isNotBlank(qw.reason)) {
                    System.debug('Found negative answer with reason for: ' + qw.questionLabel);
                    return false;
                }
            }
            
            return true; // ✅ All answers are valid
        }
        
        
        //Accout ID
        public Id getObjectId() {
            //System.debug('get Id');
            return this.objectId;
        }
        
        public  void createDocumentImage() {
            
            if (objectId == null) return;
            Boolean checkAlreadyDoc= alreadyDocument();
            if(!checkAlreadyDoc){
                Document__c doc = new Document__c();
                doc.Document_Name__c = 'Program Verification Image';
                doc.Status__c = 'Document created';
                doc.Account__c = objectId;
                doc.RecordTypeId=studentDocumentRecordTypeId;
                
                try{
                    insert doc;
                    docId=doc.Id;
                    //checkDocumentImage();
                    //System.debug('Document created: ' + doc.Id);
                } catch (DmlException e) {
                    System.debug('Error inserting document: ' + e.getMessage());
                }
            //}
        }
    }
    public void verifyImage(){
        String photoIdUrl='';
        String ProgramVerificationURL='';
        //String ProgramVerificationID='';
        List<Document__c> lstDocument = [SELECT Id,Document_Url__c,Document_Name__c FROM Document__c WHERE Account__c=:objectId AND 
                                    Document_Name__c IN ('Program Verification Image', 'Colored Passport Size Photo') LIMIT 2];
        for(Document__c objDocument : lstDocument){
            if(objDocument.Document_Name__c == 'Colored Passport Size Photo'){
                photoIdUrl = objDocument.Document_Url__c;
                System.debug('photoURL'+photoIdUrl);
            }else{
                ProgramVerificationURL = objDocument.Document_Url__c;
                System.debug('ProgramVerificationURL'+ProgramVerificationURL);
                //coloredPassportSizePhotoID = objDocument.Id;
            }
        }
        Decimal percentage=CheckPhotoMatchingPercentage.callFaceCompareAPI(photoIdUrl,ProgramVerificationURL,objectId);
        photoMatchPercentage=percentage;
        //photoMatchPercentage=1.0;
        if(photoMatchPercentage > 0){
            
            //updateDocumentImage(photoMatchPercentage,false);
            isPhotoVerified = photoMatchPercentage > 0 ? true : false;
            
        }
        
        //System.debug('percentage--->'+percentage);
    }
    public PageReference autoVerify() {
        
        String recordId = ApexPages.currentPage().getParameters().get('recordId');
        String response = ApexPages.currentPage().getParameters().get('response');
        
        if(recordId != null && response != null){
            
            if(response == 'Yes'){
                verifyImage();
            }
            else if(response == 'No'){
                //updateRecord(recordId);
            }
        }
        
        PageReference pr = new PageReference('/bu/EnrollmentsBU?tab=programVerification');
        pr.setRedirect(true);
        return pr;
    }
    public void setObjectId(Id objectId) {
        this.objectId = objectId;
        System.debug('set Id-->'+this.objectId);
        if (this.objectId != null && isDataFetch==false) {
            queryRecordData();
            
            this.isDataFetch = true;
        }
    }
    
    /**
     * @description Fetch and populate account-related data for program verification
     * Loads account info, program details, questions, and payment data
     */
    public void queryRecordData() {
        try {
            if (String.isBlank(objectId)) {
                System.debug('Warning: objectId is blank');
                return;
            }
            
            Account account = fetchAccountData();
            if (account == null) {
                System.debug('Error: Account not found for Id: ' + objectId);
                return;
            }
            
            // Fetch related data
            studentImageUrl = getStudentImage(objectId);
            programWiseQuestion = fetchProgramQuestions(account.Program__r.Name);
            System.debug('programWiseQuestion:' + programWiseQuestion);
            lstPayment = fetchPaymentData(account.Id);
            lstLoanDetails = fetchLoanDetails(account.Id);
            System.debug('lstLoanDetails--->'+lstLoanDetails);
            
            // Populate controller fields
            populateAccountFields(account);
            populateProgramFields(account);
            populatePaymentFields();
            //checkDocumentImage();
            // Load verification state
            getPDVTranscript();
            getPDVQuestion();
            checkVerificationState();
            
            System.debug('queryRecordData completed successfully');
            
        } catch (Exception e) {
            System.debug('Error in queryRecordData: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    public Void checkDocumentImage(){
        List<Document__c> doc = [
            SELECT Id, Document_Name__c, Status__c, Account__c,Document_Url__c,Photo_Matching_Percentages__c
            FROM Document__c
            WHERE Account__c = :objectId
            AND Document_Name__c = 'Program Verification Image'
            LIMIT 1
        ];
        
        if(doc.size()>0){
            docId=doc[0].id;
            docImageURL = doc[0].Document_Url__c;
            //isPhotoVerified = false;
            System.debug('Document URL: ' + docImageURL);
            isPhotoVerified = false;
            //return true;
        }
        //return false;
    }
    public Boolean alreadyDocument(){
        List<Document__c> doc = [
            SELECT Id, Document_Name__c, Status__c, Account__c,Document_Url__c,Photo_Matching_Percentages__c
            FROM Document__c
            WHERE Account__c = :objectId
            AND Document_Name__c = 'Program Verification Image'
            LIMIT 1
        ];
        if(doc.size()>0){
            docId=doc[0].id;
            return true;
        }
        return false;
    }
    public void updateDocumentImage(Decimal percentage, Boolean isUrlDelete){
        System.debug('updateDocumentImage called with percentage: ' + percentage);
        System.debug('Document Id to update: ' + docId);
        
        if(docId != null && percentage != null){
            System.debug('Preparing to update Document with Id: ' + docId + ' with percentage: ' + percentage);
            try{
                Document__c doc = new Document__c(
                    Id = docId,
                Photo_Matching_Percentages__c = percentage,
                Document_Url__c = isUrlDelete ? null : docImageURL
                    //Status__c = 'Verified'
                );
                update doc;
                System.debug('Document updated successfully: ' + doc.Id);
                System.debug('Updated Photo_Matching_Percentages__c to: ' + percentage);
            } catch (DmlException e) {
                System.debug('Error updating document: ' + e.getMessage());
                System.debug('Error details: ' + e.getStackTraceString());
            } catch (Exception e) {
                System.debug('Unexpected error in updateDocumentImage: ' + e.getMessage());
                System.debug('Error type: ' + e.getTypeName());
            }
        } else {
            System.debug('Cannot update: docId is ' + docId + ', percentage is ' + percentage);
        }
    }
    /**
     * @description Fetch account record with all related fields
     * @return Account record or null if not found
     */
    
    private Account fetchAccountData() {
        List<Account> accounts = [
            SELECT Id, Salutation, Name, Student_Verified_Name__c,
                   Batch__r.Brochure_Link__c, Batch__r.Start_Date__c, 
                   Batch__r.End_Date__c, Program__r.Name, Program__r.Program_Name__c,Programme_Awarness_DateTime__c,
                   Date_of_Birth__c, School__r.Name, School__r.Brand_Color__c,Country_Dialing_Code__c,Document_Status__c,Admission_Payment_Status__c,
                   Specialization__c, Is_Programme_Awareness_Verified__c,PersonMobilePhone,School__r.SMS_API_Code_Feed_Id__c
            FROM Account
            WHERE Id = :objectId
            LIMIT 1
        ];
        
        return accounts.isEmpty() ? null : accounts[0];
    }
    
    /**
     * @description Fetch program-related questions
     * @param programName The name of the program
     * @return List of VVC Map Question records
     */
    private List<PAV_Map_Question__c> fetchProgramQuestions(String programName) {
        return [
            SELECT Id,
                 
                   PAV_Question__r.Question__c,
                   
    Program__c
            FROM PAV_Map_Question__c
            WHERE Program__r.Name = :programName 
            AND Is_Active__c = true
            ORDER BY Name ASC
        ];
    }
    
    /**
     * @description Fetch payment data for the account
     * @param accountId The account Id
     * @return List of Payment records
     */
    private List<Payment__c> fetchPaymentData(Id accountId) {
        return [
            SELECT Payment_Status__c, Product__c, Amount__c
            FROM Payment__c
            WHERE Account_Id__c = :accountId
            AND Payment_Status__c = 'Payment Made'
            AND Product__r.Product_Name__c = 'Application Fee'
        ];
    }
    private List<Loan_Details__c> fetchLoanDetails(Id accountId){
        return [SELECT Id ,Loan_Amount__c ,Down_Payment_Made__c ,Is_Applied_For_Financial_Support__c ,Applied_For_Loan__c ,Loan_Application_Cancelled__c ,Tenure__c ,Loan_Type__c FROM Loan_Details__c WHERE Opportunity__r.AccountId= :accountId And Loan_Order_Status__c='DISBURSED' LIMIT 1];
    }
    /**
     * @description Populate account-related fields
     * @param account The account record
     */
    private void populateAccountFields(Account account) {
        this.isEligibleForPDV = account.Document_Status__c == 'Approved' && account.Admission_Payment_Status__c == 'Payment Made'? true:false;
        this.studentVerifiedName = account.Name;
        this.dobValb = String.valueOf(account.Date_of_Birth__c);
        this.salution = account.Salutation;
        this.schoolColor = account.School__r.Brand_Color__c;
        this.schoolName = account.School__r.Name;
        this.BrochureLink = account.Batch__r.Brochure_Link__c;
        this.countryDialingCode=account.Country_Dialing_Code__c;
        this.MobilePhone=account.PersonMobilePhone;
        this.schoolSmsApiCodeFeedId=account.School__r.SMS_API_Code_Feed_Id__c;
        
    }
    
    /**
     * @description Populate program-related fields and calculate duration
     * @param account The account record
     */
    private void populateProgramFields(Account account) {
        this.programName = account.Program__r.Program_Name__c;
        this.specialization = account.Specialization__c;
        this.batchOfEndDate = String.valueOf(account.Batch__r.End_Date__c);
        //this.batchOfStartDate = String.valueOf(account.Batch__r.Start_Date__c);
        
        // Calculate program duration in months
        Integer durationMonths = calculateProgramDuration(
            account.Batch__r.Start_Date__c,
        account.Batch__r.End_Date__c
            );
        this.duration = String.valueOf(durationMonths);
        this.validityEndDate = this.programName == 'Bachelor of Business Administration(BBA)'? String.valueOf(account.Batch__r.End_Date__c.addYears(3)) : String.valueOf(account.Batch__r.End_Date__c.addYears(2));
        
        System.debug('Program duration calculated: ' + this.duration + ' months');
    }
    
    /**
     * @description Calculate program duration in months
     * @param startDate Program start date
     * @param endDate Program end date
     * @return Duration in months
     */
    private Integer calculateProgramDuration(Date startDate, Date endDate) {
        if (startDate == null || endDate == null) {
            return 0;
        }
        return ((endDate.year() - startDate.year()) * 12) +
            (endDate.month() - startDate.month());
    }
    
    /**
     * @description Populate payment-related fields
     */
    private void populatePaymentFields() {
        if (!lstPayment.isEmpty()) {
            appFeeAmount = String.valueOf(lstPayment[0].Amount__c);
            System.debug('Application fee populated: ' + appFeeAmount);
        } else {
            System.debug('Warning: No payment records found');
            appFeeAmount = '0';
        }
    }
    //get Student Image URL
    public static String getStudentImage(String recordId){
        String imageUrl = '';
        try {
            List<Document__c> lstDocument = [SELECT Document_Url__c FROM Document__c WHERE  Account__r.Id=:recordId And Document_Name__c = 'Colored Passport Size Photo' LIMIT 1];
            if (lstDocument.size() > 0) {
                imageUrl = lstDocument[0].Document_Url__c;
                //    System.debug('document image'+lstDocument[0].Document_Url__c);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return imageUrl;
    }
    // All Options
    public List<SelectOption> getPhotoMatchOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, the photo matches','Yes, the photo matches'),
            new SelectOption('No, the photo does not match','No, the photo does not match')
        };
    }
    public List<SelectOption> getDobOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, it is correct','Yes, it is correct'),
            new SelectOption('No, it does not match','No, it does not match')
        };
    }
    public List<SelectOption> getEnrolledProgramOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, correct','Yes, correct'),
            new SelectOption('No, incorrect','No, incorrect')
        };
    }
    public List<SelectOption> getProgrammeDurationOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I am aware and would like to continue','Yes, I am aware and would like to continue'),
            new SelectOption('No, I was unaware and do not wish to continue','No, I was unaware and do not wish to continue'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    
    public List<SelectOption> getProgrammeEndDateOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I am aware','Yes, I am aware'),
            new SelectOption('No, I was unaware and disagree','No, I was unaware and disagree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    
    public List<SelectOption> getProgrammeExamsOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I am aware','Yes, I am aware'),
            new SelectOption('No, I was unaware and I disagree','No, I was unaware and I disagree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    public List<SelectOption> getUGCGuideLineOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I understand','Yes, I understand'),
            new SelectOption('No, I had the wrong information and do not agree','No, I had the wrong information and do not agree'),
            new SelectOption('I was unaware earlier, but I understand this and would like to continue.','I was unaware earlier, but I understand this and would like to continue.')
        };
    }
    
    public List<SelectOption> getPassingCriteriaOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I am aware','Yes, I am aware'),
            new SelectOption('No, I was unaware and disagree','No, I was unaware and disagree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    public List<SelectOption> getFailCriteriaOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I am aware','Yes, I am aware'),
            new SelectOption('No, I was unaware and disagree','No, I was unaware and disagree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    public List<SelectOption> getEndTermExaminationOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I agree','Yes, I agree'),
            new SelectOption('No, I do not agree','No, I do not agree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    public List<SelectOption> getRefundPolicyOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I understand','Yes, I understand'),
            new SelectOption('No, I was unaware and do not agree','No, I was unaware and do not agree'),
            new SelectOption('I was unaware earlier, but I\'m fine with it and would like to continue.','I was unaware earlier, but I\'m fine with it and would like to continue.')
        };
    }
    public List<SelectOption> getPlacementPromisesOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I understand','Yes, I understand'),
            new SelectOption('No, I had the wrong information and do not wish to continue','No, I had the wrong information and do not wish to continue'),
            new SelectOption('I was unaware earlier, but I understand this and would like to continue','I was unaware earlier, but I understand this and would like to continue.')
        };
    }
    public List<SelectOption> getLoanInfoOption() {
        return new List<SelectOption>{
            new SelectOption('','--None--'),
            new SelectOption('Yes, I understand','Yes, I understand'),
            new SelectOption('No, I do not agree','No, I do not agree')
                
        };
    }
    
    
    //All  Labels
    public String getPhotoMatchLabel(){
        return 'Please confirm whether the photograph shown below is yours.';
    }
    public String getDobLabel() {
        return 'Please could you confirm your Date of Birth? [' + dobValb + ']';
    }
    public String getEnrolledProgramLabel() {
        return 'You have enrolled in the program ' + programName + ' and specialization ' + (specialization != null ? specialization : 'Not Specified') + '. Can you confirm this?';
    }
    public String getProgrammeDurationLabel(){
        return 'Are you aware that the program duration is ' + this.duration  + ' months and mode of delivery is online? Do you wish to continue?';
    }
    public String getProgrammeEndDateLabel(){
        return 'You will need to complete your program by ' + this.validityEndDate + '. Are you aware of this Program validity end date?';
    }
    public  String  getProgrammeExamsLabel(){
        return this.programWiseQuestion[4].PAV_Question__r.Question__c;
        
    }
    public  String  getUGCGuideLineLabel(){
        return this.programWiseQuestion[5].PAV_Question__r.Question__c;
        
    }
    public  String  getPassingCriteriaLabel(){
        return this.programWiseQuestion[6].PAV_Question__r.Question__c;
        
    }
    public  String  getFailCriteriaLabel(){
        return this.programWiseQuestion[7].PAV_Question__r.Question__c;
        
    }
    public  String  getEndTermExaminationLabel(){
        return this.programWiseQuestion[8].PAV_Question__r.Question__c;
        
    }
    public  String  getRefundPolicyLabel(){
        return 'Please note that the last date of application is ' + this.batchOfEndDate + ' As per the '+ this.schoolName +'-CDOE refund policy, if a cancellation is applied. <br> i. ≥15 days before the last date - 100% tuition fee is eligible for refund  <br> ii. <15 days till the last date - 90% tuition fee is eligible for refund <br> iii. ≤15 days after the last date - 80% tuition fee is eligible for refund <br> iv. 16 to 30 days after the last date - 50% tuition fee is eligible for refund <br> v. >30 days after the last date - No refund is allowed after that.<br> Application fees rs ' + this.appFeeAmount + ' is non-refundable. Are you aware of this policy?';
    }
    public String getPlacementPromisesLabel(){
        return 'Please note that '+ this.schoolName +'-CDOE does NOT promise or guarantee a job or progression in your current job.We do not promise placement as a service. Do you wish to continue?';
    }
    
    public String getloanInfoLabel(){
        if(!lstLoanDetails.isEmpty()){
            return 'We understand that you have opted for a loan from ' + this.lstLoanDetails[0].Loan_Type__c  + ' for ' + this.lstLoanDetails[0].Loan_Amount__c + ' for a period of ' + this.lstLoanDetails[0].Tenure__c + ' months. Please note that the University only facilitates this loan; the agreement is directly between you and ' + this.lstLoanDetails[0].Loan_Type__c + '. You have to abide by the terms of the loan agreement and any issues due to this agreement is not University’s responsibility and you will have to directly deal with the loan provider. Do you agree?';
        }
        return '';
    }
    /**q uestion preview */
    
    public void handleChange() {
        
        String dataValue = ApexPages.currentPage().getParameters().get('dataValue');
        
        if (String.isBlank(dataValue)) {
            return;
        }
        
        // ── Question 2 : Date of Birth ────────────────────────────────────────────
        if (dataValue == 'Question2') {
            if (dobVal == 'No, it does not match') {
                IsReasonDob = true;                     // Show reason box
            } else {
                IsReasonDob = false;                    // Hide reason box
                question2   = true;                     // Unlock next question
            }
        }
        else if (dataValue == 'ExtraTextDob') {
            if (dobVal == 'No, it does not match' && String.isNotBlank(NoReasonDobVal)) {
                question2 = true;                       // Reason filled → unlock next
            }
        }
        
        // ── Question 3 : Enrolled ─────────────────────────────────────────────────
        else if (dataValue == 'Question3') {
            if (enrolledVal == 'No, incorrect') {
                IsReasonEnrolled = true;
            } else {
                IsReasonEnrolled = false;
                question3        = true;
            }
        }
        else if (dataValue == 'ExtraTextEnrolled') {
            if (enrolledVal == 'No, incorrect' && String.isNotBlank(NoReasonEnrolledVal)) {
                question3 = true;
            }
        }
        
        // ── Question 4 : Duration ─────────────────────────────────────────────────
        else if (dataValue == 'Question4') {
            if (durationVal == 'No, I was unaware and do not wish to continue') {
                IsReasonDuration = true;
            } else {
                IsReasonDuration = false;
                question4        = true;
            }
        }
        else if (dataValue == 'ExtraTextDuration') {
            if (durationVal == 'No, I was unaware and do not wish to continue' && String.isNotBlank(NoReasonDurationVal)) {
                question4 = true;
            }
        }
        
        // ── Question 5 : End Date ─────────────────────────────────────────────────
        else if (dataValue == 'Question5') {
            if (endDateVal == 'No, I was unaware and disagree') {
                IsReasonEndDate = true;
            } else {
                IsReasonEndDate = false;
                question5       = true;
            }
        }
        else if (dataValue == 'ExtraTextEndDate') {
            if (endDateVal == 'No, I was unaware and disagree' && String.isNotBlank(NoReasonEndDateVal)) {
                question5 = true;
            }
        }
        
        // ── Question 6 : Exams ────────────────────────────────────────────────────
        else if (dataValue == 'Question6') {
            if (examsVal == 'No, I was unaware and I disagree') {
                IsReasonExams = true;
            } else {
                IsReasonExams = false;
                question6     = true;
            }
        }
        else if (dataValue == 'ExtraTextExams') {
            if (examsVal == 'No, I was unaware and I disagree' && String.isNotBlank(NoReasonExamsVal)) {
                question6 = true;
            }
        }
        
        // ── Question 7 : UGC Guideline ────────────────────────────────────────────
        else if (dataValue == 'Question7') {
            if (ugcGuidelineVal == 'No, I had the wrong information and do not agree') {
                IsReasonUgcGuideline = true;
            } else {
                IsReasonUgcGuideline = false;
                question7            = true;
            }
        }
        else if (dataValue == 'ExtraTextUgcGuideline') {
            if (ugcGuidelineVal == 'No, I had the wrong information and do not agree' && String.isNotBlank(NoReasonUgcGuidelineVal)) {
                question7 = true;
            }
        }
        
        // ── Question 8 : Passing Criteria ─────────────────────────────────────────
        else if (dataValue == 'Question8') {
            if (passingCriteriaVal == 'No, I was unaware and disagree') {
                IsReasonPassingCriteria = true;
            } else {
                IsReasonPassingCriteria = false;
                question8               = true;
            }
        }
        else if (dataValue == 'ExtraTextPassingCriteria') {
            if (passingCriteriaVal == 'No, I was unaware and disagree' && String.isNotBlank(NoReasonPassingCriteriaVal)) {
                question8 = true;
            }
        }
        
        // ── Question 9 : Fail Criteria ────────────────────────────────────────────
        else if (dataValue == 'Question9') {
            if (failCriteriaVal == 'No, I was unaware and disagree') {
                IsReasonFailCriteria = true;
            } else {
                IsReasonFailCriteria = false;
                question9            = true;
            }
        }
        else if (dataValue == 'ExtraTextFailCriteria') {
            if (failCriteriaVal == 'No, I was unaware and disagree' && String.isNotBlank(NoReasonFailCriteriaVal)) {
                question9 = true;
            }
        }
        
        // ── Question 10 : End Term Examination ───────────────────────────────────
        else if (dataValue == 'Question10') {
            if (endTermExaminationVal == 'No, I do not agree') {
                IsReasonEndTermExamination = true;
            } else {
                IsReasonEndTermExamination = false;
                question10                 = true;
            }
        }
        else if (dataValue == 'ExtraTextEndTermExamination') {
            if (endTermExaminationVal == 'No, I do not agree' && String.isNotBlank(NoReasonEndTermExaminationVal)) {
                question10 = true;
            }
        }
        
        // ── Question 11 : Refund Policy ───────────────────────────────────────────
        else if (dataValue == 'Question11') {
            if (refundPolicyVal == 'No, I was unaware and do not agree') {
                IsReasonRefundPolicy = true;
            } else {
                IsReasonRefundPolicy = false;
                question11           = true;
            }
        }
        else if (dataValue == 'ExtraTextRefundPolicy') {
            if (refundPolicyVal == 'No, I was unaware and do not agree' && String.isNotBlank(NoReasonRefundPolicyVal)) {
                question11 = true;
            }
        }
        
        // ── Question 12 : Placement Promises ──────────────────────────────────────
        else if(dataValue == 'ExtraPlacementPromises'){
            if (placementPromisesVal == 'No, I had the wrong information and do not wish to continue' && String.isNotBlank(NoReasonPlacementPromisesVal)){
                question12 = true;
            }
            
        }
        else if (dataValue == 'Question12') {
            if (placementPromisesVal == 'No, I had the wrong information and do not wish to continue') {
                IsReasonPlacementPromises = true;
            } else {
                IsReasonPlacementPromises = false;
                question12                = true;
            }
        }
        // ── Question 13 : loan info  ──────────────────────────────────────
        else if(dataValue == 'Question13'){
            if(loanInfoVal == 'No, I do not agree' ){
                IsLoanInfo = true;
            }
            else{
                IsLoanInfo =false;
            }
        }
    }
    //get Program Awareness Verification Record
    /**
     * @description Fetch Program Awareness Verification records for the current account
     * @return List of Program Awareness Verification records ordered by most recent first, or empty list if none found
     */
    public List<Program_Details_Verification__c> getProgramDetailVerificationRecord() {
        try {
            if (String.isBlank(objectId)) {
                System.debug('Warning: objectId is blank, cannot fetch records');
                return new List<Program_Details_Verification__c>();
            }
            
            List<Program_Details_Verification__c> records = [
                SELECT Id, Account__c, program_Verification_Time__c, 
                       Program_Verification_Date_Only__c, Is_Program_Details_Verified__c, 
                       Status__c, Verification_Completed_Date__c 
                FROM Program_Details_Verification__c 
                WHERE Account__c = :objectId 
                ORDER BY CreatedDate DESC
            ];
            
            //System.debug('Program Awareness Verification records fetched: ' + records.size());
            return records;
            
        } catch (Exception e) {
            System.debug('Error in getProgramDetailVerificationRecord: ' + e.getMessage());
            return new List<Program_Details_Verification__c>();
        }
    }
    /**
     * @description Evaluate Program Awareness Verification status and set state flags
     * Determines if verification is completed and verified based on the latest record
     */
    public void checkVerificationState() {
        try {
            List<Program_Details_Verification__c> lstPDV = getProgramDetailVerificationRecord();
            
            if (lstPDV.isEmpty()) {
                resetVerificationState();
                return;
            }
            
            Program_Details_Verification__c latestPDV = lstPDV[0];
            System.debug('Latest PDV Id: ' + latestPDV.Id);
            System.debug('Latest PDV Status: ' + latestPDV.Status__c);
            
            updateVerificationState(latestPDV);
            
        } catch (Exception e) {
            System.debug('Error in retakeDetailVerificationState: ' + e.getMessage());
            resetVerificationState();
        }
    }
    
    /**
     * @description Update verification state flags based on PDV record
     * @param pdvRecord The latest Program Awareness Verification record
     */
    private void updateVerificationState(Program_Details_Verification__c pdvRecord) {
        // Check if verified
        this.isVerified = (pdvRecord.Is_Program_Details_Verified__c == true);
        
        // Check if process is completed
        this.isQuestionProcessCompleted = (pdvRecord.Status__c == 'Completed');
        
        System.debug('Verification State - isVerified: ' + isVerified +
            ', isQuestionProcessCompleted: ' + isQuestionProcessCompleted);
    }
    
    /**
     * @description Reset verification state to default values.8888888888
     */
    private void resetVerificationState() {
        this.isQuestionProcessCompleted = false;
        this.isVerified = false;
        System.debug('Verification state reset to defaults');
    }
    /**
     * @description Reset Program Awareness Verification status to allow retake
     * Creates a new record with 'In Progress' status
     */
    public void retakeProgramVerification() {
        try {
            if (String.isBlank(objectId)) {
                //System.debug('Error: objectId is blank, cannot create Program Awareness Verification record');
                return;
            }
            
            Program_Details_Verification__c pdvRecord = createInProgressRecord();
            insert pdvRecord;
            
            updateDocumentImage(0, true); // Reset photo verification status and clear image URL
            this.isQuestionProcessCompleted = false;
            this.isVerified=false;
            checkDocumentImage();
            //System.debug('Successfully created new Program Awareness Verification record with Id: ' + pdvRecord.Id);
            
        } catch (Exception e) {
            System.debug('Error in retakeProgramVerification: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    
    /**
     * @description Create a new Program Awareness Verification record with 'In Progress' status
     * @return Program_Details_Verification__c record ready to be inserted
     */
    private Program_Details_Verification__c createInProgressRecord() {
        Program_Details_Verification__c pdvRecord = new Program_Details_Verification__c();
        pdvRecord.Account__c = objectId;
        pdvRecord.Status__c = 'In Progress';
        return pdvRecord;
    }
    
    
    /**
     * @description Populate VVC Transcript records by querying latest data from database
     * Refreshes the list completely to include newly created verification records
     */
    public void getPDVTranscript() {
        try {
            // Query fresh data from database
            List<Program_Details_Verification__c> lstPDV = getProgramDetailVerificationRecord();
            
            if (lstPDV.isEmpty()) {
                System.debug('No verification records found');
                lstVVCTranscript = new List<Program_Details_Verification__c>();
                return;
            }
            
            // Replace entire list with fresh data
            lstVVCTranscript = lstPDV;
            
            //System.debug('lstVVCTranscript refreshed with ' + lstVVCTranscript.size() + ' records');
            //System.debug('Final lstVVCTranscript --> ' + lstVVCTranscript);
            
        } catch (Exception e) {
            System.debug('Error in getPDVTranscript: ' + e.getMessage());
            lstVVCTranscript = new List<Program_Details_Verification__c>();
        }
    }
    
    /*It is Sent OTP First Time */
    public void sentOTP() {
        //     errorMsg = '';
        //     // if(objLead.MobilePhone == null || objLead.MobilePhone == '' ) {
            //         //     errorMsg = 'Please enter your mobile number';
            //         //     return ;
        //     // }
        //     // System.debug('objLead.MobilePhone-->'+objLead.MobilePhone);
        String countryDialingCode = this.countryDialingCode != null ? this.countryDialingCode : '';
        objOTP.mobileNo = countryDialingCode +  this.MobilePhone;
        objOTP.OtpMode = 'M';
        objOTP.schoolName = this.schoolName;
        objOTP.feedId = this.schoolSmsApiCodeFeedId;
        if(!sendOTP()) {
            errorMsg = 'OTP couldn\'t be able to send,kindly try again';
        }else {
            //errorMsg = 'OTP sent successfully';
            //System.debug('OTP sent successfully');
        }
        //System.debug('objOTP --> ' + objOTP);
    }
    
    //resend OTP
    public void reSendOTP() {
        errorMsg = '';
        if(!sendOTP()) {
            errorMsg = 'OTP couldn\'t be able to send,kindly try again';
        }else{
            errorMsg = 'OTP sent again successfully';
        }
        // System.debug('objOTP --> ' + objOTP);
        // System.debug('errorMsg --> ' + errorMsg);
    }
    
    /*It is use to Send OTP */
    public Boolean sendOTP() {
        System.debug('OtpMode --> ' + objOTP.OtpMode);
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
        System.debug('isOTPSent ==>'+objOTP.isOTPSent);
        return objOTP.isOTPSent;
    }
    
    /*It is use for Verify OTP  */
    public void verifyOTP() {
        errorMsg = '';
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.verifyOTP(objOTP);
        //System.debug('isSuccess ==>'+objOTP.isSuccess);
        if(objOTP.isSuccess) {
            //Is_Mobile_Verified__c = true;
            saveDetail();
            
            return;
        } else {
            errorMsg = objOTP.errorMsg;
        }
    }
    public class QuestionWrapper {
        public String questionLabel { get; set; }
        public String answer        { get; set; }
        public String reason        { get; set; }
        
        public QuestionWrapper(String questionLabel, String answer, String reason) {
            this.questionLabel = questionLabel;
            this.answer        = answer;
            this.reason        = reason;
        }
    }
}