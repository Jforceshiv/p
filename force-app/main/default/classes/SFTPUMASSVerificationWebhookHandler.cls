/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-15-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD')
@RestResource(urlMapping = '/UMASSSFTPVerification/*')
global without sharing class SFTPUMASSVerificationWebhookHandler {
    global class ResponseWrapper {
        public String status;

        global ResponseWrapper(String status) {
            this.status = status;
        }
    }

   @HttpPost
    global static ResponseWrapper verifySFTP() {
        Map<Id, Account> mapOfAccIdVsAccount = new Map<Id, Account>();
        Set<Id> setOfAccIds = new Set<Id>();
        ResponseWrapper objResponseWrapper = null;
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        System.debug('requestString '+requestString);
        SFTPUMASSVerificationWrapper reqWrapper = SFTPUMASSVerificationWrapper.parse(requestString);
        List<ExcelDataWrapper> excelData = reqWrapper.data;

        //Create List of ApiRequestHelper
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();

        try{
            if (excelData != null && excelData.size() > 0 && String.isNotBlank(excelData[0].emeritusId) ) {
                for (ExcelDataWrapper objExcelData : excelData) {
                    mapOfAccIdVsAccount.put( objExcelData.emeritusId,new Account(Id= objExcelData.emeritusId, University_Decision__c = objExcelData.latestDecisionDesc, University_Decision_Date__c = getFormattedDate(objExcelData.latestDecisionDate), UMass_App_Id__c = objExcelData.appId,  UMass_Email__c = objExcelData.umassEmail,UMass_Id__c = objExcelData.id,UMass_User_Name__c= objExcelData.username));
                    if (objExcelData.latestDecisionDesc == 'Admit Regular' || objExcelData.latestDecisionDesc == 'Deposit Paid') {
                        setOfAccIds.add(objExcelData.emeritusId);
                    }
    
                    //Create API Request Record
                    ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
                    apiRequestWrapper.typeOfRequest = 'SFTP';
                    apiRequestWrapper.apiName = 'SFTP_UMASSSFTPVerification';
                    apiRequestWrapper.request = objExcelData.toString();
                    apiRequestWrapper.isSuccess = true;
                    apiRequestWrapper.recordId = objExcelData.emeritusId;
                    apiRequestWrapper.response = 'SUCCESS';
                    apiRequestWrapper.program = 'UMass-Global MBA';
                    apiRequestWrapperList.add(apiRequestWrapper);
    
                }
                
                RestContext.response.statusCode = 200;
                objResponseWrapper= new ResponseWrapper('SUCCESS');
            } else {
    
                //Create API Request Record
                ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
                apiRequestWrapper.typeOfRequest = 'SFTP';
                apiRequestWrapper.apiName = 'SFTP_UMASSSFTPVerification';
                apiRequestWrapper.request = requestString.toString();
                apiRequestWrapper.isSuccess = true;
                apiRequestWrapper.program = 'UMass-Global MBA';
                apiRequestWrapper.response = 'ERROR';
                apiRequestWrapperList.add(apiRequestWrapper);
                
                objResponseWrapper= new ResponseWrapper('ERROR');
                RestContext.response.statusCode = 400;
            }
    
            List<Document__c> lastDocToApproved = new List<Document__c>();
            for (Document__c objAcc : [SELECT Id FROM Document__c WHERE Account__c IN : setOfAccIds AND Status__c = 'Document Initial Approval Granted']) {
                lastDocToApproved.add(new Document__c(Id= objAcc.Id, Status__c = 'Document Approved'));
            }
            if (!mapOfAccIdVsAccount.isEmpty()) {
                update mapOfAccIdVsAccount.values();                
            }
            if (lastDocToApproved.size() > 0) {
                update lastDocToApproved;
            }
        }catch(Exception e){

            objResponseWrapper= new ResponseWrapper('ERROR');
            RestContext.response.statusCode = 400;

            System.debug('Error occurred during update: ' + e.getMessage());
            //Create API Request Record
            ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
            apiRequestWrapper.typeOfRequest = 'SFTP';
            apiRequestWrapper.apiName = 'SFTP_UMASSSFTPVerification';
            apiRequestWrapper.request = requestString.toString();
            apiRequestWrapper.isSuccess = false;
            apiRequestWrapper.response = e.getMessage();
            apiRequestWrapper.program = 'UMass-Global MBA';
            apiRequestWrapperList.add(apiRequestWrapper);
        }

        

        System.debug('apiRequestWrapperList -->'+apiRequestWrapperList);
        System.debug('apiRequestWrapperList Size -->'+apiRequestWrapperList.size());

        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);

        return objResponseWrapper;
        
    }

    public static Date getFormattedDate(String strDate) {
        if (strDate.contains('/')) {
            List<String> lstStr = strDate.split('/');
            return Date.newInstance(Integer.valueOf(lstStr[2]), Integer.valueOf(lstStr[0]), Integer.valueOf(lstStr[1]));
        } else if (strDate.contains('-')) {
            List<String> lstStr = strDate.split('-');
            return Date.newInstance(Integer.valueOf(lstStr[2]), Integer.valueOf(lstStr[1]), Integer.valueOf(lstStr[0]));
        }
        return null;
    }

    public static SFTPUMASSVerificationWrapper parse(String json) {
        return (SFTPUMASSVerificationWrapper) System.JSON.deserialize(json, SFTPUMASSVerificationWrapper.class);
    }


    public class SFTPUMASSVerificationWrapper {
        public string applicationDate; // String
        public string fileName; // name of the file
        public List<ExcelDataWrapper> data;
    }

    public class ExcelDataWrapper {
        public string emeritusId; //006RC000007r0YvYAI
        public string appId; //79b10c07-c143-4e20-bcbd-6b019896512e
        public string id; //B00736734
        public string name; //., Bittu
        public string latestDecision; //RA
        public string latestDecisionDesc; //Registration Cancelled
        public string latestDecisionDate; //7/12/2024
        public string studentLevel; //GR
        public string applicationDate; //4/2/2024
        public string campus; //EI
        public string program; //MBA.BUAD.ZZ
        public string username; //bittu
        public string umassEmail; //bittu@mail.umassglobal.edu
    }
}