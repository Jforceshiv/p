/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-24-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class CancelLoanApplicationTest {

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');
        Loan_Details__c objLoanDetail1 = GenericMethodTest.createLoanDetails(objOpportunity.Id, '150000', 'Propelld', '1234567890', true, false, objOpportunity.Product__c);
        Loan_Details__c objLoanDetail2 = GenericMethodTest.createLoanDetails(objOpportunity.Id, '150000', 'Avanse', '1234567890', true, false, objOpportunity.Product__c);
        List<Loan_Details__c> loanDetailsList = new List<Loan_Details__c>();

        

    }

    @IsTest
    static void testCancelLoanApplicationbyRO(){

        Test.startTest();
        List<Loan_Details__c> lstLoanDeatils = [SELECT Id FROM Loan_Details__c];
        List<Loan_Details__c> lstLoanDetailsToUpdate = new List<Loan_Details__c>();
        
        for(Loan_Details__c objLoan : lstLoanDeatils){
            objLoan.Is_Applied_For_Financial_Support__c = true;
            lstLoanDetailsToUpdate.add(objLoan);
        }
        update lstLoanDetailsToUpdate;
        Account objAccount = [Select Id From Account Limit 1];
        CancelLoanApplication.cancelLoanApplicationbyRO(new List<Id>{objAccount.Id});
        Test.stopTest();
    }
}