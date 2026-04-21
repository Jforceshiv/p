/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 04-10-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class CreateCasePageController {
    
    public Id caseId;
    public CaseWrapper caseWrapper { get; set; }
    public CaseCommentDetail objComment {get;set;}
    public String errorMsg {get;set;}
    public Boolean isEscalatable {get;set;}
    
    public CreateCasePageController() {
        caseWrapper = new CaseWrapper();
        objComment = new CaseCommentDetail();
        errorMsg = '';
        isEscalatable = false;
    }
    
    public Id getCaseId() {
        return caseId;
    }
    
    public void setCaseId(Id caseId) {
        this.caseId = caseId;
        if(String.isNotBlank(this.caseId)) {
            System.debug('caseId set to: ' + this.caseId);
            queryCaseData(this.caseId);
        }
    }
    
    public void queryCaseData(Id recordID) {
        List<Case> caseRecords = [SELECT CaseNumber, Subject ,Description ,Lead_Category__c, Lead_Sub_Category__c, Student_Category_Other_Reason__c, CreatedDate, Student_Status__c, Expected_Close_Date__c, Escalation_Level__c,ClosedDate,RecordType.Name FROM Case WHERE Id = :recordID LIMIT 1];
        if(!caseRecords.isEmpty()) {
            Case c = caseRecords[0];
            System.debug('case_details'+c.CaseNumber+' '+c.CreatedDate+' '+c.closedDate);
            
            caseWrapper.caseId = c.Id;
            caseWrapper.caseNumber = c.CaseNumber;
            caseWrapper.subject = c.Subject;
            caseWrapper.description = c.Description;
            caseWrapper.category = c.Lead_Category__c;
            caseWrapper.subCategory = c.Lead_Sub_Category__c;
            caseWrapper.otherCategory = c.Student_Category_Other_Reason__c;
            caseWrapper.Status = c.Student_Status__c;
            caseWrapper.createdDate = c.CreatedDate;
            caseWrapper.expectedCloseDate = c.Expected_Close_Date__c;
            caseWrapper.isOpen = c.Student_Status__c != 'Closed' ? true : false;
            caseWrapper.isCaseCreated = true;
            caseWrapper.closedDate = c.ClosedDate;
            caseWrapper.escalationLevel = c.Escalation_Level__c;
            isEscalatable = (c.Student_Status__c != 'Closed' && c.Expected_Close_Date__c < System.today() && (c.Escalation_Level__c < 3 || c.Escalation_Level__c == null) ? true : false);
        }
    }
    
    public void addCaseComment() {
        errorMsg = '';
        System.debug('actionType ==>'+objComment.actionType);
        if(String.isBlank(objComment.comment) || String.isBlank(objComment.actionType)) {
            errorMsg = 'Comment cannot be blank';
            return;
        }
        
        try {
            insertComment();
            if(objComment.actionType == 'CloseTicket') {
                closeTicket();
            } else if(objComment.actionType == 'ReOpen'){
                reOpenTicket();
            }
        } catch (Exception e) {
            errorMsg = 'Internal Error Occured - ' + e.getMessage();
            System.debug('Error ==>'+e.getMessage());
            System.debug('Error ==>'+e.getLineNumber());
        }
    }
    
    /**
     * @description
     * @author @Ravi | 10-02-2024
     **/
    public void insertComment() {
        CaseComment comm = new CaseComment();
        comm.CommentBody = objComment.comment;
        comm.ParentId = getCaseId();
        comm.IsPublished = true;
        insert comm;
        
        // update status to response recieved
        if(objComment.actionType == 'AddComment') {
            Case c = [SELECT Status,OwnerId,Recent_Comment__c,Id FROM Case WHERE Id = :caseId];
            if(c.Status != 'Closed') {
                c.Status = 'Response Received';
                c.Recent_Comment__c = objComment.comment;
                update c;
                
                Map<String, Object> params = new Map<String, Object>();
                params.put('RecordId', c.Id);
                
                // Invoke the flow
                Flow.Interview.Case_Ticketing_Tool_Notify_Case_Owner_of_New_Comment flow1 = new Flow.Interview.Case_Ticketing_Tool_Notify_Case_Owner_of_New_Comment(params);
                flow1.start();
            }
        }
    }
    
    /**
     * @description
     * @author @Ravi | 23--10--2024
     **/
    public void reOpenTicket() {
        Case c = new Case();
        c.id = getCaseId();
        c.Status = 'Re-Open';
        c.Reason_for_Re_Opening_Case__c = objComment.reasonForReOpen;
        
        if(String.isNotBlank(objComment.reasonForReOpen) && objComment.reasonForReOpen == 'Not happy with the resolution') {
            escalateCaseWithoutDateCheck(c);
        }
        
        update c;
    }
    
    public void escalateTicket(){
        Id caseId = getCaseId();
        Case c = [SELECT Id, Escalated_Date__c, Escalation_Level__c, Expected_Close_Date__c, IsEscalated FROM Case WHERE Id = :caseId];
        if(c.Expected_Close_Date__c < System.today()){
            performEscalation(c);
        }
    }
    public void escalateCaseWithoutDateCheck(Case c){
        System.debug('escalateCaseWithoutDateCheck called for Case Id: ' + c.Id);
        performEscalation(c);
    }
    private void performEscalation(Case c){
        Integer level = c.Escalation_Level__c != null ? Integer.valueOf(c.Escalation_Level__c) : 0;
        System.debug('Current escalation level: ' + level);
        if(level == 0){
            c.Escalation_Level__c = 1;
        }
        else if(level == 1){
            c.Escalation_Level__c = 2;
        }
        else if(level == 2){
            c.Escalation_Level__c = 3;
        }
        
        c.Expected_Close_Date__c = getExpectedCloseDays();
        c.Escalated_Date__c = System.today();
        c.IsEscalated = true;
        update c;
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
    
    /**
     * @description
     * @author @Ravi | 10-02-2024
     **/
    public void closeTicket() {
        Case c = new Case(  id = getCaseId(), Status = 'Closed');
        update c;
    }
    
    public class CaseWrapper {
        public string actionType { get; set; }
        public Id caseId { get; set; }
        public String caseNumber { get; set; }
        public String queryType { get; set; }
        public String category { get; set; }
        public String subCategory { get; set; }
        public String otherCategory {get;set;}
        public String subject { get; set; }
        public String description { get; set; }
        public Boolean attachFiles { get; set; }
        public Boolean isCaseCreated { get; set; }
        public String comment { get; set; }
        public Decimal escalationLevel { get; set; }
        public String searchKeyword { get; set; }
        public DateTime createdDate { get; set; }
        public Date expectedCloseDate { get; set; }
        public String Status { get; set; }
        public Boolean isCommentsAvailble { get; set; }
        public Boolean isAttachmentsAvailble { get; set; }
        public Boolean isCallsAvailable { get; set; }
        public DateTime ClosedDate { get; set; }
        // public Boolean isClosed { get; set; }
        public Boolean isOpen { get; set; }
        public Boolean isFeedback {get;set;}
        
        // Constructor to initialize default values
        public CaseWrapper() {
            this.queryType = '';
            this.category = '';
            this.subCategory = '';
            this.otherCategory = '';
            this.subject = '';
            this.description = '';
            this.attachFiles = false;
            this.isCaseCreated = false;
            this.comment = '';
            this.escalationLevel = 0;
            this.searchKeyword = '';
            this.isCommentsAvailble = false;
            this.isAttachmentsAvailble =false;
            this.isCallsAvailable = false;
            // this.isClosed = false;
            this.isOpen = false;
            this.isFeedback = false;
        }
    }
    
    public class CaseCommentDetail {
        public CaseCommentDetail() {
            this.comment = '';
            this.actionType = 'AddComment';
            this.isAttachment = false;
            this.reasonForReOpen = '';
        }
        
        public String comment {get;set;}
        public Boolean isAttachment {get;set;}
        public String actionType {get;set;}
        public String reasonForReOpen {get;set;}
    }
}