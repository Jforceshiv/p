/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 04-10-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class MyCasesPageController {
    
    // public static String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Ticketing Tool').getRecordTypeId();
    
    // Instance variables
    public Id objectId;
    public String objectType;
    public String errorMsg {get;set;}
    public CaseDetail caseWrapper { get; set; }
    public Id selectedCaseId { get; set; }
    public List<CaseDetail> caseList { get; set; }
    public String caseFilterType {get;set;}
    public List<CaseComment> comments { get; set; }
    public String vfParam {get; set;}
    public String ticket {get; set;}
    public String schoolColorCode {get; set;}
    public String categoryValue { get;set; }
    public Boolean isConfirmed { get; set; }
    public Boolean isVIT {get;set;}
    
    public MyCasesPageController() {
        caseWrapper = new CaseDetail();
        caseFilterType = 'Open';
        comments = new List<CaseComment>();
        selectedCaseId = null;
        errorMsg = '';
        ticket = '';
        schoolColorCode = '#000000'; // Default color code, can be set based on the school or context
        categoryValue = '';
        isConfirmed = false;
        isVIT = false;
    }
    
    // Getter and setter for objectId
    public Id getObjectId() {
        return objectId;
    }
    
    public void setObjectId(Id objectId) {
        this.objectId = objectId;
        if(String.isNotBlank(this.objectId)) {
            queryRecordData();
        }
    }
    
    //  for objectType
    public String getObjectType() {
        return objectType;
    }
    
    public void setObjectType(String objectType) {
        this.objectType = objectType;
    }
    
    public void setSelectedCase() {
        selectedCaseId = ApexPages.currentPage().getParameters().get('caseId');
        System.debug('Updated Case Id: ' + selectedCaseId);
    }
    
    public void queryRecordData() {
        Id recordID = getObjectId();
        ticket = getCaseRecordType(recordID);
        if(String.isBlank(ticket)) {
            errorMsg = 'Record Type not found for the selected record.';
            return;
        }
        List<Case> caseDetails = new List<Case>();
        if(caseFilterType == 'Open') {
            caseDetails = [SELECT Id,CaseNumber,Subject,Status,CreatedDate,RecordTypeId,AccountId,ClosedDate,Description,Expected_Close_Date__c,Escalation_Level__c,Lead_Category__c,Lead_Sub_Category__c,Student_Category_Other_Reason__c,Student_Status__c
                            FROM Case 
                            WHERE (RecordTypeId =: ticket) AND (AccountId =: recordID OR Lead__c =: recordID) AND Status!='Closed'
                            ORDER BY CreatedDate DESC];
        } else if(caseFilterType == 'Close') {
            caseDetails = [SELECT Id,CaseNumber,Subject,Status,CreatedDate,RecordTypeId,AccountId,ClosedDate,Description,Expected_Close_Date__c,Escalation_Level__c,Lead_Category__c,Lead_Sub_Category__c,Student_Category_Other_Reason__c,Student_Status__c
                            FROM Case 
                            WHERE (RecordTypeId =: ticket) AND (AccountId =: recordID OR Lead__c =: recordID) AND Status='Closed'
                            ORDER BY CreatedDate DESC];
        }
        
        System.debug('caseList : ' + caseDetails);
        setCaseData(caseDetails);
    }
    
    private String getCaseRecordType(Id recordId) {
        String objectType = recordId.getSObjectType().getDescribe().getName();
        System.debug('Object Type: ' + objectType);
        String recordTypeName = '';
        String recordTypeId = '';
        if(objectType == 'Account') {
            List<Account> accountList = [SELECT Id,School__r.Case_Record_Type__c,School__r.Brand_Color__c,PersonEmail,Admission_Status__c FROM Account WHERE Id = :recordId LIMIT 1];
            recordTypeName = accountList.isEmpty() ? null : accountList[0].School__r.Case_Record_Type__c;
            schoolColorCode = accountList.isEmpty() ? '#000000' : accountList[0].School__r.Brand_Color__c;
            isConfirmed = !accountList.isEmpty() && accountList[0].Admission_Status__c == 'Confirmed' ? true : false;
        } else {
            List<Lead> leadList = [SELECT Id, School__r.Case_Record_Type__c, School__r.Brand_Color__c,Email FROM Lead WHERE Id = :recordId LIMIT 1];
            recordTypeName = leadList.isEmpty() ? null : leadList[0].School__r.Case_Record_Type__c;
            schoolColorCode = leadList.isEmpty() ? '#000000' : leadList[0].School__r.Brand_Color__c;
        }
        if(String.isNotBlank(recordTypeName)) {
            recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
            isVIT = recordTypeName == 'VIT Case';
        }
        return recordTypeId;
    }
    
    private void setCaseData(List<Case> caseRecords) {
        caseList = new List<CaseDetail>();
        for (Case obj : caseRecords) {
            CaseDetail objWrapper = new CaseDetail();
            objWrapper.caseId = obj.Id;
            objWrapper.createdDate = obj.CreatedDate;
            objWrapper.expectedCloseDate = obj.Expected_Close_Date__c;
            objWrapper.status = obj.Student_Status__c;
            objWrapper.subject = obj.Subject;
            objWrapper.caseNumber = obj.CaseNumber;
            objWrapper.closedDate = obj.ClosedDate;
            objWrapper.category = obj.Lead_Category__c;
            objWrapper.subCategory = obj.Lead_Sub_Category__c;
            objWrapper.otherCategory = obj.Student_Category_Other_Reason__c;
            objWrapper.description = obj.Description;
            objWrapper.escalateButtonVisibility = obj.Expected_Close_Date__c < System.today() && (obj.Escalation_Level__c < 4 || obj.Escalation_Level__c == null) ? 'block' : 'none';
            objWrapper.escalationLevel = obj.Escalation_Level__c+'';
            caseList.add(objWrapper);
        }
    }
    
    /**
     * @description  :::Get subcategories for case creation
     * @author @Ravi | 10-02-2024
     * @return List<SelectOption>
     **/
    public List<SelectOption> getSubCategories() {
        List<SelectOption> options = new List<SelectOption>();
        if(categoryValue == 'Need More Information') {
            options.add(new SelectOption('', '--None--'));
            options.add(new SelectOption('Regarding Program', 'Regarding Program'));
            options.add(new SelectOption('Regarding Exams','Regarding Exams'));
            options.add(new SelectOption('Regarding Eligibility and Admission Process', 'Regarding Eligibility and Admission Process'));
            options.add(new SelectOption('Regarding Loan Options and Fees', 'Regarding Loan Options and Fees'));
            options.add(new SelectOption('Brochure', 'Brochure'));
            options.add(new SelectOption('Curriculum', 'Curriculum'));
            options.add(new SelectOption('Reasons other than the above', 'Reasons other than the above'));
        } else if(categoryValue == 'Personal Details Change') {
            options.add(new SelectOption('', '--None--'));
            if(isVIT) {
                options.add(new SelectOption('DEB ID Issues', 'DEB ID Issues'));
                options.add(new SelectOption('ABC ID Issues', 'ABC ID Issues'));
                options.add(new SelectOption('Specialization change', 'Specialization change'));
            }
            options.add(new SelectOption('Name Change', 'Name Change'));
            options.add(new SelectOption('Mobile No Change', 'Mobile No Change'));
            options.add(new SelectOption('Email ID Change', 'Email ID Change'));
            options.add(new SelectOption('DOB Change', 'DOB Change'));
            options.add(new SelectOption('Batch change', 'Batch change'));
        }
        return options;
    }
    
    public List<SelectOption> getSearchList() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('Open', 'My Open Tickets'));
        options.add(new SelectOption('Close', 'My Closed Tickets'));
        return options;
    }
    
    /**
     * @description   ::::::: Get categories for case creation
     * @author @Ravi | 10-02-2024
     * @return List<SelectOption>
     **/
    public List<SelectOption> getCategories() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('', '--None--'));
        options.add(new SelectOption('Need More Information', 'Need More Information'));
        options.add(new SelectOption('Personal Details Change', 'Personal Details Change'));
        options.add(new SelectOption('Ask to Call Back', 'Ask to Call Back'));
        options.add(new SelectOption('Counsellor Verification', 'Counsellor Verification'));
        options.add(new SelectOption('DND', 'DND'));
        options.add(new SelectOption('Others', 'Others'));
        return options;
    }
    
    
    /**
     * @description
     * @author @BK | 02-06-2025
     **/
    public void insertCase() {
        errorMsg = '';
        System.debug('objLead---' + objectId);
        Case c = validateStudent(objectId);
        if (c == null) {
            errorMsg = 'Record Details Not Found';
            return;
        }
        try {
            createCase(c);
        } catch (Exception e) {
            errorMsg = 'Internal Error Occured, Kindly try again Later';
            System.debug('Error-->' + e.getMessage());
        }
    }
    
    /**
     * @description
     * @author @BK | 02-06-2025
     * @param objectId
     * @return Case
     **/
    public Case validateStudent(Id objectId) {
        Case c = new Case();
        if(getObjectType() == 'Lead') {
            List<Lead> leadLst = [SELECT Id, Name, MobilePhone, Email, Service_Provider__c, Service_Provider__r.OwnerId, Service_Provider__r.RecordType.Name FROM Lead WHERE Id=:objectId LIMIT 1];
            if(leadLst.isEmpty()) {
                return null;
            }
            System.debug(leadLst[0].Id);
            if(leadLst[0].Service_Provider__c != null) {
                c.OwnerId = getOwnerId(leadLst[0].Service_Provider__c, leadLst[0].Service_Provider__r.RecordType.Name);
                c.OwnerId = c.OwnerId == null ? leadLst[0].Service_Provider__r.OwnerId : c.OwnerId;
            }
            c.Lead__c = leadLst[0].Id;
            c.SuppliedEmail = leadLst[0].Email;
            c.SuppliedName = leadLst[0].Name;
            System.debug('Case Object ==>'+c);
        } else if(getObjectType() == 'Account') {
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
    
    private void createCase(Case c) {
        try {
            System.debug('objLead---' + objectId + ' query type' + caseWrapper.queryType + 'category' + caseWrapper.category);
            c.Lead_Category__c = caseWrapper.category;
            c.Lead_Sub_Category__c = caseWrapper.subCategory;
            c.Subject = caseWrapper.subject;
            c.Student_Category_Other_Reason__c = caseWrapper.otherCategory;
            c.Description = caseWrapper.description;
            c.RecordTypeId = ticket;
            c.Expected_Close_Date__c = getExpectedCloseDays();
            c.Origin = 'Web';
            c.Student_Status__c = 'Open';
            c.Original_Case_Owner__c = c.OwnerId;
            c.Original_Expected_Close_Date__c = c.Expected_Close_Date__c;
            System.debug('Case record object' + c);
            insert c;
            
            caseWrapper.caseId = c.Id;
            List<CaseTeamRole> lstRoles = [SELECT Id,Name FROM CaseTeamRole WHERE Name = 'Editor'];
            if(!lstRoles.isEmpty() && c.OwnerId != null) {
                CaseTeamMember obj = new CaseTeamMember(ParentId = c.Id, MemberId = c.OwnerId, TeamRoleId = lstRoles[0].Id);
                insert obj;
            }
            
            System.debug('case record'+ c.Id);
        } catch (Exception e) {
            errorMsg = 'Case Created error message: ' + e.getMessage();
            System.debug('Case Created error message: ' + e.getMessage());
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
    
    public  void escalateTicket(String caseId){
        System.debug('caseId123 '+caseId);
        Case c = [SELECT Id, Escalated_Date__c, Escalation_Level__c, Expected_Close_Date__c, IsEscalated FROM Case WHERE Id = :caseId];
        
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
            else if(level == 3){
                c.Escalation_Level__c = 4;
            }
            c.Expected_Close_Date__c = getExpectedCloseDays();
            c.Escalated_Date__c = System.today();
            c.IsEscalated = true;
            update c;
        }
    }
    
    /**
     * @description If tomorrow or day after tomorrow is Sunday, set Expected_Close_Date__c to 3 days from today, else 2 days
     * @author @BK | 16-07-2025
     * @return Date
     **/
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
    
    public PageReference doActionFunction(){
        // Do Something...
        System.debug('vfParam : ' + vfParam);
        escalateTicket(vfParam);
        return null;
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
        
    }
}