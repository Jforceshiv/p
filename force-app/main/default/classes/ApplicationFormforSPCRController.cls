/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-17-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD')
public without sharing class ApplicationFormforSPCRController {

    public Id recordId{ get; set; }
    public Service_Provider_Change_Request__c objSPCR{ get; set; }
    // public List<Document__c> lstDoc { get; set; }
    public string uplodadedDocumentString {get;set;}
    public Map<Id, DocumentDetails> mapOfDocLinkIdVsDocRelated {get;set;}
    public String isAllDocumentSubmitted {get; set;}

    public ApplicationFormforSPCRController() {

        if (apexpages.currentPage().getParameters().get('id') != null && apexpages.currentPage().getParameters().get('id') != '') {
            recordId = apexpages.currentPage().getParameters().get('id');
        }
        if(recordId!=null){
            objSPCR = getSPCRrecord(recordId);
            objSPCR = objSPCR.clone();
            objSPCR.Id = null;
        }
        mapOfDocLinkIdVsDocRelated = new Map<Id, DocumentDetails>();
        uplodadedDocumentString = '';
        getDocumentList();
        isAllDocumentSubmitted = null;

        System.debug('Type_of_Change__c-->' + objSPCR.Type_of_Change__c);

    }

    public Service_Provider_Change_Request__c getSPCRrecord(Id recordId) {
        List<Service_Provider_Change_Request__c> lstSPCR = [SELECT Service_Provider__r.Service_Provider_Onboarding__r.Name,Type_of_Change__c,Current_Company_Name__c,Current_Service_Provider_Type__c,New_Service_Provider_Type__c,
        New_Company_Name__c,Current_GST_Number__c,New_GST_Number__c,Current_Account_Type__c,Current_IFSC_Code__c,Current_Bank_Account_Number__c,Current_Bank_Name_and_Branch__c,
        Current_MICR_Code__c,New_Account_Type__c,New_IFSC_Code__c,New_Bank_Account_Number__c,New_Bank_Name_and_Branch__c,N_MICR_Code__c,Current_Address__Street__s,
        Current_Address__City__s,Current_Address__StateCode__s,Current_Address__CountryCode__s,Current_Address__PostalCode__s,New_Address__Street__s,Reason_for_Change__c,
        New_Address__City__s,New_Address__StateCode__s,New_Address__CountryCode__s,New_Address__PostalCode__s FROM Service_Provider_Change_Request__c 
        WHERE Id = :recordId LIMIT 1];
        
        return lstSPCR[0];
    }

    public PageReference handleSubmit(){
        try{
            Service_Provider_Change_Request__c updateSPCR = objSPCR;
            updateSPCR.Id = recordId;
            update updateSPCR;
            PageReference pageRef = new PageReference('/ApplicationFormforSPCR?id='+recordId+'&tab=document');
            pageRef.setRedirect(true);
            return pageRef;
        }catch(Exception e){
            System.debug(e);
            PageReference pageRef = new PageReference('/ApplicationFormforSPCR?id='+recordId);
            pageRef.setRedirect(true);
            return pageRef;
        }
    }

    public void getDocumentList(){
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved'};

        for (Document__c objDoc : [SELECT Id, Document_Name__c, Document_Url__c,Reason__c,Status__c FROM Document__c WHERE Service_Provider_Change_Request__c =:recordId ]) {
            DocumentDetails documentDetails = new DocumentDetails();
            documentDetails.documentLinkId = objDoc.Id;
            documentDetails.documentTitle = objDoc.Document_Name__c;
            documentDetails.docId = objDoc.Id;
            documentDetails.docUrl = objDoc.Document_Url__c;
            documentDetails.reason = objDoc.Reason__c;
            documentDetails.status = String.isBlank(objDoc.Status__c) ? 'Document Created' :  setOfDocStatusApproved.contains(objDoc.Status__c) ? 'Document Submitted' : objDoc.Status__c;
            mapOfDocLinkIdVsDocRelated.put(objDoc.Id, documentDetails);
        }
    }

    public void uploadImageToBackend() {
        system.debug('uplodadedDocumentString --> ' + uplodadedDocumentString);
        Map<String, Object> mapOfUploadedDocument = (Map<String, Object>)JSON.deserializeUntyped(uplodadedDocumentString);
        List<Document__c> lstDoc = new List<Document__c>();
        for (String docLinkId : mapOfUploadedDocument.keySet()) {
            if (mapOfDocLinkIdVsDocRelated.containsKey(docLinkId)) {
                String fileJson = JSON.serialize(mapOfUploadedDocument.get(docLinkId));
                FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(fileJson, FileUploadWrapper.class);
                DocumentDetails docRelated = mapOfDocLinkIdVsDocRelated.get(docLinkId);
                String documentId = docRelated.docId;
                String documentStatus = 'Document Submitted';
                fileUpload.recordId = documentId;
                // UploadFilesUsingContentVersionHandler uploadFiles = new UploadFilesUsingContentVersionHandler();
                // String url = uploadFiles.uploadFilesOnContentVersion(fileUpload);
                fileUpload.folderName = 'ServiceProvider';
                fileUpload.referenceNumber = (objSPCR.Service_Provider__r.Service_Provider_Onboarding__r.Name).replace(' ', '');
                String url =  GoogleCloudStorageBucketController.upload(fileUpload);
                if(url == 'NOT OK'){
                    continue;
                }
                lstDoc.add(new Document__c(Id= documentId, Document_Url__c = url, Status__c = documentStatus));
                system.debug(url);
                docRelated.docId = documentId;
                docRelated.docUrl = url;
                docRelated.status = 'Document Submitted';
                mapOfDocLinkIdVsDocRelated.put(docLinkId, docRelated);
            }
        }

        update lstDoc;
        
        uplodadedDocumentString = '';       
        system.debug(JSON.serialize(mapOfDocLinkIdVsDocRelated));
    }

    public void submitDocuments(){
        Set<String> setOfDocStatusApproved = new Set<String>{'Document Submitted', 'Document Re-Submitted', 'Document Approved'};
        Integer noOfDocumentApprovedOrSumbmitted = 0;
        for(DocumentDetails docRelated : mapOfDocLinkIdVsDocRelated.values()){
            if (setOfDocStatusApproved.contains(docRelated.status)) {
                noOfDocumentApprovedOrSumbmitted ++ ;
            }
        }

        isAllDocumentSubmitted = noOfDocumentApprovedOrSumbmitted >= mapOfDocLinkIdVsDocRelated.size() ? 'true' : 'false';
        if(isAllDocumentSubmitted == 'true'){ 
            update new Service_Provider_Change_Request__c(Id = recordId,Document_Status__c = 'Submitted');
        }
    }

    public class DocumentDetails {
        public Id documentLinkId {get;set;}
        public string documentTitle {get;set;}
        public string reason {get;set;}
        public Id docId {get;set;}
        public String docUrl {get;set;}
        public String docName {get;set;}
        public String status {get; set;}
    }
    
}