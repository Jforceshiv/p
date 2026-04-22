/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-23-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class ApiRequestHelper {

    /**
    * @description 
    * @author Hrithik Gupta | 03-07-2025 
    * @param apiRequestWrapper 
    **/
    public static void apiRequestsInsertion(List<ApiRequestWrapper> lstApiRequestWrapper) {
        if(lstApiRequestWrapper != null){
            try {
                List<API_Request__c> lstApiRequest = new List<API_Request__c>();
                for(ApiRequestWrapper apiRequestWrapper : lstApiRequestWrapper){
                    System.debug('ApiRequestHelper apiRequestWrapper-->'+apiRequestWrapper);
                    API_Request__c apiRequest = new API_Request__c();
                    apiRequest.Type_of_Request__c= apiRequestWrapper.typeOfRequest;
                    apiRequest.API_Name__c= apiRequestWrapper.apiName;
                    apiRequest.Success__c = apiRequestWrapper.isSuccess != null ? apiRequestWrapper.isSuccess : false;
                    // apiRequest.Success__c = apiRequestWrapper.isSuccess;
                    apiRequest.Request__c = apiRequestWrapper.request;
                    apiRequest.Response__c = apiRequestWrapper.response;
                    apiRequest.Choose_Program__c = apiRequestWrapper.program;
                    if (String.isNotBlank(apiRequestWrapper.recordId)) {
                        String objectName = getObjName(apiRequestWrapper.recordId);
                        switch on objectName {
                            when 'Account' { apiRequest.Account__c = apiRequestWrapper.recordId; }
                            when 'Lead' { apiRequest.Lead__c = apiRequestWrapper.recordId; }
                            when 'Opportunity' { apiRequest.Opportunity__c = apiRequestWrapper.recordId; }
                        }
                    }
                    if (String.isNotBlank(apiRequestWrapper.subOppId)) {
                        apiRequest.Opportunity__c = apiRequestWrapper.subOppId;
                    }
                    System.debug('apiRequest-->'+apiRequest);
                    lstApiRequest.add(apiRequest);
                }
                
                    
                insert lstApiRequest;
            } catch (DmlException e) {
                System.debug(e.getMessage());
            }
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-07-2025 
    * @param recordId 
    * @return String 
    **/
    public static String getObjName(Id recordId) {
        try {
            return recordId!=null ? recordId.getSObjectType().getDescribe().getName() : null;
        } catch (Exception error) {
            System.debug('Get Object Name Error');
            System.debug(error.getMessage());
            return null;
        }
    }

    public class ApiRequestWrapper{

        public String apiName {get;set;}
        public String request {get;set;}
        public String response {get;set;}
        public Boolean isSuccess {get;set;}
        public String typeOfRequest {get;set;}
        public String recordId {get;set;}
        public String subOppId {get;set;}
        public String program {get;set;}

    }
}