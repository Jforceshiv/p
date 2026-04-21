/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 01-22-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class programDetailsVerificationController {
    
    // Values store from frontend
    public String photoMatchVal { get; set; }
    public String dobVal { get; set; }
    public String enrolledVal { get; set; }
    public String durationVal {get; set;}
    public String endDateVal {get; set;}
    public String examsVal {get; set;}
    public String ugcGuidelineVal {get; set;}
    public String passingCriteriaVal {get; set;}
    public String failCriteriaVal {get; set;}
    public String endTermExaminationVal {get; set;}
    public String refundPolicyVal {get; set;}
    public String placementPromisesVal {get; set;}
    public Boolean displayQuestionProcess{get;set;}
    //public String loanInfoVal {get; set;}
    
    //it is use for label and query fetch data
    public String objectId;
    public Boolean isDataFetch { get; set; }
    public OTPFieldsWrapper objOTP {get;set;}
    //public Boolean isVerified { get; set; }
    public String callDate {get;set;}
    public String callTime {get;set;}
    public String dobValb { get; set; }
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
    public String studentVerifiedName { get; set; }
    public String studentImageUrl { get; set; }
    public String schoolColor { get; set; }
    public Boolean isBlankQuestion{get; set;}
    public Boolean isVerified{get; set;}
    public String vvcJunctionId {get;set;}
    public String countryDialingCode {get;set;}
    public String schoolSmsApiCodeFeedId {get;set;}
    public List<Program_Details_Verification__c> lstVVCTranscript {get;set;}
    List<VVC_Map_Question__c> programWiseQuestion;
    List<Payment__c> lstPayment;
    //public Map<Id,List<VVC_Store__c>> mapOfIdAndQuestion {get;set;}
    public Map<Id,List<VVC_Store__c>> mapOfIdAndQuestion {get;set;}
    public List<VVC_Store__c> lstQuestion {get;set;}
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
    
    
    public programDetailsVerificationController(){
        System.debug('Inside Constructor');
        callDate = '';
        callTime = '';
        errorMsg = '';
        isVerified=false;
        this.isDataFetch = false;
        this.isBlankQuestion=false;
        this.isQuestionProcessCompleted=false;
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
        mapOfIdAndQuestion = new Map<Id,List<VVC_Store__c>>();
        objOTP = new OTPFieldsWrapper();
        lstVVCTranscript = new List<Program_Details_Verification__c>();
        lstQuestion = new List<VVC_Store__c>();
        
    }
    public void CheckFieldValue(){
        System.debug('dobVal-->'+String.isBlank(dobVal));
        System.debug('enrolledVal-->'+String.isBlank(enrolledVal));
        System.debug('durationVal-->'+String.isBlank(durationVal));
        System.debug('endDateVal-->'+String.isBlank(endDateVal));
        System.debug('examsVal-->'+String.isBlank(examsVal));
        System.debug('ugcGuidelineVal-->'+String.isBlank(ugcGuidelineVal));
        System.debug('passingCriteriaVal-->'+String.isBlank(passingCriteriaVal));
        System.debug('failCriteriaVal-->'+String.isBlank(failCriteriaVal));
        System.debug('endTermExaminationVal-->'+String.isBlank(endTermExaminationVal));
        System.debug('refundPolicyVal-->'+String.isBlank(refundPolicyVal));
        System.debug('placementPromisesVal-->'+String.isBlank(placementPromisesVal));
        
        System.debug('Inside CheckFieldValue');
        
        if(String.isBlank(dobVal) || String.isBlank(enrolledVal) || String.isBlank(durationVal) || String.isBlank(endDateVal) || String.isBlank(examsVal) || String.isBlank(ugcGuidelineVal) || String.isBlank(passingCriteriaVal) || String.isBlank(failCriteriaVal) || String.isBlank(endTermExaminationVal) || String.isBlank(refundPolicyVal) || String.isBlank(placementPromisesVal)){
            System.debug('Blank Question Found');
            this.isBlankQuestion=true;
        }
        else{
            System.debug('No Blank Question Found');
            this.isBlankQuestion=false;
        }
        //return this.isBlankQuestion;
    }
    //get video and question
    public void getPDVQuestion() {
        // System.debug('objAccount.Id-->'+objAccount.Id);
        mapOfIdAndQuestion.clear();
        List<VVC_Store__c>  lstQuestion = [SELECT Id,Answer__c,Question__c,Video_Verification__c,Program_Details_Verification__c,Display_to_Student__c FROM VVC_Store__c WHERE Program_Details_Verification__r.Account__c=: objectId And Display_to_Student__c=true  order by CreatedDate ASC];
        System.debug('lstQuestion-->'+lstQuestion);
        System.debug('Program_Details_Verification__c-->'+lstQuestion[0].Program_Details_Verification__c);
        System.debug('lstQuestion.size()-->'+lstQuestion.size());
        if (lstQuestion.size() > 0) {
            System.debug('LST Question is stared');
            for (VVC_Store__c obj : lstQuestion) {
                if (obj.Display_to_Student__c) {
                    List<VVC_Store__c> lst = mapOfIdAndQuestion.containsKey(obj.Program_Details_Verification__c) ? mapOfIdAndQuestion.get(obj.Program_Details_Verification__c) : new List<VVC_Store__c>();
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
            lstQuestion = mapOfIdAndQuestion.containsKey(vvcJunctionId) ? mapOfIdAndQuestion.get(vvcJunctionId) : new List<VVC_Store__c>();
            
            System.debug('lstQuestion-->'+lstQuestion);
        }
        else {
            lstQuestion = null;
        }
    }
    public PageReference saveDetail() {
        try {
            Map<String, String> questionAnswerMap = buildQuestionAnswerMap();
            
            // Check if any answer contains "No"
            Boolean hasNotNegativeResponse = containsNegativeOrBlankResponse(questionAnswerMap);
            
            Program_Details_Verification__c pdvRecord = upsertProgramDetailsVerification(hasNotNegativeResponse);
            
            if (pdvRecord == null) {
                System.debug('Error: Failed to create or update Program Details Verification record');
                return null;
            }
            
            List<VVC_Store__c> lstResponse = buildVVCStoreRecords(questionAnswerMap, pdvRecord.Id);
            
            if (!lstResponse.isEmpty()) {
                insert lstResponse;
            }
            
            System.debug('Saved Question Answer Map --> ' + questionAnswerMap);
            System.debug('Has Negative Response --> ' + hasNotNegativeResponse);
            this.isQuestionProcessCompleted = true;
            this.isVerified = hasNotNegativeResponse;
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
    private Map<String, String> buildQuestionAnswerMap() {
        Map<String, String> questionAnswerMap = new Map<String, String>();
        questionAnswerMap.put(getDobLabel(), dobVal);
        questionAnswerMap.put(getEnrolledProgramLabel(), enrolledVal);
        questionAnswerMap.put(getProgrammeDurationLabel(), durationVal);
        questionAnswerMap.put(getProgrammeEndDateLabel(), endDateVal);
        questionAnswerMap.put(getProgrammeExamsLabel(), examsVal);
        questionAnswerMap.put(getUGCGuideLineLabel(), ugcGuidelineVal);
        questionAnswerMap.put(getPassingCriteriaLabel(), passingCriteriaVal);
        questionAnswerMap.put(getFailCriteriaLabel(), failCriteriaVal);
        questionAnswerMap.put(getEndTermExaminationLabel(), endTermExaminationVal);
        questionAnswerMap.put(getRefundPolicyLabel(), refundPolicyVal);
        questionAnswerMap.put(getPlacementPromisesLabel(), placementPromisesVal);
        return questionAnswerMap;
    }
    
    /**
     * @description Create or update Program Details Verification record
     * @param hasNotNegativeResponse - true if any answer contains "No"
     */
    private Program_Details_Verification__c upsertProgramDetailsVerification(Boolean hasNotNegativeResponse) {
        List<Program_Details_Verification__c> lstPDV = getProgramDetailVerificationRecord();
        Program_Details_Verification__c pdvRecord;
        
        // Determine verification status based on responses
        Boolean isVerified = hasNotNegativeResponse;
        
        if (!lstPDV.isEmpty() && lstPDV[0].Status__c == 'In Progress') {
            pdvRecord = lstPDV[0];
            pdvRecord.Status__c = 'Completed';
            pdvRecord.Is_Program_Details_Verified__c = isVerified;
            pdvRecord.Verification_Completed_Date__c = DateTime.now();
            update pdvRecord;
        } else {
            pdvRecord = new Program_Details_Verification__c();
            pdvRecord.Account__c = objectId;
            pdvRecord.Status__c = 'Completed';
            pdvRecord.Is_Program_Details_Verified__c = isVerified;
            pdvRecord.Verification_Completed_Date__c = DateTime.now();
            insert pdvRecord;
        }
        
        return pdvRecord;
    }
    
    /**
     * @description Build VVC Store records from question-answer map
     */
    private List<VVC_Store__c> buildVVCStoreRecords(Map<String, String> questionAnswerMap, Id pdvRecordId) {
        List<VVC_Store__c> lstResponse = new List<VVC_Store__c>();
        
        for (String question : questionAnswerMap.keySet()) {
            String answer = questionAnswerMap.get(question);
            
            if (String.isNotBlank(answer)) {
                VVC_Store__c objQuest = new VVC_Store__c();
                objQuest.Question__c = question;
                objQuest.Answer__c = answer;
                objQuest.Account__c = objectId;
                objQuest.Program_Details_Verification__c = pdvRecordId;
                objQuest.Display_to_Student__c = true;
                lstResponse.add(objQuest);
            }
        }
        
        return lstResponse;
    }
    
    
    
    private Boolean containsNegativeOrBlankResponse(
        Map<String, String> questionAnswerMap
    ) {
        
        for (String answer : questionAnswerMap.values()) {
            
            // ❌ Blank answer found
            if (String.isBlank(answer)) {
                System.debug('Found blank answer');
                return false;
            }
            
            // ❌ Negative answer found
            if (answer.contains('No')) {
                System.debug('Found negative answer: ' + answer);
                return false;
            }
        }
        
        return true; // ✅ all answers are valid
    }
    
    
    //Accout ID
    public Id getObjectId() {
        //System.debug('get Id');
        return this.objectId;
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
            lstPayment = fetchPaymentData(account.Id);
            
            // Populate controller fields
            populateAccountFields(account);
            populateProgramFields(account);
            populatePaymentFields();
            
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
    
    /**
     * @description Fetch account record with all related fields
     * @return Account record or null if not found
     */
    private Account fetchAccountData() {
        List<Account> accounts = [
            SELECT Id, Salutation, Name, Student_Verified_Name__c,
                   Batch__r.Brochure_Link__c, Batch__r.Start_Date__c, 
                   Batch__r.End_Date__c, Program__r.Name, Program__r.Program_Name__c,
                   Date_of_Birth__c, School__r.Name, School__r.Brand_Color__c,Country_Dialing_Code__c,
                   Specialization__c, isVideoCallVerified__c,PersonMobilePhone,School__r.SMS_API_Code_Feed_Id__c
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
    private List<VVC_Map_Question__c> fetchProgramQuestions(String programName) {
        return [
            SELECT Video_Verification_Question__r.isDynamic__c,
                   Video_Verification_Question__r.Title__c,
                   Video_Verification_Question__r.Question__c,
                   
    Program__c
            FROM VVC_Map_Question__c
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
    
    /**
     * @description Populate account-related fields
     * @param account The account record
     */
    private void populateAccountFields(Account account) {
        this.studentVerifiedName = account.Student_Verified_Name__c;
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
        this.validityEndDate = String.valueOf(account.Batch__r.End_Date__c.addYears(2));
        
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
            new SelectOption('No, I do not agree','No, I do not agree'),
            new SelectOption('I was unaware earlier, but I understand this and would like to continue.','I was unaware earlier, but I understand this and would like to continue.')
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
        return 'Are you aware that the program duration is ' + this.duration  + ' month and mode of delivery is online? Do you wish to continue?';
    }
    public String getProgrammeEndDateLabel(){
        return 'You will need to complete your program by ' + this.validityEndDate + '. Are you aware of this program validity end date?';
    }
    public  String  getProgrammeExamsLabel(){
        return this.programWiseQuestion[3].Video_Verification_Question__r.Question__c;
        
    }
    public  String  getUGCGuideLineLabel(){
        return this.programWiseQuestion[4].Video_Verification_Question__r.Question__c;
        
    }
    public  String  getPassingCriteriaLabel(){
        return this.programWiseQuestion[5].Video_Verification_Question__r.Question__c;
        
    }
    public  String  getFailCriteriaLabel(){
        return this.programWiseQuestion[6].Video_Verification_Question__r.Question__c;
        
    }
    public  String  getEndTermExaminationLabel(){
        return this.programWiseQuestion[7].Video_Verification_Question__r.Question__c;
        
    }
    public  String  getRefundPolicyLabel(){
        return 'Please note that the last date of application is ' + this.batchOfEndDate+2  + ' As per the '+ this.schoolName +' refund policy, if a cancellation is applied. i> ≥15 days before the last date - 100% tuition fee is eligible for refund  ii. <15 days till the last date - 90% tuition fee is eligible for refund  iii. ≤15 days after the last date - 80% tuition fee is eligible for refund  iv. 16 to 30 days after the last date - 50% tuition fee is eligible for refund  v. >30 days after the last date - No refund is allowed after that.<br> Registration fees rs ' + this.appFeeAmount + ' is non-refundable. Are you aware of this policy?';
    }
    public String getPlacementPromisesLabel(){
        return 'Please note that '+ this.schoolName +' does NOT promise or guarantee a job or progression in your current job. Career services, offered by Emeritus, empower you to manage your career proactively. We do not promise placement as a service. Do you wish to continue?';
    }
    
    // get loanInfoLabel(){
        //       if(this.loanData){
            //           return "We understand that you have opted for financial assistance from ${this.loanData.Loan_Type__c} for an amount of ${this.loanData.Loan_Amount__c} over a tenure of ${this.loanData.Tenure__c}. Please note that the University has no role in this arrangement. The agreement is strictly between you and ${this.loanData.Loan_Type__c}. You must abide by the terms and conditions of this agreement, and any issues arising from it must be resolved directly with them. Do you acknowledge and agree to this?"
        //     }
        //       return '';
    // }
    /**q uestion preview */
    
    public void handleChange() {
        String dataValue =
            ApexPages.currentPage().getParameters().get('dataValue');
        // System.debug('dob: ' + dob); // Question1
        if(dataValue == 'Question2' && dobVal != '') {
            question2 = true;
        }
        else if(dataValue == 'Question3' && enrolledVal != ''){
            question3 = true;
        }
        else if(dataValue == 'Question4' && durationVal != ''){
            
            question4 = true;
        }
        else if(dataValue == 'Question5' && endDateVal != ''){
            question5 = true;
        }
        else if(dataValue == 'Question6' && examsVal != ''){
            question6 = true;
        }
        else if(dataValue == 'Question7' && ugcGuidelineVal != ''){
            question7 = true;
        }
        else if(dataValue == 'Question8' && passingCriteriaVal != ''){
            question8 = true;
        }
        else if(dataValue == 'Question9' && failCriteriaVal != ''){
            question9 = true;
        }
        else if(dataValue == 'Question10' && endTermExaminationVal != ''){
            question10 = true;
        }
        else if(dataValue == 'Question11' && refundPolicyVal != ''){
            question11 = true;
        }
        
        //System.debug('Question2 Value: ' + question2); // Question7
        //System.debug('Data Value: ' + dataValue); // Question8
    }
    //get program Detail Verification Record
    /**
     * @description Fetch Program Details Verification records for the current account
     * @return List of Program Details Verification records ordered by most recent first, or empty list if none found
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
            
            //System.debug('Program Details Verification records fetched: ' + records.size());
            return records;
            
        } catch (Exception e) {
            System.debug('Error in getProgramDetailVerificationRecord: ' + e.getMessage());
            return new List<Program_Details_Verification__c>();
        }
    }
    /**
     * @description Evaluate Program Details Verification status and set state flags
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
     * @param pdvRecord The latest Program Details Verification record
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
     * @description Reset verification state to default values
     */
    private void resetVerificationState() {
        this.isQuestionProcessCompleted = false;
        this.isVerified = false;
        System.debug('Verification state reset to defaults');
    }
    /**
     * @description Reset Program Details Verification status to allow retake
     * Creates a new record with 'In Progress' status
     */
    public void retakeProgramVerification() {
        try {
            if (String.isBlank(objectId)) {
                //System.debug('Error: objectId is blank, cannot create Program Details Verification record');
                return;
            }
            
            Program_Details_Verification__c pdvRecord = createInProgressRecord();
            insert pdvRecord;
            
            this.isQuestionProcessCompleted = false;
            this.isVerified=false;
            //System.debug('Successfully created new Program Details Verification record with Id: ' + pdvRecord.Id);
            
        } catch (Exception e) {
            System.debug('Error in retakeProgramVerification: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
        }
    }
    
    /**
     * @description Create a new Program Details Verification record with 'In Progress' status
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
        //String countryDialingCode = objLead.Country_Dialing_Code__c != null ? objLead.Country_Dialing_Code__c : '';
        objOTP.mobileNo = countryDialingCode + MobilePhone;
        objOTP.OtpMode = 'M';
        objOTP.schoolName = 'VIT';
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
}