/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-11-2025
 * @last modified by  : Suyog Deshmukh
**/

@isTest
public without sharing class PaymentStatusControllerTest {
    @TestSetup
    static void makeData(){
        
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        GenericMethodTest.createProductPricebookEntry('License Fee', customPB.Id, 1000, 'dummy product');
        Service_Provider_Onboarding__c objSPOnBoarding = GenericMethodTest.createSPOnBoarding('Test', 'Trust', 'test@test.com', 'Mumbai');
        insert new Payment__c(Merchant_Track_Id__c= 'dfgdfgdfgdfg', Payment_Status__c = 'Payment Made', Service_Provider_Onboarding__c = objSPOnBoarding.Id, Email__c = 'test@test.com');
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objLead.Reference_Number__c = '48987445645654';
        update objLead;
        insert new Payment__c(Merchant_Track_Id__c= 'ttttttttttt', Payment_Status__c = 'Payment Made', Lead__c = objLead.Id, Email__c = 'test@test.com');

    }
    @IsTest
    static void testServiceProviderStatus(){
        Test.startTest();
        PageReference pageRef = Page.PaymentStatus;

        ApexPages.currentPage().getParameters().put('ResTrackId','dfgdfgdfgdfg');
        PaymentStatusController PaymentStatusController = new PaymentStatusController();
        PaymentStatusController.getPaymentStatus('dfgdfgdfgdfg');

        Test.stopTest();
        
    }
    
    @IsTest
    static void testLeadStatus(){
        Test.startTest();
        PageReference pageRef = Page.PaymentStatus;

        ApexPages.currentPage().getParameters().put('ResTrackId','ttttttttttt');
        PaymentStatusController PaymentStatusController = new PaymentStatusController();
        PaymentStatusController.getPaymentStatus('ttttttttttt');
        PaymentStatusController.redirectToApplyPageThroughSos();

        Test.stopTest();
        
    }
}