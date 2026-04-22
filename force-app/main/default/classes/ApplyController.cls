/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 03-20-2026
 * @last modified by  : Hrithik Gupta
 **/
public without sharing class ApplyController {
    public SessionUser objSessionUser { get; set; }
    public RequestWrapper objRequest {get;set;}
    public School__c objSchool {get;set;}
    public List<Account> lstAccount { get; set; }
    public List<Lead> lstLead { get; set; }
    public Boolean redirectTo404;
    public OTPFieldsWrapper objOTP {get;set;}
    public Boolean skipOTP;
    public String ipAddress {get;set;}
    public String loginType;
    public Boolean isMobileSignUpEnabled {get;set;}
    public Boolean shouldAskOtpMode{get;set;}
    
    
    public ApplyController() {
        objSessionUser = new SessionUser();
        objRequest = new RequestWrapper();     
        
        skipOTP = false;
        isMobileSignUpEnabled = false;
        shouldAskOtpMode = false;
        if (apexpages.currentPage().getParameters().get('referenceNumber') != null && apexpages.currentPage().getParameters().get('referenceNumber') != '') {
            objRequest.referenceNumber = apexpages.currentPage().getParameters().get('referenceNumber');
        }
        if (apexpages.currentPage().getParameters().get('skipOTP') != null && apexpages.currentPage().getParameters().get('skipOTP') != '') {
            skipOTP = apexpages.currentPage().getParameters().get('skipOTP') == 'true' ? true : false;
        }
        if (apexpages.currentPage().getParameters().get('loginType') != null && apexpages.currentPage().getParameters().get('loginType') != '') {
            loginType = apexpages.currentPage().getParameters().get('loginType');
        }
        redirectTo404 = false;
        objSchool = SchoolUtility.getSchoolDetails(null);
        System.Debug('objSchool====================' +objSchool);
        objOTP = new OTPFieldsWrapper();
        objRequest.errorMsg = '';
        if (objSchool == null) {
            redirectTo404 = true;
        }
        if(objSchool!= null && String.isNotBlank(objSchool.Login_Options__c)){
            Set<String> opts = new Set<String>(objSchool.Login_Options__c.split(';'));
            isMobileSignUpEnabled = opts.contains('Mobile OTP');
            objOTP.feedId = objSchool.SMS_API_Code_Feed_Id__c;
            objOTP.schoolName = objSchool.Name;
        }
        if(isMobileSignUpEnabled) isMobileSignUpEnabled = !Boolean.valueOf(System.Label.Skip_Mobile_OTP);
    }
    
    
    public void updateIpAddress(String ipAddress){
        try{
            if(String.isNotBlank(ipAddress)){
                
                if(objRequest.objectType == 'Lead'){
                    if(String.isNotBlank(ipAddress) && lstLead.size() > 0){
                        lstLead[0].Student_IP_Address__c = (lstLead[0].Student_IP_Address__c == null ? '' : lstLead[0].Student_IP_Address__c) + ipAddress + ';';
                        
                    }
                    update lstLead;
                } else if(objRequest.objectType == 'Account'){
                    if(String.isNotBlank(ipAddress) && lstAccount.size() > 0){
                        lstAccount[0].Student_IP_Address__c = (lstAccount[0].Student_IP_Address__c == null ? '' : lstAccount[0].Student_IP_Address__c) + ipAddress + ';';
                    }
                    update lstAccount;
                }
            }
        }
        catch(Exception e){
            System.debug('Error while updating IP Address: ' + e.getMessage());
            
        }
    }
    
    public PageReference checkForValidToken() {
        try {
            if (apexpages.currentPage().getParameters().get('token') != null && apexpages.currentPage().getParameters().get('token') != '') {
                String jsonToken = apexpages.currentPage().getParameters().get('token');
                // String jsonToken = 'Wqf0DpOiuFVQQM/OvH1k139ouUvzmYPJurAceT+Hkxg1Jyo0DgFBQXLTvPw/KYxfmnxTjBGpIQQt9b6dUguYkQ==';
                Map<String, Object> mapOfJsonBody = decryptAndValidateToken(jsonToken);
                String studentId = mapOfJsonBody.containsKey('studentId') ? (String) mapOfJsonBody.get('studentId') : null;
                String fromSos = mapOfJsonBody.containsKey('from') ? (String) mapOfJsonBody.get('from') : null;
                Long loginDateAndTime = mapOfJsonBody.containsKey('time') ? Long.valueOf((String) mapOfJsonBody.get('time')) : null;
                long differenceINSecond = (DateTime.now().getTime() - loginDateAndTime) / 1000;
                if (differenceINSecond <= 600 && String.isNotBlank(studentId)) {
                    List<Account> lstAcc = [SELECT Id,School__r.Name FROM Account WHERE (Reference_Number__c = :studentId AND Reference_Number__c != null) OR (Application_Confirmation_Number__c = :studentId AND Application_Confirmation_Number__c != null)  LIMIT 1 ];
                    if (lstAcc.size() > 0) {
                        objRequest.schoolName = lstAcc[0].School__r.Name;
                        SessionManager objSession = new SessionManager();
                        Boolean isSuccess = objSession.loginSuccessFull(lstAcc[0].Id, 'Account', null);
                        System.debug(isSuccess);
                        if(!isSuccess) {
                            objRequest.canvasErrorMsg = fromSos == 'sos' ? null : 'No Record found with Application confirmation number';
                            return null;
                        }
                        return getEnrollmentPage();
                    } else {
                        objRequest.canvasErrorMsg = fromSos == 'sos' ? null : 'No Record found with Application confirmation number';
                        return null;
                    }
                    
                } else if(differenceINSecond > 600 ) {
                    objRequest.canvasErrorMsg = fromSos == 'sos' ? null : 'Session expired';
                    return null;
                }
                objRequest.canvasErrorMsg = fromSos == 'sos' ? null : 'No Record found with Application confirmation number or session expired';
                return null;
            }
        } catch (Exception e) {
            objRequest.canvasErrorMsg = loginType == 'sos' ? null : 'No Record found with Application confirmation number or session expired';
            system.debug(e.getMessage());
        }
        return null;
    }
    
    private Map<String, Object> decryptAndValidateToken(String token) {
        try {
            token = token.replace(' ', '+');
            Blob key = EncodingUtil.base64Decode(Label.Login_Secret_Key);
            Blob decryptedData = Crypto.decryptWithManagedIV('AES128', key, EncodingUtil.base64Decode(token));
            return (Map<String, Object>)JSON.deserializeUntyped(decryptedData.toString());
        } catch (Exception e) {
            System.debug('Token decryption error: ' + e.getMessage());
            objRequest.errorMsg = 'An error occurred. Please try again.';
            return null;
        }
    }

    public PageReference signIn(){
        objRequest.errorMsg = '';
        if(!validateSignInRequest()) {
            return null;
        }
        
        if (skipOTP) {
            return redirectToEnrollment();
        } else {
            if(!isMobileSignUpEnabled){
                objOTP.OtpMode = 'E';
            }else if(objRequest.schoolName == 'BU'){
                shouldAskOtpMode = true;
                return null;
            }else if(!objOTP.isEmailVerified && !objOTP.isMobileVerified) {
                objOTP.OtpMode = 'EM';
            }else if(objOTP.isEmailVerified && !objOTP.isMobileVerified) {
                objOTP.OtpMode = 'M';
            }else if(!objOTP.isEmailVerified && objOTP.isMobileVerified) {
                objOTP.OtpMode = 'E';
            }else{
                shouldAskOtpMode = true;
                return null;
            }
            if(!sendOTP()) {
                objRequest.errorMsg = 'OTP couldn\'t be able to send';
                return null;
            }    
        }
        return null;
    }
    
    public PageReference signInViaEmail() {
        shouldAskOtpMode = false;
        objOTP.OtpMode = 'E';
        if(!sendOTP()) {
            objRequest.errorMsg = 'OTP couldn\'t be able to send';
            return null;
        }
        return null;
    }

    public PageReference signInViaMobile() {
        shouldAskOtpMode = false;
        objOTP.OtpMode = 'M';
        if(!sendOTP()) {   
            objRequest.errorMsg = 'OTP couldn\'t be able to5 send';
            return null;
        }
        return null;
    }

    public PageReference redirectToEnrollment() {
        SessionManager objSession = new SessionManager();
        Boolean isSuccess = objSession.loginSuccessFull(objRequest.recordId, objRequest.objectType, null);
        System.debug(isSuccess);
        if(!isSuccess) {
            objRequest.errorMsg = 'Something went wrong, Kindly try again later.';
            return null;
        }
        return getEnrollmentPage();
    }
    
    public PageReference verifyOTP() {
        objRequest.errorMsg = '';
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.verifyOTP(objOTP);
        // System.debug('isSuccess ==>'+objOTP.isSuccess);
        // System.debug('errorMsg ==>'+objOTP.errorMsg);
        if(objOTP.isSuccess) {
            SessionManager objSession = new SessionManager();
            Boolean isSuccess = objSession.loginSuccessFull(objRequest.recordId, objRequest.objectType, null);
            // System.debug(isSuccess);
            if(!isSuccess) {
                objRequest.errorMsg = 'Something went wrong, Kindly try again later.';
                return null;
            }
            getUserIP();
            return getEnrollmentPage();
        } else {
            objRequest.errorMsg = objOTP.errorMsg;
        }
        // System.debug('errorMsg after OTP verification ==>'+objRequest.errorMsg);
        return null;
    }
    
    public Boolean getRecordDetails() {
        if(objSchool == null) {
            return false;
        }
        objRequest.referenceNumber = objRequest.referenceNumber.trim();
        // Use class-level list so updateIpAddress() can access the fetched records
        lstLead = [SELECT Id,MobilePhone,Email, School__r.Name,Student_IP_Address__c,Is_Mobile_Verified__c,Is_Email_Verified__c,Country_Dialing_Code__c FROM Lead WHERE Reference_Number__c = :objRequest.referenceNumber AND isConverted=FALSE AND School__c = :objSchool.Id LIMIT 1];

        if(lstLead.isEmpty()) {
            List<String> lstExcludeStatus = String.isNotBlank(System.Label.Exclude_Duplicate_Status)
                ? System.Label.Exclude_Duplicate_Status.split(';')
                : new List<String>();
            
            // Use class-level list so updateIpAddress() can access the fetched records
            lstAccount = [SELECT Id, PersonEmail, PersonMobilePhone, PersonContactId, School__r.Name,Student_IP_Address__c,Is_Mobile_Verified__c,Is_Email_Verified__c,Country_Dialing_Code__c FROM Account WHERE Reference_Number__c=:objRequest.referenceNumber AND Admission_Status__c NOT IN :lstExcludeStatus AND School__c = :objSchool.Id LIMIT 1];
            if (lstAccount.isEmpty()) {
                return false;
            }
            
            
            objRequest.objAccount = lstAccount[0];
            objRequest.recordId = objRequest.objAccount.Id;
            objRequest.objectType = 'Account';
            objRequest.schoolName = objRequest.objAccount.School__r.Name;
            String countryCode = objRequest.objAccount.Country_Dialing_Code__c != null ? objRequest.objAccount.Country_Dialing_Code__c : '';
            objOTP.mobileNo = countryCode + objRequest.objAccount.PersonMobilePhone;
            objOTP.EmailId = objRequest.objAccount.PersonEmail;
            objOTP.PersonContactId = objRequest.objAccount.PersonContactId;
            objOTP.recordObject = 'Account';
            objOTP.recordId = objRequest.objAccount.Id;
            objOTP.isEmailVerified = objRequest.objAccount.Is_Email_Verified__c;
            objOTP.isMobileVerified = objRequest.objAccount.Is_Mobile_Verified__c;
            return true;
        }
        else {
            
            objRequest.objLead = lstLead[0];
            objRequest.recordId = objRequest.objLead.Id;
            objRequest.objectType = 'Lead';
            objRequest.schoolName = objRequest.objLead.School__r.Name;
            String countryCode = objRequest.objLead.Country_Dialing_Code__c != null ? objRequest.objLead.Country_Dialing_Code__c : '';
            objOTP.mobileNo = countryCode + objRequest.objLead.MobilePhone;
            objOTP.EmailId = objRequest.objLead.Email;
            objOTP.recordObject = 'Lead';
            objOTP.recordId = objRequest.objLead.Id;
            objOTP.isEmailVerified = objRequest.objLead.Is_Email_Verified__c;
            objOTP.isMobileVerified = objRequest.objLead.Is_Mobile_Verified__c;
            return true;
        }
        
        
    }
    
    
    public Boolean checkEmailMobile() {
        System.debug('OtpMode ==>'+objOTP.OtpMode + ', mobileNo ==>'+objOTP.mobileNo+', EmailId ==>'+objOTP.EmailId);
        if(String.isBlank(objOTP.EmailId) || String.isBlank(objOTP.mobileNo)|| objOTP.OtpMode == 'N') {
            return false;
        }
        return true;
    }
    
    public Boolean sendOTP() {
        System.debug('OtpMode --> ' + objOTP.OtpMode);
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
        System.debug('isOTPSent ==>'+objOTP.isOTPSent);
        return objOTP.isOTPSent;
    }
    
    public PageReference redirectOnFailed() {
        return checkForValidToken();
    }
    
    public void reSendOTP() {
        objRequest.errorMsg = '';
        if(!sendOTP()) {
            objRequest.errorMsg = 'OTP couldn\'t be able to send';
            // return null;
        }
        // return null;
    }
    
    private Boolean validateSignInRequest() {
        if (String.isBlank(objRequest.referenceNumber) || !getRecordDetails()) {
            objRequest.errorMsg = 'No record found for the entered reference number. Please verify and try again.';
            return false;
        }
        
        if (!checkEmailMobile()) {
            objRequest.errorMsg = 'Email Id Or Mobile Number is Missing.';
            return false;
        }
        
        if (objOTP.otpStatus == 'OTP Verified') {
            objRequest.errorMsg = 'OTP Already Verified';
            return false;
        }
        return true;
    }

    public void getUserIP() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.ipify.org?format=json');
        req.setMethod('GET');
        req.setTimeout(12000); // 12 seconds timeout
        
        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            
            if (res.getStatusCode() == 200) {
                // Parse the JSON response
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String userIp = (String) responseMap.get('ip');
                
                // System.debug('User IP: ' + userIp);
                
                // Call your method to save the IP
                updateIpAddress(userIp);
            } else {
                System.debug('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
    }
    
    private PageReference getEnrollmentPage() {
        String pageName = 'Enrollments';
        if (objRequest.schoolName == 'UMASS') {
            pageName = 'EnrollmentsUMass';
        } else if (objRequest.schoolName == 'BU') {
            pageName = 'EnrollmentsBU';
        }
        
        PageReference pageRef = new PageReference('/apex/' + pageName);
        pageRef.setRedirect(true);
        return pageRef;
    }
    
    public class RequestWrapper {
        public String referenceNumber {get;set;}
        public String objectType {get;set;}
        public Id recordId {get;set;}
        public Lead objLead {get;set;}
        public Account objAccount {get;set;}
        public String errorMsg {get;set;}
        public String canvasErrorMsg {get;set;}
        public String schoolName {get;set;}
        
        public RequestWrapper() {
            this.errorMsg = '';
            this.referenceNumber = '';
            this.canvasErrorMsg = '';
        }
    }
    
}