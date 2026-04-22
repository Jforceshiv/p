/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-25-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class CancelLoanApplication {

    @InvocableMethod(label='Loan Cancellation by Regional Sales Team' description='Loan Cancellation by Regional Sales Team')
    public static List<Boolean> cancelLoanApplicationbyRO(List<Id> accountId){
        if(accountId == null || accountId.isEmpty()) return new List<Boolean>{false};

        List<LoanApplicationHelper.Response> responses = new List<LoanApplicationHelper.Response>();
        List<Loan_Details__c> lstLoanDetails = [SELECT Id,Opportunity__c,Loan_Order_Id__c,Loan_Order_Status__c,Loan_Type__c,Loan_Id__c FROM Loan_Details__c 
                                                WHERE ((Account__r.School__r.Name = 'VIT' AND Is_Applied_For_Financial_Support__c = true AND Loan_Disbursement_Approval__c = false) OR 
                                                (Account__r.School__r.Name IN ('UMass', 'UMASS') AND Down_Payment_Made__c = true)) AND Loan_Application_Cancelled__c = false AND Account__c =:accountId];
        
        if(lstLoanDetails.isEmpty()) return new List<Boolean>{false};
        
        Boolean PropelldAPIresult = true;
        Boolean AvanseAPIresult = true;
        
        for (Loan_Details__c loanDetails : lstLoanDetails) {
            LoanApplicationHelper.Response resp = new LoanApplicationHelper.Response();
            if(loanDetails.Loan_Type__c == 'Propelld' && loanDetails.Loan_Order_Status__c != 'DISBURSED') {
                resp = PropelldWebService.updateStatusByQuoteId(loanDetails.Loan_Id__c,false,loanDetails.Opportunity__c);
                System.debug('Loan_Order_Status__c-->'+loanDetails.Loan_Order_Status__c);
                PropelldAPIresult = loanDetails.Loan_Order_Status__c == null || loanDetails.Loan_Order_Status__c == '' ? true : resp.isSuccess;
                responses.add(resp);
            }else if(loanDetails.Loan_Type__c == 'Avanse' && loanDetails.Loan_Order_Status__c != 'Disbursed') {
                resp = AvanseWebService.cancelAvanseLoanByAdmissionTeam(loanDetails.Loan_Id__c,'Account',loanDetails.Opportunity__c);
                AvanseAPIresult = resp.isSuccess;
                responses.add(resp);
            }
        }
        
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        Boolean isSuccess = true;
        for(LoanApplicationHelper.Response resp : responses){
            apiRequestWrapperList.add(resp.apiRequestWrapper);
        }  
        System.debug('PropelldAPIresult--' + PropelldAPIresult +' ' + '--AvanseAPIresult--'+AvanseAPIresult);
        if(!PropelldAPIresult || !AvanseAPIresult) {
            isSuccess = false;
        }
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
         
        return new List<Boolean>{isSuccess};
    } 
}