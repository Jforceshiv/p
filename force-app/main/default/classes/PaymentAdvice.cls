/**
 * @description       : Class for Payment Advice Visualforce Page
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 08-10-2024
 * @last modified by  : HrithikGupta
**/
@SuppressWarnings('PMD')
public without sharing class PaymentAdvice {
    public String merchantTrackId {get; set;}
    public List<Payment__c> lstPayment {get; set; }
    public RecipeVariable recipeVariable {get; set; }
    public String paymentFor {get;set;}


    public PaymentAdvice() {
        merchantTrackId='';
        lstPayment = new List<Payment__c>();
        recipeVariable = new RecipeVariable();
        paymentFor = '';
        if(ApexPages.currentPage().getParameters().get('merchantTrackId') !=null && ApexPages.currentPage().getParameters().get('merchantTrackId') !=''){
            this.merchantTrackId = ApexPages.currentPage().getParameters().get('merchantTrackId');
            System.debug('merchantTrackId-->'+merchantTrackId);
            getPaymentDetail();
        }else {
            System.debug('merchantTrackId is not present');
        }
    }

    /**
    * @description Get Payment Details
    * @author HrithikGupta | 08-10-2024 
    **/
    public void getPaymentDetail(){
        Decimal amount=0;
        Set<String> setOfPayment = new Set<String>{'Payment Approved', 'Payment Made'};
        for (Payment__c objPay : [SELECT Transaction_Date__c,Transaction_ID__c,Payment_Mode__c,Amount__c, 
                    Service_Provider_Onboarding__c, Service_Provider_Onboarding__r.Company_Name__c
                    FROM Payment__c WHERE Merchant_Track_Id__c =: merchantTrackId AND Payment_Status__c IN :setOfPayment]){
                        amount += objPay.Amount__c;
                        recipeVariable.transactionDate = objPay.Transaction_Date__c;
                        recipeVariable.paymentMode = objPay.Payment_Mode__c;
                        recipeVariable.transactionId =objPay.Transaction_ID__c;
                        recipeVariable.amount = amount;
                        if (objPay.Service_Provider_Onboarding__c != null) {
                                        paymentFor = 'OnBoarding';
                                        recipeVariable.studentName = objPay.Service_Provider_Onboarding__r.Company_Name__c;
                                    }
                    }
    }

    /**
    * @description Get Payment Details
    * @author HrithikGupta | 07-19-2024 
    **/
    // public void getPaymentDetail(){
    //     Decimal amount=0;
    //     Set<String> setOfPayment = new Set<String>{'Payment Approved', 'Payment Made'};
    //     for (Payment__c objPay : [SELECT Transaction_Date__c,Transaction_ID__c,Payment_Mode__c,Amount__c, 
    //             Lead__c, Lead__r.Registration__c, Lead__r.Program__c, Lead__r.Program__r.Program_Name__c, Lead__r.Name,
    //             Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Account.Registration__c, Opportunity__r.Account.Name, Opportunity__r.Account.Program__c, Opportunity__r.Account.Program__r.Program_Name__c,
    //             Service_Provider_Onboarding__c, Service_Provider_Onboarding__r.Company_Name__c
    //             FROM Payment__c WHERE Merchant_Track_Id__c =: merchantTrackId AND Payment_Status__c IN :setOfPayment ]) {
    //         amount += objPay.Amount__c;
    //         recipeVariable.transactionDate = objPay.Transaction_Date__c;
    //         recipeVariable.paymentMode = objPay.Payment_Mode__c;
    //         recipeVariable.transactionId =objPay.Transaction_ID__c;
    //         recipeVariable.amount = amount;
    //         if (objPay.Lead__c != null) {
    //             paymentFor = 'Student';
    //             recipeVariable.studentName = objPay.Lead__r.Name;
    //             recipeVariable.program = objPay.Lead__r.Program__r.Program_Name__c;
    //             recipeVariable.registrationNo = objPay.Lead__r.Registration__c;
    //         } else if (objPay.Opportunity__c != null && objPay.Opportunity__r.AccountId != null) {
    //             paymentFor = 'Student';
    //             recipeVariable.studentName = objPay.Opportunity__r.Account.Name;
    //             recipeVariable.program = objPay.Opportunity__r.Account.Program__r.Program_Name__c;
    //             recipeVariable.registrationNo = objPay.Opportunity__r.Account.Registration__c;
    //         } else if (objPay.Service_Provider_Onboarding__c != null) {
    //             paymentFor = 'OnBoarding';
    //             recipeVariable.studentName = objPay.Service_Provider_Onboarding__r.Company_Name__c;
    //         }        
    //     }

        // lstPayment = [SELECT Transaction_Date__c,Transaction_ID__c,Opportunity__c,Payment_Mode__c,Amount__c FROM Payment__c WHERE Merchant_Track_Id__c =: merchantTrackId];
        // System.debug('lstPayment-->'+lstPayment);
        // if(lstPayment.size()>0){
        //     setAccountDetail(lstPayment[0].Opportunity__c);
        //     recipeVariable.transactionDate = lstPayment[0].Transaction_Date__c;
        //     recipeVariable.paymentMode = lstPayment[0].Payment_Mode__c;
        //     recipeVariable.transactionId =lstPayment[0].Transaction_ID__c;
        //     Decimal amount=0;
        //     for (Payment__c payment : lstPayment) {
        //         amount=amount+payment.Amount__c;
        //         System.debug('Amount-->'+amount);
        //     }
        //     recipeVariable.amount=amount;
        //     System.debug('recipeVariable-->'+recipeVariable);
        // }
    // }

    /**
    * @description setting the account details 
    * @author HrithikGupta | 07-19-2024 
    * @param opportunityId 
    **/
    // public void setAccountDetail(String opportunityId){
    //     List<Opportunity> lstOpportunity = [SELECT Account.Name,Account.Registration__c,Program__c FROM Opportunity WHERE Id =: opportunityId LIMIT 1 ];
    //     if(lstOpportunity.size()>0){
    //         recipeVariable.studentName = lstOpportunity[0].Account.Name;
    //         recipeVariable.registrationNo = lstOpportunity[0].Account.Registration__c;
    //         Account account = [SELECT Batch__c,School__c,Program__c FROM Account WHERE Id =: lstOpportunity[0].Account.Id LIMIT 1];
    //         if(account.Batch__c !=null){
    //             recipeVariable.batch= [SELECT Name FROM Batch__c WHERE Id =: account.Batch__c].Name;
    //         }
    //         if(account.School__c !=null){
    //             recipeVariable.logo= [SELECT Logo__c FROM School__c WHERE Id =: account.School__c].Logo__c;
    //         }
    //         if(account.Program__c !=null){
    //             recipeVariable.program= [SELECT Name FROM Program__c WHERE Id =: account.Program__c].Name;
    //         }
            
          
    //         System.debug('studentName-->'+recipeVariable.studentName); 
    //         System.debug('registrationNo-->'+recipeVariable.registrationNo);
    //     }
    // }

    /**
     *  @description Creating wrapper of variable 
     *  @author HrithikGupta | 07-19-2024 
     */
    class RecipeVariable{
        public String studentName {get; set;}
        public String registrationNo {get; set;}
        public String program {get; set;}
        public String batch {get; set;}
        public Datetime transactionDate {get; set; }
        public String transactionId {get; set;}
        public String paymentMode {get; set;}
        public Decimal amount {get; set;}
        public String logo{get; set; }
        
    }
}