/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @test class        : BatchClassSyncStudentPhotoOnVITTest
 * @last modified on  : 04-21-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class BatchClassSyncStudentPhotoOnVIT implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    
    public List<String> lstFailedRecords;
    public List<API_Request__c> lstAPIRequest = new List<API_Request__c>();
    public List<Account> lstAccountToUpdate = new List<Account>();
    public List<Document__c> lstOfDocumentToUpdate = new List<Document__c>();


    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<API_Request__c> lstAPIRequests = [SELECT Id,Account__c FROM API_Request__c WHERE Type_Of_Request__c='VIT' AND API_Name__c = 'VIT Photo Sync' AND Success__c = FALSE AND Account__r.Photo_Synced_on_VIT__c = FALSE];
        List<Id> lstAccountIds = new List<Id>();
        for (API_Request__c apiReq : lstAPIRequests) {
            lstAccountIds.add(apiReq.Account__c);
        }

        // Query the records you need to process
        return Database.getQueryLocator('SELECT Id, VIT_Registration_Number__c, Photo_Synced_on_VIT__c, (SELECT Id,Document_Url__c,Document_Name__c FROM Documents__r WHERE Document_Name__c IN (\'Colored Passport Size Photo\', \'Digital Signature\') AND Document_Url__c!=null) FROM Account WHERE School__r.Name=\'VIT\' AND '+
            'Photo_Synced_on_VIT__c=false AND Admission_Status__c=\'Confirmed\' AND '+
            'VIT_Registration_Number__c!=null AND Id NOT IN :lstAccountIds');
    }

    public void execute(Database.BatchableContext bc, List<Account> lstAccounts) {
        List<ContentVersion> contentVersions = new List<ContentVersion>();
        for (Account acc : lstAccounts) {
            if (acc.Documents__r != null && !acc.Documents__r.isEmpty()) {
                API_Request__c apiReq = callExternalAPI(acc);
                if(apiReq.Success__c) { 
                    lstAccountToUpdate.add(new Account(Id = acc.Id, Photo_Synced_on_VIT__c = true));
                    for (Document__c objDoc : acc.Documents__r){
                        lstOfDocumentToUpdate.add(new Document__c(Id = objDoc.Id, Document_Sync_to_VIT__c = true));
                    }
                }
                lstAPIRequest.add(apiReq);
            }
        }
    }

    private API_Request__c callExternalAPI(Account acc) {
        String requestBody = createRequest(acc);
        API_Request__c apiReq = new API_Request__c();
        if (String.isBlank(requestBody)) {
            System.debug('Failed to create request body for Account: ' + acc.Id);
            apiReq.Success__c = false;
            apiReq.Response__c = 'Failed to create request body';
            apiReq.Type_of_Request__c= 'VIT';
            apiReq.API_Name__c='VIT Photo Sync';
            apiReq.Account__c = acc.Id;
            return apiReq;
        }

        String canvasUrl = System.Label.Canvas_Url;
        if(System.Label.Environment != 'Production') {
            canvasUrl = 'https://degree-courses-staging.emerituss.org';
        }

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // API Endpoint
        request.setEndpoint(canvasUrl + '/enrollment/admin/api/v1/vit/data/upload'); // API path
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(requestBody);
        apiReq.Request__c = requestBody;

        try {
            HttpResponse response = http.send(request);
            String resBody = response.getBody();
            if (response.getStatusCode() == 200 && resBody == 'Photo and Sign updated') {
                System.debug('Success: ' + resBody);
                apiReq.Success__c = true;
            } else {
                System.debug('Error: ' + response.getStatusCode() + ' - ' + resBody);
                apiReq.Success__c = false;
            }
            apiReq.Response__c = resBody;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            apiReq.Success__c = false;
            apiReq.Response__c = e.getMessage();
        }
        apiReq.Type_of_Request__c= 'VIT';
        apiReq.API_Name__c='VIT Photo Sync';
        apiReq.Account__c = acc.Id;
        return apiReq;
    }

    private String createRequest(Account acc) {
        try {
            String photoUrl = null;
            String signUrl = null;
            for (Document__c doc : acc.Documents__r) {
                if (doc.Document_Name__c == 'Colored Passport Size Photo') {
                    photoUrl = doc.Document_Url__c;
                } else if (doc.Document_Name__c == 'Digital Signature') {
                    signUrl = doc.Document_Url__c;
                }
            }
            if (String.isBlank(photoUrl) || String.isBlank(signUrl)) {
                System.debug('Photo or Signature URL is missing for Account: ' + acc.Id);
                return null;
            }
            return '{"regNo":"'+acc.VIT_Registration_Number__c+'","photoUrl":"'+photoUrl+'","signUrl":"'+signUrl+'"}';
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        return null;
    }

    public void finish(Database.BatchableContext bc) {
        if (!lstAPIRequest.isEmpty()) {
            lstFailedRecords = new List<String>();
            // Insert the API Request records
            insert lstAPIRequest;
            
            if(!lstAccountToUpdate.isEmpty()) {
                // Update the Account records
                Database.SaveResult[] results = Database.update(lstAccountToUpdate, false);
                // iterate over the list of returned results
                for(Database.SaveResult result : results) {
                    if(result.isSuccess()) {
                        System.debug('Successfully updated Accounts : ' + result.getId());
                    } else {
                    // iterate over the failed ones
                        for(Database.Error error : result.getErrors()) {
                            System.debug('Error Status : ' + error.getStatusCode() + ' : ' + 'Error Fields : ' + error.getFields());
                            lstFailedRecords.add('Failed to update Account Id: ' + result.getId() + ' - ' + error.getMessage());
                        }
                    }
                }
            }

            if(!lstOfDocumentToUpdate.isEmpty()) {
                // Update the Document records
                Database.SaveResult[] results = Database.update(lstOfDocumentToUpdate, false);
                // iterate over the list of returned results
                for(Database.SaveResult result : results) {
                    if(result.isSuccess()) {
                        System.debug('Successfully updated Document : ' + result.getId());
                    } else {
                    // iterate over the failed ones
                        for(Database.Error error : result.getErrors()) {
                            System.debug('Error Status : ' + error.getStatusCode() + ' : ' + 'Error Fields : ' + error.getFields());
                            lstFailedRecords.add('Failed to update Document Id: ' + result.getId() + ' - ' + error.getMessage());
                        }
                    }
                }
            }

            if(!lstFailedRecords.isEmpty()){
                String subject = 'Errors in BatchClassSyncStudentPhotoOnVIT while updating Accounts';
                String body = String.join(lstFailedRecords, '\n\n');
                SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
            }

            if(!Test.isRunningTest() && System.Label.Environment == 'Production') {
                // Trigger the BatchClassSyncStudentDocumentOnVIT to sync student document
                Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), 75);
            }
        }

        System.debug('Batch Job Completed!');
    }

    public void execute(SchedulableContext sc) {
        // Schedule the batch job
        Database.executeBatch(new BatchClassSyncStudentPhotoOnVIT(), 75);
    }
}