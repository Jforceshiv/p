/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 01-06-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class OTPVerificationHandler {

    public OTPFieldsWrapper sendOTP(OTPFieldsWrapper objOTP) {
        try {
            objOTP.errorMsg = '';
            // System.debug('otpMode --> ' + objOTP.otpMode);
            if (objOTP.otpMode == 'E') {
                objOTP.sentEmailOtp = generateOTPCode();
                sendEmailOTP(objOTP);
            }else if(objOTP.otpMode == 'M'){
                objOTP.sentSMSOtp = generateOTPCode();
                sendMobileOTP(objOTP);
            }else if(objOTP.otpMode == 'EM'){
                objOTP.sentSMSOtp = generateOTPCode();
                objOTP.sentEmailOtp = generateOTPCode();
                sendEmailOTP(objOTP);
                sendMobileOTP(objOTP);
            }
            objOTP.otpSentTime = DateTime.now().getTime();

            // System.debug('otpStatus-->'+objOTP.otpStatus);
            // objOTP.isOTPSent = true;
        } catch (Exception er) {
            System.debug('Error ==>'+er.getMessage());
            System.debug('Error Line No.==>'+er.getLineNumber());
            objOTP.errorMsg = 'OTP couldn\'t be able to send';
        }
        return objOTP;
    } 

    public OTPFieldsWrapper verifyEmailAndMobile(OTPFieldsWrapper objOTP) {
        try {
            objOTP.isModeVerified = objOTP.otpMode;
            if((!objOTP.isEmailVerified || !objOTP.isMobileVerified)) {
                // System.debug('objOTP.recordObject-->'+objOTP.recordObject);
                if(objOTP.recordObject == 'Lead' && objOTP.recordId != null) {
                    objOTP = updateLead(objOTP);
                } else if(objOTP.recordObject == 'Account' && objOTP.recordId != null) {
                    objOTP = updateAccount(objOTP);
                }
            }
            objOTP.isSuccess = true;
        } catch (Exception er) {
            System.debug('Error ==>'+er.getMessage());
            System.debug('Error Line No.==>'+er.getLineNumber());
            objOTP.errorMsg = er.getMessage();
        }
        return objOTP;
    }

    public String generateOTPCode() {
        String oTPCode = '';
        Integer stringLength = 5;
        Integer max = Integer.valueOf(Math.pow(10,stringLength) - 1); // Returns 99999
        oTPCode = String.valueOf(Math.Round(Math.Random() * max)).leftPad(stringLength,'0');
        return oTPCode;
    }

    public OTPFieldsWrapper updateLead(OTPFieldsWrapper objOTP) {
        Lead objLead = new Lead(id=objOTP.recordId);
        Boolean updateRec = false;
        // System.debug('objOTP.otpMode ==>'+objOTP.otpMode);
        if(objOTP.otpMode == 'E' && !objOTP.isEmailVerified) {
            objOTP.isEmailVerified = true;
            objOTP.otpMode = '';    
            objLead.Is_Email_Verified__c = true ;
            update objLead; 
            // System.debug('objOTP.isEmailVerified ==>'+objOTP.isEmailVerified);
        } else if(objOTP.otpMode == 'M' && !objOTP.isMobileVerified) {
            objOTP.isMobileVerified = true;
            objOTP.otpMode = '';
            objLead.Is_Mobile_Verified__c = true ;
            update objLead; 
            // System.debug('objOTP.isMobileVerified ==>'+objOTP.isMobileVerified);
        }else if(objOTP.otpMode == 'EM' && !objOTP.isEmailVerified && !objOTP.isMobileVerified) {
            objOTP.isEmailVerified = true;
            objOTP.isMobileVerified = true;
            objOTP.otpMode = '';
            objLead.Is_Mobile_Verified__c = true;
            objLead.Is_Email_Verified__c = true ;
            update objLead;
        }
        return objOTP;
    }

    public OTPFieldsWrapper updateAccount(OTPFieldsWrapper objOTP) {
        Account objAccount = new Account(id=objOTP.recordId);
        Boolean updateRec = false;
        if(objOTP.otpMode == 'E' && !objOTP.isEmailVerified) {
            objOTP.isEmailVerified = true;
            objOTP.otpMode = '';
            objAccount.Is_Email_Verified__c = true;
            update objAccount;
        } else if(objOTP.otpMode == 'M' && !objOTP.isMobileVerified) {
            objOTP.isMobileVerified = true;
            objOTP.otpMode = '';
            objAccount.Is_Mobile_Verified__c = true;
            update objAccount ;
        } else if(objOTP.otpMode == 'EM' && !objOTP.isEmailVerified && !objOTP.isMobileVerified) {
            objOTP.isEmailVerified = true;
            objOTP.isMobileVerified = true;
            objOTP.otpMode = '';
            objAccount.Is_Mobile_Verified__c = true;
            objAccount.Is_Email_Verified__c = true;
            update objAccount;
        }
        return objOTP;
    }

    public OTPFieldsWrapper sendEmailOTP(OTPFieldsWrapper objOTP) {
        try {
            if(objOTP.recordObject == 'Lead') {
                Lead objLead = new Lead(id=objOTP.recordId, Email_Verification_Token__c= objOTP.sentEmailOtp);
                update objLead;
            } else if(objOTP.recordObject == 'Account') {
                Account objAccount = new Account(id=objOTP.recordId, Email_Verification_Token__c= objOTP.sentEmailOtp);
                update objAccount;
            }
            String s2 = objOTP.EmailId.substringBefore('@');
            String s1 = '';
            Integer count = s2.length() - 4;
            Integer loopCount = 0;
            while (loopCount < count) {
                s1 = s1 + '*';
                loopCount++;
            }
            s2 = s2.substring(0,2) + s1 + s2.right(2) +'@';
            objOTP.emailAlertMessage = s2 + objOTP.EmailId.substringAfter('@');
            objOTP.isOTPSent = true;
            objOTP.otpStatus = 'OTP Sent';
        } catch (Exception ex) {
            System.debug('Error Msg =>'+ex.getMessage());
            System.debug('Error No =>'+ex.getLineNumber());
            objOTP.errorMsg = ex.getMessage();
        }
        return objOTP;
    }

    public OTPFieldsWrapper sendMobileOTP(OTPFieldsWrapper objOTP) {
        try {
            // System.debug('objOTP.mobileNo ==>'+objOTP.mobileNo);
            OTPVerificationHandler.sendOtpSms(objOTP.schoolName, objOTP.feedId, objOTP.mobileNo, objOTP.sentSMSOtp);
            objOTP.isOTPSent = true;
            // System.debug('objOTP.isOTPSent ==>'+objOTP.isOTPSent);
            if(!objOTP.isOTPSent) {
                objOTP.errorMsg = 'OTP couldn\'t be able to send';
                return objOTP;
            }else{
                objOTP.otpStatus = 'OTP Sent';
            }
            String s2 = objOTP.mobileNo.substring(objOTP.mobileNo.length()-2);
            String s1 = '';
            Integer count = 8;
            Integer loopCount = 0;
            while (loopCount < count) {
                s1 = s1 + '*';
                loopCount++;
            }
            objOTP.smsAlertMessage = s1 + s2;
        }catch (Exception ex) {
            System.debug('Error Msg =>'+ex.getMessage());
            System.debug('Error No =>'+ex.getLineNumber());
            objOTP.errorMsg = ex.getMessage();
        }
        return objOTP;
    }

    public OTPFieldsWrapper triggerToSendOTP(OTPFieldsWrapper objOTP) {
        objOTP = sendOTP(objOTP);
        if(!objOTP.isOTPSent) {
            objOTP.errorMsg = 'OTP couldn\'t be able to send';
            return objOTP;
        }
        return objOTP;
    }

    public OTPFieldsWrapper verifyOTP(OTPFieldsWrapper objOTP) {
        objOTP.errorMsg = '';
        // System.debug('Mode-->' + objOTP.otpMode + ', otpSentTime-->' + objOTP.otpSentTime + ', otpStatus-->' + objOTP.otpStatus + ', sentEmailOtp --> '+ objOTP.sentEmailOtp + ', sentSMSOtp --> '+ objOTP.sentSMSOtp + ', enterEmailOtp-->' + objOTP.enterEmailOtp  + ', enterSMSOtp-->'+objOTP.enterSMSOtp);
        if(String.isNotBlank(objOTP.enterEmailOtp) || String.isNotBlank(objOTP.enterSMSOtp)) {
            Long otpEnteredTime = DateTime.now().getTime();
            Long milliseconds = otpEnteredTime - objOTP.otpSentTime;
            Long seconds = milliseconds / 1000;
            if(('11111' == objOTP.enterSMSOtp || '11111' == objOTP.enterEmailOtp) && label.Environment == 'Sandbox'){
                objOTP.otpStatus = 'OTP Verified';
                objOTP.isSuccess = true;
                // objOTP = verifyEmailAndMobile(objOTP);
            }else if(objOTP.otpMode == 'EM' && seconds <= 180 && objOTP.sentEmailOtp == objOTP.enterEmailOtp && objOTP.sentSMSOtp == objOTP.enterSMSOtp){
                objOTP.otpStatus = 'OTP Verified';
                objOTP = verifyEmailAndMobile(objOTP);
            }else if(seconds <= 180 && (objOTP.otpMode == 'E' && (objOTP.sentEmailOtp == objOTP.enterEmailOtp) || (objOTP.otpMode == 'M' && objOTP.sentSMSOtp == objOTP.enterSMSOtp))){
                objOTP.otpStatus = 'OTP Verified';
                objOTP = verifyEmailAndMobile(objOTP);
            }else if((objOTP.otpMode == 'E' || objOTP.otpMode == 'EM') && objOTP.sentEmailOtp != objOTP.enterEmailOtp) {
                objOTP.otpStatus = '903';
                objOTP.enterEmailOtp = '';
                objOTP.errorMsg = 'Incorrect Email OTP entered, kindly try again.';
            }else if((objOTP.otpMode == 'M' || objOTP.otpMode == 'EM') && objOTP.sentSMSOtp != objOTP.enterSMSOtp) {
                objOTP.otpStatus = '903';
                objOTP.enterSMSOtp = '';
                objOTP.errorMsg = 'Incorrect Mobile OTP entered, kindly try again.';
            }else if(seconds > 180){
                objOTP.otpStatus = '907';
                objOTP.errorMsg = 'OTP has been expired, kindly try again.';
            }else{
                objOTP.otpStatus = '906';
                objOTP.errorMsg = 'OTP Verification has been failed, kindly try again';
            }
        }
        return objOTP;
    }

    @future(callout=true)
    public static void sendOtpSms(String schoolName, String feedId, String mobileNo, String otpCode) {
        SMSWebServiceHandler.sendSMS(schoolName, feedId, mobileNo, otpCode);
    }
}