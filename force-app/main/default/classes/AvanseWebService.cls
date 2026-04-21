/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-04-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class AvanseWebService {

    public AvanseResponseWrapper createNewLead(AvanseCreateNewLeadWrapper objAvanseCreateNewLead) {
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        Map<String,Object> mapOfRequestParamsOtherFields = new Map<String,Object>();
        mapOfRequestParamsOtherFields.put('admission_number', objAvanseCreateNewLead.orderId);

        Map<String,Object> mapOfRequestParams = new Map<String,Object>();
        mapOfRequestParams.put('other_fields', mapOfRequestParamsOtherFields);
        mapOfRequestParams.put('course_code', objAvanseCreateNewLead.courseCode);
        mapOfRequestParams.put('loan_plan_code', objAvanseCreateNewLead.loanPlanCode);
        mapOfRequestParams.put('email', objAvanseCreateNewLead.email);
        mapOfRequestParams.put('expected_loan_amount', objAvanseCreateNewLead.expectedLoanAmount);
        mapOfRequestParams.put('first_name', objAvanseCreateNewLead.firstName);
        mapOfRequestParams.put('last_name', objAvanseCreateNewLead.lastName == '.' ? '' : objAvanseCreateNewLead.lastName);
        mapOfRequestParams.put('mobile_number', objAvanseCreateNewLead.mobileNumber);
        mapOfRequestParams.put('relation', objAvanseCreateNewLead.relation);
        mapOfRequestParams.put('student_name', objAvanseCreateNewLead.firstName);

        String mapOfRequestParamsJsonString = JSON.serialize(mapOfRequestParams);
        System.debug('jsonString---> ' + mapOfRequestParamsJsonString);

        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(System.label.Avanse_Base_Url	 + 'api/v1/lead');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('apikey', System.label.Avanse_API_Key);
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(mapOfRequestParamsJsonString);
        System.debug('Request--->' + objRequest);
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'Create_Avanse_Loan_Application';
        apiRequestWrapper.recordId = objAvanseCreateNewLead.opportunityId;
        apiRequestWrapper.request = objRequest.getBody();
        try {
            objResponse = http.send(objRequest);
            String result = objResponse.getBody();
            if (objResponse.getStatusCode() == 201) {
                apiRequestWrapper.response = result;
                apiRequestWrapper.isSuccess = true;
                apiRequestWrapperList.add(apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                AvanseResponseWrapper objWrapper = AvanseResponseWrapper.parse(result);
                return objWrapper;
            }
            apiRequestWrapper.response = objResponse.getBody();
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody();
            System.debug('Error ---> ' + e);
            System.debug('Error msg ---> ' + e.getMessage());
            System.debug('Line No ---> ' + e.getLineNumber());
        }
        apiRequestWrapper.isSuccess = false;
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return null;
    }


    public static Boolean cancelAvanseLoan(String quoteId,String recordType,String recordId) {
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        Boolean result = false;
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(System.Label.Avanse_Base_Url + 'api/v1/status/' + quoteId);
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('apikey',System.label.Avanse_API_Key);
        objRequest.setHeader('Accept', 'application/json');
        String jsonString  = '{"status" : "INACTIVE"}';
        objRequest.setBody(jsonString);
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'Cancel_Avanse_Loan_Application';
        apiRequestWrapper.recordId = recordId;
        apiRequestWrapper.request = objRequest.getBody();
        try {
            objResponse = http.send(objRequest);
            apiRequestWrapper.response = objResponse.getBody();
            System.debug('objRequest---->' + objRequest);
            System.debug('objResponse---->' + objResponse);
            System.debug('objRequest.setBody---->' + objRequest.getBody());
            if (objResponse.getStatusCode() == 200) {
                String response = objResponse.getBody();
                Map<String,Object> mapOfResponseParameter = (Map<String,Object>) json.deserializeUntyped(response);
                result =  Boolean.valueOf(mapOfResponseParameter.get('status'));
                System.debug('result---->' + result);
            }
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody();
            System.debug('Exception error---> ' + e);
            System.debug('Error Msg---> ' + e.getMessage());
            System.debug('Line Number ---> ' + e.getLineNumber());
        }
        apiRequestWrapper.isSuccess = result;
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return result;
    }

    public static LoanApplicationHelper.Response cancelAvanseLoanByAdmissionTeam(String quoteId,String recordType,String recordId) {
        Boolean result = false;
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(System.Label.Avanse_Base_Url + 'api/v1/status/' + quoteId);
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('apikey',System.label.Avanse_API_Key);
        objRequest.setHeader('Accept', 'application/json');
        String jsonString  = '{"status" : "INACTIVE"}';
        objRequest.setBody(jsonString);
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'Cancel_Avanse_Loan_Application';
        apiRequestWrapper.recordId = recordId;
        apiRequestWrapper.request = objRequest.getBody() + ' | ' + objRequest.getEndPoint();
        try {
            objResponse = http.send(objRequest);
            apiRequestWrapper.response = objResponse.getBody();
            System.debug('objRequest---->' + objRequest);
            System.debug('objResponse---->' + objResponse);
            System.debug('objRequest.setBody---->' + objRequest.getBody());
            if (objResponse.getStatusCode() == 200) {
                String response = objResponse.getBody();
                Map<String,Object> mapOfResponseParameter = (Map<String,Object>) json.deserializeUntyped(response);
                result =  Boolean.valueOf(mapOfResponseParameter.get('status'));
                System.debug('result---->' + result);
            }
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody();
            System.debug('Exception error---> ' + e);
            System.debug('Error Msg---> ' + e.getMessage());
            System.debug('Line Number ---> ' + e.getLineNumber());
        }
        apiRequestWrapper.isSuccess = result;
        LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
        loanApplicationWrapper.isSuccess = result;
        loanApplicationWrapper.apiRequestWrapper = apiRequestWrapper;
        return loanApplicationWrapper;
    }

    //Avanse Loan API for Approval and waiting in Ready to Disbursment status
    public static Boolean updateAvanseLoanStatus(String quoteId,String recordType,String recordId) {
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        Boolean result = false;
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(System.Label.Avanse_Base_Url + 'api/v1/disbursement/' + quoteId);
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setHeader('apikey',System.label.Avanse_API_Key);

        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'update_Avanse_Loan_Status';
        apiRequestWrapper.recordId = recordId;
        apiRequestWrapper.request = objRequest.getBody();
        try {
            objResponse = http.send(objRequest);
            apiRequestWrapper.response = objResponse.getBody();
            if (objResponse.getStatusCode() == 200) {
                String response = objResponse.getBody();
                Map<String,Object> mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(response);
                System.debug('mapOfResponseParameters -->'+mapOfResponseParameters);
                result = Boolean.valueOf(mapOfResponseParameters.get('status'));
            } 
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody() +' | ' +e.getMessage();
            System.debug('Exception ---> ' + e);
            System.debug('Error Msg ---> ' + e.getMessage());
            System.debug('Line Number ---> ' + e.getLineNumber());
        }
        apiRequestWrapper.isSuccess = result;
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return result;
    }

    public static LoanApplicationHelper.Response updateAvanseLoanStatusByAdmissionTeam(String quoteId,String recordType,String recordId) {
        Boolean result = false;
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(System.Label.Avanse_Base_Url + 'api/v1/disbursement/' + quoteId);
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setHeader('apikey',System.label.Avanse_API_Key);

        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'update_Avanse_Loan_Status';
        apiRequestWrapper.recordId = recordId;
        apiRequestWrapper.request = objRequest.getEndPoint();
        try {
            objResponse = http.send(objRequest);
            apiRequestWrapper.response = objResponse.getBody();
            if (objResponse.getStatusCode() == 200) {
                String response = objResponse.getBody();
                Map<String,Object> mapOfResponseParameters = (Map<String,Object>)Json.deserializeuntyped(response);
                System.debug('mapOfResponseParameters -->'+mapOfResponseParameters);
                result = Boolean.valueOf(mapOfResponseParameters.get('status'));
            } 
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody() +' | ' +e.getMessage();
            System.debug('Exception ---> ' + e);
            System.debug('Error Msg ---> ' + e.getMessage());
            System.debug('Line Number ---> ' + e.getLineNumber());
        }
        apiRequestWrapper.isSuccess = result;
        LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
        loanApplicationWrapper.isSuccess = result;
        loanApplicationWrapper.apiRequestWrapper = apiRequestWrapper;
        return loanApplicationWrapper;
    }

    public Map<String,Object> createDSACode(String email, String mobile, String name) {
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        HttpResponse objResponse = new HttpResponse();
        objRequest.setEndpoint(System.Label.Avanse_Base_Url + 'api/v1/dsa');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('apikey', System.label.Avanse_API_Key);
        Boolean result = false;
        Map<String,Object> mapOfResponseParameter = new Map<String,Object>();
        Map<String,Object> mapOfRequestParm = new Map<String,Object>{
            'name' => name,
            'email' => email,
            'mobile' => Long.valueOf(mobile),
            'partner_codes' => System.Label.Avanse_Partner_Code

        };
        String jsonString = JSON.serialize(mapOfRequestParm);
        objRequest.setMethod('POST');
        objRequest.setBody(jsonString);
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Avanse';
        apiRequestWrapper.apiName = 'create_DSA_Code';
        apiRequestWrapper.request = objRequest.getBody();
        try {
            objResponse = http.send(objRequest);
            apiRequestWrapper.response = objResponse.getBody();
            if (objResponse.getStatusCode() == 201) {
                apiRequestWrapper.isSuccess = true;
                String response = objResponse.getBody();
                mapOfResponseParameter = (Map<String,Object>) json.deserializeUntyped(response);                
                System.debug('mapOfResponseParameters -->'+mapOfResponseParameter);
            }
            else {
                apiRequestWrapper.isSuccess = false;
                System.debug('Something went wrong during api call' + objResponse.getBody());
            }
            
        } catch (Exception e) {
            apiRequestWrapper.response = objResponse.getBody();
            apiRequestWrapper.isSuccess = false;
            System.debug('Exception ---> ' + e);
            System.debug('Error Msg ---> ' + e.getMessage());
            System.debug('Line Number ---> ' + e.getLineNumber());
        }
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return mapOfResponseParameter;
    }





    public class AvanseCreateNewLeadWrapper{
        public string courseCode;
        public string loanPlanCode;
        public string email;
        public Decimal expectedLoanAmount;
        public string firstName;
        public string lastName;
        public string mobileNumber;
        public string relation = '5';
        public String studentName;
        public string orderId;
        public Id opportunityId = null;

    }
}