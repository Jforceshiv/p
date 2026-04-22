/**
 * @description       : 
 * @TestClass         : DEBVerificationHandlerTest
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-04-2026
 * @last modified by  : @BK
**/
public without sharing class DEBUGCWebServiceHandler {
    /**
    * @description 
    * @author Suyog Deshmukh | 09-27-2024 
    * @param debUniqueID 
    * @param recordId 
    * @return DEBStudentDetailsWrapper 
    **/
    public static DEBStudentDetailsWrapper getStudentDetails(String debUniqueID, Id recordId,String schoolName) {
        if(schoolName == 'VIT'){
            return getVITStudentDEBDetails(debUniqueID, recordId);
        }else{
            return getStudentDEBDetails(debUniqueID, recordId);
        }       
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2026 
    * @param debUniqueID 
    * @param recordId 
    * @return DEBStudentDetailsWrapper 
    **/
    public static DEBStudentDetailsWrapper getVITStudentDEBDetails(String debUniqueID, Id recordId) {
        // API_Key__mdt objVitKey = [SELECT Id, Base_Url__c, User_Name__c, Password__c FROM API_Key__mdt WHERE DeveloperName = 'VIT' LIMIT 1];
        HttpRequest req = new HttpRequest();

        // Setting up the request endpoint and headers
        // req.setEndpoint(objVitKey.Base_Url__c + '/onlinestudent/DebUniqueID/GetStudentDetails?DEBUniqueID=' +debUniqueID);
        req.setEndpoint('callout:VTOPGateway/onlinestudent/DebUniqueID/GetStudentDetails?DEBUniqueID=' +debUniqueID); // API path
        req.setMethod('GET');
        req.setHeader('Content-Type','application/x-www-form-urlencoded'); 
        // Blob headerValue = Blob.valueOf(objVitKey.User_Name__c + ':' + objVitKey.Password__c);
        // String authorizationHeader = 'BASIC ' +EncodingUtil.base64Encode(headerValue);
        // req.setHeader('Authorization', authorizationHeader);

        // Handling the API response
        return handleUGCStudentDetails(req, 'GetVITDEBStudentDetails', recordId);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2026 
    * @param debUniqueID 
    * @param recordId 
    * @return DEBStudentDetailsWrapper 
    **/
    public static DEBStudentDetailsWrapper getStudentDEBDetails(String debUniqueID, Id recordId) {
        HttpRequest req = new HttpRequest();

        // Setting up the request endpoint and headers
        req.setEndpoint('callout:BUDEBAPI/deb-service/getStudentDetails');
        req.setMethod('POST');
        req.setHeader('Content-Type','application/json'); 
        req.setBody('{"DEBUniqueID": "' + debUniqueID + '"}');

        // Handling the API response
        return handleUGCStudentDetails(req, 'GetBUDEBStudentDetails', recordId);
    }
    
    /**
    * @description 
    * @author Suyog Deshmukh | 09-27-2024 
    * @param req 
    * @param apiName 
    * @param recordId 
    * @return DEBStudentDetailsWrapper 
    **/
    private static DEBStudentDetailsWrapper handleUGCStudentDetails(HttpRequest req, String apiName, Id recordId) {
        Http http = new Http();
        HttpResponse resp;
        DEBStudentDetailsWrapper response = new DEBStudentDetailsWrapper();

        try {
            resp = http.send(req);
            if (resp.getStatusCode() == 200) {
                response = DEBStudentDetailsWrapper.parse(resp.getBody());
                return response;
            } 
        } catch (Exception e) {
            System.debug(e.getMessage() + ' -- ' + e.getLineNumber());
        }
        return null;
    }
}