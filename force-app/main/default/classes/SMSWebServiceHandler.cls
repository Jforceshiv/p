/**
 * @description       : Handles SMS delivery via third-party SMS API (BulkPush)
 * @author            : Hrithik Gupta
 * @group             : SMS Services
 * @last modified on  : 01-06-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class SMSWebServiceHandler {
    /**
    * @description Sends OTP SMS to the provided mobile number using BulkPush API
    * @author Hrithik Gupta | 12-02-2025 
    * @param objOTP OTPFieldsWrapper containing feedId, mobileNo, otpCode, and schoolName
    * @return Boolean true if SMS sent successfully, false otherwise
    **/
    public static void sendSMS(String schoolName, String feedId, String mobileNo, String otpCode){
        try {
            System.debug('sendSMS called with parameters - FeedId: ' + feedId + ', MobileNo: ' + mobileNo + ', OTPCode: ' + otpCode + ', SchoolName: ' + schoolName);
            if(feedId=='' || mobileNo=='' || otpCode=='' || schoolName==''){
                return;
            }
            
            String userNamePassword = EncodingUtil.urlDecode(Label.SMS_API_UserName_Password, 'UTF-8');
            String smsText = EncodingUtil.urlEncode(getSMSBody(schoolName, otpCode), 'UTF-8');

            // Log request details
            System.debug(LoggingLevel.INFO, 'SMS Request - FeedId: ' + feedId + ', MobileNo: ' + 
                mobileNo + ', SchoolName: ' + schoolName);
            System.debug(LoggingLevel.INFO,' SMS Text: ' + smsText);

            // Build API request parameters
            String smsApiEndpoint = 'https://bulkpush.mytoday.com/BulkSms/SingleMsgApi';
            String header = 'feedid=' + feedId + '&' + userNamePassword + '&To=' + mobileNo + '&text=' + smsText;
            

            // Create and configure HTTP request
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(smsApiEndpoint + '?' + header);
            req.setMethod('GET');
            req.setTimeout(120000); // 120 seconds
            req.setHeader('Content-Type', 'application/json');

            System.debug(LoggingLevel.DEBUG, 'SMS API Endpoint: ' + req.getEndpoint());

            // Send HTTP request and check response
            HttpResponse resp = http.send(req);
            if (resp.getStatusCode() == 200) {
                System.debug(LoggingLevel.INFO, 'SMS sent successfully. Response: ' + resp.getBody());  
            } else {
                System.debug(LoggingLevel.WARN, 'SMS send failed with status: ' + resp.getStatusCode() + 
                    ', Response: ' + resp.getBody());
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in sendSMS - Message: ' + e.getMessage() + 
                ', Line: ' + e.getLineNumber() + ', StackTrace: ' + e.getStackTraceString());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-02-2025 
    * @param schoolName The name of the school (VIT, BU, or default)
    * @param otpCode The OTP code to include in the message
    * @return String The formatted SMS message body
    **/
    private static String getSMSBody(String schoolName, String otpCode) {
        if (schoolName == 'VIT') {
            return 'Your VIT verification code is ' + otpCode + '. Valid for 3 minutes. Do not share. - VIT Online';
        } else if (schoolName == 'BU') {
            return 'Your BU-CDOE verification code is ' + otpCode + '. Valid for 3 minutes. Do not share. - BU-CDOE';
        } else {
            return 'Your verification code is ' + otpCode + '. Valid for 3 minutes. Do not share.';
        }
    }
}