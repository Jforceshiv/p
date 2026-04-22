/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @test class        : BatchClassSyncStudentDocumentOnVITTest
 * @last modified on  : 04-21-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class BatchClassSyncStudentDocumentOnVIT implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
    public List<String> lstFailedRecords;
    public List<Document__c> lstOfDocumentToUpdate = new List<Document__c>();
    private static final Integer BATCH_SIZE = 75;
    Set<String> validDocumentNames = new Set<String>{'Photo ID Proof','UG Marks Statement','Community Certificate','12th Marksheet','UG Degree Certificate'};
    public Map<Account,API_Request__c> accountApiRequestMap = new Map<Account,API_Request__c>();

    private static final Map<String, String> Certificate_Code_Map = new Map<String, String>{
        '12th Marksheet' => 'HSC',
        'UG Marks Statement' => 'UGCONSOLIDATE',
        'UG Degree Certificate' => 'UGDEGREE',
        'Passport' => 'PASSPORT',
        'Aadhaar Card' => 'AADHAR',
        'Community Certificate' => 'COMMUNITY'
    };

    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<API_Request__c> lstAPIRequests = [SELECT Id,Account__c FROM API_Request__c WHERE Type_Of_Request__c='VIT' AND API_Name__c = 'Document Sync API' AND Success__c = True];
        List<Id> lstAccountIds = new List<Id>();
        for (API_Request__c apiReq : lstAPIRequests) {
            lstAccountIds.add(apiReq.Account__c);
        }

        return Database.getQueryLocator([SELECT Id,(SELECT Id, Document_Name__c, Document_Sync_to_VIT__c, Document_Url__c,Account__r.VIT_Registration_Number__c,Type_of_Document__c FROM Documents__r 
                                        WHERE Document_Url__c != null AND Document_Name__c IN :validDocumentNames AND Document_Sync_to_VIT__c = false) FROM Account
                                        WHERE Admission_Status__c = 'Confirmed' AND VIT_Registration_Number__c != null AND Id NOT IN :lstAccountIds ]);
    }

    public void execute(Database.BatchableContext bc, List<Account> lstAccount){
        system.debug('Size of Account in this batch -->' + lstAccount.size());
        if (!lstAccount.isEmpty()) {
            String timestamp =  System.now().format('dd-MM-yyyy HH:mm:ss');
            for (Account objAccount : lstAccount) {
                if (objAccount.Documents__r != null) {
                    System.debug('Size of Document --> ' + objAccount.Documents__r.size() + ' -- for account --> ' + objAccount.Id);
                    for (Document__c objDoc : objAccount.Documents__r) {
                        try{
                            String documentName = objDoc.Document_Name__c == 'Photo ID Proof' ? objDoc.Type_of_Document__c : objDoc.Document_Name__c;

                            // Handle null or missing document name
                            if (String.isBlank(documentName)) {
                                System.debug('Blank document name for Document: ' + objDoc.Id);
                                continue;
                            }
                            
                            // Get certificate code with null check
                            String certificateCode = Certificate_Code_Map.get(documentName);
                            if (String.isBlank(certificateCode)) {
                                System.debug('No certificate code mapping found for Document: ' + documentName + ' (ID: ' + objDoc.Id + ')');
                                continue;
                            }
                                
                            String requestBody = '{"regNo":"'+objDoc.Account__r.VIT_Registration_Number__c+'","fileUrl":"'+ objDoc.Document_Url__c +'","certificateCode":"'+ certificateCode +'"}';

                            API_Request__c tempReq = new API_Request__c();
                            tempReq.Request__c = requestBody;
                            tempReq = callExternalAPI(tempReq);
                            if(tempReq.Success__c){
                                lstOfDocumentToUpdate.add(new Document__c(Id = objDoc.Id, Document_Sync_to_VIT__c = true));
                            }

                            // ── Aggregate per Account ──
                            if (!accountApiRequestMap.containsKey(objAccount)) {
                                API_Request__c aggReq = new API_Request__c();
                                aggReq.Type_of_Request__c = 'VIT';
                                aggReq.API_Name__c        = 'Document Sync API';
                                aggReq.Account__c         = objAccount.Id;
                                aggReq.Request__c         = '';
                                aggReq.Response__c        = '';
                                aggReq.Success__c         = true;
                                accountApiRequestMap.put(objAccount, aggReq);
                            }

                            API_Request__c aggReq = accountApiRequestMap.get(objAccount);
                            aggReq.Request__c += documentName + ' -- ' + requestBody + ' -- ' + timestamp + '<br>';
                            aggReq.Response__c += documentName + ' -- ' + tempReq.Response__c + ' -- ' + timestamp + '<br>';

                            if (!tempReq.Success__c) {
                                aggReq.Success__c = false;
                            }

                            accountApiRequestMap.put(objAccount, aggReq);

                        }catch (Exception e) {
                            System.debug('Error processing Document: ' + objDoc.Id + ' - ' + e.getMessage());

                            if (!accountApiRequestMap.containsKey(objAccount)) {
                                API_Request__c aggReq = new API_Request__c();
                                aggReq.Type_of_Request__c = 'VIT';
                                aggReq.API_Name__c        = 'Document Sync API';
                                aggReq.Account__c         = objAccount.Id;
                                aggReq.Request__c         = '';
                                aggReq.Response__c        = '';
                                aggReq.Success__c         = false;
                                accountApiRequestMap.put(objAccount, aggReq);
                            }

                            API_Request__c aggReq = accountApiRequestMap.get(objAccount);
                            aggReq.Response__c += 'ERROR for Doc ' + objDoc.Document_Name__c + ' ---\n' + e.getMessage() + ' -- ' + timestamp + '<br>';
                            aggReq.Success__c   = false;
                            accountApiRequestMap.put(objAccount, aggReq);
                        }
                    }
                }
            }
        }
    }

    private API_Request__c callExternalAPI(API_Request__c apiReq){
        String canvasUrl = System.Label.Canvas_Url;
        if(System.Label.Environment != 'Production') {
            canvasUrl = 'https://degree-courses-staging.emerituss.org';
        }

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // API Endpoint
        request.setEndpoint(canvasUrl + '/enrollment/admin/api/v1/vit/data/certificate/upload-from-url'); // API path
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(apiReq.Request__c);

        try {
            HttpResponse response = http.send(request);
            String resBody = response.getBody();
            if (response.getStatusCode() == 200) {
                System.debug('Success: ' + resBody);
                Map<String, Object> resMap = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());

                String status = (String) resMap.get('status');
                String vitResponseStr = (String) resMap.get('vitResponse');

                Boolean isVitSuccess = false;

                if (vitResponseStr != null) {
                    try {
                        Map<String, Object> vitMap = (Map<String, Object>) JSON.deserializeUntyped(vitResponseStr);
                        
                        // check success OR no error
                        if (vitMap.containsKey('success')) {
                            isVitSuccess = true;
                        } else if (vitMap.containsKey('error')) {
                            isVitSuccess = false;
                        }
                    } catch (Exception e) {
                        System.debug('Error parsing vitResponse: ' + e.getMessage());
                    }
                }
                if (status == 'SUCCESS' && isVitSuccess) {
                    apiReq.Success__c = true;
                } else {
                    apiReq.Success__c = false;
                }
            } else {
                System.debug('Error: ' + response.getStatusCode() + ' - ' + resBody);
                apiReq.Success__c = false;
            }
            apiReq.Response__c = resBody;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            apiReq.Success__c = false;
            apiReq.Response__c = 'Error: ' + e.getMessage();
        }

        return apiReq;
    }

    public void finish(Database.BatchableContext bc) {
        List<API_Request__c> lstAPIRequest = accountApiRequestMap.values(); 

        if (!lstAPIRequest.isEmpty()) {
            lstFailedRecords = new List<String>();
            insert lstAPIRequest;

            if (!lstOfDocumentToUpdate.isEmpty()) {
                Database.SaveResult[] results = Database.update(lstOfDocumentToUpdate, false);
                for (Database.SaveResult result : results) {
                    if (result.isSuccess()) {
                        System.debug('Successfully updated Document: ' + result.getId());
                    } else {
                        for (Database.Error error : result.getErrors()) {
                            lstFailedRecords.add('Failed to update Document Id: ' 
                                + result.getId() + ' - ' + error.getMessage());
                        }
                    }
                }
            }

            if (!lstFailedRecords.isEmpty()) {
                String subject = 'Errors in BatchClassSyncStudentDocumentOnVIT while updating Document';
                String body    = String.join(lstFailedRecords, '\n\n');
                SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
            }
        }

        System.debug('Batch Job Completed!');
    }

    public void execute(SchedulableContext sc) {
        // Schedule the batch job
        Database.executeBatch(new BatchClassSyncStudentDocumentOnVIT(), BATCH_SIZE);
    }

}