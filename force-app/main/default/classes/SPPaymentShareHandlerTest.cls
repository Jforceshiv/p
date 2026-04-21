/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-16-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class SPPaymentShareHandlerTest {

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        update new Program__c(Id = objAccount.Program__c, SP_Share_Percentage__c = 35, SP_Number_Of_Share__c = 2, SP_First_Month_Percentage__c = 60);
        insert new OpportunityLineItem(OpportunityId= objOpportunity.Id, Quantity = 1, PriceBookEntryId = pbEntry1.Id, UnitPrice = 40000);
    }

    @IsTest
    static void testCreateSPShare(){
        
        Test.startTest();
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;
        Test.stopTest();
        
    }

    @IsTest
    static void testTransferSPShares(){
        
        Test.startTest();
        Service_Provider__c SP = GenericMethodTest.createServiceProviderWithRegionalSales('Mumbai', 'Mumbai-Andheri');
        Service_Provider_Counsellor__c SPC = new Service_Provider_Counsellor__c(Service_Provider__c = sp.Id, IsActive__c  = true, Email__c = 'tesfgdfg@test.com', Mobile_Number__c = '9876543210', Last_Name__c = 'TYest');
        insert SPC;
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;
        SPPaymentShareHandler.TransferShareDetail TransferShareDetail= new SPPaymentShareHandler.TransferShareDetail();
        TransferShareDetail.accId = objOpportunity.AccountId;
        TransferShareDetail.spId = SP.Id;
        SPPaymentShareHandler.transferSharesToAnotherSP(new List<SPPaymentShareHandler.TransferShareDetail>{TransferShareDetail});
        Test.stopTest();
        
    }

    @isTest
    static void testCreateSPDebitShare(){
        Test.startTest();

            Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
            objOpportunity.StageName = 'Closed Won';
            update objOpportunity;

            insert new Refund_Payment__c(
                Account__c=objOpportunity.AccountId,
                Opportunity__c=objOpportunity.Id,
                Type_of_Refund__c='Admission Cancelled',
                Refunded_Amount__c = 100,
                Deduction__c = 0,
                Refund_Amount__c = 100,
                Refund_Percentage__c = 100,
                Refund_Status__c = 'Payment Refunded'
            );

            Account account = new Account(id=objOpportunity.AccountId);
            account.Admission_Status__c = 'Admission Cancelled';
            account.Application_Confirmation_Number__c = '1234567890';
            update account;
        Test.stopTest();
        
    }
}