/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-18-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class DigiLockerController {

    public String recordId;
    public String returnUrl;
    public String objectType;
    public Boolean isDocumentSectionVisible;
    public String rerenderedSection;

    // Separate data fetched flags for each variable
    public Boolean isRecordIdFetched;
    public Boolean isReturnUrlFetched;
    API_Key__mdt apiKey;
    public String clientId {get;set;}
    public List<SelectOption> lstOfDocumentsFetchedOptions {get;set;}
    public Map<Id, DocRelated> mapOfDocLinkIdVsDocRelated {get;set;}
    public List<DocumentDetails> lstDocumentDetails {get;set;}
    public Boolean isDocumentFetched {get;set;}
    public String jsonMapOfProgramSchIdVsDigiId {get;set;}
    public Map<String, String> mapOfDigiIdVsName;
    public RecordDetails recordDetails {get;set;}
    public Boolean showDigiLocker {get;set;}
    




    public DigiLockerController() {
        // Initialize all fetched flags to false
        isRecordIdFetched = false;
        isReturnUrlFetched = false;
        lstOfDocumentsFetchedOptions = new List<SelectOption>();
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocRelated>();
        lstDocumentDetails = new List<DocumentDetails>();
        isDocumentFetched = false;
        jsonMapOfProgramSchIdVsDigiId = '';
        mapOfDigiIdVsName = new Map<String, String>();
        recordDetails = new RecordDetails();
        showDigiLocker = true;

        
        system.debug('isDocumentSectionVisible --> ' + isDocumentSectionVisible);
    }

    // RecordId getter and setter
    public Id getRecordId() {
        return this.recordId;
    }

    public void setRecordId(Id recordId) {
        if(String.isBlank(this.recordId) && !isRecordIdFetched) {
            this.recordId = recordId;
            isRecordIdFetched = true;
            apiKey = getDigiLockerAPIKeys();
            getRecordDetails();
        }
    }

    // ReturnUrl getter and setter
    public String getReturnUrl() {
        return this.returnUrl;
    }

    public void setReturnUrl(String returnUrl) {
        if(String.isBlank(this.returnUrl) && !isReturnUrlFetched) {
            this.returnUrl = extractTextBetweenSlashes(returnUrl);
            isReturnUrlFetched = true;
        }
    }

    public String getObjectType() {
        return this.objectType;
    }

    public void setObjectType(String objectType) {
        if(String.isBlank(this.objectType)) {
            this.objectType = objectType;
        }
    }

    public void getDocumentDetails(Id programId) {
        Set<String> setOfDocsToNotInclude = new Set<String>{'Colored Passport Size Photo'};
        for (Program_Eligible_Documents__c objDocPro : [SELECT Id, isMandatory__c, Is_If_Needed__c, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c, Accepted_Format__c, Eligible_Documents__r.Document_Description__c, Max_File_Size__c, Is_Provisional_Option_Available__c FROM Program_Eligible_Documents__c WHERE Program__c = :programId AND Document_Name__c NOT IN :setOfDocsToNotInclude AND Is_Additional_Document__c = false ]) {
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
            docRelated.isProvisionalApplicable = objDocPro.Is_Provisional_Option_Available__c;
            mapOfDocLinkIdVsDocRelated.put(objDocPro.Id, docRelated);
        }
    }

    public void getDocumentList() {
        List<Document__c> lstDocToInsert = new List<Document__c>();

        Set<String> setOfDocStatusApproved = new Set<String>{'Document Approved', 'Document Initial Approval Granted', 'Document Final Approval Granted'};
        String documentQuery = 'SELECT Id, Program_Eligible_Documents__c, Document_Url__c, Status__c, Reason__c,Document_Source__c FROM Document__c';
        if (recordDetails.objectType == 'Lead') {
            documentQuery = documentQuery + ' WHERE Lead__c = :recordId';
        } else {
            documentQuery = documentQuery + ' WHERE Account__c = :recordId';
        }
        for (Document__c objDoc : Database.query(documentQuery)) {
            if (mapOfDocLinkIdVsDocRelated.containsKey(objDoc.Program_Eligible_Documents__c)) {
                DocRelated docRelated = mapOfDocLinkIdVsDocRelated.get(objDoc.Program_Eligible_Documents__c);
                docRelated.docId = objDoc.Id;
                docRelated.docUrl = objDoc.Document_Url__c;
                docRelated.docStatus = String.isBlank(objDoc.Status__c) ? 'Document Created' : objDoc.Status__c;
                docRelated.showDocument = String.isBlank(objDoc.Status__c) ? true : !setOfDocStatusApproved.contains(objDoc.Status__c);
                if(!docRelated.showDocument && recordDetails.isCitizenOfIndia && String.isNotBlank(objDoc.Document_Source__c) && objDoc.Document_Source__c == 'Self-attested'&&
                                                                String.isNotBlank(objDoc.Status__c) && objDoc.Status__c == 'Document Initial Approval Granted'){
                    docRelated.showDocument = true;
                }
                mapOfDocLinkIdVsDocRelated.put(objDoc.Program_Eligible_Documents__c, docRelated);
            }
        }
    }

    public API_Key__mdt getDigiLockerAPIKeys() {
        return [SELECT Base_Url__c, Expiry_Time__c, Token__c FROM API_Key__mdt WHERE DeveloperName = 'DigiLocker' LIMIT 1];
    }

    public PageReference initializeDigiLockerSession() {
        try {
            system.debug('https://' + ApexPages.currentPage().getHeaders().get('Host') + returnUrl + '&modeSelected=digiLocker');
            system.debug(returnUrl );
            fetchDocumentsFromDigiLocker();
            if (!isDocumentFetched) {
                // Create request
                DigiLockerRequest request = DigiLockerWebServiceHandler.createInitializeDigiLockerRequest(
                    recordDetails.studentName, 
                    recordDetails.studentEmail, 
                    recordDetails.studentMobilePhone, 
                    'https://' + ApexPages.currentPage().getHeaders().get('Host') + returnUrl + '&modeSelected=digiLocker',
                    recordDetails.schoolLogo,
                    apiKey.Expiry_Time__c == null ? 10 : Integer.valueOf(apiKey.Expiry_Time__c)
                );
                
                // Call the API
                DigiLockerResponse response = DigiLockerWebServiceHandler.initializeDigiLocker(request, apiKey);
                system.debug(JSON.serialize(response));
                
                if (response.success) {
                    isDocumentSectionVisible = false;
                    clientId = response.data.client_id;
                    System.debug('DigiLocker URL: ' + response.data.url);
                    System.debug('Token: ' + response.data.token);
                    System.debug('Expires in: ' + response.data.expiry_seconds + ' seconds');
                    System.debug('client_id: ' + clientId);
    
                    SessionManager obj = new SessionManager();
                    Map<String,String> mapOfParameters = obj.getSessionData();
                    mapOfParameters.put('client_id',response.data.client_id);
                    obj.updateSessionData(mapOfParameters);
                    PageReference pgURL = new PageReference(response.data.url);
                    pgURL.setRedirect(true);
                    return pgURL;
    
                    
                    
    
                    // Use the URL to redirect user to DigiLocker
                } else {
                    System.debug('API call failed: ' + response.message);
                }
                
            }
            
            
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        system.debug('mapOfDocLinkIdVsDocRelated --> ' + JSON.serialize(mapOfDocLinkIdVsDocRelated));
        system.debug('lstDocumentDetails --> ' + JSON.serialize(lstDocumentDetails));
        return null;
    }

    public void getDigiLockerDocuments() {

        try {
            
            DigiLockerListDocumentsResponse response = DigiLockerWebServiceHandler.listDocuments(clientId, apiKey);
            
            if (response.success) {
                System.debug('Total documents: ' + response.data.documents.size());
                lstOfDocumentsFetchedOptions.add(new SelectOption('','---None---'));
                SelectOption aadhaarOption = null;
                for (DigiLockerListDocumentsResponse.Document doc : response.data.documents) {
                    System.debug('Document: ' + doc.name);
                    System.debug('Type: ' + doc.doc_type);
                    System.debug('File ID: ' + doc.file_id);
                    System.debug('Issuer: ' + doc.issuer);
                    System.debug('---');
                    if (doc.file_id != null && String.isNotBlank(doc.name) && !checkIfDocIsRestricted(doc.name)) {
                        String docName = getDocumentName(doc);
                        if (docName != null && docName.equalsIgnoreCase('Aadhaar Photo')) {
                            aadhaarOption = new SelectOption(doc.file_id, docName);
                        } else {
                            // Add all other documents to the list immediately
                            lstOfDocumentsFetchedOptions.add(new SelectOption(doc.file_id, docName));
                        }
                        isDocumentFetched = true;
                        mapOfDigiIdVsName.put(doc.file_id, docName);
                    }

                    if (doc.file_id != null && doc.file_id == 'aadhaar') {
                        
                    }
                }

                if (aadhaarOption != null) {
                    lstOfDocumentsFetchedOptions.add(aadhaarOption);
                }
                
                // Process documents as needed
            } else {
                System.debug('API call failed: ' + response.message);
            }
            
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
    }

    public Boolean checkIfDocIsRestricted(string docName) {
        List<String> lstOfRestrictedDocNames = Label.DigiLocker_Restricted_Doc.split(';');
        return lstOfRestrictedDocNames.contains(docName);
    }

    public String getDocumentName(DigiLockerListDocumentsResponse.Document doc) {
        if (doc.file_id.contains('digilocker') && doc.name == 'Aadhaar Card') {
            return 'Aadhaar Photo';
        }else {
            return doc.name;
        }
    }

    public PageReference fetchDocumentsFromDigiLocker() {
        try {
            SessionManager obj = new SessionManager();
            Map<String, String> options = new Map<String, String>();
            Map<String,String> mapOfParameters = obj.getSessionData();
            system.debug(JSON.serialize(obj.getSessionData()));
            // Map<String,String> mapOfParameters = new Map<String,String>();
            // mapOfParameters.put('client_id', 'digilocker_ombIcQXzruONgfjoZEoq');
            if (!mapOfParameters.isEmpty() 
                && mapOfParameters.containsKey('client_id') 
                && DigiLockerWebServiceHandler.getStatus(mapOfParameters.get('client_id'), apiKey)) {
                
                clientId = mapOfParameters.get('client_id');
                getDocumentDetails(recordDetails.programId);
                getDocumentList();
                getDigiLockerDocuments();
            }
        } catch (Exception error) {
            System.debug('Error =>' + error.getMessage());
            System.debug('Line =>' + error.getLineNumber());
        }
        return null;
    }

    public PageReference fetchDocumentAndUploadToBucket() {
        List<Document__c> lstDocumentToUpsert = new List<Document__c>();
        if (jsonMapOfProgramSchIdVsDigiId != null) {
            Map<String, String> mapOfProgramSchIdVsDigiId = (Map<String, String>)JSON.deserialize(
                jsonMapOfProgramSchIdVsDigiId, 
                Map<String, String>.class
            );
            Id studentDocumentRecordTypeId = Schema.SObjectType.Document__c.getRecordTypeInfosByName().get('Student Document').getRecordTypeId();
            for (String docLinkId : mapOfProgramSchIdVsDigiId.keySet()) {
                if (mapOfDocLinkIdVsDocRelated.containsKey(docLinkId)) {
                    DocumentDataWithMimeTypeWrapper documentDataWithMimeTypeWrapper = DigiLockerWebServiceHandler.getDocumentFromDigiLocker(clientId, mapOfProgramSchIdVsDigiId.get(docLinkId), apiKey);
                    
                    
                    FileUploadWrapper fileUpload = new FileUploadWrapper();
                    fileUpload.folderName = recordDetails.folderName;
                    String fileName = mapOfDigiIdVsName.get(mapOfProgramSchIdVsDigiId.get(docLinkId)) + '.' + documentDataWithMimeTypeWrapper.mimeType;
                    fileUpload.PathOnClient = fileName;
                    fileUpload.Title = fileName;
                    fileUpload.VersionData = documentDataWithMimeTypeWrapper.documentData;
                    DocRelated docRelated = mapOfDocLinkIdVsDocRelated.get(docLinkId);
                    String documentId;
                    Document__c objDoc;
                    String documentStatus = 'Document Submitted';
                    if (docRelated.docId == null) {
                        objDoc = new  Document__c(Program_Eligible_Documents__c= docLinkId, Document_Name__c = docRelated.documentDetails.documentTitle.left(60), RecordTypeId=studentDocumentRecordTypeId);
                        if (recordDetails.objectType == 'Account') {
                            objDoc.Account__c = recordId;
                        } else if (recordDetails.objectType == 'Lead') {
                            objDoc.Lead__c = recordId;
                        }
                    } else {
                        documentStatus = recordDetails.objectType == 'Lead' ? documentStatus : docRelated.docStatus == 'Document Created' ? 'Document Submitted' : 'Document Re-Submitted';
                        documentId = docRelated.docId;
                        objDoc = new  Document__c(Id=documentId);
                    }
                    if (docRelated.isProvisionalApplicable) {
                        objDoc.Provisional_Status__c = 'Original Document Uploaded';
                    }
                    if (recordDetails.objectType == 'Lead') {
                        objDoc.Lead__c = recordId;
                    }
                    objDoc.Is_Provisional__c = false;

                    if(docRelated.documentDetails.documentTitle=='Photo ID Proof'){
                        objDoc.Type_of_Document__c= getDocumentType(mapOfDigiIdVsName.get(mapOfProgramSchIdVsDigiId.get(docLinkId)));
                    }
                    fileUpload.recordId = documentId;
                    fileUpload.documentBaseURL = recordDetails.documentBaseURL;
                    fileUpload.referenceNumber = recordDetails.referenceNumber;
                    String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                    
                    if (url != 'NOT OK') {
                        objDoc.Document_Url__c = url;
                        objDoc.Status__c = documentStatus;
                        objDoc.Document_Source__c = 'DigiLocker';
                        docRelated.docId = objDoc.Id;
                        docRelated.docUrl = url;
                        mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
                        lstDocumentToUpsert.add(objDoc);
                    }
                }
            }
        }
        if (lstDocumentToUpsert.size() > 0) {
            upsert lstDocumentToUpsert;
            saveDocumentDeclaration();
        }
        return null;
    }

    public void saveDocumentDeclaration(){
        if (recordDetails.objectType == 'Lead') {
            Lead objLead = new Lead();
            objLead.Id = recordId;
            objLead.Document_Disclaimer_Accepted__c = true;
            objLead.Document_Disclaimer_Accepted_Date_Time__c = System.now();
            update objLead;

        } else if(recordDetails.objectType == 'Account'){
            Account objAccount = new Account();
            objAccount.Id = recordId;
            objAccount.Document_Disclaimer_Accepted__c = true;
            objAccount.Document_Disclaimer_Accepted_Date_Time__c = System.now();
            update objAccount;
        }
    }

    public void getRecordDetails() {
        recordDetails.recordId = recordId;
        recordDetails.objectType = objectType;
        if(recordDetails.objectType == 'Lead') {
            Lead objLead = getLeadDetail(recordDetails.recordId);
            recordDetails.programId = objLead.Program__c;
            recordDetails.folderName = objLead.School__r.Folder_Name__c;
            recordDetails.schoolLogo = objLead.School__r.Logo__c;
            recordDetails.schoolName = objLead.School__r.Name;
            recordDetails.documentBaseURL = objLead.School__r.Document_Base_URL__c;
            recordDetails.referenceNumber = objLead.Reference_Number__c;
            recordDetails.studentName = objLead.Name;
            recordDetails.studentEmail = objLead.Email;
            recordDetails.studentMobilePhone = objLead.MobilePhone;
            recordDetails.documentDisclaimer = objLead.Batch__r.Document_Disclaimer__c;
            recordDetails.isCitizenOfIndia = objLead.Are_you_a_citizen_of_India__c == 'No' ? false : true;
        } else if(recordDetails.objectType == 'Account') {
            Account objAccount = getAccountDetail(recordDetails.recordId);
            recordDetails.programId = objAccount.Program__c;
            recordDetails.folderName = objAccount.School__r.Folder_Name__c;
            recordDetails.schoolLogo = objAccount.School__r.Logo__c;
            recordDetails.schoolName = objAccount.School__r.Name;
            recordDetails.documentBaseURL = objAccount.School__r.Document_Base_URL__c;
            recordDetails.referenceNumber = objAccount.Reference_Number__c;
            recordDetails.studentName = objAccount.Name;
            recordDetails.studentEmail = objAccount.PersonEmail;
            recordDetails.studentMobilePhone = objAccount.PersonMobilePhone;
            recordDetails.documentDisclaimer = objAccount.Batch__r.Document_Disclaimer__c;
            recordDetails.isCitizenOfIndia = objAccount.Are_you_a_citizen_of_India__c == 'No' ? false : true;
            showDigiLocker = checkIfDigiLockerShouldBeVisible(objAccount);
        }
    }

    public String extractTextBetweenSlashes(String returnUrl) {
        try {
            // Get the full current page URL including domain
            PageReference currentPage = ApexPages.currentPage();
            String fullUrl = URL.getCurrentRequestUrl().toExternalForm();
            
            System.debug('Full URL: ' + fullUrl); // Debug to see what URL we're working with
            
            if (String.isBlank(fullUrl)) {
                return returnUrl;
            }
            
            // Remove protocol and domain part
            String domainPattern = 'https?://[^/]+';
            String pathPart = fullUrl.replaceFirst(domainPattern, '');
            
            System.debug('Path part: ' + pathPart); // Debug the path part
            System.debug('Path part: ' +  ApexPages.currentPage().getUrl()); // Debug the path part
            
            // Look for pattern //word/ in the path
            String[] pathSegments = pathPart.split('/');
        
            for (String segment : pathSegments) {
                if (String.isNotBlank(segment)) {
                    System.debug('First segment: ' + segment);
                    
                    // Check if segment is "apex" - if yes, return original returnUrl
                    if ('apex'.equalsIgnoreCase(segment)) {
                        return returnUrl;
                    }
                    
                    // Otherwise, return with extracted text
                    return '/' + segment + returnUrl;
                }
            }
            
            return returnUrl;
        } catch (Exception e) {
            System.debug('Error extracting text from URL: ' + e.getMessage());
            return returnUrl;
        }
    }

    public Boolean checkIfDigiLockerShouldBeVisible(Account objAccount) {
        // Set<String> setOfDoNotAllowDocumentStatus = new Set<String>{'Submitted', 'Re-submitted', 'Approved', 'Initial Approval Granted'};
        Set<String> setOfDoNotAllowDocumentStatus = new Set<String>{'Approved', 'Initial Approval Granted'};
        Set<String> setOfDoNotAllowAdmissionStatus = new Set<String>{'Confirmed', 'Admission Cancelled', 'Registration Cancelled', 'Alumni'};
        
        Boolean isDocumentStatusAllowed = String.isBlank(objAccount.Document_Status__c) ? 
            true : 
            !setOfDoNotAllowDocumentStatus.contains(objAccount.Document_Status__c);
        
        Boolean isAdmissionStatusAllowed = String.isBlank(objAccount.Admission_Status__c) ? 
            true : 
            !setOfDoNotAllowAdmissionStatus.contains(objAccount.Admission_Status__c);
        
        return isDocumentStatusAllowed && isAdmissionStatusAllowed;
    }

    public Lead getLeadDetail(Id leadId) {
        return [SELECT Id, Name, Email, MobilePhone, Program__c, School__r.Folder_Name__c, Reference_Number__c, School__r.Logo__c, School__r.Name, School__r.Document_Base_URL__c, Batch__r.Document_Disclaimer__c,Are_you_a_citizen_of_India__c FROM Lead WHERE Id = :leadId LIMIT 1];
    }

    public Account getAccountDetail(Id accId) {
        return [SELECT Id, Name, PersonEmail, PersonMobilePhone, Program__c, School__r.Folder_Name__c, Reference_Number__c, School__r.Logo__c, School__r.Name, School__r.Document_Base_URL__c, Admission_Status__c, Document_Status__c, Batch__r.Document_Disclaimer__c,Are_you_a_citizen_of_India__c FROM Account WHERE Id = :accId LIMIT 1];
    }

    public String getDocumentType(String documentName) {
        if (String.isBlank(documentName)) return null;
        if(documentName.containsIgnoreCase('aadhaar')) {
            return 'Aadhaar Card';
        } else if (documentName.containsIgnoreCase('passport')) {
            return 'Passport';
        }
        return null;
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
        public Boolean showDocument {get;set;}
        public DocumentDetails documentDetails {get;set;}
        public Boolean isProvisionalApplicable {get;set;}
        public DocRelated() {
            this.showDocument = true;
            this.isProvisionalApplicable = false;
        }
    } 

    public class FileSizeAllowed {
        public string minimumSizeAllowed = '0';
        public string maximumSizeAllowed = String.valueOf(Integer.valueOf(label.Max_File_Size_Limit_In_MB) * 1024) ;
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

    public class RecordDetails {
        public String recordId {get;set;}
        public String objectType {get;set;}
        public Id programId {get;set;}
        public String folderName {get;set;}
        public String documentBaseURL {get;set;}
        public String referenceNumber {get;set;}
        public String schoolLogo {get;set;}
        public String schoolName {get;set;}
        public String documentDisclaimer {get;set;}
        public String studentName {get;set;}
        public String studentEmail {get;set;}
        public String studentMobilePhone {get;set;}
        public Boolean isCitizenOfIndia {get;set;}
    }

}