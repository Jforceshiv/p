/**
 * @description       : Get document details for document verfication
 * @author            : Hrithik Gupta
 * @group             :
 * @last modified on  : 03-31-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class GetAccountDocumentforVerficationHandler {
    
    @AuraEnabled
    public static List<DocumentsDetails> getDocuments(Id recordId){
        if (recordId==null) {
            return null;
        }
        System.debug('recordId-->'+recordId);
        
        List<DocumentsDetails> lstDocumentsDetails=new List<DocumentsDetails>();
        
        try {
            List<Document__c> lstDocument=[SELECT ID,Document_Name__c,Document_Url__c,Status__c,Account__r.School__r.Name,Account__r.GPA_Conservation__c,Account__r.Is_DEB_Verified__c,Account__r.Batch__r.Document_Verification_Level__c,Is_Mandatory__c,
                                            Reason__c,Type_of_Document__c,Document_Discussion_Log__c,Document_Source__c,Photo_Matching_Percentages__c, Account__r.Provisional_Admission__c, 
                                            Provisional_Status__c, Program_Eligible_Documents__r.Is_Provisional_Option_Available__c, Program_Eligible_Documents__c FROM Document__c WHERE Account__c=:recordId AND Document_Name__c != 'Program Verification Image' AND Program_Eligible_Documents__r.Is_Additional_Document__c = false];
            
            for(Document__c document:lstDocument){
                DocumentsDetails documentsDetails=new DocumentsDetails();
                documentsDetails.documentId=document.Id;
                documentsDetails.documentName=document.Document_Name__c;
                documentsDetails.documentUrl=document.Document_Url__c;
                String status = document.Status__c;
                if ( status == 'Document Submitted' || status == 'Document Re-Submitted' || status == 'Document Created') {
                    documentsDetails.documentStatus = 'Submitted';
                } else {
                    documentsDetails.documentStatus = status;
                }
                documentsDetails.documentType = 'General-Document';
                documentsDetails.school = document.Account__r.School__r.Name;
                documentsDetails.gPA = document.Account__r.GPA_Conservation__c;
                documentsDetails.isDEBVerified = document.Account__r.Is_DEB_Verified__c;
                documentsDetails.levelOfVerification = document.Account__r.Batch__r.Document_Verification_Level__c;
                documentsDetails.isMandatory = document.Is_Mandatory__c;
                documentsDetails.reason = document.Reason__c;
                documentsDetails.typeofDocument = document.Type_of_Document__c;
                documentsDetails.discussionLog = document.Document_Discussion_Log__c;
                documentsDetails.documentSource = document.Document_Source__c;
                documentsDetails.photoMatchingPercentages = document.Photo_Matching_Percentages__c;
                documentsDetails.isProvisionalApplicable = document.Program_Eligible_Documents__c != null && document.Program_Eligible_Documents__r.Is_Provisional_Option_Available__c;
                documentsDetails.provisionalDocumentStatus = document.Provisional_Status__c;
                documentsDetails.isProvisionalTaken = document.Account__r.Provisional_Admission__c;
                lstDocumentsDetails.add(documentsDetails);
            }
            List<Scholarship_Application__c> lstScholarshipApplication=[SELECT Id, Document_Url__c, Scholarship_Name__c,Scholarship_Status__c,Account__r.School__r.Name,Scholarship_Discussion_Log__c,Reason__c,Document_Source__c
                                                                        FROM Scholarship_Application__c WHERE Account__c=:recordId AND Scholarship_Status__c != 'Withdrawn' AND Program_Scholarship__r.Is_University_Rebate__c = false];
            if(!(lstScholarshipApplication.isEmpty())){
                for (Scholarship_Application__c scholarshipApplication : lstScholarshipApplication) {
                    DocumentsDetails documentsDetails=new DocumentsDetails();
                    documentsDetails.documentId=scholarshipApplication.Id;
                    documentsDetails.documentName=scholarshipApplication.Scholarship_Name__c;
                    documentsDetails.documentUrl=scholarshipApplication.Document_Url__c;
                    documentsDetails.documentStatus = mapDocumentStatusToScholarship(scholarshipApplication.Scholarship_Status__c);
                    documentsDetails.documentType = 'Scholarship-Document';
                    documentsDetails.documentSource = scholarshipApplication.Document_Source__c;
                    documentsDetails.school = scholarshipApplication.Account__r.School__r.Name;
                    documentsDetails.isMandatory = true;
                    documentsDetails.reason = scholarshipApplication.Reason__c;
                    documentsDetails.discussionLog = scholarshipApplication.Scholarship_Discussion_Log__c;
                    lstDocumentsDetails.add(documentsDetails);
                }
            }
            
            System.debug('lstDocumentsDetails.size()-->'+lstDocumentsDetails.size());
            System.debug('lstDocumentsDetails-->'+ lstDocumentsDetails);
            return lstDocumentsDetails;
        } catch (Exception e) {
            System.debug(e.getMessage());
            return null;
        }
    }
    
    /**
     * @description Get the details for Document section and update the details
     * @author Hrithik Gupta | 08-23-2024
     * @param recordId
     * @return Document__c
     **/
    // @AuraEnabled
    // public static DocumentDetail getDocumentRecord(Id recordId,String documentType){
        //     if (recordId==null) {
            //         return null;
        //     }
        //     try {
            //         DocumentDetail documentDetail = new DocumentDetail();
            //         System.debug('Document Type --->' + documentType);
            //         if(documentType == 'General-Document'){
                //             Document__c document=[SELECT Id,Document_Name__c,Document_Url__c,Reason__c,Status__c,Account__r.School__r.Name,Type_of_Document__c,Document_Discussion_Log__c,Photo_Matching_Percentages__c, Document_Source__c,Is_Mandatory__c 
    //                                     FROM Document__c WHERE Id=:recordId];
                //             documentDetail.documentId=document.Id;
                //             documentDetail.documentName=document.Document_Name__c;
                //             documentDetail.documentUrl=document.Document_Url__c;
                //             documentDetail.documentStatus=document.Status__c;
                //             documentDetail.reason=document.Reason__c;
                //             documentDetail.typeofDocument=document.Type_of_Document__c;
                //             documentDetail.photoMatchingPercentages = document.Photo_Matching_Percentages__c;
                //             documentDetail.discussionLog=document.Document_Discussion_Log__c;
                //             documentDetail.documentSource = document.Document_Source__c;
                //             documentDetail.documentIsMandatory = document.Is_Mandatory__c;
                //             System.debug('documentDetail-->'+documentDetail);
                //             return documentDetail;
            //         }else if(documentType == 'Scholarship-Document'){
                //             Scholarship_Application__c scholarshipApplication=[SELECT Id, Document_Url__c, Scholarship_Name__c,Scholarship_Status__c,Reason__c,Account__r.School__r.Name,Scholarship_Discussion_Log__c 
    //                                                                 FROM Scholarship_Application__c WHERE Id=:recordId AND Program_Scholarship__r.Is_University_Rebate__c = false];
                //             System.debug('record details-->'+scholarshipApplication);
                //             documentDetail.documentId=scholarshipApplication.Id;
                //             documentDetail.documentName=scholarshipApplication.Scholarship_Name__c;
                //             documentDetail.documentUrl=scholarshipApplication.Document_Url__c;
                //             documentDetail.documentStatus = mapDocumentStatusToScholarship(scholarshipApplication.Scholarship_Status__c);
                //             documentDetail.reason=scholarshipApplication.Reason__c;
                //             documentDetail.discussionLog=scholarshipApplication.Scholarship_Discussion_Log__c;
                //             documentDetail.documentSource = '';
                //             documentDetail.documentIsMandatory = true;
                //             System.debug('documentDetail-->'+documentDetail);
                //             return documentDetail;
            //         }
            
            //         return null;
        //     }
        //     catch (Exception e) {
            //         System.debug(e.getMessage());
            //         return null;
        //     }
    // }
    
    /**
     * @description Update the document Status and reason
     * @author Hrithik Gupta | 08-23-2024
     * @param document
     **/
    // @AuraEnabled
    // public static String updateDocumentDetails(DocumentDetail documentDetail){
        //     System.debug('documentDetail-->'+documentDetail);
        //     Account account = new Account();
        //     String message;
        //     if(documentDetail.documentId == null){
            //     return'Document not found';
        //     }
        //     try {
            //         if (documentDetail.documentType == 'General-Document') {
                //             Document__c document = new Document__c();
                //             document.Id = documentDetail.documentId;
                //             document.Status__c = documentDetail.documentStatus;
                //             if(documentDetail.documentStatus.contains('Query')){
                    //                 document.Document_Discussion_Log__c =documentDetail.reason + ' | ' + System.now().format('d MMM, yyyy hh:mm a') + ' | ' + UserInfo.getName() +
                    //                                                         (String.isNotBlank(documentDetail.discussionLog) ? ' |  \n' + documentDetail.discussionLog : '');
                //             }else{
                    //                 document.Reason__c = documentDetail.reason;
                //             }
                //             if(documentDetail.documentStatus.contains('Query') || (documentDetail.admissionCounsellor != null && documentDetail.admissionCounsellor != '')){
                    //                 document.Admission_Counsellor__c = documentDetail.admissionCounsellor;
                    //                 Document__c doc = [SELECT Account__c,Account__r.Query_Raised__c,Admission_Counsellor__c FROM Document__c WHERE Id=:documentDetail.documentId];
                    //                 account.Id = doc.Account__c;
                    //                 account .Admission_Counsellor__c = documentDetail.admissionCounsellor;
                    //                 account.Query_Raised__c = doc.Account__r.Query_Raised__c;
                //             }
                //             update document;
                //             System.debug('document-->'+document);
            //         }else if(documentDetail.documentType == 'Scholarship-Document'){
                //             Scholarship_Application__c scholarshipApplication = new Scholarship_Application__c();
                //             scholarshipApplication.Id = documentDetail.documentId;
                //             switch on documentDetail.documentStatus {
                    //                 when 'Document Submitted' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Applied';
                    //                 }
                    //                 when 'Document Created' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Applied';
                    //                 }
                    //                 when 'Document Approved' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Approved';
                    //                 }
                    //                 when 'Document Rejected by L1' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Rejected by L1';
                    //                 }
                    //                  when 'Document Rejected by L2' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Rejected by L2';
                    //                 }
                    //                 when 'Document Not Eligible'{
                        //                     scholarshipApplication.Scholarship_Status__c = 'Not Eligible';
                    //                 }
                    //                 when 'Document Initial Approval Granted' {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Initial Approval Granted';
                    //                 }when else {
                        //                     scholarshipApplication.Scholarship_Status__c = 'Applied';
                    //                 }
                //             }
                //             //scholarshipApplication.Scholarship_Status__c = documentStatus;
                //             if(documentDetail.documentStatus.contains('Query')){
                    //                 scholarshipApplication.Scholarship_Discussion_Log__c = documentDetail.reason + ' | ' + System.now().format('d MMM, yyyy hh:mm a') + ' | ' + UserInfo.getName() +
                    //                                                                         (String.isNotBlank(documentDetail.discussionLog) ? ' |  \n' + documentDetail.discussionLog : '');
                //             }else{
                    //                 scholarshipApplication.Reason__c = documentDetail.reason;
                //             }
                //             if(documentDetail.documentStatus.contains('Query') || (documentDetail.admissionCounsellor != null && documentDetail.admissionCounsellor != '')){
                    //                 scholarshipApplication.Admission_Counsellor__c = documentDetail.admissionCounsellor;
                    //                 Scholarship_Application__c doc = [SELECT Account__c,Account__r.Query_Raised__c,Admission_Counsellor__c FROM Scholarship_Application__c WHERE Id=:documentDetail.documentId];
                    //                 account.Id = doc.Account__c;
                    //                 account .Admission_Counsellor__c = documentDetail.admissionCounsellor;
                    //                 account.Query_Raised__c = doc.Account__r.Query_Raised__c;
                //             }
                //             System.debug('scholarshipApplication-->'+scholarshipApplication);
                //             update scholarshipApplication;
                
            //         }
            //         System.debug('account-->'+account);
            //         if(account != null && account.Id != null){
                //             account.Admission_Counsellor__c = documentDetail.admissionCounsellor != null && documentDetail.admissionCounsellor != '' ? documentDetail.admissionCounsellor : account.Admission_Counsellor__c;
                //             account.Query_Raised__c = documentDetail.documentStatus.contains('Query') ? true : account.Query_Raised__c;
                //             update account;
            //         }
            //         return 'Document Status updated successfully';
            
        //     }catch (Exception e) {
            //         if(e.getMessage().contains('If scholarship is rejected then Reason should be filled.') || e.getMessage().contains('Please provide a reason for rejection.')){
                //             return 'Please provide a reason for rejection';
            //         }else if(e.getMessage().contains('You do not have the required permissions to set the Document Status to Document Approved.') ||
            //          e.getMessage().contains('You do not have the required permissions to set the Status to Approved.')){
                //             return 'You are not authorized to change the document status to Approved.';
            //         }else{
                //             return e.getMessage();
            //         }
        //     }
    // }
    
    /**
     * @description
     * @author Hrithik Gupta | 11-14-2025
     * @param lstDocumentsDetails
     * @return String
     **/
    @AuraEnabled
    public static String updateDocumentsDetails(List<DocumentsDetails> lstDocumentsDetails){
        // Guard: null/empty input
        if (lstDocumentsDetails == null || lstDocumentsDetails.isEmpty()) {
            return 'No documents to update';
        }
        
        System.debug('lstDocumentsDetails-->'+lstDocumentsDetails);
        
        List<Document__c> docsToUpdate = new List<Document__c>();
        List<Scholarship_Application__c> scholarshipsToUpdate = new List<Scholarship_Application__c>();
        List<Account> accountsToUpdate = new List<Account>();
        Map<Id, DocumentsDetails> dtoById = new Map<Id, DocumentsDetails>();
        String admissionCounsellor = '';
        Boolean isQueryRaised  = false;
        
        try {
            for (DocumentsDetails documentsDetails : lstDocumentsDetails) {
                System.debug('Current Document is ' + documentsDetails);
                if (documentsDetails == null || documentsDetails.documentId == null) continue;
                dtoById.put(documentsDetails.documentId, documentsDetails);
                
                if ('Submitted' == documentsDetails.documentStatus || documentsDetails.documentStatus == null || documentsDetails.documentStatus == '') continue;
                
                Boolean isQuery = (documentsDetails.documentStatus != null && documentsDetails.documentStatus.contains('Query'));
                if(documentsDetails.documentStatus == 'Raise Query to L1'){
                    isQueryRaised = true;
                }
                
                if (documentsDetails.documentType == 'General-Document') {
                    // System.debug('Doucument Type is General-Document');
                    Document__c doc = new Document__c();
                    doc.Id = documentsDetails.documentId; // fix: set Id, not a non-existent field
                    doc.Status__c = documentsDetails.documentStatus;
                    if(documentsDetails.documentStatus.contains('Query')){
                        doc.Document_Discussion_Log__c = documentsDetails.discussionLog;
                    }
                    doc.Reason__c = documentsDetails.reason;
                    if (!String.isBlank(documentsDetails.admissionCounsellor)) {
                        doc.Admission_Counsellor__c = documentsDetails.admissionCounsellor;
                        admissionCounsellor =  documentsDetails.admissionCounsellor;
                    }
                    
                    docsToUpdate.add(doc);
                    // System.debug('docsToUpdate-->'+docsToUpdate);
                } else if (documentsDetails.documentType == 'Scholarship-Document') {
                    // System.debug('Doucument Type is Scholarship-Document');
                    Scholarship_Application__c scholarshipApplication = new Scholarship_Application__c();
                    scholarshipApplication.Id = documentsDetails.documentId;
                    scholarshipApplication.Scholarship_Status__c = mapDocumentStatusToScholarship(documentsDetails.documentStatus);
                    if(documentsDetails.documentStatus.contains('Query')){
                        scholarshipApplication.Scholarship_Discussion_Log__c = documentsDetails.discussionLog;
                    }
                    scholarshipApplication.Reason__c = documentsDetails.reason;
                    if (!String.isBlank(documentsDetails.admissionCounsellor)) {
                        scholarshipApplication.Admission_Counsellor__c = documentsDetails.admissionCounsellor;
                        admissionCounsellor =  documentsDetails.admissionCounsellor;
                    }
                    scholarshipsToUpdate.add(scholarshipApplication);
                    // System.debug('scholarshipsToUpdate-->'+scholarshipsToUpdate);
                }
            }
            
            Document__c objDocument = [SELECT Id, Account__c,Account__r.Query_Raised__c FROM Document__c WHERE Id =:docsToUpdate[0].Id LIMIT 1];
            Account objAccount = new Account();
            
            if (isQueryRaised) {
                objAccount.Id = objDocument.Account__c;
                objAccount.Query_Raised__c = true;
            }else if(objDocument.Account__r.Query_Raised__c) {
                objAccount.Id = objDocument.Account__c;
                objAccount.Query_Raised__c = false;
            }
            if (!String.isBlank(admissionCounsellor)) {
                objAccount.Id = objDocument.Account__c;
                objAccount.Admission_Counsellor__c = admissionCounsellor;
            }
            if(objAccount.Id != null || objAccount.Id == ''){
                accountsToUpdate.add(objAccount);
            }
            System.debug('accountsToUpdate-->'+accountsToUpdate);
            System.debug('scholarshipsToUpdate-->'+scholarshipsToUpdate);
            System.debug('docsToUpdate-->'+docsToUpdate);
            
            // DML in user mode with partial success handling
            if (!docsToUpdate.isEmpty()) {
                Database.SaveResult[] docResults = Database.update(docsToUpdate, false);
                String docErrors = collectErrors(docResults, docsToUpdate);
                if (!String.isBlank(docErrors)) return docErrors;
            }
            
            if (!scholarshipsToUpdate.isEmpty()) {
                Database.SaveResult[] schResults = Database.update(scholarshipsToUpdate, false);
                String schErrors = collectErrors(schResults, scholarshipsToUpdate);
                if (!String.isBlank(schErrors)) return schErrors;
            }
            
            if (!accountsToUpdate.isEmpty()) {
                Database.SaveResult[] accResults = Database.update(accountsToUpdate, false);
                String accErrors = collectErrors(accResults, accountsToUpdate);
                if (!String.isBlank(accErrors)) return accErrors;
            }
            
            return 'Document updates processed successfully';
        } catch (Exception e) {
            if (e != null && e.getMessage() != null &&
                (e.getMessage().contains('If scholarship is rejected then Reason should be filled.') ||
            e.getMessage().contains('Please provide a reason for rejection.'))) {
                return 'Please provide a reason for rejection';
            } else if (e != null && e.getMessage() != null &&
            (e.getMessage().contains('You do not have the required permissions to set the Document Status to Document Approved.') ||
            e.getMessage().contains('You do not have the required permissions to set the Status to Approved.'))) {
                return 'You are not authorized to change the document status to Approved.';
            } else {
                return e.getMessage();
            }
        }
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 01-24-2025
     * @param recordId
     * @return DEB_Detail__c
     **/
    @AuraEnabled
    public static DEBDetails getDEBDetails(String recordId){
        String debDocName = '%'+label.DEB_Additional_Document_Name+'%';
        
        Account acc = [SELECT Id,Name,DEB_Id__c,Date_of_Birth__c,Full_Name_as_per_UG_Certificate__c, Reason_For_Mismatch_Name_on_DEB__c FROM Account WHERE Id =: recordId];
        List<Document__c> lstdocument = [SELECT Id,Document_Url__c FROM Document__c WHERE Account__c =: recordId AND 
            Program_Eligible_Documents__c != null AND Program_Eligible_Documents__r.Is_Additional_Document__c = true
            AND Program_Eligible_Documents__r.Document_Name__c LIKE :debDocName AND Document_Url__c != null  LIMIT 1];
        DEBDetails debDetails = new DEBDetails();
        debDetails.accountName = acc.Name;
        debDetails.accountDOB = acc.Date_of_Birth__c;
        debDetails.nameAsUGC = acc.Full_Name_as_per_UG_Certificate__c;
        debDetails.debId = acc.DEB_Id__c;
        debDetails.reasonForNameMisMatch = acc.Reason_For_Mismatch_Name_on_DEB__c;
        List<DEB_Detail__c> lstDEBDetail = [SELECT Id,Student_Name__c,Date_of_Birth__c,ABCID__c FROM DEB_Detail__c WHERE Account__c =: recordId ORDER BY CreatedDate DESC LIMIT 1];
        System.debug('dEBDetail-->'+lstDEBDetail);
        if(lstDEBDetail.size() > 0){
            debDetails.studentName = lstDEBDetail[0].Student_Name__c;
            // debDetails.debId = lstDEBDetail[0].Id;
            debDetails.dobOnDEB = lstDEBDetail[0].Date_of_Birth__c;
            debDetails.abcId = lstDEBDetail[0].ABCID__c;
            debDetails.documentUrl = lstdocument.size() > 0 ? lstdocument[0].Document_Url__c : '';
        }
        return debDetails;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 01-28-2025
     * @param recordId
     * @param status
     * @param reason
     * @return Boolean
     **/
    @AuraEnabled
    public static Boolean updateDEB(String recordId,String status,String reason){
        try{
            Account account = [SELECT Id,DEB_Rejection_Reason__c,DEB_Status__c,Is_DEB_Verified__c FROM Account WHERE Id =: recordId];
            account.DEB_Status__c = status;
            account.DEB_Rejection_Reason__c = reason;
            if(status == 'DEB Verified'){
                account.Is_DEB_Verified__c = true;
            }
            update account;
            return true;
        }catch(Exception e){
            return false;
        }
    }
    
    private static String mapDocumentStatusToScholarship(String documentStatus) {
        switch on documentStatus {
            when 'Document Submitted'      { return 'Applied'; }
            when 'Document Created'        { return 'Applied'; }
            when 'Document Approved'       { return 'Approved'; }
            when 'Document Rejected by L1' { return 'Rejected by L1'; }
            when 'Document Rejected by L2' { return 'Rejected by L2'; }
            when 'Document Not Eligible'   { return 'Not Eligible'; }
            when 'Document Initial Approval Granted' { return 'Initial Approval Granted'; }
            when 'Applied'                 {return 'Document Submitted';}
            when 'Approved'                {return 'Document Approved';}
            when 'Rejected by L1'          {return 'Document Rejected by L1';}
            when 'Rejected by L2'          {return 'Document Rejected by L2';}
            when 'Not Eligible'            {return 'Document Not Eligible'; }
            when 'Initial Approval Granted' { return 'Document Initial Approval Granted';}
            when else                      { return 'Applied'; }
        }
    }
    
    // Collect DML errors into a single user-facing string
    private static String collectErrors(Database.SaveResult[] results, List<SObject> records) {
        List<String> errs = new List<String>();
        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                for (Database.Error e : results[i].getErrors()) {
                    errs.add('Record ' + String.valueOf(records[i].Id) + ': ' + e.getMessage());
                }
            }
        }
        return String.join(errs, ' | ');
    }
    
    public class DEBDetails{
        @AuraEnabled
        public String accountName;
        @AuraEnabled
        public Date accountDOB;
        @AuraEnabled
        public String nameAsUGC;
        @AuraEnabled
        public String studentName;
        @AuraEnabled
        public String debId;
        @AuraEnabled
        public Date dobOnDEB;
        @AuraEnabled
        public String abcId;
        @AuraEnabled
        public String documentUrl;
        @AuraEnabled
        public String reasonForNameMisMatch;
        
        
    }
    
    public class DocumentsDetails{
        @AuraEnabled
        public Id documentId {get; set;}
        @AuraEnabled
        public String documentName;
        @AuraEnabled
        public String documentUrl;
        @AuraEnabled
        public String documentStatus {get; set;}
        @AuraEnabled
        public String documentType {get; set;}
        @AuraEnabled
        public String school;
        @AuraEnabled
        public Decimal gPA;
        @AuraEnabled
        public Boolean isDEBVerified;
        @AuraEnabled
        public String levelOfVerification;
        @AuraEnabled
        public Boolean isMandatory;
        @AuraEnabled
        public String reason {get; set;}
        @AuraEnabled
        public String typeofDocument {get; set;}
        @AuraEnabled
        public String discussionLog {get; set;}
        @AuraEnabled
        public String admissionCounsellor {get; set;}
        @AuraEnabled
        public Decimal photoMatchingPercentages;
        @AuraEnabled
        public String documentSource {get; set;}
        @AuraEnabled
        public Boolean isProvisionalApplicable {get; set;}
        @AuraEnabled
        public Boolean isProvisionalTaken {get; set;}
        @AuraEnabled
        public String provisionalDocumentStatus  {get; set;}
        
        
    }
    
    public class DocumentDetail{
        @AuraEnabled
        public Id documentId {get; set;}
        @AuraEnabled
        public String documentName {get; set;}
        @AuraEnabled
        public String documentUrl {get; set;}
        @AuraEnabled
        public String documentStatus {get; set;}
        @AuraEnabled
        public String reason {get; set;}
        @AuraEnabled
        public String typeofDocument {get; set;}
        @AuraEnabled
        public String discussionLog {get; set;}
        @AuraEnabled
        public String admissionCounsellor {get; set;}
        @AuraEnabled
        public String documentType {get; set;}
        @AuraEnabled
        public Decimal photoMatchingPercentages;
        @AuraEnabled
        public String documentSource {get; set;}
        @AuraEnabled
        public Boolean documentIsMandatory {get; set;}
        @AuraEnabled
        public Boolean isProvisionalApplicable {get; set;}
        @AuraEnabled
        public String provisionalDocumentStatus  {get; set;}
    }
}