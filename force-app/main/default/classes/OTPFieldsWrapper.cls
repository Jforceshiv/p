/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 01-06-2026
 * @last modified by  : Hrithik Gupta
**/
public class OTPFieldsWrapper {
    public String otpStatus {get;set;}
    public String enterEmailOtp {get;set;}
    public String enterSMSOtp {get;set;}
    public String recordObject {get;set;}
    public String sentEmailOtp {get;set;}
    public String sentSMSOtp {get;set;}
    public String resendOtp {get;set;}
    public Long otpSentTime {get;set;}
    public String mobileNo {get;set;}
    public String emailId {get;set;}
    public Boolean isOtpAllowed {get;set;}
    public Boolean skipOTP {get;set;}
    public String otpMode {get;set;}
    public String personContactId {get;set;}
    public String smsAlertMessage {get;set;}
    public String emailAlertMessage {get;set;}
    public Boolean isEmailVerified {get;set;}
    public Boolean isMobileVerified {get;set;}
    public String errorMsg {get;set;}
    public Id recordId {get;set;}
    public Boolean isOTPSent {get;set;}
    public Boolean isSuccess {get;set;}
    public String isModeVerified {get;set;}
    public String feedId {get;set;}
    public String schoolName {get;set;}


    public OTPFieldsWrapper() {
        this.otpStatus = '';
        this.enterEmailOtp = '';
        this.enterSMSOtp = '';
        this.recordObject = 'Lead';
        this.sentEmailOtp = '';
        this.sentSMSOtp = '';
        this.resendOtp = 'false';
        this.otpSentTime = 0;
        this.mobileNo = null;
        this.EmailId = null;
        this.isOtpAllowed = false;
        this.skipOTP = false;
        this.OtpMode = '';
        this.PersonContactId = '';
        this.smsAlertMessage = '';
        this.emailAlertMessage = '';
        this.isEmailVerified = false;
        this.isMobileVerified = false;
        this.errorMsg = '';
        this.recordId = null;
        this.isOTPSent = false;
        this.isSuccess = false;
        this.isModeVerified = '';
        this.feedId = '';
        this.schoolName = '';
    }
}