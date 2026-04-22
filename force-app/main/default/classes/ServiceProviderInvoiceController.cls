/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-20-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class ServiceProviderInvoiceController {

    public String serviceProviderInvoiceId {get;set;}
    public Service_Provider_Invoice__c objSPInvoice {get;set;}
    public Service_Provider__c objSP {get;set;}
    public StateCountryDetail objStateCountry {get;set;}
    public ServiceProviderDetail objSPDetail {get;set;}
    public String invoiceReferenceNumber {get;set;}
    public String invoiceReferenceDate {get;set;}
    public String serviceProviderId;
    public String spPaymentShareId;

    public ServiceProviderInvoiceController() {
        if(ApexPages.currentPage().getParameters().get('id') !=null && ApexPages.currentPage().getParameters().get('id') !=''){
            this.serviceProviderInvoiceId = ApexPages.currentPage().getParameters().get('id');
            System.debug('serviceProviderInvoiceId-->'+this.serviceProviderInvoiceId);
            if(this.serviceProviderInvoiceId != null){
                getServiceProviderInvoice();
                getServiceProvider();
                getStateCountry();
                creditNoteInvoiceDetails();
            }
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-09-2024 
    **/
    public void getServiceProviderInvoice(){
        if(this.serviceProviderInvoiceId != null){
            this.objSPInvoice = [SELECT Id, Service_Provider__c,Base_Amount__c,Amount__c,CGST__c,IGST__c,SGST__c,Invoice_Number__c,Invoice_Date__c,Payment_Month__c,Payment_Year__c,
            Debit_Base_Amount__c,SGST_Debit__c,CGST_Debit__c,IGST_Debit__c,Debit_Amount__c,SP_Payment_Share__c,Credit_Note_Date__c,Credit_Note_Number__c, Credit_Base_Amount__c,
            IGST_Credit__c, CGST_Credit__c, SGST_Credit__c, Credit_Amount__c FROM Service_Provider_Invoice__c WHERE Id =:this.serviceProviderInvoiceId LIMIT 1];
            this.serviceProviderId = this.objSPInvoice.Service_Provider__c;
            System.debug('objSPInvoice-->'+this.objSPInvoice);
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-09-2024 
    **/
    public void getServiceProvider(){
        this.objSP = [SELECT Id,Company_Name__c,Address__Street__s,Address__City__s,Address__StateCode__s,Address__PostalCode__s,Address__CountryCode__s,
                       IFSC_Code__c,Bank_Name_and_Branch__c,Bank_Account_Number__c,GST_Type__c,Permanent_Account_Number_PAN__c,GST_Registration_Number__c FROM Service_Provider__c WHERE Id =:this.serviceProviderId LIMIT 1];

        this.objSPDetail = new ServiceProviderDetail();

        this.objSPDetail.companyName = this.objSP.Company_Name__c;
        this.objSPDetail.street = this.objSP.Address__Street__s;
        this.objSPDetail.city = this.objSP.Address__City__s;
        this.objSPDetail.postalCode = this.objSP.Address__PostalCode__s;
        this.objSPDetail.bankName = this.objSP.Bank_Name_and_Branch__c;
        this.objSPDetail.accountNumber = this.objSP.Bank_Account_Number__c;
        this.objSPDetail.ifscCode = this.objSP.IFSC_Code__c;
        this.objSPDetail.gstType = this.objSP.GST_Type__c;   
        this.objSPDetail.panCard = this.objSP.Permanent_Account_Number_PAN__c;
        this.objSPDetail.gstNumber = this.objSP.GST_Registration_Number__c;                 
    }

    public void creditNoteInvoiceDetails(){
        Set<Id> setOfSPPaymentShareId = new Set<Id>();
        Set<Id> setOfAccountId = new Set<Id>();
        
        List<SP_Payment_Transaction__c> lstSPPaymentTransaction = [SELECT Id,Account__c,Opportunity__c FROM SP_Payment_Transaction__c WHERE SP_Payment_Share__c =: objSPInvoice.SP_Payment_Share__c AND Transaction_Type__c = 'Adjustment - Debit'];
        for(SP_Payment_Transaction__c objSPPaymentTransaction : lstSPPaymentTransaction){
            setOfAccountId.add(objSPPaymentTransaction.Account__c);
        }

        for(SP_Payment_Transaction__c objSPPaymentTransaction : [SELECT Id,SP_Payment_Share__c FROM SP_Payment_Transaction__c WHERE Account__c =: setOfAccountId AND Transaction_Type__c = 'Admission Commission - Credit']){
                setOfSPPaymentShareId.add(objSPPaymentTransaction.SP_Payment_Share__c);
        }
       
        if(setOfSPPaymentShareId.size() > 0){
            String invoiceReferenceNumber = '';
            String invoiceReferenceDate = '';
            for(Service_Provider_Invoice__c objSPI : [SELECT Id,Invoice_Number__c,Invoice_Date__c FROM Service_Provider_Invoice__c WHERE SP_Payment_Share__c IN: setOfSPPaymentShareId]){
                invoiceReferenceNumber += String.valueOf(objSPI.Invoice_Number__c) + '/';
                invoiceReferenceDate += objSPI.Invoice_Date__c.format() + '/'; 
            }
            this.invoiceReferenceNumber = invoiceReferenceNumber.removeEnd('/');
            this.invoiceReferenceDate = invoiceReferenceDate.removeEnd('/');
        }





    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-09-2024 
    **/
    public void getStateCountry(){
        this.objStateCountry = new StateCountryDetail();

        Schema.DescribeFieldResult stateCodeResult = User.statecode.getDescribe();
        List<Schema.PicklistEntry> stateCodePickList = stateCodeResult.getPicklistValues();
        for( Schema.PicklistEntry entry : stateCodePickList){
            if(entry.getValue().equalsIgnoreCase(this.objSP.Address__StateCode__s)){
                this.objStateCountry.state = entry.getLabel();
            }
        }

        Schema.DescribeFieldResult countryCodeResult = User.Countrycode.getDescribe();
        List<Schema.PicklistEntry> countryCodePickList = countryCodeResult.getPicklistValues();
        
        for( Schema.PicklistEntry entry : countryCodePickList){
            if(entry.getValue().equalsIgnoreCase(this.objSP.Address__CountryCode__s)){
                this.objStateCountry.country = entry.getLabel();
            }
        }
    }

    class StateCountryDetail{
        public String state {get;set;}
        public String country {get;set;}
    }

    class ServiceProviderDetail{
        public String companyName {get;set;}
        public String street {get;set;}
        public String city {get;set;}
        public String postalCode {get;set;}
        public String iFSCCode {get;set;}
        public String bankName {get;set;}
        public String accountNumber {get;set;}
        public String gstType {get; set;}
        public String panCard {get; set;}
        public String gstNumber {get; set;}
    }
}