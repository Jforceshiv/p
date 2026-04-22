/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-19-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class SyncPaymentWithVITWebServiceHandler {
    private static final String apiKeyName = 'VIT_Payment';

    public static Boolean calloutHttpRequestToSendPaymentDetailsToVIT(String jsonBody) {
        Boolean isSuccess = false;
        API_Key__mdt objVitKey = [SELECT Id, Base_Url__c, User_Name__c, Password__c FROM API_Key__mdt WHERE DeveloperName = :apiKeyName LIMIT 1];
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        String endpoint = objVitKey.Base_Url__c + '/onlinestudent/StudentBase';
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type','application/json'); 
        req.setTimeout(120000);
        req.setBody(jsonBody);
        // convert in Blob
        Blob headerValue = Blob.valueOf(objVitKey.User_Name__c + ':' + objVitKey.Password__c);
        String authorizationHeader = 'BASIC ' +EncodingUtil.base64Encode(headerValue);
        req.setHeader('Authorization', authorizationHeader);
        system.debug('jsonBody --> ' + jsonBody);
        system.debug('endpoint --> ' + endpoint);
        // HTTPResponse to get response from send request
        HTTPResponse res;
        try {
            res = http.send(req);
            System.debug('res==> '+res);
            System.debug('Response Status Code==> '+res.getStatusCode());
            System.debug('Response Status==> '+res.getStatus());
            System.debug('Response Body==> '+res.getBody());
                    
            if(res.getStatusCode() == 200){
                isSuccess = true;
            }
        } catch(Exception e) {
            System.debug('Exception==>'+e);
        }

        return label.Environment == 'Sandbox' ? true : isSuccess;
    }

    public static Boolean handleHttpRespectToSyncWithVIT(Payment__c objPayment, Decimal amount) {
        Map<String, Object> mapOfBody = new Map<String, Object>();
        mapOfBody.put('student_data', getMapOfStudentData(objPayment, amount));
        mapOfBody.put('gateway_response_payload', getMapOfGatewayResponsePayload(objPayment, amount));
        return calloutHttpRequestToSendPaymentDetailsToVIT(JSON.serialize(mapOfBody));
    }

    public static Map<String, Object> getMapOfStudentData(Payment__c objPayment, Decimal amount) {
        return new Map<String, Object>{
            'name' => objPayment.Account__r.Name,
            'application_number'=> objPayment.Account__r.Application_Confirmation_Number__c.right(7),
            'admission_session'=> getAdmissionSession(objPayment.Account__r.Batch__r.Admission_Session_Year__c, objPayment.Account__r.Batch__r.Admission_Session_Month__c),
            'order_number'=> objPayment.Merchant_Track_Id__c,
            'date_of_birth'=> getDateInRequiredFormat(objPayment.Account__r.Date_of_Birth__c),
            'gender'=> objPayment.Account__r.Gender__c,
            'email'=> objPayment.Account__r.PersonEmail,
            'contact_number'=> '+91' +objPayment.Account__r.PersonMobilePhone,
            'amount'=> amount,
            'program_name'=> objPayment.Account__r.Program__r.Program_Name_as_Per_Admission_Team__c,
            'promotion'=> 0,
            'fee_category'=> 'course_fee',
            'payment_type'=> 'Semester Payment'
        };
    }
    public static Map<String, Object> getMapOfGatewayResponsePayload(Payment__c objPayment, Decimal amount) {
        return new Map<String, Object>{
            'id'=> objPayment.Online_Payment_Id__c,
            'amount'=> amount,
            'entity'=> 'payment',
            'method'=> objPayment.Payment_Transaction_Mode__c,
            'status'=> 'captured',
            'currency'=> 'INR',
            'order_id'=> objPayment.Transaction_ID__c,
            'description'=> null
        };
    }

    public static String getAdmissionSession(String year, string month) {
        return month.left(3).toUpperCase() + '-' + year.right(2);
    }

    public static string getDateInRequiredFormat(Date dateField) {
        return dateField.year() + '-' + dateField.month() + '-' +dateField.day();
    }

    public class PaymentRelatedDetialsWrapper {
        public Payment__c objPayment;
        public Decimal actualPaymentAmount;
        public Decimal totalPaymentAmount;
        public Set<Id> setOfPayIds;
        public PaymentRelatedDetialsWrapper() {
            setOfPayIds = new Set<Id>();
            actualPaymentAmount = 0;
            totalPaymentAmount = 0;
        }

    }


}