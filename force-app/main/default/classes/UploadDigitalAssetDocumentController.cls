/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-31-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class UploadDigitalAssetDocumentController {

    /**
    * @description 
    * @author Hrithik Gupta | 03-16-2026 
    * @param recordId 
    * @return Boolean 
    **/
    @AuraEnabled(cacheable=true)
    public static String isDocumentUploadAllowed(Id recordId){
        try{
            // System.debug('isDocumentUploadAllowed --> ' + recordId);
            SP_Digital_Asset__c digitalAsset = [SELECT Id,Status__c FROM SP_Digital_Asset__c WHERE Id =: recordId LIMIT 1];
            // System.debug('digitalAsset --> ' + digitalAsset);
            if(String.isBlank(digitalAsset.Status__c) || new Set<String>{'Draft','Marketing Rejected','Sales Rejected'}.contains(digitalAsset.Status__c)){
                return 'allow';
            }else{
                return 'notAllow';
            }
        }catch(Exception e){
            System.debug(e.getMessage() + '---' + e.getLineNumber());
            throw new AuraHandledException('Something went wrong while uploading document. Please try again.');
        }
    }
    
    @AuraEnabled
    public static String uploadDigitalAssetDocument(String filesUploaded){
        try{
            String url = getDocumentUrl(filesUploaded);
            // System.debug('url-->'+url);
           FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(filesUploaded , FileUploadWrapper.class);
            if (url != 'NOT OK') {
                 update new SP_Digital_Asset__c(Id= fileUpload.recordId, URL__c = url);
                return 'Digital Asset Document Uploaded Successfully';
            }else{
                throw new AuraHandledException('Please refresh & try again.');
            }
        }catch(Exception e){
            System.debug(e.getMessage() + '---' + e.getLineNumber());
            throw new AuraHandledException('Something went wrong while uploading document. Please try again.');
        }
    }

    @AuraEnabled
    public static String getDocumentUrl(String filesUploaded){
        try{
            system.debug('uploadDigitalAssetDocument --> ' + filesUploaded);
            FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(filesUploaded , FileUploadWrapper.class);
            SP_Digital_Asset__c digitalAsset = [SELECT Id,Service_Provider__r.Service_Provider_Onboarding__r.Name FROM SP_Digital_Asset__c WHERE Id =: fileUpload.recordId Limit 1];
            String spName = digitalAsset.Service_Provider__r.Service_Provider_Onboarding__r.Name != null ? digitalAsset.Service_Provider__r.Service_Provider_Onboarding__r.Name : '';
            fileUpload.folderName = 'ServiceProvider/DigitalAssetDocuments';
            fileUpload.referenceNumber = spName.replace(' ', '');
            
            String url =  GoogleCloudStorageBucketController.upload(fileUpload);
            if (url != 'NOT OK') {
                return url;
            }else{
                throw new AuraHandledException('Unable to fetch document. Please try again.');
            }
        }catch(Exception e){
            System.debug(e.getMessage() + '---' + e.getLineNumber());
            throw new AuraHandledException('Something went wrong while fetching document. Please try again.');
        }
    }

    @AuraEnabled(cacheable=true)
    public static ProcessInstanceWorkitem getPendingApprovalForRecord(Id recordId) {
        List<ProcessInstanceWorkitem> pendingApprovals = [ SELECT Id, ActorId, Actor.Name, Actor.Email, ProcessInstanceId FROM ProcessInstanceWorkitem 
                                                            WHERE ProcessInstance.TargetObjectId = :recordId LIMIT 1];
        if(pendingApprovals.isEmpty()){
            // System.debug('No pending approvals found for record Id: ' + recordId);
            if(!Test.isRunningTest()){
                throw new AuraHandledException('Currently there is no review request for this record. Please try again.');
            }
            return null;
        } else {
            System.debug('Pending approval found: ' + pendingApprovals[0]);
            return pendingApprovals[0];
        }  
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isReviewRequest(Id recordId){
        SP_Digital_Asset__c digitalAsset = [SELECT Id, Status__c FROM SP_Digital_Asset__c WHERE Id =: recordId Limit 1];
        // System.debug('isReviewRequest --> ' + digitalAsset);
        if(new Set<String>{'Marketing Approved','Closed'}.contains(digitalAsset.Status__c)){
            // System.debug('isReviewRequest is false');
            return false;
        }else{
            // System.debug('isReviewRequest is true');
            return true;
        }
    }

    @AuraEnabled
    public static Boolean updateApprovalStatus(Id digitalAssetId,Id workItemId, String status,String comment,String documentUrl) {
        try {
            Savepoint sp = Database.setSavepoint();
            SP_Digital_Asset__c digitalAsset = [SELECT Id,Review_Comments__c,Review_Document__c,Status__c,Rejection_Reason__c FROM SP_Digital_Asset__c WHERE Id = :digitalAssetId LIMIT 1];
            if(isReviewRequest(digitalAssetId)){
                digitalAsset.Rejection_Reason__c = comment;
            }else{
                digitalAsset.Review_Comments__c = comment;
                digitalAsset.Review_Document__c = documentUrl;
            }
            
            update digitalAsset;
            if(!approveRecord(workItemId, status, comment)){
                Database.rollback(sp);
                return false;
            }
            return true;
        } catch (Exception e) {
            System.debug(e.getMessage() + '---' + e.getLineNumber());
            throw new AuraHandledException('Something went wrong while updating approval status. Please try again.');
        }
    }

    public static Boolean approveRecord(Id workItemId,String status,String comment) {
        Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
        req.setWorkitemId(workItemId);
        req.setAction(status);
        req.setComments(comment);
        
        Approval.ProcessResult result = Approval.process(req);
        System.debug('Approval result: ' + result.isSuccess());
        return result.isSuccess();
    }
}