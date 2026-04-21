/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-08-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class LicenseFeePaymentControllerTest {
    @TestSetup
    static void makeData(){
        
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        GenericMethodTest.createProductPricebookEntry('License Fee', customPB.Id, 1000, 'dummy product');
        Service_Provider_Onboarding__c objSPOnBoarding = GenericMethodTest.createSPOnBoarding('Test', 'Trust', 'test@test.com', 'Mumbai');

    }
    @IsTest
    static void methodName(){
        Test.startTest();
        Service_Provider_Onboarding__c objSPOnBoarding = [SELECT Id FROM Service_Provider_Onboarding__c LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objSPOnBoarding.Id);
        LicenseFeePaymentController licenseFeePaymentController = new LicenseFeePaymentController();
        licenseFeePaymentController.productSelected = 'dummy product';
        licenseFeePaymentController.makeOnlinePayment();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
                Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1000, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        licenseFeePaymentController.makePaymentAfterResponse(objResponse);

        Test.stopTest();
        
    }
}