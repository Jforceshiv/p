/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 12-29-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
private class OTPVerificationHandlerTest {

    @testSetup
    static void setupTestData() {
        // Create a lead to be used in tests
        Lead testLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('lead@test.com', '9854120120', 'Web', 'MBA', 'VIT');
        
        // Create an account to be used in tests
        Account testAccount =  GenericMethodTest.createAccountByProgramNameAndSchoolName('account@test.com', '9854120124', 'Web', 'MBA', 'VIT');
    }

    @isTest
    static void testSendOTPForLead() {
        // Retrieve the test lead
        Test.startTest();
        Lead testLead = [SELECT Id, Email, MobilePhone FROM Lead LIMIT 1];

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFieldsWrapperEM = new OTPFieldsWrapper();
        otpFieldsWrapperEM.OtpMode = 'EM';
        otpFieldsWrapperEM.recordId = testLead.Id;
        otpFieldsWrapperEM.recordObject = 'Lead';
        otpFieldsWrapperEM.EmailId = testLead.Email;
        otpFieldsWrapperEM.mobileNo = testLead.MobilePhone;

        OTPFieldsWrapper otpFieldsWrapperE = new OTPFieldsWrapper();
        otpFieldsWrapperE.OtpMode = 'E';
        otpFieldsWrapperE.recordId = testLead.Id;
        otpFieldsWrapperE.recordObject = 'Lead';
        otpFieldsWrapperE.EmailId = testLead.Email;
        otpFieldsWrapperE.mobileNo = testLead.MobilePhone;

        OTPFieldsWrapper otpFieldsWrapperM = new OTPFieldsWrapper();
        otpFieldsWrapperM.OtpMode = 'M';
        otpFieldsWrapperM.recordId = testLead.Id;
        otpFieldsWrapperM.recordObject = 'Lead';
        otpFieldsWrapperM.EmailId = testLead.Email;
        otpFieldsWrapperM.mobileNo = testLead.MobilePhone;


        // Call the sendOTP method
        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpHandler.triggerToSendOTP(otpFieldsWrapperEM);
        otpHandler.triggerToSendOTP(otpFieldsWrapperE);
        otpHandler.triggerToSendOTP(otpFieldsWrapperM);
        Test.stopTest();
    }

    @isTest
    static void testSendOTPForAccount() {
        // Retrieve the test account
        Test.startTest();
        Account testAccount = [SELECT Id, PersonEmail, PersonMobilePhone FROM Account LIMIT 1];

         OTPFieldsWrapper otpFieldsWrapperEM = new OTPFieldsWrapper();
        otpFieldsWrapperEM.OtpMode = 'EM';
        otpFieldsWrapperEM.recordId = testAccount.Id;
        otpFieldsWrapperEM.recordObject = 'Account';
        otpFieldsWrapperEM.EmailId = testAccount.PersonEmail;
        otpFieldsWrapperEM.mobileNo = testAccount.PersonMobilePhone;

        OTPFieldsWrapper otpFieldsWrapperE = new OTPFieldsWrapper();
        otpFieldsWrapperE.OtpMode = 'E';
        otpFieldsWrapperE.recordId = testAccount.Id;
        otpFieldsWrapperE.recordObject = 'Account';
        otpFieldsWrapperE.EmailId = testAccount.PersonEmail;
        otpFieldsWrapperE.mobileNo = testAccount.PersonMobilePhone;

        OTPFieldsWrapper otpFieldsWrapperM = new OTPFieldsWrapper();
        otpFieldsWrapperM.OtpMode = 'M';
        otpFieldsWrapperM.recordId = testAccount.Id;
        otpFieldsWrapperM.recordObject = 'Account';
        otpFieldsWrapperM.EmailId = testAccount.PersonEmail;
        otpFieldsWrapperM.mobileNo = testAccount.PersonMobilePhone;

        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpHandler.triggerToSendOTP(otpFieldsWrapperEM);
        otpHandler.triggerToSendOTP(otpFieldsWrapperE);
        otpHandler.triggerToSendOTP(otpFieldsWrapperM);
        Test.stopTest();
    }

    @isTest
    static void testVerifyOTPForLeadEM() {
        Test.startTest();
        // Retrieve the test lead
        Lead testLead = [SELECT Id, MobilePhone, Email FROM Lead LIMIT 1];

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFieldsWrapperEM = new OTPFieldsWrapper();
        otpFieldsWrapperEM.otpMode = 'EM';
        otpFieldsWrapperEM.recordId = testLead.Id;
        otpFieldsWrapperEM.recordObject = 'Lead';
        otpFieldsWrapperEM.isEmailVerified = false;
        otpFieldsWrapperEM.isMobileVerified = false;
        otpFieldsWrapperEM.sentEmailOtp = '12345';
        otpFieldsWrapperEM.enterSMSOtp = '12345';
        otpFieldsWrapperEM.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperEM.mobileNo = testLead.MobilePhone;
        otpFieldsWrapperEM.EmailId = testLead.Email;
        otpFieldsWrapperEM.sentSMSOtp = '12345';
        otpFieldsWrapperEM.enterEmailOtp = '12345';

        OTPFieldsWrapper otpFieldsWrapperE = new OTPFieldsWrapper();
        otpFieldsWrapperE.otpMode = 'E';
        otpFieldsWrapperE.recordId = testLead.Id;
        otpFieldsWrapperE.recordObject = 'Lead';
        otpFieldsWrapperE.isEmailVerified = false;
        otpFieldsWrapperE.isMobileVerified = false;
        otpFieldsWrapperE.sentEmailOtp = '12345';
        otpFieldsWrapperE.enterEmailOtp = '12345';
        otpFieldsWrapperE.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperE.mobileNo = testLead.MobilePhone;
        otpFieldsWrapperE.EmailId = testLead.Email;

        OTPFieldsWrapper otpFieldsWrapperM = new OTPFieldsWrapper();
        otpFieldsWrapperM.otpMode = 'M';
        otpFieldsWrapperM.recordId = testLead.Id;
        otpFieldsWrapperM.recordObject = 'Lead';
        otpFieldsWrapperM.isEmailVerified = false;
        otpFieldsWrapperM.isMobileVerified = false;
        otpFieldsWrapperM.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperM.mobileNo = testLead.MobilePhone;
        otpFieldsWrapperM.EmailId = testLead.Email;
        otpFieldsWrapperM.sentSMSOtp = '12345';
        otpFieldsWrapperM.enterSMSOtp = '12345';

        // Call the verifyEmailAndMobile method
        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpHandler.verifyOTP(otpFieldsWrapperEM);
        otpHandler.verifyOTP(otpFieldsWrapperE);
        otpHandler.verifyOTP(otpFieldsWrapperM);
        Test.stopTest();
    }


    @isTest
    static void testVerifyOTPForAccount() {
        Test.startTest();
        // Retrieve the test Account
        Account testAccount = [SELECT Id, PersonMobilePhone, PersonEmail FROM Account LIMIT 1];

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFieldsWrapperEM = new OTPFieldsWrapper();
        otpFieldsWrapperEM.otpMode = 'EM';
        otpFieldsWrapperEM.recordId = testAccount.Id;
        otpFieldsWrapperEM.recordObject = 'Account';
        otpFieldsWrapperEM.isEmailVerified = false;
        otpFieldsWrapperEM.isMobileVerified = false;
        otpFieldsWrapperEM.sentEmailOtp = '12345';
        otpFieldsWrapperEM.enterSMSOtp = '12345';
        otpFieldsWrapperEM.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperEM.mobileNo = testAccount.PersonMobilePhone;
        otpFieldsWrapperEM.EmailId = testAccount.PersonEmail;
        otpFieldsWrapperEM.sentSMSOtp = '12345';
        otpFieldsWrapperEM.enterEmailOtp = '12345';

        OTPFieldsWrapper otpFieldsWrapperE = new OTPFieldsWrapper();
        otpFieldsWrapperE.OtpMode = 'E';
        otpFieldsWrapperE.recordId = testAccount.Id;
        otpFieldsWrapperE.recordObject = 'Account';
        otpFieldsWrapperE.isEmailVerified = false;
        otpFieldsWrapperE.isMobileVerified = false;
        otpFieldsWrapperE.sentEmailOtp = '12345';
        otpFieldsWrapperE.enterEmailOtp = '12345';
        otpFieldsWrapperE.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperE.mobileNo = testAccount.PersonMobilePhone;
        otpFieldsWrapperE.EmailId = testAccount.PersonEmail;

        OTPFieldsWrapper otpFieldsWrapperM = new OTPFieldsWrapper();
        otpFieldsWrapperM.OtpMode = 'M';
        otpFieldsWrapperM.recordId = testAccount.Id;
        otpFieldsWrapperM.recordObject = 'Account';
        otpFieldsWrapperM.isEmailVerified = false;
        otpFieldsWrapperM.isMobileVerified = false;
        otpFieldsWrapperM.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago
        otpFieldsWrapperM.mobileNo = testAccount.PersonMobilePhone;
        otpFieldsWrapperM.EmailId = testAccount.PersonEmail;
        otpFieldsWrapperM.sentSMSOtp = '12345';
        otpFieldsWrapperM.enterSMSOtp = '12345';

        // Call the verifyEmailAndMobile method
        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpHandler.verifyOTP(otpFieldsWrapperEM);
        otpHandler.verifyOTP(otpFieldsWrapperE);
        otpHandler.verifyOTP(otpFieldsWrapperM);
        Test.stopTest();
    }

    @isTest
    static void testVerifyOTPWithIncorrectOTP() {
        Test.startTest();
        // Retrieve the test lead
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFields = new OTPFieldsWrapper();
        otpFields.recordId = testLead.Id;
        otpFields.recordObject = 'Lead';

        otpFields.sentEmailOtp = '12345';
        otpFields.enterSMSOtp = '54321'; // Simulate incorrect OTP
        otpFields.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago

        // Call the verifyOTP method
        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpFields = otpHandler.verifyOTP(otpFields);
        Test.stopTest();
    }

    @isTest
    static void testVerifyOTPWithExpiredOTP() {
        Test.startTest();
        // Retrieve the test lead
        Lead testLead = [SELECT Id FROM Lead LIMIT 1];

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFields = new OTPFieldsWrapper();
        otpFields.recordId = testLead.Id;
        otpFields.recordObject = 'Lead';
        otpFields.sentEmailOtp = '12345';
        otpFields.enterSMSOtp = '12345'; // Simulate correct OTP
        otpFields.otpSentTime = DateTime.now().getTime() - 200000; // OTP sent more than 3 minutes ago

        // Call the verifyOTP method
        OTPVerificationHandler otpHandler = new OTPVerificationHandler();
        otpFields = otpHandler.verifyOTP(otpFields);

        // Verify OTP expired handling
        System.assertEquals('907', otpFields.otpStatus);
        System.assertEquals('OTP has been expired, kindly try again.', otpFields.errorMsg);
        Test.stopTest();
    }
}