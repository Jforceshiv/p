/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class BatchPushPaymentDatatoVIT implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {
    public List<String> lstFailedRecords;
    public List<Student_Detail__c> lstStudentDeatailToUpdate = new List<Student_Detail__c>();

    public void execute(SchedulableContext sc) {
        // Schedule the batch job
        Database.executeBatch(new BatchPushPaymentDatatoVIT(), 75);
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param bc 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id,Reference_Number__c,Admission_session__c,Amount__c,Application_Number__c,Method__c,Contact_Number__c,Date_of_Birth__c,Email__c,'+
        'Fee_Category__c,Gender__c,Id__c,Name__c,Order_Id__c,Order_Number__c,Payment_Type__c,Program_Name__c,Promotion_applied__c,Transaction_Timestamp__c FROM Student_Detail__c WHERE API_Response_Status__c = \'\' OR API_Response_Status__c = null ORDER BY Transaction_Timestamp__c ASC LIMIT 75');
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param bc 
    * @param lstOpportunities 
    **/
    public void execute(Database.BatchableContext bc, List<Student_Detail__c> lstStudentDetail) {
        for (Student_Detail__c objSD : lstStudentDetail) {
            ApiDetailsWrapper apiDetailsWrapper = callExternalAPI(objSD);
                lstStudentDeatailToUpdate.add(new Student_Detail__c(Id = objSD.ID,isSuccess__c = apiDetailsWrapper.success,Request__c = apiDetailsWrapper.request,Response__c = apiDetailsWrapper.response, API_Response_Status__c = apiDetailsWrapper.success ? 'Success' : 'Failed'  ));
        }
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param bc 
    **/
    public void finish(Database.BatchableContext bc) {
        
        if(!lstStudentDeatailToUpdate.isEmpty()) {
            // Update the Account records
            update lstStudentDeatailToUpdate;
        }
        System.debug('Batch Job Completed!');
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param objSD 
    * @return String 
    **/
    private String createJSONRequest(Student_Detail__c objSD) {
        StudentDetailsVITRequestWrapper objRequestWrapper = new StudentDetailsVITRequestWrapper();

        StudentDetailsVITRequestWrapper.cls_student_data objStudentData = new StudentDetailsVITRequestWrapper.cls_student_data();
        objStudentData.name = objSD.Name__c;
        objStudentData.email = objSD.Email__c;
        objStudentData.contact_number = objSD.Contact_Number__c;
        objStudentData.gender = objSD.Gender__c;
        objStudentData.date_of_birth = getDateInRequiredFormat(objSD.Date_of_Birth__c);
        objStudentData.application_number = String.isBlank(objSD.Application_Number__c) ? getSuffix(objSD.Reference_Number__c,objSD.Fee_Category__c):getSuffix(objSD.Application_Number__c,objSD.Fee_Category__c);
        objStudentData.amount = objSD.Amount__c;
        objStudentData.fee_category = objSD.Fee_Category__c;
        objStudentData.order_number = objSD.Order_Number__c;
        objStudentData.payment_type = objSD.Payment_Type__c;
        objStudentData.program_name = objSD.Program_Name__c;
        objStudentData.admission_session = objSD.Admission_session__c;
        objStudentData.promotion = objSD.Promotion_applied__c;
        objRequestWrapper.student_data = objStudentData;

        StudentDetailsVITRequestWrapper.cls_gateway_response_payload objGatewayResponsePayload = new StudentDetailsVITRequestWrapper.cls_gateway_response_payload();
        objGatewayResponsePayload.id = objSD.Id__c;
        objGatewayResponsePayload.amount = objSD.Amount__c;
        objGatewayResponsePayload.entity = 'payment';
        objGatewayResponsePayload.method = objSD.Method__c;        
        objGatewayResponsePayload.status = 'captured';
        objGatewayResponsePayload.currencyCode = 'INR';
        objGatewayResponsePayload.order_id = objSD.Order_Id__c;
        objGatewayResponsePayload.description = null;
        objGatewayResponsePayload.transaction_timestamp = objSD.Transaction_Timestamp__c.format('yyyy-MM-dd HH:mm:ss');
        objRequestWrapper.gateway_response_payload = objGatewayResponsePayload;

        // to replace the key of the parameter.
        String jsonRequest = JSON.serialize(objRequestWrapper);
        jsonRequest = jsonRequest.replace('currencyCode', 'currency');
        return jsonRequest;
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param applicantNumber 
    * @return String 
    **/
    private String getSuffix(String applicantNumber,String paymentType) {
        try {
            System.debug('paymentType-->'+paymentType);
            return paymentType.toLowerCase() == 'Application_Fee'  ? applicantNumber.substring(applicantNumber.length() - 7) : applicantNumber.substring(applicantNumber.length() - 10);
            // return applicantNumber.substring(applicantNumber.length() - 7);
        } catch (Exception error) {
            System.debug('Error on applicant Number conversion =>'+error.getMessage());
        }
        return applicantNumber;
    }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param optedScholloarship 
    * @return Decimal 
    **/
    // private Decimal getPromotion(Decimal optedScholloarship) {
    //     if (optedScholloarship > 0) {
    //         return optedScholloarship * 100;
    //     } 
    //     return 0;
    // }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param year 
    * @param month 
    * @return String 
    **/
    // public static String getAdmissionSession(String year, string month) {
    //     return month.left(3).toUpperCase() + '-' + year.right(2);
    // }

    /**
    * @description 
    * @author @BK | 02-07-2025 
    * @param dateField 
    * @return string 
    **/
    public static String getDateInRequiredFormat(Date dateField) {
        String month = dateField.month() < 10 ? '0' + String.valueOf(dateField.month()) : String.valueOf(dateField.month());
        String day = dateField.day() < 10 ? '0' + String.valueOf(dateField.day()) : String.valueOf(dateField.day());
    
        return dateField.year() + '-' + month + '-' + day;
    }

    private ApiDetailsWrapper callExternalAPI(Student_Detail__c objSD) {
        String jsonBody = createJSONRequest(objSD);
        ApiDetailsWrapper apiDetailsWrapper = new ApiDetailsWrapper();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // API Endpoint
        request.setEndpoint('callout:VITPortal_NC'); // API path
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(jsonBody);
        apiDetailsWrapper.request = jsonBody;
        try {
            HttpResponse response = http.send(request);
            String resBody = response.getBody();
            if (response.getStatusCode() == 200 && resBody == 'Success') {
                System.debug('Success: ' + resBody);
                apiDetailsWrapper.success = true;
            } else {
                System.debug('Error: ' + response.getStatusCode() + ' - ' + resBody);
                apiDetailsWrapper.success = false;
                
            }
            apiDetailsWrapper.response = resBody;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            apiDetailsWrapper.success = false;
            apiDetailsWrapper.response = e.getMessage();
        }
        // apiReq.Type_of_Request__c= 'VIT';
        // apiReq.API_Name__c='VIT Portal Sync';
        // //apiReq.Account__c = objOpp.AccountId;
        return apiDetailsWrapper;
    }

    private class ApiDetailsWrapper {
        public String request;
        public String response;
        public Boolean success;
    }
}