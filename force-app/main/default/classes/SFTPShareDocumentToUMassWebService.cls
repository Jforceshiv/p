public class SFTPShareDocumentToUMassWebService {
    
    @future(callout=true)
    public static void transferDocument(Id accountId) {
        API_Key__mdt objSFTPcreateApplication = [SELECT Id, Base_Url__c, User_Name__c, Password__c FROM API_Key__mdt WHERE DeveloperName = 'SFTP_Create_Application' LIMIT 1];

        Account objAcc = [SELECT Id, UMass_Generated_Document__c, UMass_Id__c From Account WHERE Id = :accountId LIMIT 1];
        // Construct the URL with query parameters
        String endpoint = objSFTPcreateApplication.Base_Url__c + '/sftp-app/api/v1/transfer-docs' 
                        + '?url=' + EncodingUtil.urlEncode(objAcc.UMass_Generated_Document__c, 'UTF-8') 
                        + '&umassNo=' + EncodingUtil.urlEncode(objAcc.UMass_Id__c, 'UTF-8');
        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setTimeout(120000);
        Blob headerValue = Blob.valueOf(objSFTPcreateApplication.User_Name__c + ':' + objSFTPcreateApplication.Password__c);
        String authorizationHeader = 'BASIC ' +EncodingUtil.base64Encode(headerValue);
        system.debug('authorizationHeader --->'+authorizationHeader);
        request.setHeader('Authorization', authorizationHeader);
        request.setHeader('Content-Type', 'application/json');

        //Create API Request 
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'SFTP';
        apiRequestWrapper.apiName = 'SFTP_ShareDocumentToUMass';
        apiRequestWrapper.request = request.getBody();
        apiRequestWrapper.recordId = objAcc.Id;
        apiRequestWrapper.program = 'UMass-Global MBA';
        apiRequestWrapper.request = 'URL: ' + endpoint;

        try {
            HttpResponse response = http.send(request);
            apiRequestWrapper.response = response.toString();
            
            if (response.getStatusCode() == 200) {
                apiRequestWrapper.isSuccess = true;
                apiRequestWrapper.response = apiRequestWrapper.response + ' | Success: ' + response.getBody();
                System.debug('Transfer Successful: ' + response.getBody());
                // Optional: Update a status field on the Account here
            } else {
                System.debug('Error: ' + response.getStatusCode() + ' ' + response.getStatus());
                apiRequestWrapper.response = apiRequestWrapper.response + ' | Error: ' + response.getStatusCode() + ' ' + response.getStatus();
            }
        } catch (Exception e) {
            System.debug('Exception during callout: ' + e.getMessage());
            apiRequestWrapper.response = apiRequestWrapper.response + ' | Exception: ' + e.getMessage();
        }

        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
    }
}