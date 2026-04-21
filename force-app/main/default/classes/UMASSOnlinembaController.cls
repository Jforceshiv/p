/**
 * @description       : Controller for UMASS MBA Landing Page
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class UMASSOnlinembaController {

    public Lead objLead {get;set;}
    public String url {get;set;}
    public String referenceNumber {get;set;}
    public String signInUrl {get;set; }
    public Boolean consent {get; set ;}
    public String batchStartDate {get; set;}
    public String applicationEndDate { get; set; }
    public Batch__c batch {get;set;}
    public Program__c program ;
    public String schoolId  {get;set;}

    public UMASSOnlinembaController() {
        objLead = new Lead();
        referenceNumber = '';

        this.program = LandingPageHelper.getProgramDetails('UMASS-Global MBA'); 
        this.batch = LandingPageHelper.getBatchDetails(program.Id);
        this.schoolId = program.School__r.Id;

        if(batch != null){
            System.debug('batch-->'+batch);
            setStartEndDate(batch);
        }
        
        if(ApexPages.currentPage().getParameters().get('referenceNumber') !=null && ApexPages.currentPage().getParameters().get('referenceNumber') !=''){
            referenceNumber = ApexPages.currentPage().getParameters().get('referenceNumber');
            signInUrl='apply?referenceNumber='+referenceNumber+'&sId='+this.program.School__r.Id;
        }
    }

    public PageReference init() {
        if(IpCountryBlocker.isBlockedUser()) {
            PageReference pageRef = new PageReference('https://www.umassglobal.edu/admissions/international-admission');
            pageRef.setRedirect(true);
            return pageRef;
        }
        return null;
    }


    /**
    * @description get global state and country option list and value
    * @author Hrithik Gupta | 08-23-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getGlobalStateAndCountryValues(){
        return LandingPageHelper.getGlobalStateAndCountryValues('UMASS');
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
    * @author Hrithik Gupta | 08-23-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getWorkExperience(){
        return LandingPageHelper.getWorkExperience();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-12-2025 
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
    * @author Hrithik Gupta | 08-23-2024 
    * @return PageReference 
    **/
    public PageReference handleSubmit() { 
        try {           
            objLead.FirstName = (this.objLead.FirstName).trim();
            objLead.LastName = (this.objLead.LastName).trim();
            objLead.Program__c = this.program.Id;
            objLead.School__c = this.program.School__r.Id;
            objLead.Batch__c = this.batch.Id;

            // System.debug('consent-->'+consent);
            // System.debug('Country_Dialing_Code__c-->'+objLead.Country_Dialing_Code__c);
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
            // System.debug('objLead.City --->'+objLead.City );
            if(objLead.Countrycode != 'IN'){
                objLead.City = 'Others';
            }
            objLead.LeadSource  = 'Emeritus - Web';
            objLead.Lead_Subsource__c ='Web - Organic';
            objLead.State = CityStateService.getStateByCity(objLead.City);
            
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

            //system.debug('Current date/time-->'+objLead.Consent_Time__c);
            //system.debug('lstProgram --> ' + lstProgram); 
            System.debug(logginglevel.INFO, 'LP, objLead --> ' + objLead);
            // insert objLead;
            objLead = InsertLeadHandler.insertLead(objLead);
            system.debug('Lead Created');
            system.debug('objLead.Reference_Number__c --> ' + objLead.Reference_Number__c);
            // referenceNumber = ;
            // system.debug('ReferenceNumber --> ' + referenceNumber);
            // url = 'referenceNumber='+referenceNumber;
            PageReference pageRef = new PageReference('/onlinemba');
            pageRef.setRedirect(true);
            pageRef.getParameters().put('referenceNumber',objLead.Reference_Number__c);
            pageRef.getParameters().put('thank_you','true');
            return pageRef;
        } catch (Exception e) {
            system.debug(LoggingLevel.ERROR,'Error in handlesubmit, getmeassage -->'+e.getMessage());
            PageReference pageRef = new PageReference('/apply');
            pageRef.setRedirect(true);
            return pageRef;            
        }
    }

}