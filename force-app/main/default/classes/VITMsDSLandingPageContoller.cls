/**
 * @description       : Controller for VIT MsDS Landing Page
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class VITMsDSLandingPageContoller {

    public Lead objLead {get;set;}
    public String url {get;set;}
    public String referenceNumber {get;set;}
    public String signInUrl {get;set; }


    public VITMsDSLandingPageContoller() {
        objLead = new Lead();
        referenceNumber = '';
        
        if(ApexPages.currentPage().getParameters().get('referenceNumber') !=null && ApexPages.currentPage().getParameters().get('referenceNumber') !=''){
            referenceNumber = ApexPages.currentPage().getParameters().get('referenceNumber');
            List<School__c> lstSchool= [SELECT Id FROM School__c WHERE Name='VIT' LIMIT 1 ];
            signInUrl='apply?referenceNumber='+referenceNumber+'&sId='+lstSchool[0].Id;
        }
    }

    

    /**
    * @description calls onclick of download brocuhure
    * @author HrithikGupta | 07-26-2024 
    * @return PageReference return to same page with new url
    **/
    public PageReference handleSubmit() {        
        try {
            List<Program__c> lstProgram = [SELECT Id, Name FROM Program__c WHERE Name = 'VIT-Data Science' LIMIT 1 ];
            List<School__c> lstSchool= [SELECT Id FROM School__c WHERE Name='VIT' LIMIT 1 ];
            if(lstProgram.size() > 0) {
                objLead.Program__c = lstProgram[0].Id;
            }
            if(lstSchool.size()>0){
                objLead.School__c=lstSchool[0].Id;
            }
            objLead.Consent_Status__c='Agreed';
            objLead.Consent_Time__c = System.now();
            objLead.LeadSource  = 'Web';
            system.debug('lstProgram --> ' + lstProgram);
            system.debug('objLead --> ' + objLead);
            insert objLead;
            Id objId=objLead.Id;
            system.debug('Lead Created');
            List<Lead> leadlst=[SELECT Name, Reference_Number__c FROM Lead WHERE Id=:objId LIMIT 1 ];
            system.debug('Registration --> ' + leadlst[0].Reference_Number__c);
            referenceNumber=leadlst[0].Reference_Number__c;
            system.debug('Registration --> ' + referenceNumber);
            url='referenceNumber='+referenceNumber;
            PageReference pageRef = new PageReference('/master_of_data_science?thank_you=true&'+url);
            pageRef.setRedirect(true);
            return pageRef;
        } catch (Exception e) {
            system.debug(e.getMessage());
            PageReference pageRef = new PageReference('/master_of_data_science');
            pageRef.setRedirect(true);
            return pageRef;
        }
    }
}