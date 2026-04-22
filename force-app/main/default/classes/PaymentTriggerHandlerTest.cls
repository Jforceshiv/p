/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 12-30-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class PaymentTriggerHandlerTest {
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 50000, 'Semester 1 & 2');
    }

    @IsTest
    static void testChangePaymentStatusOnLead(){
        Product2 objProduct = [SELECT Id FROM Product2 WHERE family = 'Application Fee' LIMIT 1];
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Payment__c objPayment = new Payment__c(Amount__c = 1200, Product__c=objProduct.Id, Lead__c = objLead.Id, Email__c = 'test@test.com', Payment_status__c = 'Payment Captured');
        insert objPayment;
        objPayment.Payment_status__c = 'Payment Made';
        update objPayment;
    }

    @IsTest
    static void testChangePaymentStatusOnAccount(){
        Product2 objProduct = [SELECT Id FROM Product2 WHERE family = 'Tuition Fee' LIMIT 1];
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        Opportunity opp = new Opportunity(Name = 'Test Opportunity', StageName = 'Pending Payment', CloseDate = System.today(), AccountId = objAccount.Id, Product__c = objProduct.Id, Program__c = objAccount.Program__c);
        insert opp;
        Payment__c objPayment = new Payment__c(Amount__c = 1200, Product__c=objProduct.Id, Opportunity__c = opp.Id, Email__c = 'test@test.com', Payment_status__c = 'Payment Captured');
        insert objPayment;
        objPayment.Payment_status__c = 'Payment Made';
        update objPayment;
    }
}