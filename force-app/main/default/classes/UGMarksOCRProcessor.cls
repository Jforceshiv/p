/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-26-2026
 * @last modified by  : SHIV GUPTA
 **/
public with sharing class UGMarksOCRProcessor {
    
    @AuraEnabled
    public static Decimal calculateUGPercentage(String accountId) {
        
        String promptVersion = 'v1';
        
        
        try {
            System.debug('----> running');
            
            // Build request body
            Map<String, Object> requestBody = new Map<String, Object>();
            requestBody.put('account_ids',new List<String>{accountId});
            requestBody.put('prompt_version', promptVersion);
            
            // HTTP request
            HttpRequest req = new HttpRequest();
            req.setEndpoint(System.label.OCR_API);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            req.setTimeout(120000);
            List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
            ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
            apiRequestWrapper.typeOfRequest = 'OCR UG Marks API';
            apiRequestWrapper.apiName = 'UG Marks Calculate ';
            apiRequestWrapper.recordId = accountId;
            apiRequestWrapper.request = req.getBody();
            
            Http http = new Http();
            HttpResponse response = http.send(req);
            
            if (response.getStatusCode() == 200) {
                String jsonResponse = response.getBody();
                apiRequestWrapper.response = jsonResponse;
                apiRequestWrapper.isSuccess = true;
                ApiResponse res =
                    (ApiResponse) JSON.deserialize(response.getBody(), ApiResponse.class);
                
                if (res != null && res.documents != null && !res.documents.isEmpty()) {
                    
                    Decimal percentage = res.documents[0].percentage;
                    apiRequestWrapperList.add(apiRequestWrapper);
                    ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                    updatePercentage(accountId, percentage);
                    
                    
                    System.debug('Saved Percentage: ' + percentage);
                    
                    return percentage;
                }
            } else {
                apiRequestWrapper.response = response.getBody();
                System.debug('Success apiRequestWrapper--->'+apiRequestWrapper);
                apiRequestWrapperList.add(apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                System.debug('OCR API Error: ' + response.getBody());
            }
            
        } catch (Exception e) {
            System.debug('Exception-->: ' + e.getMessage());
            SendEmailHandler.sendErrorEmailToSFDCDeveloper('Face Compare API call failed.)', e.getMessage());
        }
        
        return null;
    }
    public static void updatePercentage(String accountId, Decimal percentage){
        
        List<Document__c> docs = [
        SELECT Id, Account__c, Document_Name__c, Final_percentage__c 
        FROM Document__c 
        WHERE Account__c = :accountId 
        AND Document_Name__c = 'UG Marks Statement'
        LIMIT 1
    ];
        
        if(!docs.isEmpty()){
            Document__c doc = docs[0];
            
            doc.Final_percentage__c = percentage;
            
            update doc;
        } else {
            System.debug('No Document found for Account: ' + accountId);
        }
    }
    
    public class ApiResponse {
        public String message;
        public Integer total_documents;
        public List<Document> documents;
    }
    
    public class Document {
        public Decimal percentage;
    }
}