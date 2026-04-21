/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-30-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class UMassTicketController {

    public CaseDetail caseWrapper { get; set;}
    public String errorMsg {get; set;}
    public String caseNo {get; set;}
    public String recordTypeName {get; set;}
    public String categoryValue { get;set; }
    public Boolean isSubCategoryExist {get; set;}
    public School__c objSchool {get; set;}
    public OTPFieldsWrapper objOTP {get; set;}
    public String caseFilterType {get;set;}
    public List<CaseDetail> caseList { get; set; }
    public String ticket {get; set;}
    public Id recordId {get;set;}
    public Id selectedCaseId { get; set; }
    public String vfParam {get; set;}
    public SessionUser objSessionUser { get; set; }



    public UMassTicketController(){
        caseWrapper = new CaseDetail();
        errorMsg = '';
        caseNo = '';
        categoryValue = '';
        isSubCategoryExist = false;
        objOTP = new OTPFieldsWrapper();
        caseFilterType = 'Open';
        ticket = '';
        caseList = new List<CaseDetail>();
        objSessionUser = new SessionUser();
        recordId = null;
        selectedCaseId = null;
        initializePage();
    }

    public void initializePage() {
        objSchool = SchoolUtility.getSchoolDetails(null);
        if(objSchool == null) {
            errorMsg = 'Something went wrong while loading the page. Please try again later.';
            PageReference pageRef = new PageReference('/PageNotFound');
            pageRef.setRedirect(true);
            return;
        }
        if(objSchool != null) {
            recordTypeName = objSchool.Case_Record_Type__c;
        }

        if(String.isBlank(recordTypeName)) {
            errorMsg = 'Something went wrong while loading the page. Please try again later.';
        }

        validateSession();
    }

    public List<SelectOption> getSearchList() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('Open', 'My Open Tickets'));
        options.add(new SelectOption('Close', 'My Closed Tickets'));
        return options;
    }

    public void verifyStudent() {
        errorMsg = '';
        try {
            if (String.isBlank(caseWrapper.studentDetail)) {
                errorMsg = 'Please enter Registration No., Email ID, Mobile No., or Application Number to open the ticketing tool..';
                return;
            }

            String studentDetail = caseWrapper.studentDetail.trim();
            String schoolId = objSchool.Id;
            
            List<String> baseAccountFields = new List<String>(new Set<String>{'Email', 'School_Email_Id__c', 'MobilePhone', 'Reference_Number__c', 'Application_Confirmation_Number__c','UMass_Id__c'});
            List<String> contactFields = new List<String>(new Set<String>{'Email', 'MobilePhone'});
            String contactQuery = 'SELECT Id, Name, AccountId, Email, MobilePhone FROM Contact WHERE Account.IsPersonAccount = true AND Account.School__c = :schoolId AND Account.UMass_Id__c != \'\' AND Account.UMass_Id__c != null AND (';
            List<String> conditions = new List<String>();
            for (String field : baseAccountFields) {
                if(contactFields.contains(field)) {
                    conditions.add(field + ' = :studentDetail');
                } else {
                    conditions.add('Account.' + field + ' = :studentDetail');
                }
            }
            contactQuery += String.join(conditions, ' OR ') + ') LIMIT 1';
            List<Contact> lstContact= Database.query(contactQuery);
            if(lstContact.isEmpty()) {
                errorMsg = 'No Student Details Found with the provided Detail.';
                return;
            }else{
                objOTP.mobileNo = lstContact[0].MobilePhone;
                objOTP.EmailId = lstContact[0].Email;
                objOTP.PersonContactId = lstContact[0].Id;
                objOTP.recordObject = 'Account';
                objOTP.recordId = lstContact[0].AccountId;
                objOTP.schoolName = objSchool.Name;  
                recordId = lstContact[0].AccountId;
            }            
            if(!sendOTP()) {
                errorMsg = 'Failed to send OTP. Please try again.';
            }

        } catch (Exception e) {
            errorMsg = 'Internal Error Occured, Kindly try again Later';
            System.debug('Error-->' + e.getMessage());
        }
    }

    private Boolean sendOTP() {
        objOTP.OtpMode = 'E';
        System.debug('OtpMode --> ' + objOTP.OtpMode);
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
        System.debug('isOTPSent ==>'+objOTP.isOTPSent);
        return objOTP.isOTPSent;
    }

    public void reSendOTP() {
        if(!sendOTP()) {
            errorMsg = 'OTP couldn\'t be able to send';
            return;
        }
    }

    

    public void verifyOTP() {
        errorMsg = '';
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.verifyOTP(objOTP);
        System.debug('isSuccess ==>'+objOTP.isSuccess +'OtpStatus ==>'+ objOTP.otpStatus + 'errorMsg ==>'+ objOTP.errorMsg);
        if(!objOTP.isSuccess) {
            errorMsg = objOTP.errorMsg;
        }else{
            SessionManager objSession = new SessionManager();
            Boolean isSuccess = objSession.loginSuccessFull(objOTP.recordId, objOTP.recordObject, null);
            // System.debug(isSuccess);
            if(!isSuccess) {
                errorMsg = 'Something went wrong, Kindly try again later.';
                return;
            }
            recordId = objOTP.recordId;
            queryRecordData();
        }
    }

    public String getObjectType() {
        return  recordId.getSObjectType().getDescribe().getName();
    }

    public void setSelectedCase() {
        selectedCaseId = ApexPages.currentPage().getParameters().get('caseId');
        System.debug('Updated Case Id: ' + selectedCaseId);
    }

    public void queryRecordData() {
        ticket = getCaseRecordType(recordID);
        if(String.isBlank(ticket)) {
            errorMsg = 'Record Type not found for the selected record.';
            return;
        }
        List<Case> caseDetails = new List<Case>();
        System.debug('caseFilterType ==>'+caseFilterType);
        if(caseFilterType == 'Open') {
            caseDetails = [SELECT Id,CaseNumber,Subject,Status,CreatedDate,RecordTypeId,AccountId,ClosedDate,Description,Expected_Close_Date__c,Escalation_Level__c,Student_Category__c,Student_Sub_Category__c,Student_Category_Other_Reason__c,Student_Status__c
                            FROM Case 
                            WHERE (RecordTypeId =: ticket) AND (AccountId =: recordID OR Lead__c =: recordID) AND Status!='Closed'
                            ORDER BY CreatedDate DESC];
        } else if(caseFilterType == 'Close') {
            caseDetails = [SELECT Id,CaseNumber,Subject,Status,CreatedDate,RecordTypeId,AccountId,ClosedDate,Description,Expected_Close_Date__c,Escalation_Level__c,Student_Category__c,Student_Sub_Category__c,Student_Category_Other_Reason__c,Student_Status__c
                            FROM Case 
                            WHERE (RecordTypeId =: ticket) AND (AccountId =: recordID OR Lead__c =: recordID) AND Status='Closed'
                            ORDER BY CreatedDate DESC];
        } 

        System.debug('caseList : ' + caseDetails);
        setCaseData(caseDetails);
    } 

    private String getCaseRecordType(Id recordId) {
        String recordTypeId = '';
        if(getObjectType() == 'Account') {
            List<Account> accountList = [SELECT Id,School__r.Case_Record_Type__c,School__r.Brand_Color__c,PersonEmail,Admission_Status__c FROM Account WHERE Id = :recordId LIMIT 1];
            recordTypeName = accountList.isEmpty() ? null : accountList[0].School__r.Case_Record_Type__c;
        }
        if(String.isNotBlank(recordTypeName)) {
            recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
        }
        return recordTypeId;
    }

    private void setCaseData(List<Case> caseRecords) {
        caseList = new List<CaseDetail>();
        Map<String, Integer> escalationLevelMap = new Map<String, Integer>();
        for (Category_Escalation_Config__mdt obj : [ SELECT Category__c, Category__r.MasterLabel, Escalation_Level__c FROM Category_Escalation_Config__mdt WHERE RecordType__c = :recordTypeName]) {
            if (obj.Category__c != null && obj.Escalation_Level__c != null) {
                String key = obj.Category__r.MasterLabel;
                Integer escalationLevel = Integer.valueOf(obj.Escalation_Level__c);
                if (!escalationLevelMap.containsKey(key) || escalationLevelMap.get(key) < escalationLevel) {
                    escalationLevelMap.put(key, escalationLevel);
                }
            }
        }
        for (Case obj : caseRecords) {
            CaseDetail objWrapper = new CaseDetail();
            objWrapper.caseId = obj.Id;
            objWrapper.createdDate = obj.CreatedDate;
            objWrapper.expectedCloseDate = obj.Expected_Close_Date__c;
            objWrapper.status = obj.Student_Status__c;
            objWrapper.subject = obj.Subject;
            objWrapper.caseNumber = obj.CaseNumber;
            objWrapper.closedDate = obj.ClosedDate;
            objWrapper.category = obj.Student_Category__c;
            objWrapper.subCategory = obj.Student_Sub_Category__c;
            objWrapper.otherCategory = obj.Student_Category_Other_Reason__c;
            objWrapper.description = obj.Description;
            objWrapper.escalateButtonVisibility = obj.Expected_Close_Date__c < System.today() && (obj.Escalation_Level__c < escalationLevelMap.get(obj.Student_Category__c) || obj.Escalation_Level__c == null) ? 'block' : 'none';
            objWrapper.escalationLevel = obj.Escalation_Level__c+'';
            caseList.add(objWrapper);
        }
    }

    public List<SelectOption> getCategories() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '--None--'));

        List<RecordType_Category_Config__mdt> categoryConfigs = [SELECT Id, Category__r.MasterLabel FROM RecordType_Category_Config__mdt WHERE RecordType__c = :recordTypeName];

        for (RecordType_Category_Config__mdt catConfig : categoryConfigs) {
            String masterLabel = catConfig.Category__r.MasterLabel;
            if (masterLabel != null) {
                options.add(new SelectOption(masterLabel, masterLabel));
            }
        }
        return options;
    }

    public List<SelectOption> getSubCategories() {
        isSubCategoryExist = false;
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '--None--'));

        if (String.isBlank(categoryValue)) {
            return options;
        }

        List<RecordType_Category_SubCategory_Map__mdt> subCatMaps = [SELECT SubCategory__r.Full_Sub_Category_Name__c FROM RecordType_Category_SubCategory_Map__mdt
            WHERE RecordType__c = :recordTypeName AND Category__r.MasterLabel = :categoryValue];

        for (RecordType_Category_SubCategory_Map__mdt subMap : subCatMaps) {
            if (subMap.SubCategory__r.Full_Sub_Category_Name__c != null) {
                options.add(new SelectOption(subMap.SubCategory__r.Full_Sub_Category_Name__c, subMap.SubCategory__r.Full_Sub_Category_Name__c));
                isSubCategoryExist = true;
            }
        }
        return options;
    }

    public void insertCase() {
        errorMsg = '';
        System.debug('objLead---' + recordId);
        Case c = validateStudent(recordId);
        if (c == null) {
            errorMsg = 'Record Details Not Found';
            return;
        }
        try {
            createCase();
        } catch (Exception e) {
            errorMsg = 'Internal Error Occured, Kindly try again Later';
            System.debug('Error-->' + e.getMessage());
        }
    }

    public Case validateStudent(Id objectId) {
        Case c = new Case();
        if(getObjectType() == 'Account') {
            List<Account> accountLst = [SELECT Id, Name, PersonContactId, PersonMobilePhone, PersonEmail, Service_Provider__r.OwnerId, Service_Provider__c, Service_Provider__r.RecordType.Name FROM Account WHERE Id=:objectId LIMIT 1];
            if(accountLst.isEmpty()) {
                return null;
            }
            if(accountLst[0].Service_Provider__c != null) {
                c.OwnerId = getOwnerId(accountLst[0].Service_Provider__c, accountLst[0].Service_Provider__r.RecordType.Name);
                c.OwnerId = c.OwnerId == null ? accountLst[0].Service_Provider__r.OwnerId : c.OwnerId;
            }
            c.AccountId = accountLst[0].Id;
            c.ContactId = accountLst[0].PersonContactId;
            c.SuppliedEmail = accountLst[0].PersonEmail;
            c.SuppliedName = accountLst[0].Name;
        }
        return c;
    }

    private void createCase() {
        Case c = new Case();
        try {
            List<Group> grpList = [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Name = 'Support & Services' LIMIT 1];
            List<Contact> contactList = [SELECT Id FROM Contact WHERE AccountId=:recordId LIMIT 1];

            c.Student_Category__c = caseWrapper.category;
            c.Student_Sub_Category__c = caseWrapper.subCategory;
            c.Subject = caseWrapper.subject;
            c.Student_Category_Other_Reason__c = caseWrapper.otherCategory;
            c.Description = caseWrapper.description;
            c.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
            c.Expected_Close_Date__c = getExpectedCloseDays(caseWrapper.category,0);
            c.Origin = 'Web';
            c.Student_Status__c = 'Open';
            //c.SuppliedEmail = objOTP.EmailId;
            c.IsStudent__c = true;
            c.ContactId = contactList[0].Id;
            c.AccountId = objOTP.recordId;
            c.Original_Expected_Close_Date__c = c.Expected_Close_Date__c;
            if(grpList.size() > 0) {
                c.OwnerId = grpList[0].Id;

            }
            System.debug('Case record object' + c);

            insert c;
            caseWrapper.caseId = c.Id;
            System.debug('case record'+ c.Id);

            List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE Id = :c.Id LIMIT 1];
            caseNo = caseList[0].CaseNumber;

        } catch (Exception e) {
            errorMsg = 'Something went wrong while creating the case. Please try again later.';
            System.debug('Case Created error message: ' + e.getMessage());
            System.debug('Error Message Line Number: ' + e.getLineNumber());
        }
    }

    private Id getOwnerId(Id serviceProviderId, String recordTypeName) {
        Id ownerId = null;
        Id spId = serviceProviderId;
        if (serviceProviderId != null) {
            if(recordTypeName == 'Service Provider') {
                List<Service_Provider__c> sp = [SELECT Id, Reports_To__c FROM Service_Provider__c WHERE Id = :serviceProviderId LIMIT 1];
                spId = sp.isEmpty() ? serviceProviderId : sp[0].Reports_To__c;
            } 
            List<Service_Provider_User__c> SPUsers = [SELECT Id, User__c FROM Service_Provider_User__c WHERE Service_Provider__c = :spId AND RO_User__c = true LIMIT 1];
            if (!SPUsers.isEmpty()) {
                ownerId = SPUsers[0].User__c;
            }
        }
        return ownerId;
    }

    public void escalateTicket(String caseId){ 
        System.debug('caseId123 '+caseId);
        Case c = [SELECT Id, Escalated_Date__c, Escalation_Level__c, Expected_Close_Date__c, IsEscalated,Student_Category__c FROM Case WHERE Id = :caseId];

        if(c.Expected_Close_Date__c < System.today()){
            Integer level = Integer.valueOf(c.Escalation_Level__c);
            System.debug('caseId1234 '+caseId);
            System.debug('level-->' + level+ +c.Expected_Close_Date__c +' : '+ System.today());
            if(level == 0 || level == null){  
                c.Escalation_Level__c = 1;           
            }
            else if(level == 1){
                c.Escalation_Level__c = 2;
            }
            else if(level == 2){
                c.Escalation_Level__c = 3;     
            }
            c.Expected_Close_Date__c = getExpectedCloseDays(c.Student_Category__c,level);
            c.Escalated_Date__c = System.today();
            c.IsEscalated = true;
            update c;
        }
    }

    private Date getExpectedCloseDays(String category,Integer escalationLevel) {
        Integer daysToAdd = 2; // Base rule: Expected close after 2 days
        Datetime today = System.now();

        String escalationConfigsQuery = 'SELECT Id,Expected_Close_Value__c FROM Category_Escalation_Config__mdt WHERE Category__r.MasterLabel = : category';
        if(escalationLevel != 0){
            escalationConfigsQuery += ' AND Escalation_Level__c =: escalationLevel';
        }
        escalationConfigsQuery += ' ORDER BY Escalation_Level__c DESC LIMIT 1';
        List<Category_Escalation_Config__mdt> escalationConfigs = Database.query(escalationConfigsQuery);
        if(escalationConfigs.size() > 0){
            daysToAdd = Integer.valueOf(escalationConfigs[0].Expected_Close_Value__c);
        }      

        for (Integer i = 1; i <= daysToAdd; i++) {
            Datetime nextDay = today.addDays(i);
            String dayName = nextDay.format('E'); // E = short weekday name
            if (dayName == 'Sat' || dayName == 'Sun') {
                daysToAdd++; // Skip weekend day by adding one more
            }
        }
        return today.addDays(daysToAdd).date();
    }

    public PageReference doActionFunction(){
        // Do Something...
        System.debug('vfParam : ' + vfParam);
        escalateTicket(vfParam);
        return null;
    }

    public void validateSession() {
        SessionManager obj = new SessionManager();
        objSessionUser = obj.isSessionAvailable();
        system.debug('objSessionUser --> ' + JSON.serialize(objSessionUser));
        if(objSessionUser.isVerified == null || !objSessionUser.isVerified) {
            objOTP.otpStatus = '';  
        } else {
            recordId = objSessionUser.recordId;
            objOTP.otpStatus = 'OTP Verified';
            queryRecordData(); 
        }
    }


    public class CaseDetail {
        public CaseDetail() {
            this.caseId = '';
            this.createdDate = null;
            this.expectedCloseDate = null;
            this.inProgressDate = null;
            this.status = '';
            this.subject = '';
            this.type = '';
            this.caseNumber = '';
            this.closedDate = null;
            this.queryType = '';
            this.category = '';
            this.subCategory = '';
            this.otherCategory = '';
            this.description = '';
            this.escalateButtonVisibility = '';
            this.escalationLevel = '';
            this.studentDetail = '';
           
        }

        public String caseId {get;set;}
        public String subject {get;set;}
        public String status {get;set;}
        public DateTime createdDate {get;set;}
        public Date expectedCloseDate {get;set;}
        public DateTime inProgressDate {get;set;}
        public String type {get;set;}
        public String caseNumber {get;set;}
        public DateTime closedDate {get;set;}
        public String queryType { get; set; }
        public String category { get; set; }
        public String subCategory { get; set; }
        public String otherCategory { get; set; }
        public String description { get; set; }
        public String escalateButtonVisibility { get; set; }
        public String escalationLevel { get; set; }
        public String studentDetail { get; set; }
    }
}