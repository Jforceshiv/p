/**
 * @description       : 
 * @author            : 
 * @group             : 
 * @last modified on  : 10-30-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class PropelldWebService {
       public String URL;
       public String propelldClientId;
       public String propelldClientSecret;
       public Integer propelldSize;
     public void propelldConfiguration(String opportunityId){
       
    //     List<Propelld_Configuration__mdt> propelldConfigurationMetadataRecords = [SELECT clientId__c, ClientSecret__c, PropelldCenterCode__c , PropelldProgramCode__c ,Propelld_URL__c  FROM Propelld_Configuration__mdt WHERE DeveloperName='Propelld_API' LIMIT 1];
    //     if(propelldConfigurationMetadataRecords.size()>0){
    //     URL = propelldConfigurationMetadataRecords[0].Propelld_URL__c;
    //     propelldClientId = propelldConfigurationMetadataRecords[0].ClientId__c;
    //     propelldClientSecret = propelldConfigurationMetadataRecords[0].ClientSecret__c;System.debug('url ==>'+URL);
    //     propelldSize=propelldConfigurationMetadataRecords.size();
    //     System.debug('propelldClientId ==>'+propelldClientId);
    //    System.debug('propelldClientSecret ==>'+propelldClientSecret);
        List<Opportunity> lstOpp = [SELECT Id, Account.Batch__r.Propelld_Client_Id__c, Account.Batch__r.Propelld_Secret_Key__c, Account.Batch__r.Propelld_URL__c FROM Opportunity WHERE Id = :opportunityId LIMIT 1];
        if(lstOpp.size()>0){
            URL = lstOpp[0].Account.Batch__r.Propelld_URL__c;
            propelldClientId = lstOpp[0].Account.Batch__r.Propelld_Client_Id__c;
            propelldClientSecret = lstOpp[0].Account.Batch__r.Propelld_Secret_Key__c;
            System.debug('url ==>'+URL);
            propelldSize=lstOpp.size();
            System.debug('propelldClientId ==>'+propelldClientId);
            System.debug('propelldClientSecret ==>'+propelldClientSecret);
       //System.debug('courseFee ==>'+courseFee);
        }
    }
    
    
    public String createNewLoanApplication(     
        String orderId,   
        String EmailAddress, 
        String firstName,
        String lastName,
        String mobileNumber,
        String callbackUrlBase, 
        Integer totalPrice,
        Integer tenure,
        Integer courseFee,
        String instituteCode,
        String programCode,
        String opportunityId,
        Boolean isAppliedForFinancialSupport){    
            propelldConfiguration(opportunityId);     
           System.debug('propelldConfigurationMetadataRecords ==>'+propelldSize);
           List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
           
           if (propelldSize > 0) {    
            Map<String,Object> mapOfRequestParam = new Map<String,Object>();
            mapOfRequestParam.put('CourseId',Integer.valueOf(programCode));
            mapOfRequestParam.put('InstituteId',Integer.valueOf(instituteCode));
            mapOfRequestParam.put('Email',EmailAddress);
            mapOfRequestParam.put('Mobile', mobileNumber);
            mapOfRequestParam.put('FirstName', firstName);
            mapOfRequestParam.put('LastName', lastName);
            mapOfRequestParam.put('DiscountedCourseFee', courseFee);
            mapOfRequestParam.put('ReferenceNumber', orderId);
            mapOfRequestParam.put('Tenor',tenure);
            mapOfRequestParam.put('SendEmail',isAppliedForFinancialSupport);
            if (isAppliedForFinancialSupport) {
                mapOfRequestParam.put('LoanAmount', totalPrice - 10000);
                mapOfRequestParam.put('DownPayment', 10000);
            } else {
                mapOfRequestParam.put('LoanAmount', totalPrice);
            }
                //mapOfRequestParam.put('RedirectUrl', callbackUrlBase);
            string jsonString = JSON.serialize(mapOfRequestParam);
    
            HttpRequest req=new HttpRequest();
            HttpResponse resp = new HttpResponse();
            Http http = new Http();
            URL=URL+'v1/product/apply/generic';   
           System.debug(URL);   
           System.debug(propelldClientId);
           
           System.debug(propelldClientSecret);
        req.setEndpoint(URL);
        req.setMethod('POST');
        req.setHeader('content-type', 'application/json');
        req.setHeader('client-id', propelldClientId);
        req.setHeader('client-secret', propelldClientSecret);
        req.setHeader('Cache-Control','no-cache');
        req.setBody(jsonString);

        //Create API Request 
        
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Propelld';
        apiRequestWrapper.apiName = 'Create_Propelld_Loan_Application';
        apiRequestWrapper.recordId = opportunityId;
        apiRequestWrapper.program = 'UMass-Global MBA';
        apiRequestWrapper.request = req.getBody();

        System.debug('jsonBody---'+jsonString);

        try {
            
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('LoanApplications_API__c:statusCode = '+statusCode);
            if(statusCode == 200){
                String result = resp.getBody();
                System.debug('result ==>'+result);
                apiRequestWrapper.response = result;
                apiRequestWrapper.isSuccess = true;
                
                
                PropelledResponseWrapper responseWrapper = PropelledResponseWrapper.parse(result);
                if(responseWrapper.Code == 0) {
                
                    System.debug('RedirectionUrl ==>'+responseWrapper.Payload.RedirectionUrl);              
                    System.debug('QuoteId ==>'+responseWrapper.Payload.QuoteId);
                    result = JSON.serialize(responseWrapper.Payload);
                    System.debug(result);
                    System.debug('Success apiRequestWrapper--->'+apiRequestWrapper);
                    apiRequestWrapperList.add(apiRequestWrapper);
                    ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                    return result;
                }
            }
            else{
                apiRequestWrapper.response = resp.getBody();
                apiRequestWrapperList.add(apiRequestWrapper);
                System.debug('Error apiRequestWrapper--->'+apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                System.debug('LoanApplications_API__c Error :'+resp.getBody());
                //apiRequestsInsertion(apiReq);
            }
        }
        catch(Exception e){
            apiRequestWrapper.response = resp.getBody();
            apiRequestWrapperList.add(apiRequestWrapper);
            System.debug('Catch apiRequestWrapper--->'+apiRequestWrapper);
            ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
            System.debug('Callout Exception LoanApplications_API__c :'+e.getMessage());
            String a;
            String b;
            String c;
            String d;
            String f;
            String g;
            String h;
        }
    
                 }
        
        return null;

    }

    public static LoanApplicationHelper.Response updateStatusByQuoteId(String quoteId,Boolean status,String recordId){
        String URL = '';
        String propelldClientId = '';
        String propelldClientSecret = '';
        Boolean result = false;
        List<ApiRequestHelper.ApiRequestWrapper> lstApiRequestWrapper = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();

        apiRequestWrapper.typeOfRequest = 'Propelld';
        apiRequestWrapper.apiName = 'Update Propelld Loan Status by admission team as '+status;
        apiRequestWrapper.recordId = recordId;
       
        List<Opportunity> lstOpp = [SELECT Id, Batch__r.Propelld_Client_Id__c, Batch__r.Propelld_Secret_Key__c, Batch__r.Propelld_URL__c  FROM Opportunity WHERE Id=:recordId];
        if(lstOpp.size()>0){
            URL = lstOpp[0].Batch__r.Propelld_URL__c;
            propelldClientId = lstOpp[0].Batch__r.Propelld_Client_Id__c;
            propelldClientSecret = lstOpp[0].Batch__r.Propelld_Secret_Key__c;
            System.debug('url ==>'+URL);
        }else{
            apiRequestWrapper.response = 'Propelld Configuration not found';
            apiRequestWrapper.isSuccess = false;
            LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
            loanApplicationWrapper.isSuccess = result;
            loanApplicationWrapper.apiRequestWrapper = apiRequestWrapper;
            return loanApplicationWrapper;
        }
        
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        URL= URL+'v1/quote/approve';
        req.setEndpoint(URL);
        req.setMethod('POST');
        req.setHeader('content-type', 'application/json');
        req.setHeader('client-id',propelldClientId);
        req.setHeader('client-secret',propelldClientSecret);
        req.setHeader('Cache-Control','no-cache');
        Map<String,Object> mapOfRequestParam = new Map<String,Object>();
        mapOfRequestParam.put('QuoteId',quoteId);
        mapOfRequestParam.put('Approved',status);
        String jsonBody = JSON.serialize(mapOfRequestParam);
        req.setBody(jsonBody);
        apiRequestWrapper.request = req.getBody();
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('statusCode = '+statusCode);
            if(statusCode == 200){
                System.debug('response  ==>'+resp.getBody());
                apiRequestWrapper.response = resp.getBody();
                PropelledResponseWrapper responseWrapper = PropelledResponseWrapper.parse(resp.getBody());
                if(responseWrapper.Code == 0 && responseWrapper.Payload.StatusUpdated) {
                    apiRequestWrapper.isSuccess = true;
                    result = true;
                    System.debug('Propelld Loan Application is approved = '+result);
                }
            }else{              
                apiRequestWrapper.isSuccess = false;
                apiRequestWrapper.response = resp.getBody();
                System.debug('Cancellation_API__c Error :'+resp.getBody());  
            }
        }catch(Exception e){
            apiRequestWrapper.isSuccess = false;
            apiRequestWrapper.response = e.getMessage();
            System.debug('Callout Exception Cancellation_API__c :'+e.getMessage());
        }
        // lstApiRequestWrapper.add(apiRequestWrapper);
        System.debug('lstApiRequestWrapper-->'+lstApiRequestWrapper);
        // ApiRequestHelper.apiRequestsInsertion(lstApiRequestWrapper);
        System.debug('result-->'+result);
        LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
        loanApplicationWrapper.isSuccess = result;
        loanApplicationWrapper.apiRequestWrapper = apiRequestWrapper;
        
        return loanApplicationWrapper;
    } 
           

}
    
 

//     public String updateStatusByQuoteId(String quoteId, Boolean status, String recordId, String recordType){
//         String url = nmCommon.getConfigSettings('Propelld_Status_API__c');
//         String propelldClientId = nmCommon.getConfigSettings('Propelld_ClientId__c');
//         String propelldClientSecret = nmCommon.getConfigSettings('Propelld_Client_Secret__c');

//         if(Test.isRunningTest()) {
//             url = System.Label.Site_Url;
//             propelldClientId = 'test';
//             propelldClientSecret = 'test';
//         }
        
//         API_Request__c apiReq = new API_Request__c();
//         HttpRequest req = new HttpRequest();
//         HttpResponse resp = new HttpResponse();
//         Http http = new Http();

//         req.setEndpoint(url);
//         req.setMethod('POST');
//         req.setHeader('content-type', 'application/json');
//         req.setHeader('client-id',propelldClientId);
//         req.setHeader('client-secret',propelldClientSecret);
//         req.setHeader('Cache-Control','no-cache');
        
//         Map<String,Object> mapOfRequestParam = new Map<String,Object>();
//         mapOfRequestParam.put('QuoteId',quoteId);
//         mapOfRequestParam.put('Approved',status);
//         String jsonBody = JSON.serialize(mapOfRequestParam);
//         apiReq.Request__c = jsonBody;
//         req.setBody(jsonBody);
//         try{
//             resp = http.send(req);
//             Integer statusCode = resp.getStatusCode();
//             System.debug('Cancellation_API__c:statusCode = '+statusCode);
//             if(statusCode == 200){
//                 System.debug('result ==>'+resp.getBody());
//                 apiReq.Response__c = resp.getBody();
//                 apiReq.API_Name__c = 'PropelldApprovalAPI';
//                 apiReq.Type_of_Request__c = 'Propelld';
//                 if(recordType == 'Opportunity'){
//                     apiReq.Opportunity__c = recordId;
//                 }else if(recordType == 'Lead'){
//                     apiReq.Lead__c = recordId;
//                 }
//                 PropelledResponseWrapper responseWrapper = PropelledResponseWrapper.parse(resp.getBody());
//                 if(responseWrapper.Code == 0 && responseWrapper.Payload.StatusUpdated) {
//                     apiReq.Success__c = true;
//                     String result = 'Loan application cancelled';
//                     System.debug(result);
//                     apiRequestsInsertion(apiReq);
//                     return result;
//                 } else {
//                     apiRequestsInsertion(apiReq);
//                 }
//             }else{
//                 System.debug('Cancellation_API__c Error :'+resp.getBody());
//                 apiRequestsInsertion(apiReq);
//             }
//         }catch(Exception e){
//             System.debug('Callout Exception Cancellation_API__c :'+e.getMessage());
//         }
//         return 'Loan application cancelled';
// }
// public static void apiRequestsInsertion(API_Request__c apiRequest){
//     if(apiRequest != null){
//         try {
//             System.debug('apiRequest ==>'+apiRequest);
//             insert apiRequest;
//         } catch (DmlException e) {
//             System.debug(e.getMessage());
//         }
//     }
// }

//}
//}