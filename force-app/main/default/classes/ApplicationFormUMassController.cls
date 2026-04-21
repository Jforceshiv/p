/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 04-01-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD')
public without sharing class ApplicationFormUMassController {
    public SessionUser objSessionUser { get; set; }
    public School__c objSchool {get;set;}
    public Lead objLead {get;set;}
    public String recordId {get;set;}
    public String redirectURL;
    public List<SelectOption> items {get;set;}
    public Map<String, Work_Experience__c> mapOfNameVsWk {get; set;}
    public Map<String, Id> mapOfWKNaMEVsWkId {get; set;}
    public string sectionName {get;set;}
    public Boolean isStudentHaveWk {get;set;}
    public List<DocumentDetails> lstDocumentDetails {get;set;}
    public string uplodadedDocumentString {get;set;}
    public Map<Id, DocRelated> mapOfDocLinkIdVsDocRelated {get;set;}
    public String errorMessage {get;set;}
    public Id studentDocumentRecordTypeId;
    public Map<String, Id> mapOfObjectNameVsRecordTypeId {get;set;}
    public list<WorkExperienceField> lstWorkExperienceField {get;set;}
    public Set<Id> removedWorkExperience {get;set;}
    public List<SelectOption> getWorkExperienceSalary{get; set;}
    public List<SelectOption> getWorkExperienceJobFunction {get; set;}
    public List<SelectOption> lstSelectOptionForScholarship {get;set;}
    public Map<String, DocRelated> mapOfScholrshipNameVsDocRelated {get;set;}
    public string scholarshipSelected {get;set;}
    public Boolean showMathemathicalBackgroundField {get;set;}
    public Boolean isLastForDocumentSubmissionOver {get;set;}
    public String dateOfBirth {get;set;}
    public String postalCode {get;set;}
    public String postalCodeMessage {get;set;}

    public ApplicationFormUMassController() {
        objSessionUser = new SessionUser();
        isStudentHaveWk = false;
        recordId = null;
        redirectURL = null;
        validateSession();
        mapOfNameVsWk = new  Map<String, Work_Experience__c>();
        mapOfWKNaMEVsWkId = new Map<String, Id>();
        lstDocumentDetails = new List<DocumentDetails>();
        sectionName = '';
        uplodadedDocumentString = '';
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocRelated>();
        errorMessage = '';
        lstWorkExperienceField = new list<WorkExperienceField>();
        removedWorkExperience = new Set<Id>();
        lstSelectOptionForScholarship = new List<SelectOption>();
        mapOfScholrshipNameVsDocRelated = new Map<String, DocRelated>();
        // studentDocumentRecordTypeId = Schema.SObjectType.Document__c.getRecordTypeInfosByName().get('Student Document').getRecordTypeId();
        mapOfObjectNameVsRecordTypeId = new Map<String, Id>();
        scholarshipSelected = '';
        showMathemathicalBackgroundField = false;
        isLastForDocumentSubmissionOver = false;
        if (String.isNotBlank(recordId) ) {
            objLead = getLeadDetails(recordId);
            objSchool = SchoolUtility.getSchoolDetails(objLead.School__c);
            items = getItems();
            getWorkExperience(recordId);
            checkDocumentSubmissionWindow();
            getDocumentDetails(objLead.Program__c);
            getDocumentList();
            getScholarshipDetails(objLead.Program__c);
            getScholarshipApplication();
            dateOfBirth = objLead.Date_of_Birth__c == null ? null : Datetime.newInstance(objLead.Date_of_Birth__c.year(),objLead.Date_of_Birth__c.month(),objLead.Date_of_Birth__c.day()).format('yyyy-MM-dd');

        }
        if (objLead == null && String.isBlank(redirectURL)) {
            redirectURL = '/PageNotFound';
        }
        
        if (lstWorkExperienceField.isEmpty()) {
            addExperience();
        }
    }
    public void consentDateTime() {
        objLead.Consent_Time__c = DateTime.now();
        
      
    }

    public List<SelectOption> getCountryCodeValues(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Lead.Countrycode.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        List<String> countryLst = String.isNotBlank(Label.Country_Allowed_In_UMass) ? Label.Country_Allowed_In_UMass.split(';') : new List<String>();
        Boolean selectAllCountry = countryLst.size() == 1 && countryLst[0] == 'false' ? true: false;
        Set<String> setOfAllowedCountry = new Set<String>(countryLst);
        options.add(new SelectOption('','Country'));
        for( Schema.PicklistEntry option : pickLists) {
            if (selectAllCountry) {
                options.add(new SelectOption(option.getValue(), option.getLabel()));
            } else if (setOfAllowedCountry.contains(option.getValue())) {
                options.add(new SelectOption(option.getValue(), option.getLabel()));
            }
        }
        return options;
    }

    public void checkDocumentSubmissionWindow() {
        isLastForDocumentSubmissionOver = objLead.Batch__r.Last_Date_For_Document_Submission__c != null && Date.today() > objLead.Batch__r.Last_Date_For_Document_Submission__c;
        List<String> lstAllowedDocumentSubmission = objLead.Batch__r.Allow_Document_Submission__c != null ? objLead.Batch__r.Allow_Document_Submission__c.split(';') : new List<String>();
        if (lstAllowedDocumentSubmission.contains(objLead.Reference_Number__c)) {
            isLastForDocumentSubmissionOver = false;
        }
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
    * @author Suyog Deshmukh | 07-29-2024 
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

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param programId 
    **/
    public void getDocumentDetails(Id programId) {
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Accepted_Format__c, Eligible_Documents__r.Document_Description__c, Max_File_Size__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId   ]) {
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
            lstDocumentDetails.add(documentDetails);
            DocRelated docRelated = new DocRelated();
            docRelated.documentDetails = documentDetails;
            mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, docRelated);
        }
    }

    public void getScholarshipDetails(Id programId) {
        lstSelectOptionForScholarship.add(new SelectOption('', '--None--'));
        for (Program_Scholarship__c objScholarship : [SELECT Id, Discount__c, Scholarship_Description__c, Scholarship_Disclaimer__c, Scholarship_Name__c, Accepted_Format__c FROM Program_Scholarship__c WHERE Program__c = :programId]) {
            lstSelectOptionForScholarship.add(new SelectOption(objScholarship.Id , objScholarship.Scholarship_Name__c));
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objScholarship.Id;
            documentDetails.documentTitle = objScholarship.Scholarship_Name__c + ' ('+objScholarship.Discount__c+'% scholarship)';
            documentDetails.documentDescription = objScholarship.Scholarship_Disclaimer__c;
            documentDetails.acceptedFormat = String.isNotBlank(objScholarship.Accepted_Format__c) ? objScholarship.Accepted_Format__c : '.jpg;.jpeg;.png;.pdf';
            FileSizeAllowed FileSizeAllowed = getFileSizeAllowed(null);
            documentDetails.maximumSizeAllowed = FileSizeAllowed.maximumSizeAllowed;
            documentDetails.minimumSizeAllowed = FileSizeAllowed.minimumSizeAllowed;
            DocRelated docRelated = new DocRelated();
            docRelated.documentDetails = documentDetails;
            docRelated.docName = objScholarship.Scholarship_Name__c;
            mapOfScholrshipNameVsDocRelated.put(objScholarship.Id, docRelated);
        }
    }

    public void getScholarshipApplication() {
        for (Scholarship_Application__c objSchApplication : [SELECT Id, Scholarship_Name__c, Document_Url__c, Program_Scholarship__c, Scholarship_Status__c FROM Scholarship_Application__c WHERE Lead__c =:recordId ]) {
            if (mapOfScholrshipNameVsDocRelated.containsKey(objSchApplication.Program_Scholarship__c)) {
                system.debug(objSchApplication);
                DocRelated docRelated = mapOfScholrshipNameVsDocRelated.get(objSchApplication.Program_Scholarship__c);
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
        for (Document__c objDoc : [SELECT Id, Program_Eligible_Documents__c, Document_Url__c FROM Document__c WHERE Lead__c=: recordId ]) {
            if (mapOfDocLinkIdVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                DocRelated docRelated = mapOfDocLinkIdVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                docRelated.docId = objDoc.Id;
                docRelated.docUrl = objDoc.Document_Url__c;
                mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, docRelated);
            }
        }
        system.debug('mapOfDocLinkIdVsDocRelated --> ' + JSON.serialize(mapOfDocLinkIdVsDocRelated));
        system.debug('lstDocumentDetails --> ' + JSON.serialize(lstDocumentDetails));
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
        try {
            system.debug('Name --> ' + objLead.FirstName + ' ' + objLead.LastName);
            system.debug('dateOfBirth --> ' + dateOfBirth);
            objLead.Date_of_Birth__c = dateOfBirth != null && dateOfBirth != '' ? Date.valueOf(dateOfBirth) : null;
            errorMessage = '';
            objLead.Id = recordId;
            objLead.Notify_Lead_Activity__c = true;
            update objLead; //NOPMD
            objLead.Id = null;
            system.debug('sectionName --> ' + sectionName);
            system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
            system.debug('lstWorkExperienceField --> ' + lstWorkExperienceField);
            if (sectionName == 'Personal Information') {
                updateWorkExperience();
                getWorkExperience(recordId);
            }
            if (sectionName == 'Additional Documents' && String.isNotBlank(uplodadedDocumentString)) {
                getDocumentList();
            }
            uplodadedDocumentString = '';
        }catch(Exception e){
            errorMessage = 'Something went wrong. Please try again.';
            System.debug('Error-->' + String.valueof(e));
        }
        return null;
    }

    public void createScholarshipApplication() {
        List<Scholarship_Application__c> lstSchAppToInsert = new List<Scholarship_Application__c>();
        if (mapOfScholrshipNameVsDocRelated.containsKey(scholarshipSelected)) {
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Scholarship_Application__c')) {
                mapOfObjectNameVsRecordTypeId.put('Scholarship_Application__c', getRecordTypeId('Scholarship_Application__c', objSchool.Name));
            }
            DocRelated docRelated = mapOfScholrshipNameVsDocRelated.get(scholarshipSelected);
            if (String.isBlank(docRelated.docId)) {
                lstSchAppToInsert.add(new  Scholarship_Application__c(Lead__c = recordId, Program_Scholarship__c= docRelated.documentDetails.documentLinkId, Scholarship_Status__c = 'Applied', RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Scholarship_Application__c')));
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
            List<Work_Experience__c> lstWorkExperience = new List<Work_Experience__c>();
            system.debug('lstWorkExperienceField --> ' + lstWorkExperienceField);
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Work_Experience__c')) {
                mapOfObjectNameVsRecordTypeId.put('Work_Experience__c', getRecordTypeId('Work_Experience__c', objSchool.Name));
            }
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
            update objLead; //NOPMD
            objLead.Id = null;
            // update new Lead(Id = recordId, Status= 'Application Submit');
            PageReference pgURL = new PageReference('/ApplicationPayment?id='+recordId);
            pgURL.setRedirect(true);
            return pgURL;
        } catch (Exception e) {
            errorMessage = 'Something went wrong.';
            system.debug(e);
        }
        return null;
    }

    public List<SelectOption> getMSPicklist {
        get {
            List<SelectOption> options = new List<SelectOption>();
            for( Schema.PicklistEntry obj : Lead.Race__c.getDescribe().getPicklistValues()) {
                options.add(new SelectOption(obj.getValue(), obj.getLabel()));
            } 
            return options;
        }  
        set;
    }

    public String[] MSItems { 
        get {
            List<String> selected = new List<String>();
            List<SelectOption> options = this.getMSPicklist;
            for(SelectOption obj : options) {
                if (this.objLead.Race__c !=null && this.objLead.Race__c.contains(obj.getValue()))
                    selected.add(obj.getValue());
            }
            return selected;
        }public set {
            String selectedCheckBox = '';
            for(String s : value) {
                if (selectedCheckBox == '') 
                    selectedCheckBox += s;
                else selectedCheckBox += ';' + s;
            }
            objLead.Race__c= selectedCheckBox;
        }
    } 

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    **/
    public void uploadImageToBackend() {
        errorMessage = '';
        system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
        if (!isLastForDocumentSubmissionOver) {
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Document__c')) {
                mapOfObjectNameVsRecordTypeId.put('Document__c', getRecordTypeId('Document__c', objSchool.Name));
            }
            if(!mapOfObjectNameVsRecordTypeId.containsKey('Scholarship_Application__c')) {
                mapOfObjectNameVsRecordTypeId.put('Scholarship_Application__c', getRecordTypeId('Scholarship_Application__c', objSchool.Name));
            }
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
                        objDoc.RecordTypeId = mapOfObjectNameVsRecordTypeId.get('Document__c');
                        upsert objDoc; 
                        system.debug(url);
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                    } else {
                    System.debug('uploadImageToBackend: Error while uploading image to backend');
                    errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Application Form UMass Page', 'ApplicationFormUMassController.uploadImageToBackend', recordId);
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
                        upsert schApp;
                        system.debug(url);
                        docRelated.docId = schApp.Id;
                        docRelated.docUrl = url;
                        mapOfScholrshipNameVsDocRelated.put(docLinkId, docRelated);
                    } else {
                    System.debug('uploadImageToBackend: Error while uploading image to backend');
                    errorMessage = GlobalErrorHandler.handleError('Document_Upload_Failure', 'Application Form UMass Page', 'ApplicationFormUMassController.uploadImageToBackend', recordId);
                }
                }
            }
        }
        uplodadedDocumentString = '';
        
        system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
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

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @return String 
    **/
    public String leadQuery() {
        return 'SELECT Id, School__c, Email, LastName, MiddleName, Lead.Consent_Status__c, Consent_Time__c,Batch__r.Application_Start_Date__c, Date_of_Birth__c, Salutation, FirstName, Country, State, Address,'+
        'Countrycode, StateCode, Gender__c, Community__c, Community_Others__c, Government_Issued_Document_Number__c, Religion__c, Linkedin_Profile__c, Father_Name__c, Mother_Name__c, Occupation__c,'+ 
        'Parents_Mobile_Contact_No__c, Parents_Annual_Income__c, Parents_Mail_Id__c, Street, City, PostalCode, Nationality__c, Locality__c, MobilePhone, Are_you_a_citizen_of_India__c,'+
        'HSC_Education_Board__c,Reason_For_No_Experience__c, Other_Reason__c,Year_Obtained_12th__c, Name_of_Institution_12th__c, Location_of_Institution_12th__c, Course_Name_Graduation__c, Total_Duration_in_Years_Graduation__c, Degree_granting_Institution__c,'+
        'Year_Obtained_Graduation__c, Graduation_Marks__c, Course_Name_Post_Graduation__c, Total_Duration_in_Years_Post_Graduation__c, Degree_granting_Institution_Post_Graduat__c,'+ 
        'Year_Obtained_Post_Graduation__c,  Batch__r.Terms_Disclaimer__c, Have_you_Completed_Post_Graduation__c,Mother_Tongue__c,Other_Mother_Tongue__c,'+
        'Admission_Agreement_Accepted__c, Program__c, Program__r.Program_Name__c, Reference_Number__c, Status, Religion_Others__c, Degree_granting_Institution_Others__c, Batch__r.Introduction_Disclaimer__c,'+
        'Preferred_First_Name__c, Former_Last_Name__c, Is_this_a_Mobile_Phone__c, Gender_Identity__c, Ethnicity__c, Document_Issuing_Country__c, English_Language_Proficiency__c, Full_Name_On_Terms_And_Condition__c,'+
        'Race__c, Country_Of_Graduation__c, State_Of_Graduation__c, Program_of_Study_Graduation__c, Full_Name_as_per_UG_Certificate__c, DEB_Id__c, Undergraduate_Cumulative_Percentage__c, Country_Dialing_Code__c, Batch__r.Allow_Document_Submission__c, Batch__r.Last_Date_For_Document_Submission__c'+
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

    public void updateAddressDetails() {
        if(String.isNotBlank(postalCode)) {
            try {
                // Create an instance of GeocodeController
                GeocodeController geocodeController = new GeocodeController();
                        
                // Call the processGeocode method
                GeocodeResult result = geocodeController.processGeocode(postalCode, System.Label.GeoCodeServiceType);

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
            'Andaman and Nicobar Islands' => 'AN',
            'Dadra and Nagar Haveli' => 'DN',
            'Lakshadweep' => 'LD',
            'Puducherry' => 'PY'
        };

        objLead.StateCode = stateCodes.get(result?.state);
        System.Debug(objLead.StateCode);
        objLead.CountryCode = 'IN';
        objLead.City = result.city;
        postalCodeMessage = result.postalCodeMessage;
        // objLead.State = result.state;
    }

    public static String getRecordTypeId(String objName, String name) {
        name = name == 'UMASS' ? 'UMass' : name;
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

    public class FileSizeAllowed {
        public string minimumSizeAllowed = '0';
        public string maximumSizeAllowed = String.valueOf(Integer.valueOf(label.Max_File_Size_Limit_In_MB) * 1024) ;
    }

    @RemoteAction
    public static List<School_Mapping__c> getUniversityList() {
        List<School_Mapping__c> universityList = [SELECT Id, Code__c, Form_Value__c, School__c, Type__c  FROM School_Mapping__c WHERE School__c ='UMASS' AND Type__c = 'Institute'];
        System.debug('University List --> ' + JSON.serialize(universityList));
        return universityList;
    }
}