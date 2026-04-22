/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 05-21-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD')
public without sharing class ApplicationFormPreviewController {
    public String recordId {get;set;}
    public CandidateApplicationWrapper objCandidateApplication {get;set;}
    public AdditionalDetail objAdditionalDetail {get;set;}
    public Batch__c objBatch {get;set;}
    public List<WorkExpWrapper> lstWkWrapper {get;set;}
    public Map<Id, DocumentDetails> mapOfDocLinkIdVsDocRelated {get;set;}
    public Map<Id, DocumentDetails> mapOfScholrshipNameVsDocRelated {get;set;}
    public Map<String, String> parentFieldLabels { get; set; }

    public ApplicationFormPreviewController() {
        recordId = ApexPages.currentPage().getParameters().get('id');
        objCandidateApplication = new CandidateApplicationWrapper();
        objAdditionalDetail = new AdditionalDetail();
        lstWkWrapper = new List<WorkExpWrapper>();
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocumentDetails>();
        mapOfScholrshipNameVsDocRelated = new Map<Id, DocumentDetails>();
        parentFieldLabels = new Map<String, string>();
        
        if (String.isNotBlank(recordId) ) {
            getRecordDetails(recordId);
        }
        if (String.isNotBlank(objCandidateApplication.batchId) ) {
            objBatch = getBatchDetails(objCandidateApplication.batchId);
        }
    }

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
            }
        } else {
            objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForLead(lstLead[0]);
        }
        if (String.isNotBlank(objCandidateApplication.objectType)) {
            getWorkExperienceDetails(objCandidateApplication.recordId);
            getDocumentDetails(objCandidateApplication.programId);
            getDocumentList();
            getScholarshipDetails(objCandidateApplication.programId);
            getScholarshipApplication();
            if (String.isNotBlank(objCandidateApplication.programShortName)) {
                Set<String> setOfProgramName = new Set<String>(label.Show_Mathematical_Background_Field.split(';'));
                objAdditionalDetail.showMathemathicalBackgroundField = setOfProgramName.contains(objCandidateApplication.programShortName);
            }
            String relationValue = String.isBlank(objCandidateApplication.relationshipType) ? 'Parent' : 
            objCandidateApplication.relationshipType == 'Parent' ? 'Father' : objCandidateApplication.relationshipType;

            // Define your field types and calculate labels
            List<String> fieldTypes = new List<String>{'Occupation', 'Annual Income', 'Mobile/Contact No.', 'Mail Id'};
            for(String fieldType : fieldTypes) {
                parentFieldLabels.put(fieldType, relationValue + '\'s  ' + fieldType + ':');
            }
        }
    }

    public void getWorkExperienceDetails(String recordId) {
        String wkQuery = 'SELECT Id, Currently_Working__c, Job_Function__c, Job_Title__c, Company_Name__c, Salary__c, Work_Experience_In_Month__c FROM Work_Experience__c';
        if (objCandidateApplication.objectType == 'Lead') {
            wkQuery = wkQuery + ' WHERE Lead__c = :recordId';
        } else {
            wkQuery = wkQuery + ' WHERE Account__c = :recordId';
        }
        Integer noOfWk = 0;
        for (Work_Experience__c objWk : Database.query(wkQuery)) {
            objAdditionalDetail.doYouHaveWorkExp = 'Yes';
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
    * @param programId 
    **/
    public void getDocumentDetails(Id programId) {
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Max_File_Size__c, Accepted_Format__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Eligible_Documents__r.Document_Description__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId 	]) {
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objDocPro.Id;
            documentDetails.documentTitle = objDocPro.Eligible_Documents__r.Document_Name__c;
            mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, documentDetails);
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-19-2024 
    **/
    public void getDocumentList() {
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved', 'Document Initial Approval Granted', 'Document Final Approval Granted'};
        String documentQuery = 'SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Status__c, Reason__c FROM Document__c';
        if (objCandidateApplication.objectType == 'Lead') {
            documentQuery = documentQuery + ' WHERE Lead__c = :recordId';
        } else {
            documentQuery = documentQuery + ' WHERE Account__c = :recordId';
        }
        for (Document__c objDoc : Database.query(documentQuery)) {
            if (mapOfDocLinkIdVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                DocumentDetails documentDetails = mapOfDocLinkIdVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                documentDetails.docUrl = objDoc.Document_Url__c;
                 mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, documentDetails);
            }
        }
    }

    public void getScholarshipDetails(Id programId) {

        for (Program_Scholarship__c objScholarship : [SELECT Id, Discount__c, Scholarship_Description__c, Scholarship_Disclaimer__c, Scholarship_Name__c, Accepted_Format__c FROM Program_Scholarship__c WHERE Program__c = :programId AND Is_Active__c = true]) {
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objScholarship.Id;
            documentDetails.documentTitle = objScholarship.Scholarship_Name__c + ' ('+objScholarship.Discount__c+'% scholarship)';
            documentDetails.documentDescription = objScholarship.Scholarship_Disclaimer__c;
            mapOfScholrshipNameVsDocRelated.put(objScholarship.Id, documentDetails);
        }
    }

    public void getScholarshipApplication() {
        String schApplicationQuery = 'SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__r.Accepted_Format__c, Program_Scholarship__r.Document_Required__c ,Program_Scholarship__c, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Program_Scholarship__r.Scholarship_Description__c, Program_Scholarship__r.Scholarship_Disclaimer__c, Program_Scholarship__r.Scholarship_Name__c, Reason__c   FROM Scholarship_Application__c WHERE Scholarship_Status__c != \'Withdrawn\' AND Program_Scholarship__r.Is_University_Rebate__c = false';
        if (objCandidateApplication.objectType == 'Lead') {
            schApplicationQuery = schApplicationQuery + ' AND Lead__c = :recordId';
        } else {
            schApplicationQuery = schApplicationQuery + ' AND Account__c = :recordId';
        }
        for (Scholarship_Application__c objSchApplication : Database.query(schApplicationQuery)) {
            if (mapOfScholrshipNameVsDocRelated.containsKey(objSchApplication.Program_Scholarship__c)) {
                objAdditionalDetail.scholarshipApplied = 'Yes';
                DocumentDetails documentDetails = mapOfScholrshipNameVsDocRelated.get(objSchApplication.Program_Scholarship__c);
                documentDetails.docUrl = objSchApplication.Scholarship_Status__c == 'Withdrawn' ? '' : objSchApplication.Document_Url__c;
                documentDetails.scholarshipApplied = true;
                mapOfScholrshipNameVsDocRelated.put(objSchApplication.Program_Scholarship__c, documentDetails);
            }
        }
    }

    public WorkExpWrapper getWkWrapper(String title, String value) {
        WorkExpWrapper workExpWrapper = new WorkExpWrapper();
        workExpWrapper.title = title;
        workExpWrapper.value = value;
        return workExpWrapper;
    }

    public Batch__c getBatchDetails(Id batchId) {
        List<Batch__c> lstBatch = [ SELECT Id, Terms_Disclaimer__c, Batch_Disclaimer__c,Document_Disclaimer__c FROM Batch__c WHERE Id = :batchId  LIMIT 1];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }

    public class AdditionalDetail {
        public String doYouHaveWorkExp {get;set;}
        public String scholarshipApplied {get;set;}
        public Boolean showMathemathicalBackgroundField {get;set;}
        public String linkedinLinkWithBreak {get;set;}
        public AdditionalDetail(){
            this.doYouHaveWorkExp = 'No';
            this.scholarshipApplied = 'No';
            this.showMathemathicalBackgroundField = false;
            this.linkedinLinkWithBreak = '';
        }
    }

    public class WorkExpWrapper {
        public String title {get;set;}
        public String value {get;set;}
    }

    public class DocumentDetails {
        public Id documentLinkId {get;set;}
        public string documentTitle {get;set;}
        public string documentDescription {get;set;}
        public String docUrl {get;set;}
        public Boolean scholarshipApplied {get;set;}
        public DocumentDetails() {
            this.docUrl = '';
            this.scholarshipApplied = false;
        }
    }
}