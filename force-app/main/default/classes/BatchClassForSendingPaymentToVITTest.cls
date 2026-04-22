/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-19-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class BatchClassForSendingPaymentToVITTest {
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Application_Confirmation_Number__c = '0000000001'; 
        update objAccount;
        update new Batch__c(Id= objAccount.Batch__c, Price_Book__c = customPB.Id);
        update new Product2(Id=pbEntry.Product2Id, Available_for_New_Admission__c = true, Program__c = objAccount.Program__c);
        insert new Payment__c(Account__c = objAccount.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='test@test.com');
    }

    @IsTest
    static void testMethodForBatch(){
    
        Test.startTest();
        Database.executeBatch(new BatchClassForSendingPaymentFromSFDCToVIT(), 50);
        Test.stopTest();
        
    }
}