/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-03-2026
 * @last modified by  : @BK
**/
public without sharing class RaiseTicketController {

    public CaseDetail caseWrapper { get; set;}
    public String errorMsg {get; set;}
    public String caseNo {get; set;}
    public String recordTypeName {get; set;}
    public String categoryValue { get;set; }
    public Boolean isSubCategoryExist {get; set;}
    public School__c objSchool {get; set;}
    public OTPFieldsWrapper objOTP {get; set;}
    public String searchLabel {get; set;}

    public RaiseTicketController() {
        caseWrapper = new CaseDetail();
        errorMsg = '';
        caseNo = '';
        categoryValue = '';
        isSubCategoryExist = false;
        objOTP = new OTPFieldsWrapper();
        searchLabel = 'Enter your \'application no\' or \'email id\' or \'mobile no\' or \'student enrollment number\'*';
        initializePage();
    }

    public void initializePage() {
        // Initialization logic if needed
        objSchool = SchoolUtility.getSchoolDetails(null);
        if(objSchool != null) {
            recordTypeName = objSchool.Case_Record_Type__c;
            if(objSchool.Name == 'VIT') {
                searchLabel = 'Enter your \'reference no\' or \'email id\' or \'mobile no\' or \'vit registration number\'*';
            }
        }

        if(String.isBlank(recordTypeName)) {
            errorMsg = 'Something went wrong while loading the page. Please try again later.';
        }
    }

    public void verifyStudent() {
        errorMsg = '';
        try {
            if (String.isBlank(caseWrapper.studentDetail)) {
                errorMsg = 'Registration No/email id/mobile no/Application Number is required to create a ticket.';
                return;
            }

            String studentDetail = caseWrapper.studentDetail.trim();
            String schoolName = objSchool.Name;
            
            List<Contact> conList = queryStudentContact(studentDetail, schoolName);
            
            if(conList.isEmpty()) {
                errorMsg = 'No Student Details Found with the provided Detail.';
                return;
            }

            setWrapper(conList[0]);

            if(!sendOTP()) {
                errorMsg = 'Failed to send OTP. Please try again.';
            }

        } catch (Exception e) {
            errorMsg = 'Internal Error Occured, Kindly try again Later';
            System.debug('Error-->' + e.getMessage());
        }
    }

    private List<Contact> queryStudentContact(String studentDetail, String schoolName) {
        List<String> baseFields = new List<String>(new Set<String>{
            'Email', 'School_Email_Id__c', 'MobilePhone', 'Reference_Number__c', 'Application_Confirmation_Number__c'
        });

        List<String> contactFields = new List<String>(new Set<String>{
            'Email', 'MobilePhone'
        });
        
        List<String> vitOnlyFields = new List<String>{'VIT_Registration_Number__c', 'VITOL_Application_Number__c'};
        
        if (schoolName == 'VIT') {
            baseFields.addAll(vitOnlyFields);
        }
        String schoolId = objSchool.Id;
        String query = 'SELECT Id, Name, AccountId, Email, MobilePhone FROM Contact WHERE Account.IsPersonAccount = true AND Account.School__c = :schoolId AND (';
        List<String> conditions = new List<String>();
        
        for (String field : baseFields) {
            if(contactFields.contains(field)) {
                conditions.add(field + ' = :studentDetail');
            } else {
                conditions.add('Account.' + field + ' = :studentDetail');
            }
        }
        
        query += String.join(conditions, ' OR ') + ') LIMIT 1';
        
        return Database.query(query);
    }

    private void setWrapper(Contact con) { 
        objOTP.mobileNo = con.MobilePhone;
        objOTP.EmailId = con.Email;
        objOTP.PersonContactId = con.Id;
        objOTP.recordObject = 'Account';
        objOTP.recordId = con.AccountId;
        objOTP.schoolName = objSchool.Name;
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
        System.debug('isSuccess ==>'+objOTP.isSuccess);
        if(!objOTP.isSuccess) {
            errorMsg = objOTP.errorMsg;
        }
    }

    public void insertCase() {
        errorMsg = '';
        try {
            createCase();
        } catch (Exception e) {
            errorMsg = 'Internal Error Occured, Kindly try again Later';
            System.debug('Error-->' + e.getMessage());
        }
    }

    private void createCase() {
        Case c = new Case();
        try {
            List<Group> grpList = [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Name = 'Support & Services' LIMIT 1];

            c.Student_Category__c = caseWrapper.category;
            c.Student_Sub_Category__c = caseWrapper.subCategory;
            c.Subject = caseWrapper.subject;
            c.Student_Category_Other_Reason__c = caseWrapper.otherCategory;
            c.Description = caseWrapper.description;
            c.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
            c.Expected_Close_Date__c = getExpectedCloseDays();
            c.Origin = 'Web';
            c.Student_Status__c = 'Open';
            //c.SuppliedEmail = objOTP.EmailId;
            c.IsStudent__c = true;
            c.ContactId = objOTP.PersonContactId;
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

    private Date getExpectedCloseDays() {
        Integer daysToAdd = 2; // Base rule: Expected close after 2 days
        Datetime today = System.now();

        for (Integer i = 1; i <= daysToAdd; i++) {
            Datetime nextDay = today.addDays(i);
            String dayName = nextDay.format('E'); // E = short weekday name
            if (dayName == 'Sat' || dayName == 'Sun') {
                daysToAdd++; // Skip weekend day by adding one more
            }
        }
        return today.addDays(daysToAdd).date();
    }

    public List<SelectOption> getCategories() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '--None--'));

        List<RecordType_Category_Config__mdt> categoryConfigs = [SELECT Id, Category__r.MasterLabel
            FROM RecordType_Category_Config__mdt
            WHERE RecordType__c = :recordTypeName];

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

        List<RecordType_Category_SubCategory_Map__mdt> subCatMaps = [SELECT SubCategory__r.Full_Sub_Category_Name__c
            FROM RecordType_Category_SubCategory_Map__mdt
            WHERE RecordType__c = :recordTypeName
            AND Category__r.MasterLabel = :categoryValue];

        for (RecordType_Category_SubCategory_Map__mdt subMap : subCatMaps) {
            if (subMap.SubCategory__r.Full_Sub_Category_Name__c != null) {
                options.add(new SelectOption(subMap.SubCategory__r.Full_Sub_Category_Name__c, subMap.SubCategory__r.Full_Sub_Category_Name__c));
                isSubCategoryExist = true;
            }
        }
        return options;
    } 

    public class CaseDetail {
        public CaseDetail() {
            category = '';
            subCategory = '';
            otherCategory = '';
            subject = '';
            description = '';
            studentDetail = '';
            caseId = '';
        }
        public String category {get;set;}
        public String subCategory {get;set;}
        public String otherCategory {get;set;}
        public String subject {get;set;}
        public String description {get;set;}
        public String studentDetail {get;set;}
        public String caseId {get;set;}
    }
}