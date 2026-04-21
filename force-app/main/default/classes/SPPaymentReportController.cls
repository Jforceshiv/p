/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-10-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class SPPaymentReportController {

    public List<SP_Payment_Transaction__c> lstPaymentTransaction {get;set;}
    public String serviceProviderId {get;set;} 
    public String schoolId {get;set;}
    public String programId {get;set;}
    public String fromDate {get;set;}
    public String toDate {get;set;}
    public String serviceProviderName {get;set;}
    public String schoolName {get;set;}
    public String programName {get;set;}


    public SPPaymentReportController() {

        if(ApexPages.currentPage().getParameters().get('Info') !=null && ApexPages.currentPage().getParameters().get('Info') !=''){
            this.serviceProviderId = ApexPages.currentPage().getParameters().get('Info');
        }
        if(ApexPages.currentPage().getParameters().get('sId') !=null && ApexPages.currentPage().getParameters().get('sId') !=''){
            this.schoolId = ApexPages.currentPage().getParameters().get('sId');
        }
        if(ApexPages.currentPage().getParameters().get('prgId') !=null && ApexPages.currentPage().getParameters().get('prgId') !=''){
            this.programId = ApexPages.currentPage().getParameters().get('prgId');
        }
        if(ApexPages.currentPage().getParameters().get('from') !=null && ApexPages.currentPage().getParameters().get('from') !=''){
            this.fromDate = ApexPages.currentPage().getParameters().get('from');
        }
        if(ApexPages.currentPage().getParameters().get('to') !=null && ApexPages.currentPage().getParameters().get('to') !=''){
            this.toDate = ApexPages.currentPage().getParameters().get('to');
        }

        if(this.serviceProviderId != '' && this.schoolId != '' && this.programId != '' && this.fromDate != '' && this.toDate != ''){
            getServiceProvider();
            getSchoolDetails();
            getProgramDetails();
            getReportDetails();
           
        }


        System.debug('Service Provider : '+ this.serviceProviderId);
        System.debug('School Id : '+ this.schoolId);
        System.debug('Program Id : '+ this.programId);
        System.debug('From Date : '+ this.fromDate);
        System.debug('To Date : '+ this.toDate);

    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-07-2024 
    **/
    public void getServiceProvider(){
        if (this.serviceProviderId != 'ALL') {
            Service_Provider__c sp = [SELECT Id,Name FROM Service_Provider__c WHERE Id =: this.serviceProviderId LIMIT 1];
        this.serviceProviderName = sp.Name;
        }else{
            this.serviceProviderName = 'ALL';
        }
        
        System.debug('Service Provider Name --> '+this.serviceProviderName);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-07-2024 
    **/
    public void getSchoolDetails(){
        if (this.schoolId != 'ALL') {
            School__c sch = [SELECT Id,Name FROM School__c WHERE Id =: this.schoolId LIMIT 1];
            this.schoolName = sch.Name;
        }else{
            this.schoolName = 'ALL';
        }
        
        System.debug('School Name --> '+this.schoolName);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-07-2024 
    **/
    public void getProgramDetails(){
        if (this.programId != 'ALL') {
            Program__c prg = [SELECT Id,Name FROM Program__c WHERE Id =: this.programId LIMIT 1];
            this.programName = prg.Name;
        }else{
            this.programName = 'ALL';
        }
        
        System.debug('Program Name --> '+this.ProgramName);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-07-2024 
    **/
    public void getReportDetails(){
        List<SP_Payment_Transaction__c> lstPaymentTransaction = new List<SP_Payment_Transaction__c>();

        Date fromDate = Date.valueOf(this.fromDate + '-01');
        Date toDate = Date.valueOf(this.toDate + '-01').addMonths(1);
        try {
            if(this.schoolId == 'ALL' && this.serviceProviderId != 'ALL'){

                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: this.serviceProviderId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(this.programId == 'ALL' && this.serviceProviderId != 'ALL'){
                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: this.serviceProviderId AND Opportunity__r.School__c =: this.schoolId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(this.serviceProviderId == 'ALL' && this.schoolId == 'ALL'){
                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(this.serviceProviderId == 'ALL' && this.schoolId != 'ALL' && this.programId == 'ALL'){
                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE Opportunity__r.School__c =: this.schoolId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(this.serviceProviderId == 'ALL' && this.schoolId != 'ALL' && this.programId != 'ALL'){
                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Service_Provider__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE Opportunity__r.School__c =: this.schoolId AND Opportunity__r.Program__c =: this.programId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else{
                lstPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Service_Provider__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: this.serviceProviderId AND Opportunity__r.School__c =: this.schoolId AND Opportunity__r.Program__c =: this.programId AND 	SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }
            System.debug('lstSPPaymentTransaction.size-->'+lstPaymentTransaction.size());
            this.lstPaymentTransaction = lstPaymentTransaction;
        } catch (Exception e) {
            System.debug('Error->'+e.getMessage()+' at Line -->'+e.getLineNumber());
        }
    }
}