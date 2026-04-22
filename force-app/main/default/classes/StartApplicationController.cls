/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 12-17-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class StartApplicationController {
    public Lead objLead {get;set;}
    public String programId {get;set;}
    public Boolean redirectTo404;
    public School__c objSchool {get;set;}
    public Map<Id, Program__c> mapOfIdVsProgram {get;set;}
    public List<SelectOption> programLst {get;set;}
    public string errorMessage {get;set;}
    public Boolean consent {get; set ;}
    
    public StartApplicationController() {
        objSchool = SchoolUtility.getSchoolDetails(null);
        objLead = new Lead();
        redirectTo404 = false;
        errorMessage = '';
        if (objSchool != null) {
            mapOfIdVsProgram = getMapOfIdVsProgram(objSchool.Id);
        } else {
            redirectTo404 = true;
        }
    }

    public PageReference createLead() {
        errorMessage = '';
        try {
            objLead.Program__c = programId;
            objLead.School__c = objSchool.Id;
            Batch__c objBatch = getBatchDetails(objLead.Program__c, objLead.School__c);
            objLead.Batch__c = objBatch != null ? objBatch.Id : null;
            objLead.LeadSource  = 'Emeritus - Web';
            objLead.Lead_Subsource__c ='Web - Organic';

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
            System.debug('objLead.City --->'+objLead.City );
            if(objLead.Countrycode != 'IN'){
                objLead.City = 'Others';
            }
            system.debug('objLead --> ' + objLead);
            objLead.State = CityStateService.getStateByCity(objLead.City);
            // insert objLead;
            objLead = InsertLeadHandler.insertLead(objLead);
            // List<Lead> lstLead = [SELECT Id, Reference_Number__c FROM Lead WHERE Id = :objLead.Id LIMIT 1];
            PageReference pgURL = new PageReference('/apply');
            pgURL.setRedirect(true);
            pgURL.getParameters().put('referenceNumber',objLead.Reference_Number__c);
            pgURL.getParameters().put('sId', objSchool.Id);
            return pgURL;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR,'Error in createLead, getmeassage -->'+e.getMessage());
            PageReference pageRef = new PageReference('/apply');
            pageRef.setRedirect(true);
            return pageRef;
        }
    }

    public List<SelectOption> getGlobalStateAndCountryValues(){
        return LandingPageHelper.getGlobalStateAndCountryValues(this.objSchool.Name);
    }

    public Map<Id, Program__c> getMapOfIdVsProgram(Id schoolId) {
        Map<Id, Program__c> mapOfIdVsProgram = new Map<Id, Program__c>([SELECT Id, Program_Name__c FROM Program__c WHERE School__c = :schoolId ]);
        programLst = new List<SelectOption>(); 
        programLst.add(new SelectOption('','---None---'));
        for (Id programId : mapOfIdVsProgram.keySet()) {
            programLst.add(new SelectOption(programId, mapOfIdVsProgram.get(programId).Program_Name__c));
        }
        return mapOfIdVsProgram;
    }

    public Batch__c getBatchDetails(Id programId, Id schoolId) {
        List<Batch__c> lstBatch = [SELECT Id FROM Batch__c WHERE Program__c =: programId AND  Is_Active__c = true AND Is_Visible_On_Landing_Page__c = true AND School__c = :schoolId LIMIT 1];
        return lstBatch.size() > 0 ? lstBatch[0] : null;
    }

    public PageReference redirectOnFailed() {
        if (redirectTo404) {
            PageReference pgURL = new PageReference('/PageNotFound');
            pgURL.setRedirect(true);
            return pgURL;
        }
        return null;
    }



}