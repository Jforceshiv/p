/**
 * @description       : Class for Payment Acknowledgement Visualforce Page
 * @author            : Hrithik Gupta
 * @group             :
 * @last modified on  : 03-13-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD')
public without sharing class PaymentAcknowledgementController {
    
    public String merchantTrackId {get; set;}
    public List<Payment__c> lstPayment {get; set; }
    public Acknowledgement acknowledgement {get; set; }
    public String paymentFor {get;set;}
    public Boolean isBUSchool {get;set;}
    
    public PaymentAcknowledgementController() {
        merchantTrackId='';
        lstPayment = new List<Payment__c>();
        acknowledgement = new Acknowledgement();
        paymentFor = '';
        isBUSchool = false;
        if(ApexPages.currentPage().getParameters().get('merchantTrackId') !=null && ApexPages.currentPage().getParameters().get('merchantTrackId') !=''){
            this.merchantTrackId = ApexPages.currentPage().getParameters().get('merchantTrackId');
            System.debug('merchantTrackId-->'+merchantTrackId);
            getPaymentDetail();
        }else {
            System.debug('merchantTrackId is not present');
        }
    }
    
    /**
     * @description  Get Payment Details
     * @author Hrithik Gupta | 08-24-2024
     **/
    public void getPaymentDetail(){
        Decimal amount=0;
        Boolean isVITSchool = false;
        acknowledgement.externalReciept = '';
        acknowledgement.isExternalReciept = false;
        Set<String> setOfPaymentMadeStatus = ProductHelper.getSetOfPaymentMadeStatus();
        List<Payment__c> lstPayment = [SELECT Id,Transaction_Date__c,Transaction_ID__c,Payment_Mode__c,Amount__c, Opportunity__r.Account.School__c,
                Lead__c, Lead__r.Reference_Number__c, Lead__r.Program__c, Lead__r.Program__r.Program_Name__c, Lead__r.Name, Lead__r.School__c,
                Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Account.Reference_Number__c, Opportunity__r.Account.Name, Opportunity__r.Account.Program__c, Opportunity__r.Account.Program__r.Program_Name__c,
                Service_Provider_Onboarding__c, Service_Provider_Onboarding__r.Company_Name__c,Service_Provider_Change_Request__c,Service_Provider_Change_Request__r.Current_Company_Name__c
                FROM Payment__c WHERE Merchant_Track_Id__c =: merchantTrackId AND Payment_Status__c IN :setOfPaymentMadeStatus ];
        for (Payment__c objPay : lstPayment) {
            amount += objPay.Amount__c;
            acknowledgement.transactionDate = objPay.Transaction_Date__c;
            acknowledgement.paymentMode = objPay.Payment_Mode__c;
            acknowledgement.transactionId =objPay.Transaction_ID__c;
            acknowledgement.amount = amount;
            Id schoolId = null;
            if (objPay.Lead__c != null) {
                paymentFor = 'Student';
                schoolId = objPay.Lead__r.School__c;
                acknowledgement.studentName = objPay.Lead__r.Name;
                acknowledgement.program = objPay.Lead__r.Program__r.Program_Name__c;
                acknowledgement.referenceNumber = objPay.Lead__r.Reference_Number__c;
            } else if (objPay.Opportunity__c != null && objPay.Opportunity__r.AccountId != null) {
                paymentFor = 'Student';
                schoolId = objPay.Opportunity__r.Account.School__c;
                acknowledgement.studentName = objPay.Opportunity__r.Account.Name;
                acknowledgement.program = objPay.Opportunity__r.Account.Program__r.Program_Name__c;
                acknowledgement.referenceNumber = objPay.Opportunity__r.Account.Reference_Number__c;
            } else if (objPay.Service_Provider_Onboarding__c != null) {
                paymentFor = 'OnBoarding';
                acknowledgement.studentName = objPay.Service_Provider_Onboarding__r.Company_Name__c;
            }else if(objPay.Service_Provider_Change_Request__c != null) {
                paymentFor = 'Change Request';
                acknowledgement.studentName = objPay.Service_Provider_Change_Request__r.Current_Company_Name__c;
            }
            System.debug('schoolId-->'+schoolId);
            if(schoolId != null){
                School__c objSchool = [SELECT Logo_Image__c,Name FROM School__c WHERE Id =: schoolId LIMIT 1];
                acknowledgement.logo = objSchool.Logo_Image__c;
                isVITSchool = objSchool.Name == 'VIT' ? true : false;
                isBUSchool = objSchool.Name == 'BU' ? true : false;
            }else {
                acknowledgement.logo = 'School_Images/emeritus_logo.png';
            }
        }
        
        
        if (isVITSchool) {
            getVITPaymentReciept(lstPayment[0].Id);
        }
    }
    
    /**
     * @description
     * @author @BK | 01-04-2025
     **/
    private void getVITPaymentReciept(Id paymentId) {
        try {
            acknowledgement.externalReciept = VTOPWebService.getPaymentReciept(merchantTrackId);
            if(String.isNotBlank(acknowledgement.externalReciept)) {
                acknowledgement.isExternalReciept = true;
            }
            System.debug('acknowledgement.isExternalReciept==>'+acknowledgement.isExternalReciept);
        } catch (Exception error) {
            System.debug('Error ==>'+ error.getMessage());
        }
    }
    
    /**
     * @description setting the account details
     * @author Hrithik Gupta | 08-24-2024
     * @param opportunityId
     **/
    // public void setAccountDetail(String opportunityId){
        //     List<Opportunity> lstOpportunity = [SELECT Account.Name,Account.Reference_Number__c,Program__c FROM Opportunity WHERE Id =: opportunityId LIMIT 1 ];
        //     if(lstOpportunity.size()>0){
            //         acknowledgement.studentName = lstOpportunity[0].Account.Name;
            //         acknowledgement.referenceNumber = lstOpportunity[0].Account.Reference_Number__c;
            //         Account account = [SELECT Batch__c,School__c,Program__c FROM Account WHERE Id =: lstOpportunity[0].Account.Id LIMIT 1];
            //         if(account.Batch__c !=null){
                //             acknowledgement.batch= [SELECT Name FROM Batch__c WHERE Id =: account.Batch__c].Name;
            //         }
            //         System.debug('School =>'+account.School__c);
            //         if(account.School__c !=null){
                //             System.debug(account.School__c);
                //             acknowledgement.logo= [SELECT Logo_Image__c FROM School__c WHERE Id =: account.School__c].Logo_Image__c;
                //             System.debug(acknowledgement.logo);
            //         }
            //         if(account.Program__c !=null){
                //             acknowledgement.program= [SELECT Name FROM Program__c WHERE Id =: account.Program__c].Name;
            //         }
            
            
            //         System.debug('studentName-->'+acknowledgement.studentName);
            //         System.debug('referenceNumber-->'+acknowledgement.referenceNumber);
        //     }
    // }
    
    class Acknowledgement{
        public String studentName {get; set;}
        public String referenceNumber {get; set;}
        public String program {get; set;}
        public String batch {get; set;}
        public Datetime transactionDate {get; set; }
        public String transactionId {get; set;}
        public String paymentMode {get; set;}
        public Decimal amount {get; set;}
        public String logo{get; set; }
        public String externalReciept {get;set;}
        public Boolean isExternalReciept {get;set;}
        
    }
}