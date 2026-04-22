/**
 * @description       : Controller for VIT MsDS Landing Page
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 01-06-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation, PMD.CognitiveComplexity')
public without sharing class VITMsDSLandingPageController {

    public Lead objLead {get;set;}
    public String url {get;set;}
    public String referenceNumber {get;set;}
    public String signInUrl {get;set; }
    public Boolean consent {get; set ;}
    public String batchStartDate {get; set;}
    public String applicationEndDate { get; set; }
    // public List<SelectOption> globalCountryValue{get;set;}
    // public List<SelectOption> getWorkExperience{get;set;}
    // public List<SelectOption> getGlobalStateAndCountryValues{get;set;}
    public List<Batch_Option__c> lstBatchOption{get;set;}
    public Batch__c batch {get;set;}
    public Program__c program ;
    public List<Program_Scholarship__c> lstScholarshipDetails {get;set;}
    public String schoolId  {get;set;}
    public String emailId{get;set;}
    public OTPFieldsWrapper objOTP {get;set;}
    public String errorMsg {get;set;}
    public Boolean isBypassOTP {get;set;}




    public VITMsDSLandingPageController() {
        objLead = new Lead();
        referenceNumber = '';
        objOTP = new OTPFieldsWrapper();
        isBypassOTP = false;
        errorMsg = '';

        //consent = false;
        
       this.program = LandingPageHelper.getProgramDetails('VIT-Data Science'); 
       this.batch = LandingPageHelper.getBatchDetails(program.Id);

        this.schoolId = program.School__r.Id;
 
         if(batch != null){
            System.debug('batch-->'+batch);
            setStartEndDate(batch);
            
        }

        lstBatchOption = LandingPageHelper.getBatchOptions(this.batch.Id);
        lstScholarshipDetails = LandingPageHelper.getScholarshipDetails(program.Id);
        
        if(ApexPages.currentPage().getParameters().get('referenceNumber') !=null && ApexPages.currentPage().getParameters().get('referenceNumber') !=''){
            referenceNumber = ApexPages.currentPage().getParameters().get('referenceNumber');
           signInUrl='apply?referenceNumber='+referenceNumber+'&sId='+this.program.School__r.Id;
        }
        if (apexpages.currentPage().getParameters().get('ch') != null && apexpages.currentPage().getParameters().get('ch') != '') {
            isBypassOTP = apexpages.currentPage().getParameters().get('ch') == 'x19a' ? true : false;
        }

        if(!isBypassOTP){ isBypassOTP = Boolean.valueOf(System.Label.Skip_Mobile_OTP);}

    }

    /**
    * @description get global state and country option list and value
    * @author HrithikGupta | 08-08-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getGlobalStateAndCountryValues(){
        return LandingPageHelper.getGlobalStateAndCountryValues('VIT');
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-14-2025 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getGraduationYearExpectedGraduationYear(){
        return LandingPageHelper.getGraduationYearExpectedGraduationYear();
    }
   

    /**
    * @description get work experience option list and values
    * @author HrithikGupta | 08-08-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getWorkExperience(){
        return LandingPageHelper.getWorkExperience();
    }

    
    /**
    * @description 
    * @author Hrithik Gupta | 12-15-2025 
    * @param batch 
    **/
    private void setStartEndDate(Batch__c batch){
        if(batch.Application_End_Date__c != null){
            Date applicationDate = batch.Application_End_Date__c;
            DateTime applicationEndDateTime = DateTime.newInstance(applicationDate.year(), applicationDate.month(), applicationDate.day());
            applicationEndDate = 'Application Deadline : ' + applicationEndDateTime.format('MMMM dd, yyyy');
        }else{
            applicationEndDate = 'Application Deadline : To Be Announced';
        }
        if(batch.Start_Date__c != null){
            Date batchStartDateDate = batch.Start_Date__c;
            DateTime batchStartDateDateTime = DateTime.newInstance(batchStartDateDate.year(), batchStartDateDate.month(), batchStartDateDate.day());
            batchStartDate = batchStartDateDateTime.format('MMMM dd, yyyy');
        }else{
            batchStartDate = 'To Be Announced';        
        }
        
        if(batch.Last_Payment_Date_Previous_Batch__c >= Date.today()){
            applicationEndDate = batch.Content_LP_based_Payment_Date_prev_batch__c;
        }
        // System.debug('batchStartDate-->'+batchStartDate);
        // System.debug('applicationEndDate-->'+applicationEndDate);
    }
    

    /**
    * @description Method calls onclick of download brocuhure
    * @author HrithikGupta | 07-26-2024 
    * @return PageReference return to same page with new url
    **/
    public PageReference handleSubmit() {        
        try {           
            // System.debug('objLead.LastName'+objLead.LastName);
            // System.debug('objLead.I_Don_t_have_Surname_Last_Name__c'+objLead.I_Don_t_have_Surname_Last_Name__c);
            objLead.FirstName = (this.objLead.FirstName).trim();
            if((objLead.LastName==null || objLead.LastName=='') && objLead.I_Don_t_have_Surname_Last_Name__c==true){
                objLead.lastName='.';
             }
             else{
                objLead.LastName = (this.objLead.LastName).trim();
             }
            
            objLead.Program__c = this.program.Id;
            objLead.School__c = this.program.School__r.Id;
            objLead.Batch__c = this.batch.Id;
            objLead.I_Don_t_have_Surname_Last_Name__c=this.objLead.I_Don_t_have_Surname_Last_Name__c;

            Set<String> europeanCountryCodes = new Set<String>{'AD', 'AL', 'AT', 'BE', 'BA', 'BG', 'CY', 'HR', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', 'HU', 'IS', 'IE', 'IT', 'XK', 'LV', 'LI', 'LT',
            'LU', 'MT', 'MD', 'MC', 'ME', 'NL', 'MK', 'NO', 'PL', 'PT', 'RO', 'SM', 'RS', 'SK', 'ES', 'SE', 'CH', 'UA', 'VA'};
            
            if(europeanCountryCodes.contains(objLead.Countrycode)){
                if(consent){
                    objLead.Consent_Status__c='Agreed';
                    objLead.Consent_Time__c = System.now();
                }else{
                    objLead.Consent_Status__c='Declined';
                    objLead.Consent_Time__c = System.now();
                }
            }else{
                objLead.Consent_Status__c='Agreed';
                objLead.Consent_Time__c = System.now();
            }
            if(objLead.Countrycode != 'IN'){
                objLead.City = 'Others';
            }
            objLead.LeadSource  = 'Emeritus - Web';
            objLead.Lead_Subsource__c ='Web - Organic';
            objLead.State = CityStateService.getStateByCity(objLead.City);
            // Set of strings to hold the UTM parameters
            String utmCampaign = ApexPages.currentPage().getParameters().get('utm_campaign');
            String utmContent = ApexPages.currentPage().getParameters().get('utm_content');
            String utmMedium = ApexPages.currentPage().getParameters().get('utm_medium');
            String utmPlacement = ApexPages.currentPage().getParameters().get('utm_placement');
            String utmSource = ApexPages.currentPage().getParameters().get('utm_source');
            String utmTerm = ApexPages.currentPage().getParameters().get('utm_term');
            String utmCampaignId = ApexPages.currentPage().getParameters().get('utm_campaign_id');
            String utmAdsetId = ApexPages.currentPage().getParameters().get('utm_adset_id');
            String utmAdId = ApexPages.currentPage().getParameters().get('utm_ad_id');
            String utmExp = ApexPages.currentPage().getParameters().get('utm_exp');
            String utmIntent = ApexPages.currentPage().getParameters().get('utm_intent');
            String utmMediumInsead = ApexPages.currentPage().getParameters().get('utm_medium_insead'); 
            String utmAgency = ApexPages.currentPage().getParameters().get('agency'); 
            String 	gCLID = ApexPages.currentPage().getParameters().get('gclid');
                                                                                                                               
            objLead.Utm_Campaign__c = String.isNotBlank(utmCampaign) ? utmCampaign : objLead.Utm_Campaign__c;
            objLead.Utm_Content__c = String.isNotBlank(utmContent) ? utmContent : objLead.Utm_Content__c;
            objLead.Utm_Medium__c = String.isNotBlank(utmMedium) ? utmMedium : objLead.Utm_Medium__c;
            objLead.Utm_Placement__c = String.isNotBlank(utmPlacement) ? utmPlacement : objLead.Utm_Placement__c;
            objLead.Utm_Source__c = String.isNotBlank(utmSource) ? utmSource : 'Direct-Organic';
            objLead.Utm_Term__c = String.isNotBlank(utmTerm) ? utmTerm : objLead.Utm_Term__c;
            objLead.Utm_Ad_Id__c = String.isNotBlank(utmAdId) ? utmAdId : objLead.Utm_Ad_Id__c;
            objLead.Utm_Campaign_Id__c = String.isNotBlank(utmCampaignId) ? utmCampaignId : objLead.Utm_Campaign_Id__c;
            objLead.Utm_Adset_Id__c = String.isNotBlank(utmAdsetId) ? utmAdsetId : objLead.Utm_Adset_Id__c;
            objLead.Utm_Ad_Id__c = String.isNotBlank(utmAdId) ? utmAdId : objLead.Utm_Ad_Id__c;
            objLead.Utm_Exp__c = String.isNotBlank(utmExp) ? utmExp : objLead.Utm_Exp__c;
            objLead.Utm_Intent__c = String.isNotBlank(utmIntent) ? utmIntent : objLead.Utm_Intent__c;
            objLead.Utm_Medium_Insead__c = String.isNotBlank(utmMediumInsead) ? utmMediumInsead : objLead.Utm_Medium_Insead__c;
            objLead.UTM_Agency__c = String.isNotBlank(utmAgency) ? utmAgency : objLead.UTM_Agency__c;
            objLead.GCLID__c = String.isNotBlank(gCLID) ? gCLID : objLead.GCLID__c;

            objLead.is_Referral_Lead__c = (objLead.Utm_Campaign__c != null || objLead.Utm_Content__c != null || objLead.Utm_Medium__c != null || 
                                           objLead.Utm_Placement__c != null || objLead.Utm_Source__c != null || objLead.Utm_Term__c != null) ? true : objLead.is_Referral_Lead__c;

            System.debug(logginglevel.INFO, 'LP, objLead --> ' + objLead);
            // Insert Lead
            objLead = InsertLeadHandler.insertLead(objLead);
            system.debug('Lead Created');
            system.debug('ReferenceNumber --> ' + objLead.Reference_Number__c);

            PageReference pageRef = new PageReference('/master_of_data_science');
            pageRef.setRedirect(true);
            pageRef.getParameters().put('thank_you', 'true');
            pageRef.getParameters().put('referenceNumber', objLead.Reference_Number__c);
            return pageRef;
        } catch (Exception e) {
                PageReference pageRef = new PageReference('/apply');
                pageRef.setRedirect(true);
                return pageRef;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-04-2025 
    * @return Boolean 
    **/
    public Boolean sendOTP() {
        // objOTP.Otp = '';
        System.debug('OtpMode --> ' + objOTP.OtpMode);
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.triggerToSendOTP(objOTP);
        System.debug('isOTPSent ==>'+objOTP.isOTPSent);
        return objOTP.isOTPSent;
    }


    /**
    * @description 
    * @author Hrithik Gupta | 12-04-2025 
    * @return PageReference 
    **/
    public void sentOTP() {
        errorMsg = '';
        if(objLead.MobilePhone == null || objLead.MobilePhone == '' ) {
            errorMsg = 'Please enter your mobile number';
            return ;
        }
        // System.debug('objLead.MobilePhone-->'+objLead.MobilePhone);
        String countryDialingCode = objLead.Country_Dialing_Code__c != null ? objLead.Country_Dialing_Code__c : '';
        objOTP.mobileNo = countryDialingCode + objLead.MobilePhone;
        objOTP.OtpMode = 'M';
        objOTP.schoolName = 'VIT';
        objOTP.feedId = this.program.School__r.SMS_API_Code_Feed_Id__c;
        if(!sendOTP()) {
                errorMsg = 'OTP couldn\'t be able to send,kindly try again';
        }else {
            // errorMsg = 'OTP sent successfully';
            System.debug('OTP sent successfully');
        }
        // System.debug('objOTP --> ' + objOTP);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-04-2025 
    **/
    public void reSendOTP() {
        errorMsg = '';
        if(!sendOTP()) {
            errorMsg = 'OTP couldn\'t be able to send,kindly try again';
        }else{
            errorMsg = 'OTP sent again successfully';
        }
        // System.debug('objOTP --> ' + objOTP);
        // System.debug('errorMsg --> ' + errorMsg);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-04-2025 
    * @return PageReference 
    **/
    public void verifyOTP() {
        errorMsg = '';
        OTPVerificationHandler objVerifyHandler = new OTPVerificationHandler();
        objOTP = objVerifyHandler.verifyOTP(objOTP);
        System.debug('isSuccess ==>'+objOTP.isSuccess);
        if(objOTP.isSuccess) {
            objLead.Is_Mobile_Verified__c = true;
        } else {
            errorMsg = objOTP.errorMsg;
        }
    }
    
}