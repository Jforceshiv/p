/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-01-2026
 * @last modified by  : Hrithik Gupta
 **/
@SuppressWarnings('PMD')
public without sharing class ApplicationFormController {
    public SessionUser objSessionUser { get; set; }
    public School__c objSchool {get;set;}
    public Lead objLead {get;set;}
    public String recordId {get;set;}
    public String redirectURL;
    public List<SelectOption> items {get;set;}
    public Map<String, Work_Experience__c> mapOfNameVsWk {get; set;}
    public Map<String, Id> mapOfWKNaMEVsWkId {get; set;}
    public string sectionName {get;set;}
    //public String selectedSpecializationProgram { get; set; }
    public Boolean showSpecialization {get;set;}
    public Boolean isThisLastDoc{get;set;}
    // public Boolean showDivyangSection {get;set;}
    public Boolean isStudentHaveWk {get;set;}
    public List<DocumentDetails> lstDocumentDetails {get;set;}
    public string uplodadedDocumentString {get;set;}
    public Map<Id, DocRelated> mapOfDocLinkIdVsDocRelated {get;set;}
    public Map<Id, DocRelated> mapOfMismatchDebVsDocRelated {get;set;}
    public String errorMessage {get;set;}
    public Id studentDocumentRecordTypeId;
    public Map<String, Id> mapOfObjectNameVsRecordTypeId;
    public list<WorkExperienceField> lstWorkExperienceField {get;set;}
    public Set<Id> removedWorkExperience {get;set;}
    public List<SelectOption> getWorkExperienceSalary{get; set;}
    public List<SelectOption> getWorkExperienceJobFunction {get; set;}
    public List<SelectOption> getDocumentType {get;set;}
    public List<SelectOption> lstSelectOptionForScholarship {get;set;}
    public List<SelectOption> lstEducationalBoardName {get;set;}
    
    public List<SelectOption> getProgramSpecialization {get; set;}
    /* */
    //public List<SelectOption> lstSelectOptionForDivyang {get;set;}
    public Map<String, DocRelated> mapOfScholrshipNameVsDocRelated {get;set;}
    public string scholarshipSelected {get;set;}
    public string documentSelected {get;set;}
    
    public DEBVerification debVerification {get;set;}
    public string jsonDEBVerification {get;set;}
    public Boolean showMathemathicalBackgroundField {get;set;}
    public Boolean isLastForDocumentSubmissionOver {get;set;}
    public Boolean isDocumentMandatoryToAllowPayment {get;set;}
    public String dateOfBirth {get;set;}
    public String postalCode {get;set;}
    public String postalCodeMessage {get;set;}
    public String addressType {get;set;}
    
    
    public ApplicationFormController() {
        objSessionUser = new SessionUser();
        isStudentHaveWk = false;
        showSpecialization = false;
        isThisLastDoc =false;
        recordId = null;
        
        
        redirectURL = null;
        validateSession();
        mapOfNameVsWk = new  Map<String, Work_Experience__c>();
        mapOfWKNaMEVsWkId = new Map<String, Id>();
        lstDocumentDetails = new List<DocumentDetails>();
        sectionName = '';
        uplodadedDocumentString = '';
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocRelated>();
        mapOfMismatchDebVsDocRelated = new Map<Id, DocRelated>();
        errorMessage = '';
        lstWorkExperienceField = new list<WorkExperienceField>();
        removedWorkExperience = new Set<Id>();
        lstSelectOptionForScholarship = new List<SelectOption>();
        lstEducationalBoardName = new List<SelectOption>();
        
        mapOfScholrshipNameVsDocRelated = new Map<String, DocRelated>();
        // studentDocumentRecordTypeId = Schema.SObjectType.Document__c.getRecordTypeInfosByName().get('Student Document').getRecordTypeId();
        mapOfObjectNameVsRecordTypeId = new Map<String, Id>();
        scholarshipSelected = '';
        documentSelected= '';
        
        debVerification = new debVerification();
        jsonDEBVerification = '';
        showMathemathicalBackgroundField = false;
        isLastForDocumentSubmissionOver = false;
        isDocumentMandatoryToAllowPayment =false;
        if (String.isNotBlank(recordId) ) {
            objLead = getLeadDetails(recordId);
            if (objLead != null && objLead.Program__c != null) {
                Set<String> setOfProgramName = new Set<String>(label.Show_Mathematical_Background_Field.split(';'));
                showMathemathicalBackgroundField = setOfProgramName.contains(objLead.Program__r.Name);
            }
            
            objSchool = SchoolUtility.getSchoolDetails(objLead.School__c);
            items = getItems();
            getWorkExperience(recordId);
            checkForBatchDetails();
            
            getDocumentDetails(objLead.Program__c);
            getDocumentList();
            getEducationalBoardName();
            getScholarshipDetails(objLead.Program__c);
            getScholarshipApplication();
            getDEBIDVerifiedDetails();
            
            getProgramSpecialization();
            
            checkPendingMandatoryDocument();
            dateOfBirth = objLead.Date_of_Birth__c == null ? null : Datetime.newInstance(objLead.Date_of_Birth__c.year(),objLead.Date_of_Birth__c.month(),objLead.Date_of_Birth__c.day()).format('yyyy-MM-dd');
            
        }
        if (objLead == null && String.isBlank(redirectURL)) {
            redirectURL = '/PageNotFound';
        }
        
        if (lstWorkExperienceField.isEmpty()) {
            addExperience();
        }
        
    }
    
    public void checkForBatchDetails() {
        isLastForDocumentSubmissionOver = objLead.Batch__r.Last_Date_For_Document_Submission__c != null && Date.today() > objLead.Batch__r.Last_Date_For_Document_Submission__c;
        List<String> lstAllowedDocumentSubmission = objLead.Batch__r.Allow_Document_Submission__c != null ? objLead.Batch__r.Allow_Document_Submission__c.split(';') : new List<String>();
        if (lstAllowedDocumentSubmission.contains(objLead.Reference_Number__c)) {
            isLastForDocumentSubmissionOver = false;
        }
        isDocumentMandatoryToAllowPayment = objLead.Batch__r.Document_Required_Before_Payment__c;
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param leadId
     * @param schoolId
     * @return Lead
     **/
    public Lead getLeadDetails(String leadId) {
        String leadQuery = leadQuery();
        leadQuery = leadQuery+' WHERE Id = :leadId LIMIT 1';
        List<Lead> lstLead = DataBase.query(leadQuery);
        return lstLead.size() > 0 ? lstLead[0].clone() : null;
    }
    
    /**
     * @description
     * @author Suyog Deshmuk | 07-29-2025
     * @param leadId
     **/
    public void getWorkExperience(String leadId) {
        lstWorkExperienceField.clear();
        // mapOfWKNaMEVsWkId.clear();
        // mapOfNameVsWk.clear();
        // system.debug('mapOfNameVsWk --> ' + JSON.serialize(mapOfNameVsWk));
        List<Work_Experience__c> lstWorkExperience = [SELECT Id, Currently_Working__c, Name, Job_Title__c, Salary__c, Company_Name__c, Job_Function__c, Work_Experience_In_Month__c FROM Work_Experience__c WHERE Lead__c = :leadId ];
        // if (lstWk.size() > 0) {
            //     for (Work_Experience__c objWk : lstWk) {
                //         isStudentHaveWk = true;
                //         if (!mapOfNameVsWk.containsKey('current') && objWk.Currently_Working__c) {
                    //             mapOfWKNaMEVsWkId.put('current', objWk.Id);
                    //             mapOfNameVsWk.put('current', objWk.clone());
                //         } else if(!mapOfNameVsWk.containsKey('past') && !objWk.Currently_Working__c) {
                    //             mapOfWKNaMEVsWkId.put('past', objWk.Id);
                    //             mapOfNameVsWk.put('past', objWk.clone());
                //         }
            //     }
            //     if (!mapOfNameVsWk.containsKey('past')) {
                //         mapOfNameVsWk.put('past', new Work_Experience__c());
            //     }
            //     if (!mapOfNameVsWk.containsKey('current')) {
                //         mapOfNameVsWk.put('current', new Work_Experience__c());
            //     }
        // } else {
            //     mapOfNameVsWk.put('current', new Work_Experience__c());
            //     mapOfNameVsWk.put('past', new Work_Experience__c());
        // }
        //lstWorkExperience = lstWk;
        if(lstWorkExperience.size()> 0){
            isStudentHaveWk = true;
            for (Work_Experience__c workExperience : lstWorkExperience) {
                WorkExperienceField workExperienceField = new WorkExperienceField();
                workExperienceField.workExperienceId = workExperience.Id;
                workExperienceField.companyName = workExperience.Company_Name__c;
                workExperienceField.jobTitle = workExperience.Job_Title__c;
                workExperienceField.jobFunction = workExperience.Job_Function__c;
                workExperienceField.salary = workExperience.Salary__c;
                workExperienceField.workExperienceMonth = workExperience.Work_Experience_In_Month__c;
                lstWorkExperienceField.add(workExperienceField);
            }
        }
        
        // system.debug('mapOfNameVsWk --> ' + JSON.serialize(mapOfNameVsWk));
    }
    
    
    public List<SelectOption> getProgramSpecialization(){
        String programSpecialization = this.objLead.Program__r.Program_Speclization__c;
        System.debug('programSpecialization-->'+programSpecialization);
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('','None'));
        if(programSpecialization == null || programSpecialization == ''){
            this.showSpecialization = false;
            return options;
        }
        
        
        List<String> specializationList = programSpecialization.split(';');
        this.showSpecialization = true;
        
        for( String option : specializationList) {
            options.add(new SelectOption(option,option));
        }
        return options;
    }
    
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param programId
     **/
    public void getDocumentDetails(Id programId) {
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Accepted_Format__c, Eligible_Documents__r.Document_Description__c, Max_File_Size__c, Provisional_Document_Disclaimer__c, Is_Provisional_Option_Available__c, Is_Additional_Document__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId   ]) {
            // for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Is_If_Needed__c, Program__c, FROM Program_Eligible_Documents__c WHERE Program__c = :programId     ]) {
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
                documentDetails.isProvisionalApplicable = objDocPro.Is_Provisional_Option_Available__c;
                documentDetails.provisionalDisclaimer = objDocPro.Provisional_Document_Disclaimer__c;
                DocRelated docRelated = new DocRelated();
                docRelated.documentDetails = documentDetails;
                if (objDocPro.Is_Additional_Document__c && documentDetails.documentTitle.contains(Label.DEB_Additional_Document_Name)) {
                    mapOfMismatchDebVsDocRelated.put(objDocPro.Id, docRelated);
                } else if(!objDocPro.Is_Additional_Document__c) {
                    lstDocumentDetails.add(documentDetails);
                    mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, docRelated);
                }
            }
        }
        
        public void getScholarshipDetails(Id programId) {
            lstSelectOptionForScholarship.add(new SelectOption('', '--None--'));
            //lstSelectOptionForDivyang.add(new SelectOption('', '--None--'));
            for (Program_Scholarship__c objScholarship : [SELECT Id, Discount__c, Scholarship_Description__c, Scholarship_Disclaimer__c, Scholarship_Name__c, Accepted_Format__c FROM Program_Scholarship__c WHERE Program__c = :programId AND Is_Active__c = true]) {
                lstSelectOptionForScholarship.add(new SelectOption(objScholarship.Id , objScholarship.Scholarship_Name__c));
                //lstSelectOptionForDivyang.add(new SelectOption(objScholarship.Id , objScholarship.Disability_Options__c));
                DocumentDetails documentDetails = new DocumentDetails();
                documentDetails.documentLinkId = objScholarship.Id;
                documentDetails.documentTitle = objScholarship.Scholarship_Name__c + ' ('+objScholarship.Discount__c+'% scholarship)';
                documentDetails.documentDescription = objScholarship.Scholarship_Disclaimer__c;
                documentDetails.acceptedFormat = String.isNotBlank(objScholarship.Accepted_Format__c) ? objScholarship.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
                //documentDetails.DivyangSelectedOption=DivyangSelected;
                FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(null);
                documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
                documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
                DocRelated docRelated = new DocRelated();
                docRelated.documentDetails = documentDetails;
                docRelated.docName = objScholarship.Scholarship_Name__c;
                mapOfScholrshipNameVsDocRelated.put(objScholarship.Id, docRelated);
            }
        }
        // public List<SelectOption> getDivyangOption(){
            //     List<SelectOption> options = new List<SelectOption>();
            //     Schema.DescribeFieldResult fieldResult = Program_Scholarship__c.Disability_Options__c.getDescribe();
            //     List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
            //     // options.add(new SelectOption('','---- None -----'));
            //     for( Schema.PicklistEntry option : pickLists) {
                //         options.add(new SelectOption(option.getLabel(), option.getValue()));
            //     }
            //     return options;
        // }
        public void getScholarshipApplication() {
            for (Scholarship_Application__c objSchApplication : [SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__c, Scholarship_Status__c FROM Scholarship_Application__c WHERE Lead__c =:recordId ]) {
                if (mapOfScholrshipNameVsDocRelated.containsKey(objSchApplication.Program_Scholarship__c)) {
                    system.debug(objSchApplication);
                    
                    DocRelated docRelated = mapOfScholrshipNameVsDocRelated.get(objSchApplication.Program_Scholarship__c);
                    // if(docRelated.docName=='Divyang' && (objSchApplication.Scholarship_Status__c == 'Applied' || objSchApplication.Scholarship_Status__c == 'Withdrawn' )){
                        //  DivyangSelected=objSchApplication.Disability_Selected__c;
                        //  System.debug('DivyangSelected'+DivyangSelected);
                    // }
                    docRelated.docId = objSchApplication.Id;
                    docRelated.docUrl = objSchApplication.Scholarship_Status__c == 'Withdrawn' ? null : objSchApplication.Document_Url__c;
                    scholarshipSelected = String.isNotBlank(scholarshipSelected) ? scholarshipSelected : objSchApplication.Scholarship_Status__c != null && ScholarshipApplicationHandler.setOfSchAppApprovedStatus.contains(objSchApplication.Scholarship_Status__c) ? objSchApplication.Program_Scholarship__c:   null;
                    mapOfScholrshipNameVsDocRelated.put(objSchApplication.Program_Scholarship__c, docRelated);
                }
            }
        }
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         **/
        public void getDocumentList() {
            List<Document__c> lstDocToInsert = new List<Document__c>();
            for (Document__c objDoc : [SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Is_Provisional__c, Provisional_Status__c FROM Document__c WHERE Lead__c=: recordId ]) {
                if (mapOfDocLinkIdVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                    DocRelated docRelated = mapOfDocLinkIdVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                    docRelated.docId = objDoc.Id;
                    docRelated.docUrl = objDoc.Document_Url__c;
                    docRelated.documentDetails.isProvisionalTaken = objDoc.Provisional_Status__c == 'Provisional Document Uploaded';
                    mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, docRelated);
                } else if (mapOfMismatchDebVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                    DocRelated docRelated = mapOfMismatchDebVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                    docRelated.docId = objDoc.Id;
                    docRelated.docUrl = objDoc.Document_Url__c;
                    mapOfMismatchDebVsDocRelated.put(objDoc.Program_Eligible_Documents__c, docRelated);
                    
                }
            }
            system.debug('mapOfDocLinkIdVsDocRelated --> ' + JSON.serialize(mapOfDocLinkIdVsDocRelated));
            system.debug('lstDocumentDetails --> ' + JSON.serialize(lstDocumentDetails));
        }
        
        /**
         * @description
         * @author Hrithik Gupta | 04-18-2025
         **/
        public void checkPendingMandatoryDocument(){
            List<Document__c> lstobjDoc = [SELECT Id FROM Document__c WHERE Lead__c=: recordId AND Is_Mandatory__c = true AND Document_Url__c = ''];
            System.debug('lstobjDoc size'+lstobjDoc.size());
            if(lstobjDoc.size() <= 1){
                isThisLastDoc = true;
            }
        }
        
        /**
         * @description
         * @author Hrithik Gupta | 04-18-2025
         **/
        public void saveDocumentDeclaration(){
            Lead objLead = new Lead();
            objLead.Id = recordId;
            objLead.Document_Disclaimer_Accepted__c = true;
            objLead.Document_Disclaimer_Accepted_Date_Time__c = System.now();
            
            update objLead;
        }
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         **/
        public void validateSession() {
            SessionManager obj = new SessionManager();
            objSessionUser = obj.isSessionAvailable();
            system.debug('objSessionUser --> ' + JSON.serialize(objSessionUser));
            if(objSessionUser.isVerified == null ||!objSessionUser.isVerified) {
                redirectURL = '/apply';
            } else {
                recordId = objSessionUser.recordId;
            }
        }
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         * @param //NOPMD
         * @return PageReference
         **/
        public PageReference nextPage() { //NOPMD
            System.debug('Next Page called --> ' + sectionName);
            try {
                system.debug('Name --> ' + objLead.FirstName + ' ' + objLead.LastName);
                system.debug('dateOfBirth --> ' + dateOfBirth);
                objLead.Date_of_Birth__c = dateOfBirth != null && dateOfBirth != '' ? Date.valueOf(dateOfBirth) : null;
                errorMessage = '';
                if (sectionName == 'Review Application' ) {
                    calloutVerfyDEBId(objLead.DEB_Id__c, objLead.Date_of_Birth__c, recordId);
                    getDEBIDVerifiedDetails();
                }
                objLead.Id = recordId;
                objLead.Notify_Lead_Activity__c = true;
                System.debug(objLead.Same_Permanent_Residential_Address__c+  ' ---- objLead.Same_Permanent_Residential_Address__c');
                System.debug(objLead.StateCode +' ---- objLead.StateCode');
                if (objLead.Same_Permanent_Residential_Address__c && String.isNotBlank(objLead.StateCode)) {
                    objLead.Permanent_Address__StateCode__s = objLead.StateCode;
                }
                System.debug(objLead.Permanent_Address__StateCode__s+  ' ---- objLead.Permanent_Address__StateCode__s');
                update objLead; //NOPMD
                objLead.Id = null;
                system.debug('sectionName --> ' + sectionName);
                system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
                if (sectionName == 'Work Experience') {
                    updateWorkExperience();
                    getWorkExperience(recordId);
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
            return null;
        }
        
        public void createScholarshipApplication() {
            List<Scholarship_Application__c> lstSchAppToInsert = new List<Scholarship_Application__c>();
            if (mapOfScholrshipNameVsDocRelated.containsKey(scholarshipSelected)) {
                if(!mapOfObjectNameVsRecordTypeId.containsKey('Scholarship_Application__c')){
                    mapOfObjectNameVsRecordTypeId.put('Scholarship_Application__c', getRecordTypeId('Scholarship_Application__c', objSchool.Name));
                }
                DocRelated docRelated = mapOfScholrshipNameVsDocRelated.get(scholarshipSelected);
                if (String.isBlank(docRelated.docId)) {
                    lstSchAppToInsert.add(new  Scholarship_Application__c(Lead__c = recordId, Program_Scholarship__c= docRelated.documentDetails.documentLinkId,Scholarship_Status__c = 'Applied',RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Scholarship_Application__c')));
                    //lstSchAppToInsert.add(new  Scholarship_Application__c(Lead__c = recordId, Program_Scholarship__c= docRelated.documentDetails.documentLinkId,Scholarship_Status__c = 'Applied',Disability_Selected__c=DivyangSelected));
                }
            }
            if (lstSchAppToInsert.size() > 0) {
                insert lstSchAppToInsert;
            }
            getScholarshipApplication();
        }
        
        
        /**
         * @description
         * @author @BK | 02-08-2024
         * @return Boolean
         **/
        public Boolean updateWorkExperience() {
            if(isStudentHaveWk == false){
                lstWorkExperienceField.clear();
                delete [SELECT id FROM Work_Experience__c WHERE Lead__c =:recordId];
            }
            try {
                if(!mapOfObjectNameVsRecordTypeId.containsKey('Work_Experience__c')){
                    mapOfObjectNameVsRecordTypeId.put('Work_Experience__c', getRecordTypeId('Work_Experience__c', objSchool.Name));
                }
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
                        workExperience.Lead__c = recordId;
                        workExperience.RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Work_Experience__c');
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
         * @author Suyog Deshmukh | 07-29-2024
         * @return PageReference
         **/
        public PageReference formSubmit() {
            try {
                errorMessage = '';
                objLead.Id = recordId;
                objLead.Notify_Lead_Activity__c = true;
                objLead.Status= 'Application Submit';
                if (objLead.Same_Permanent_Residential_Address__c && String.isNotBlank(objLead.StateCode)) {
                    objLead.Permanent_Address__StateCode__s = objLead.StateCode;
                }
                objLead.Additional_Field_Filled_Date_Time__c = Datetime.now();
                update objLead; //NOPMD
                objLead.Id = null;
                // update new Lead(Id = recordId, Status= 'Application Submit');
                PageReference pgURL = new PageReference('/ApplicationPayment?id='+recordId);
                pgURL.setRedirect(true);
                return pgURL;
            } catch (Exception e) {
                errorMessage = GlobalErrorHandler.handleException(e,'Application Form Page','ApplicationFormController.formSubmit', recordId);
                // errorMessage = 'Something went wrong.';
                system.debug(e);
            }
            return null;
        }
        
        public void withdrawOnNoScholarship() {
            system.debug('withdrawOnNoScholarship called --> ' + scholarshipSelected);
            List<Scholarship_Application__c> lsScholarshipAppToUpdate = new List<Scholarship_Application__c>();
            for (DocRelated docRelated : mapOfScholrshipNameVsDocRelated.values()) {
                //system.debug('docRelated.documentDetails.documentLinkId--->'+docRelated.documentDetails.documentLinkId +' -----' + scholarshipSelected + ' ------- '+DivyangSelected);
                system.debug(String.isNotBlank(docRelated.docId) && docRelated.documentDetails.documentLinkId != scholarshipSelected);
                if (String.isNotBlank(docRelated.docId) && docRelated.documentDetails.documentLinkId != scholarshipSelected) {
                    lsScholarshipAppToUpdate.add(new Scholarship_Application__c(Id = docRelated.docId, Scholarship_Status__c = 'Withdrawn'));
                }
                
            }
            if (lsScholarshipAppToUpdate.size() > 0) {
                update lsScholarshipAppToUpdate;
                updateScholarshipApplication(null);
                getScholarshipApplication();
                system.debug(lsScholarshipAppToUpdate);
            }
        }
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         **/
        public void uploadImageToBackend() {
            errorMessage = '';
            system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Document__c')){
                mapOfObjectNameVsRecordTypeId.put('Document__c', getRecordTypeId('Document__c', objSchool.Name));
            }
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Scholarship_Application__c')){
                mapOfObjectNameVsRecordTypeId.put('Scholarship_Application__c', getRecordTypeId('Scholarship_Application__c', objSchool.Name));
            }
            if (!isLastForDocumentSubmissionOver) {
                Map<String, Object> mapOfUploadedDocument = (Map<String, Object>)JSON.deserializeUntyped(uplodadedDocumentString);
                system.debug('mapOfUploadedDocument --> ' + mapOfUploadedDocument);
                for (String docLinkId : mapOfUploadedDocument.keySet()) {
                    if (mapOfDocLinkIdVsDocRelated.containsKey(docLinkId)) {
                        String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                        FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                        DocRelated docRelated = mapOfDocLinkIdVsDocRelated.get(docLinkId);
                        String documentId;
                        Document__c objDoc;
                        String documentStatus = 'Document Submitted';
                        if (docRelated.docId == null) {
                            objDoc = new  Document__c(Lead__c = recordId, Program_Eligible_Documents__c= docLinkId, Document_Name__c = docRelated.documentDetails.documentTitle.left(60), RecordTypeId=studentDocumentRecordTypeId);
                            // insert objDoc;
                            // documentId = objDoc.Id;
                        } else {
                            documentId = docRelated.docId;
                            objDoc = new  Document__c(Id=documentId);
                        }
                        fileUpload.recordId = documentId;
                        fileUpload.folderName = objSchool.Folder_Name__c;
                        fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                        fileUpload.referenceNumber = objLead.Reference_Number__c;
                        // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                        // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                        String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                        
                        if (url != 'NOT OK') {
                            // update new Document__c(Id= fileUpload.recordId, Document_Url__c = url, Status__c = 'Document Submitted');
                            
                            objDoc.Document_Url__c = url;
                            objDoc.Status__c = documentStatus;
                            objDoc.Document_Source__c = null;
                            if(docRelated.documentDetails.documentTitle=='Photo ID Proof'){
                                if(documentSelected!=null || documentSelected!=''){
                                    objDoc.Type_of_Document__c=documentSelected;
                                }
                            }
                            if (fileUpload.checkIfDocumentIsMarkedAsProvisional && docRelated.documentDetails.isProvisionalApplicable) {
                                objDoc.Is_Provisional__c = true;
                                objDoc.Provisional_Consent__c = true;
                                objDoc.Provisional_Consent_Date_Time__c	= Datetime.now();
                                objDoc.Provisional_Status__c = 'Provisional Document Uploaded';
                                docRelated.documentDetails.isProvisionalTaken = true;
                            } else if(docRelated.documentDetails.isProvisionalApplicable) {
                                objDoc.Is_Provisional__c = false;
                                objDoc.Provisional_Status__c = 'Original Document Uploaded';
                                docRelated.documentDetails.isProvisionalTaken = false;
                            }
                            objDoc.Is_Photo_Captured__c = false;
                            objDoc.RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Document__c');
                            upsert objDoc;
                            documentSelected='';
                            checkPendingMandatoryDocument();
                            system.debug(url);
                            docRelated.docId = objDoc.Id;
                            docRelated.docUrl = url;
                            mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                        } else {
                            System.debug('uploadImageToBackend: Error while uploading image to backend');
                            errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Application Form Page', 'ApplicationFormController.uploadImageToBackend', recordId);
                        }
                    }else if (mapOfScholrshipNameVsDocRelated.containsKey(docLinkId)) {
                        String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                        FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                        DocRelated docRelated = mapOfScholrshipNameVsDocRelated.get(docLinkId);
                        String documentId;
                        if (docRelated.docId == null) {
                            // Scholarship_Application__c objSchApp = new  Scholarship_Application__c(Lead__c = recordId, Program_Scholarship__c= docLinkId);
                            // insert objSchApp;
                            // documentId = objSchApp.Id;
                        } else {
                            documentId = docRelated.docId;
                        }
                        fileUpload.recordId = documentId;
                        fileUpload.folderName = objSchool.Folder_Name__c;
                        fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                        fileUpload.referenceNumber = objLead.Reference_Number__c;
                        // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                        // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                        String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                        
                        if (url != 'NOT OK') {
                            Scholarship_Application__c schApp = new  Scholarship_Application__c(Id= documentId, Document_Url__c = url, Scholarship_Status__c = 'Applied', Lead__c = recordId, Program_Scholarship__c= docLinkId, RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Scholarship_Application__c'));
                            // if(docRelated.docName=='Divyang'){
                                //    schApp.Disability_Selected__c=DivyangSelected;
                            // }
                            upsert schApp;
                            updateScholarshipApplication(schApp.Id);
                            system.debug(url);
                            docRelated.docId = schApp.Id;
                            docRelated.docUrl = url;
                            mapOfScholrshipNameVsDocRelated.put(docLinkId, docRelated);
                        } else {
                            System.debug('uploadImageToBackend: Error while uploading image to backend');
                            errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Application Form Page', 'ApplicationFormController.uploadImageToBackend', recordId);
                        }
                    } else if (mapOfMismatchDebVsDocRelated.containsKey(docLinkId)) {
                        String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                        FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                        DocRelated docRelated = mapOfMismatchDebVsDocRelated.get(docLinkId);
                        String documentId;
                        Document__c objDoc;
                        String documentStatus = 'Document Submitted';
                        if (docRelated.docId == null) {
                            objDoc = new  Document__c(Lead__c = recordId, Program_Eligible_Documents__c= docLinkId, Document_Name__c = docRelated.documentDetails.documentTitle.left(60), RecordTypeId=studentDocumentRecordTypeId);
                            // insert objDoc;
                            // documentId = objDoc.Id;
                        } else {
                            documentId = docRelated.docId;
                            objDoc = new  Document__c(Id=documentId);
                        }
                        fileUpload.recordId = documentId;
                        fileUpload.folderName = objSchool.Folder_Name__c;
                        fileUpload.documentBaseURL = objSchool.Document_Base_URL__c;
                        fileUpload.referenceNumber = objLead.Reference_Number__c;
                        // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                        // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                        String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                        
                        if (url != 'NOT OK') {
                            // update new Document__c(Id= fileUpload.recordId, Document_Url__c = url, Status__c = 'Document Submitted');
                            
                            objDoc.Document_Url__c = url;
                            objDoc.Status__c = documentStatus;
                            objDoc.Document_Source__c = null;
                            objDoc.RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Document__c');
                            upsert objDoc;
                            documentSelected='';
                            checkPendingMandatoryDocument();
                            system.debug(url);
                            docRelated.docId = objDoc.Id;
                            docRelated.docUrl = url;
                            mapOfMismatchDebVsDocRelated.put(docLinkId, docRelated);
                        } else {
                            System.debug('uploadImageToBackend: Error while uploading image to backend');
                            errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Application Form Page', 'ApplicationFormController.uploadImageToBackend', recordId);
                        }
                    }
                }
            }
            uplodadedDocumentString = '';
            
            system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
        }
        
        public void updateScholarshipApplication(Id scholarshipId) {
            update new Lead(Id = recordId, Scholarship_Application__c = scholarshipId);
        }
        
        public void verifyDEBID() {
            system.debug('objLead.DEB_Id__c --> ' + objLead.DEB_Id__c);
            if(String.isBlank(objLead.DEB_Id__c)) {
                return;
            }
            calloutVerfyDEBId(objLead.DEB_Id__c, objLead.Date_of_Birth__c, recordId);
            getDEBIDVerifiedDetails();
            
        }
        
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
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
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         * @return PageReference
         **/
        public PageReference logOut() {
            SessionManager obj = new SessionManager();
            obj.clearSession(null, null);
            PageReference pgURL = new PageReference('/apply');
            pgURL.setRedirect(true);
            return pgURL;
        }
        
        public void consentDateTime() {
            objLead.Consent_Time__c = DateTime.now();
            
            //return null;
        }
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         * @return List<SelectOption>
         **/
        public List<SelectOption> getItems() {
            List<SelectOption> options = new List<SelectOption>();
            options.add(new SelectOption('true','Yes'));
            options.add(new SelectOption('false','No'));
            return options;
        }
        public void updateSaveNameVerify(){
            System.debug('updateSaveNameVerify called');
            objLead.Name_Verified_Date_Time__c = DateTime.now();
            objLead.Name_Verified__c = true;
            
        }
        
        
        /**
         * @description
         * @author Suyog Deshmukh | 07-29-2024
         * @return String
         **/
        public String leadQuery() {
            return 'SELECT Id, School__c, Email, Full_Name_as_per_UG_Certificate__c, Other_Reason__c,Reason_For_No_Experience__c,LastName, Batch__r.Application_Start_Date__c, Date_of_Birth__c, Salutation, FirstName, Country, State, Address, I_Don_t_have_Surname_Last_Name__c,'+
                'Countrycode, StateCode, Gender__c, Name_Verified_Date_Time__c, Student_Verified_Name__c, Community__c, Community_Others__c,Country_of_Nationality__c,Government_Issued_Document_Number__c, Religion__c,Linkedin_Profile__c, Father_Name__c, Mother_Name__c, Occupation__c,'+
                'Parents_Mobile_Contact_No__c, Name_Verified__c, Parents_Annual_Income__c, Other_Mother_Tongue__c,Parents_Mail_Id__c, Mother_Tongue__c,Street, City, Are_you_differently_abled__c,Nature_of_Disability__c,PostalCode, Nationality__c, Locality__c, MobilePhone, Are_you_a_citizen_of_India__c,'+
                'Specialization__c, HSC_Education_Board__c, Year_Obtained_12th__c, Name_of_Institution_12th__c, Location_of_Institution_12th__c, Course_Name_Graduation__c, Total_Duration_in_Years_Graduation__c, Degree_granting_Institution__c,'+
                'Year_Obtained_Graduation__c, Graduation_Marks__c, Course_Name_Post_Graduation__c, Total_Duration_in_Years_Post_Graduation__c, Degree_granting_Institution_Post_Graduat__c,  Industry_Other__c,Industry,Batch__r.Document_Disclaimer__c,'+
                'Year_Obtained_Post_Graduation__c, Batch__r.Terms_Disclaimer__c, Batch__r.Batch_Disclaimer__c, Batch_Option__c, Have_you_Completed_Post_Graduation__c,Are_you_from_Mathematical_Background__c,Academic_Track__c,Batch__r.Academic_Track_Disclaimer__c,'+
                'Admission_Agreement_Accepted__c, Program__c,Program__r.Program_Speclization__c, Program__r.Program_Name__c, Program__r.Name,Reference_Number__c, Status,Consent_Status__c,Consent_Time__c,Religion_Others__c, Degree_granting_Institution_Others__c, Aadhar_Number__c,DEB_Id__c, DEB_Status__c,Batch__r.Allow_Document_Submission__c, Batch__r.Last_Date_For_Document_Submission__c, Batch__r.Document_Required_Before_Payment__c, '+
                'Permanent_Address__City__s, Permanent_Address__StateCode__s, Permanent_Address__PostalCode__s, Permanent_Address__CountryCode__s,Permanent_Address__Street__s, Same_Permanent_Residential_Address__c, Permanent_Area__c, Blood_Group__c, '+
                'Number_Of_Brothers__c, Number_Of_Sisters__c, Permanent_Email__c, Resident_Phone_Number__c, Resident_Mobile_Number__c, Native_State__c, Relationship_Type__c, '+
                'Degree_Institution_Address__City__s, Degree_Institution_Address__StateCode__s, Degree_Institution_Address__PostalCode__s, Degree_Institution_Address__CountryCode__s,Degree_Institution_Address__Street__s, '+
                'Medium_Of_Study__c, Degree_Institute_Register_Number__c, Class_Obtained__c, Parents_Mobile_Contact_No_2__c, Parents_Mail_Id_2__c, Parents_Annual_Income_2__c,'+
                'Degree_Institution_Branch__c, HSC_State_Board_Name__c, Parents_Occupation_2__c, Current_Area__c, Current_Phone_Number__c, Permanent_Mobile_Number__c, Permanent_Phone_Number__c, Reason_For_Mismatch_Name_on_DEB__c'+
                ' FROM Lead';
        }
        
        /**
         * @description Method use to add work experience
         * @author HrithikGupta | 08-02-2024
         **/
        public void addExperience() {
            system.debug('caleed');
            WorkExperienceField objWE = new WorkExperienceField();
            system.debug('caleed objWE ');
            lstWorkExperienceField.add(objWE);
            system.debug('caleed objWE ' + JSON.serialize(lstWorkExperienceField));
        }
        
        /**
         * @description Method use to remove work experience
         * @author HrithikGupta | 08-02-2024
         **/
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
        
        public void getDEBIDVerifiedDetails() {
            debVerification.debVerifiedByStudent = objLead.DEB_Id__c;
            debVerification.nameEnteredByStudent = objLead.student_Verified_Name__c != null ? objLead.student_Verified_Name__c : null;
            debVerification.dobEnteredByStudent = objLead.Date_of_Birth__c != null ? InfoGeneratorHandler.convertDateToDateTime(objLead.Date_of_Birth__c).format('MMMMM dd, yyyy') : '';
            debVerification.dobAsPerDEBId = '';
            debVerification.nameAsPerDEBId = '';
            debVerification.isDobMatched = false;
            debVerification.debError ='Please enter values on field Full Name as per UG Certificate and Date of birth to verify DEB Id';
            if (String.isNotBlank(objLead.DEB_Id__c) && objLead.Date_of_Birth__c != null) {
                debVerification.debError ='The DEB ID entered is invalid as per details available with UGC. Please enter correct DEB ID.';
                if (debVerification.isVerified && debVerification.debVerifiedByStudent == objLead.DEB_Id__c) {
                    debVerification.debError ='';
                    return;
                }
                List<DEB_Detail__c> lstDebDetails = [SELECT Id, ABCID__c, DEB_Unique_ID__c, Date_of_Birth__c, Student_Name__c FROM DEB_Detail__c WHERE DEB_Unique_ID__c = :objLead.DEB_Id__c AND Lead__c = :recordId LIMIT 1];
                System.debug('lstDebDetails'+lstDebDetails);
                
                if (lstDebDetails.size() > 0) {
                    debVerification.dobAsPerDEBId = InfoGeneratorHandler.convertDateToDateTime(lstDebDetails[0].Date_of_Birth__c).format('MMMMM dd, yyyy');
                    debVerification.nameAsPerDEBId = lstDebDetails[0].Student_Name__c;
                    objLead.ABC_ID__c = lstDebDetails[0].ABCID__c;
                    objLead.Full_Name_as_per_DEB__c = lstDEBDetails[0].Student_Name__c;
                    if (debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent) {
                        debVerification.isDobMatched = true;
                        objLead.DEB_Status__c = 'Initial Approved';
                    }
                    System.debug('debVerification.dobAsPerDEBId-->'+debVerification.dobAsPerDEBId);
                    System.debug('debVerification.nameAsPerDEBId-->'+debVerification.nameAsPerDEBId);
                    System.debug('debVerification.dobEnteredByStudent-->'+debVerification.nameEnteredByStudent);
                    
                    if (debVerification.dobAsPerDEBId != null && debVerification.nameAsPerDEBId != null && debVerification.nameEnteredByStudent!=null && debVerification.dobAsPerDEBId == debVerification.dobEnteredByStudent && debVerification.nameEnteredByStudent.containsIgnoreCase(debVerification.nameAsPerDEBId)) {
                        debVerification.isVerified = true;
                        objLead.Is_DEB_Verified__c = true;
                        objLead.DEB_Status__c = 'DEB Verified';
                        debVerification.debError ='';
                    } else {
                        debVerification.isVerified = false;
                        objLead.Is_DEB_Verified__c = false;
                        debVerification.debError = 'DEB Details fetched from UGC records are not matching with Details Entered on Form.Mismatch found as below.';
                    }
                }
            }
            jsonDEBVerification = JSON.serialize(debVerification);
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
        public List<SelectOption> getEducationalBoardName(){
            List<SelectOption> options = new List<SelectOption>();
            options.add(new SelectOption('','---- None -----'));
            for( String educationBoard : getLstHSCBoardName()) {
                options.add(new SelectOption(educationBoard, educationBoard));
            }
            return options;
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
        
        
        // @future(callout=true)
        public void calloutVerfyDEBId(String debId, Date dateOfBirth, String recordId) {
            try {
                List<DEB_Detail__c> lstDebDetails = [SELECT Id FROM DEB_Detail__c WHERE DEB_Unique_ID__c = :debId AND Lead__c = :recordId];
                if (lstDebDetails.size() > 0) {
                    return;
                }
                // to set the request
                DEBVerificationHandler.Request objRequest = new DEBVerificationHandler.Request();
                objRequest.recordId = recordId;
                objRequest.objType = 'Lead';
                objRequest.debId = debId;
                objRequest.dob = dateOfBirth;
                objRequest.schoolName = objSchool.Name;
                
                // After calling the function saving response
                DEBVerificationHandler.Response objResponse = DEBVerificationHandler.verifyDEBID(objRequest);
                System.debug('isSuccess ==>'+objResponse.isSuccess);
                
            } catch (Exception error) {
                System.debug('Error on => verifyDEBID');
                System.debug('Error Messgae =>'+error.getMessage());
                System.debug('Error Line Number =>'+error.getLineNumber());
                return;
            }
        }
        
        
        public void updateAddressDetails() {
            if(String.isNotBlank(postalCode)) {
                try {
                    // Create an instance of GeocodeController
                    GeocodeController geocodeController = new GeocodeController();
                    
                    // Call the processGeocode method
                    GeocodeResult result = geocodeController.processGeocode(postalCode, System.Label.GeoCodeServiceType);
                    System.debug('result--->'+result);
                    // Handle the result
                    handleGeocodeResult(result);
                } catch (Exception error) {
                    postalCodeMessage = 'Error fetching address details. Please try again.';
                    System.debug('Error on ' + error.getMessage());
                }
            }
        }
        
        
        // Method to process the result
        private void handleGeocodeResult(GeocodeResult result) {
            // Example of processing the result
            System.debug('City: ' + result.city);
            System.debug('State: ' + result.state);
            System.debug('Country: ' + result.country);
            System.debug('Message: ' + result.postalCodeMessage);
            System.debug('addressType: ' + addressType);
            
            Map<String, String> stateCodes = new Map<String, String>{
                'Andhra Pradesh' => 'AP',
                'Arunachal Pradesh' => 'AR',
                'Assam' => 'AS',
                'Bihar' => 'BR',
                'Chhattisgarh' => 'CT',
                'Goa' => 'GA',
                'Gujarat' => 'GJ',
                'Haryana' => 'HR',
                'Himachal Pradesh' => 'HP',
                'Jharkhand' => 'JH',
                'Karnataka' => 'KA',
                'Kerala' => 'KL',
                'Madhya Pradesh' => 'MP',
                'Maharashtra' => 'MH',
                'Manipur' => 'MN',
                'Meghalaya' => 'ML',
                'Mizoram' => 'MZ',
                'Nagaland' => 'NL',
                'Odisha' => 'OR',
                'Punjab' => 'PB',
                'Rajasthan' => 'RJ',
                'Sikkim' => 'SK',
                'Tamil Nadu' => 'TN',
                'Telangana' => 'TG',
                'Tripura' => 'TR',
                'Uttar Pradesh' => 'UP',
                'Uttarakhand' => 'UT',
                'West Bengal' => 'WB',
                'Delhi' => 'DL',
                'Jammu and Kashmir' => 'JK',
                'Jammu & Kashmir' => 'JK',
                'Andaman and Nicobar Islands' => 'AN',
                'Andaman & Nicobar' => 'AN',
                'Dadra and Nagar Haveli' => 'DN',
                'Dadra & Nagar Haveli' => 'DN',
                'Lakshadweep' => 'LD',
                'Puducherry' => 'PY',
                'Pondicherry' => 'PY'
            };
            
            if(addressType == 'zipCode'){
                //System.Debug('Inside if block for zipCode'+objSchool.Name);
                objLead.StateCode = stateCodes.get(result?.state);
                System.Debug(objLead.StateCode);
                //objLead.CountryCode = 'IN';
                
                objLead.City = result?.city;
                postalCodeMessage = result.postalCodeMessage;
                System.debug('succ');
            }
            else if(addressType == 'DI_zipCode'){
                objLead.Degree_Institution_Address__StateCode__s = stateCodes.get(result?.state);
                System.Debug(objLead.Degree_Institution_Address__StateCode__s);
                objLead.Degree_Institution_Address__CountryCode__s = 'IN';
                objLead.Degree_Institution_Address__City__s = result?.city;
                postalCodeMessage = result.postalCodeMessage;
                System.debug('Inside if block for City: ' + objLead.Degree_Institution_Address__City__s);
                System.debug('Inside if block for Degree_Institution_Address: ' + objLead.Degree_Institution_Address__StateCode__s);
                System.debug('Inside else block for Degree_Institution_Address: ' + objLead.Degree_Institution_Address__CountryCode__s);
            }
            else{
                objLead.Permanent_Address__StateCode__s = stateCodes.get(result?.state);
                System.Debug(objLead.StateCode);
                objLead.Permanent_Address__CountryCode__s = 'IN';
                objLead.Permanent_Address__City__s = result?.city;
                postalCodeMessage = result.postalCodeMessage;
            }
            
            // objLead.State = result.state;
        }
        
        public List<String> getLstHSCBoardName() {
            return new List<String>{
                'CENTRAL BOARD OF SECONDARY EDUCATION',
                'COUNCIL FOR THE INDIAN SCHOOL CERTIFICATE EXAMINATIONS',
                'A LEVEL OF GENERAL CERTIFICATE OF EDU.,CAMBRIDGE UNIVERSITY(IGSE)',
                'NATIONAL INSTITUTE OF OPEN SCHOOLING',
                'INTERNATIONAL BACCALAUREATE',
                'EDEXCEL,LONDON(UK)',
                'ANDHRA PRADESH BOARD OF INTERMEDIATE EDUCATION',
                'ASSAM HIGHER SECONDARY EDUCATION COUNCIL',
                'BIHAR INTERMEDIATE EDUCATION COUNCIL (BIHAR BOARD)',
                'CHATTISGARH BOARD OF SECONDARY EDUCATION',
                'GOA BOARD OF SECONDARY AND HIGHER SECONDARY EDUCATION',
                'GUJARAT SECONDARY EDUCATION BOARD',
                'HARYANA BOARD OF EDUCATION',
                'H P BOARD OF SCHOOL EDUCATION',
                'JAMMU AND KASHMIR STATE BOARD OF SCHOOL EDUCATION',
                'JHARKHAND ACADEMIC COUNCIL',
                'KARNATAKA BOARD OF PRE UNIVERSITY EDUCATION',
                'KERALA BOARD OF PUBLIC EXAMINATIONS',
                'MADHYA PRADESH BOARD OF SECONDARY EDUCATION',
                'MAHARASTRA STATE BOARD OF SECONDARY AND HR.SEC.EDUCATION',
                'MANIPUR COUNCIL OF HIGHER SECONDARY EDUCATION',
                'MEGHALAYA BOARD OF SECONDARY EDUCATION',
                'MIZORAM BOARD OF SCHOOL EDUCATION',
                'NAGALAND BOARD OF SCHOOL EDUCATION',
                'ODISHA COUNCIL OF HIGHER SECONDARY EDUCATION',
                'PUNJAB SCHOOL EDUCATION BOARD',
                'RAJASTHAN BOARD OF SECONDARY EDUCATION',
                'TAMIL NADU BOARD OF HIGHER SECONDARY EDUCATION',
                'TELANGANA STATE BOARD OF INTERMEDIATE EDUCATION',
                'TRIPURA BOARD OF SECONDARY EDUCATION',
                'U P BOARD OF HIGH SCHOOL AND INTERMEDIATE EDUCATION',
                'UTTARANCHAL SHIKSHA EVAM PARIKSHA PARISHAD',
                'WEST BENGAL COUNCIL OF HIGHER SECONDARY EDUCATION',
                'ALIGARH MUSLIM UNIVERSITY, ALIGARH',
                'BANASTHALI VIDYAPEETH, RAJASTHAN',
                'DAYALBAGH EDUCATIONAL INSTITUTE, AGRA',
                'JAMIA MILIA ISLAMIA, NEW DELHI',
                'RAJIV GANDHI UNIVERSITY OF KNOWLEDGE TECHNOLOGIES, HYDERABAD',
                'VISHWA BHARTI UNIVERSITY, SHANTINIKETAN, BIRBHOOM,WB',
                'OTHERS'
            };
            
        }

        public static String getRecordTypeId(String objName, String name) {
            return Schema.getGlobalDescribe().get(objName).getDescribe().getRecordTypeInfosByName().get(name).getRecordTypeId();
        }
        
        public class DocumentDetails {
            public string documentTitle {get;set;}
            public string documentDescription {get;set;}
            public Boolean isMandatory {get;set;}
            public Boolean isIfNeeded {get;set;}
            public string documentLink {get;set;}
            public string documentLinkId {get;set;}
            public string acceptedFormat {get;set;}
            public string minimumSizeAllowed {get;set;}
            public string maximumSizeAllowed {get;set;}
            public Boolean isProvisionalApplicable {get;set;}
            public string provisionalDisclaimer {get;set;}
            public Boolean isProvisionalTaken {get;set;}
            public DocumentDetails() {
                this.documentTitle = '';
                this.documentDescription = '';
                this.isMandatory = false;
                this.isIfNeeded = false;
                this.documentLink = '';
                this.documentLinkId = '';
                this.acceptedFormat = '';
                this.minimumSizeAllowed = '';
                this.maximumSizeAllowed = '';
                this.isProvisionalApplicable = false;
                this.provisionalDisclaimer = '';
                this.isProvisionalTaken = false;
            }
        }
        
        public class DocRelated {
            public Id docId {get;set;}
            public String docUrl {get;set;}
            public String docStatus {get;set;}
            public String docName {get;set;}
            public DocumentDetails documentDetails {get;set;}
        }
        
        public class WorkExperienceField{
            public Id workExperienceId {get;set;}
            public String companyName {get; set;}
            public String jobTitle {get; set; }
            public String jobFunction {get; set;}
            public String salary {get; set;}
            public Decimal workExperienceMonth {get; set;}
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
    }