/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 02-05-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class PaymentStatusController {
    public String resTrackId {get;set;}
    public String logo {get;set;}
    public string schoolId {get;set;}
    public string contactEmailId {get;set;}
    public Boolean isPaymentCompleted {get;set;}
    public Boolean isAdmissionPayment {get;set;}
    public string referenceName {get;set;}
    public string programName {get;set;}
    public string schoolName {get;set;}
    public Boolean isDownPaymentMade {get;set;}
    public School__c objSchool {get;set;}
    public String brandColor {get;set;}
    public String redirectURL {get;set;}
    
    public PaymentStatusController() {
        isPaymentCompleted = false;
        isAdmissionPayment = false;
        isDownPaymentMade = false;
        // contactEmailId = 'suyog.deshmukh@emeritus.org';
        contactEmailId = '';
        referenceName = '';
        programName = '';
        schoolName = '';
        brandColor = '';
        redirectURL = '';
        resTrackId = ApexPages.currentPage().getParameters().get('ResTrackId');
        if (String.isNotBlank(resTrackId)) {
            isPaymentCompleted = getPaymentStatus(resTrackId);
            isAdmissionPayment = isPaymentCompleted && isAdmissionPayment ? true : false;
        }
        
        objSchool = SchoolUtility.getSchoolDetails(null);
        logo = String.isBlank(logo) ? objSchool != null ? objSchool.Logo__c : null : logo;
        logo = String.isBlank(logo) ? label.Emeritus_Logo : logo;
    }
    
    public Boolean getPaymentStatus(String mercId) {
        List<Payment__c> lstPay = [SELECT Id, Payment_Status__c, Lead__c, Lead__r.Reference_Number__c, Lead__r.School__r.Redirect_URL__c,Lead__r.School__c,Lead__r.School__r.Name, Lead__r.School__r.Brand_Color__c,Lead__r.School__r.School_Name__c, Lead__r.School__r.Logo__c, Lead__r.Program__r.Program_Name__c,Opportunity__c, Opportunity__r.Account.School__c,Opportunity__r.Account.School__r.Name, Opportunity__r.Account.School__r.Redirect_URL__c,Opportunity__r.Account.School__r.School_Name__c, Opportunity__r.Account.School__r.Logo__c, Opportunity__r.Account.Program__r.Program_Name__c, Opportunity__r.Account.Reference_Number__c,Service_Provider_Onboarding__c, Service_Provider_Onboarding__r.Report_To__r.Emeritus_Email__c, Lead__r.Service_Provider__r.Emeritus_Email__c, Opportunity__r.Account.School__r.Brand_Color__c,Opportunity__r.Account.Service_Provider__r.Emeritus_Email__c, Service_Provider_Onboarding__r.Company_Name__c FROM Payment__c WHERE Merchant_Track_Id__c = :mercId LIMIT 1];
        // List<Payment__c> lstPay = [SELECT Id, Payment_Status__c,  Service_Provider_Onboarding__c, Service_Provider_Onboarding__r.Report_To__r.Email__c FROM Payment__c WHERE Merchant_Track_Id__c = :mercId LIMIT 1];
        if (lstPay.size() > 0) {
            Payment__c objPay = lstPay[0];
            List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
            
            if (objPay.Lead__c != null && objPay.Lead__r.School__c != null) {
                lstLoanDetails = [SELECT Id,Down_Payment_Made__c FROM Loan_Details__c WHERE Lead__c =:objPay.Lead__c ORDER BY CreatedDate DESC LIMIT 1];
                isDownPaymentMade = lstLoanDetails.size() > 0 && lstLoanDetails[0].Down_Payment_Made__c ? true : false;
                isAdmissionPayment = true;
                logo = objPay.Lead__r.School__r.Logo__c;
                schoolId = objPay.Lead__r.School__c;
                redirectURL= objPay.Lead__r.School__r.Redirect_URL__c;
                // System.debug('objPay.Lead__r.School__r.Name-->'+objPay.Lead__r.School__r.Name);
                contactEmailId =  objPay.Lead__r.School__r.Name == 'VIT' ? 'admissions@vitonline.in' : objPay.Lead__r.School__r.Name == 'BU' ? 'admissions@bennettonline.com' :  objPay.Lead__r.Service_Provider__r.Emeritus_Email__c ;
                referenceName =  objPay.Lead__r.Reference_Number__c;
                programName = objPay.Lead__r.Program__r.Program_Name__c;
                schoolName = objPay.Lead__r.School__r.School_Name__c;
                // System.debug('objPay.Lead__r.School__r.Brand_Color__c-->'+objPay.Lead__r.School__r.Brand_Color__c);
                brandColor = objPay.Lead__r.School__r.Brand_Color__c;
            }else if (objPay.Opportunity__c != null && objPay.Opportunity__r.Account.School__c != null) {
                lstLoanDetails = [SELECT Id,Down_Payment_Made__c FROM Loan_Details__c WHERE Opportunity__c =:objPay.Opportunity__c ORDER BY CreatedDate DESC LIMIT 1];
                isDownPaymentMade = lstLoanDetails.size() > 0 && lstLoanDetails[0].Down_Payment_Made__c ? true : false;
                isAdmissionPayment = true;
                logo = objPay.Opportunity__r.Account.School__r.Logo__c;
                schoolId = objPay.Opportunity__r.Account.School__c;
                redirectURL= objPay.Opportunity__r.Account.School__r.Redirect_URL__c;
                // System.debug('objPay.Opportunity__r.Account.School__r.Name-->'+objPay.Opportunity__r.Account.School__r.Name);
                contactEmailId = objPay.Opportunity__r.Account.School__r.Name == 'VIT' ? 'admissions@vitonline.in' : objPay.Opportunity__r.Account.School__r.Name == 'BU' ? 'admissions@bennettonline.com' :  objPay.Opportunity__r.Account.Service_Provider__r.Emeritus_Email__c ;
                referenceName =  objPay.Opportunity__r.Account.Reference_Number__c;
                programName = objPay.Opportunity__r.Account.Program__r.Program_Name__c;
                schoolName = objPay.Opportunity__r.Account.School__r.School_Name__c;
                brandColor = objPay.Opportunity__r.Account.School__r.Brand_Color__c;
                //System.debug('objPay.Opportunity__r.Account.School__r.Brand_Color__c-->'+objPay.Opportunity__r.Account.School__r.Brand_Color__c);
            } else if (objPay.Service_Provider_Onboarding__c != null) {
                contactEmailId = objPay.Service_Provider_Onboarding__r.Report_To__r.Emeritus_Email__c;
                referenceName = objPay.Service_Provider_Onboarding__r.Company_Name__c;
            }
            // System.debug('contactEmailId-->'+contactEmailId);
            return String.isNotBlank(objPay.Payment_Status__c) ? ProductHelper.getSetOfPaymentMadeStatus().contains(objPay.Payment_Status__c) ? true : false : false;
        }
        return false;
    }
    
    public PageReference redirectToApplyPageThroughSos() {
        Map<String, Object> mapOfJson = new Map<String, Object>{
            'studentId' => referenceName,
            'from' => 'sos',
            'time' => Datetime.now().getTime()+''
        };
        System.debug(JSON.serialize(mapOfJson));
        Blob data = Blob.valueOf(JSON.serialize(mapOfJson));
        Blob key = EncodingUtil.base64Decode(Label.Login_Secret_Key);
        Blob cipherText = Crypto.encryptWithManagedIV('AES128', key, data);
        String encryptedBase64 = EncodingUtil.base64Encode(cipherText);
        System.debug('token=' +encryptedBase64);
        PageReference pgURL = new PageReference(redirectURL+ '?loginType=sos&token=' +encryptedBase64);
        pgURL.setRedirect(true);
        return pgURL;
        
    }
    
}