/**
 * @description       : Test Class for sign in ControllerTest
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 12-29-2025
 * @last modified by  : Hrithik Gupta
**/


@isTest
public class ApplyControllerTest {

    @IsTest
    static void testLeadLogin(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objLead.Reference_Number__c = '48987445645654';
        update objLead;
        update new School__c(Id = objLead.School__c, SMS_API_Code_Feed_Id__c = '75858');
        Test.startTest();
        if(generateSession('Lead')) {
            PageReference pageRef = Page.apply;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('referenceNumber',objLead.Reference_Number__c);
            ApexPages.currentPage().getParameters().put('sId',objLead.School__c);
            ApplyController objSignIn = new ApplyController();
            OTPFieldsWrapper objOTP = new OTPFieldsWrapper();
            objOTP.otpMode = 'E';
            objOTP.sentEmailOtp = '11111';
            objOTP.enterSMSOtp = '11111';
            objOTP.otpSentTime = DateTime.now().getTime()-30;
            objSignIn.objOTP = objOTP;
            objSignIn.VerifyOTP();
            objSignIn.signIn();
            objSignIn.signInViaEmail();
            objSignIn.signInViaMobile();
        }
        Test.stopTest();
        
    }

    @IsTest
    static void testLeadLogin2(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objLead.Reference_Number__c = '48987445645654';
        update objLead;
        Test.startTest();
        PageReference pageRef = Page.apply;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('referenceNumber',objLead.Reference_Number__c);
        ApexPages.currentPage().getParameters().put('sId',objLead.School__c);
        ApexPages.currentPage().getParameters().put('skipOTP','true');
        ApplyController objSignIn = new ApplyController();
        OTPFieldsWrapper objOTP = new OTPFieldsWrapper();
        objOTP.otpStatus = '';

        objSignIn.objOTP = objOTP;
        objSignIn.signIn();
        objSignIn.signInViaEmail();
        objSignIn.signInViaMobile();
        objSignIn.updateIpAddress('123456');
        Test.stopTest();
        
    }
    
    @IsTest
    static void testAccountLogin(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Reference_Number__c = '1234567890';
        update objAccount;
        Test.startTest();
        if(generateSession('Account')) {
            PageReference pageRef = Page.apply;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('referenceNumber',objAccount.Reference_Number__c);
            ApexPages.currentPage().getParameters().put('sId',objAccount.School__c);
            ApplyController objSignIn = new ApplyController();
            objSignIn.signInViaEmail();
            OTPFieldsWrapper objOTP = new OTPFieldsWrapper();
            objOTP.otpMode = 'E';
            objOTP.sentEmailOtp = '11111';
            objOTP.enterEmailOtp = '11111';
            objOTP.isEmailVerified = false;
            objOTP.otpSentTime = DateTime.now().getTime()-30;
            objSignIn.objOTP = objOTP;
            objSignIn.VerifyOTP();
            objSignIn.signIn();
            objSignIn.updateIpAddress('123456');
        }
        Test.stopTest();
        
    }

    @IsTest
    static void testAccountLoginWithToken(){
        Map<String, Object> mapOfJson = new Map<String, Object>{
            'studentId' => '1234567890',
            'time' => Datetime.now().getTime()+''
        };
        System.debug(JSON.serialize(mapOfJson));
        Blob data = Blob.valueOf(JSON.serialize(mapOfJson));
        Blob key = EncodingUtil.base64Decode(Label.Login_Secret_Key); 
        Blob cipherText = Crypto.encryptWithManagedIV('AES128', key, data);
        String encryptedBase64 = EncodingUtil.base64Encode(cipherText);
        System.debug(encryptedBase64);
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Reference_Number__c = '1234567890';
        objAccount.Application_Confirmation_Number__c = '1234567890';
        update objAccount;
        Test.startTest();
        if(generateSession('Account')) {
            PageReference pageRef = Page.apply;
            Test.setCurrentPage(pageRef);
            // ApexPages.currentPage().getParameters().put('referenceNumber',objAccount.Reference_Number__c);
            ApexPages.currentPage().getParameters().put('sId',objAccount.School__c);
            ApexPages.currentPage().getParameters().put('token',encryptedBase64);
            ApplyController objSignIn = new ApplyController();
            objSignIn.ipAddress = '12345';
            objSignIn.VerifyOTP();
            objSignIn.signIn();
            objSignIn.checkForValidToken();
            objSignIn.redirectOnFailed();
            objSignIn.reSendOTP();
        }
        Test.stopTest();
        
    }

    @IsTest
    static void testVerifyOTP(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');

        // Create OTPFieldsWrapper object
        OTPFieldsWrapper otpFields = new OTPFieldsWrapper();
        otpFields.recordId = objLead.Id;
        otpFields.recordObject = 'Lead';
        otpFields.otpMode = 'E';
        otpFields.sentEmailOtp = '12345';
        otpFields.enterEmailOtp = '12345'; // Simulate correct OTP
        otpFields.otpSentTime = DateTime.now().getTime() - 1000; // OTP sent 1 second ago

        // Call the verifyOTP method
        ApplyController objSignIn = new ApplyController();
        objSignIn.objOTP = otpFields;
        objSignIn.VerifyOTP();
        
        Test.startTest();
        Test.stopTest();
        
    }

    public static Boolean generateSession(String type) {
        SessionManager objManager = new SessionManager();
        if(type == 'Lead') {
            List<Lead> lstLead = [SELECT id FROM Lead LIMIT 1];
            return objManager.loginSuccessFull(lstLead[0].Id,'Lead', null);
        } else {
            List<Account> lstAccount = [SELECT id FROM Account LIMIT 1];
            return objManager.loginSuccessFull(lstAccount[0].Id,'Account', null);
        }
        
    }
}