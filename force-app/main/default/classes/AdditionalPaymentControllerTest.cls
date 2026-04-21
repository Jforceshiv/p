/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 25-03-2026
 * @last modified by  : @BK
**/
@isTest
public class AdditionalPaymentControllerTest {
    @TestSetup
    static void makeData(){
        
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        GenericMethodTest.createProductPricebookEntry('Change Request Fee', customPB.Id, 1000, 'Address Change');
        GenericMethodTest.createProductPricebookEntry('Purchase License', customPB.Id, 1000, 'Purchase License');
        Service_Provider_Onboarding__c objSPOnBoarding = GenericMethodTest.createSPOnBoarding('Test', 'Trust', 'test@test.com', 'Mumbai');
        Service_Provider__c objSP = GenericMethodTest.createServiceProviderWithRegionalSales('testRs','testSP');
        List<Service_Provider_Change_Request__c> lst = new List<Service_Provider_Change_Request__c>();
        Service_Provider_Counsellor__c objSPC = createServiceProviderCounsellor('Test User','test001@gmail.com','8850232010', objSP.Id);

        Service_Provider_Change_Request__c spcr = new Service_Provider_Change_Request__c(Type_of_Change__c = 'Address Change',Email__c = 'test@test.com',Service_Provider__c = objSP.Id);
        spcr.RecordTypeId = Schema.SObjectType.Service_Provider_Change_Request__c.getRecordTypeInfosByName().get('Change Request').getRecordTypeId();
        lst.add(spcr);
        String payLoadData = '{"'+objSPC.Id+'":"User"}';
        Service_Provider_Change_Request__c spServiceRequest = new Service_Provider_Change_Request__c();
        spServiceRequest.Email__c = 'test@gmail.com';
        spServiceRequest.RO_Email__c = 'test@gmail.com';
        spServiceRequest.Number_of_Licenses_Requested__c = 1;
        spServiceRequest.Applicable_Charges__c = 1000;
        spServiceRequest.Payload_Data__c = payLoadData;
        spServiceRequest.Service_Provider__c = objSP.Id;
        spServiceRequest.Type_of_Change__c = 'Purchase License';
        spServiceRequest.Status__c = 'Pending Information';
        spServiceRequest.License_Duration__c = 2.71;
        spServiceRequest.Mode_of_Payment__c = 'Online';
        spServiceRequest.License_Billing_Start_Date__c = Date.today();
        spServiceRequest.RecordTypeId = Schema.SObjectType.Service_Provider_Change_Request__c.getRecordTypeInfosByName().get('License Purchase').getRecordTypeId();
        lst.add(spServiceRequest);

        insert lst;
    }

    @IsTest
    static void changeRequest(){
        Test.startTest();
        Service_Provider_Change_Request__c objSPCR = [SELECT Id FROM Service_Provider_Change_Request__c WHERE RecordType.Name = 'Change Request' LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objSPCR.Id);
        AdditionalPaymentController additionalPaymentController = new AdditionalPaymentController();
        additionalPaymentController.productSelected = 'Address Change';
        additionalPaymentController.makeOnlinePayment();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
                Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1000, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        additionalPaymentController.makePaymentAfterResponse(objResponse);

        Test.stopTest();
        
    }

    @IsTest
    static void licensePurchase(){
        Test.startTest();
        Service_Provider_Change_Request__c objSPCR = [SELECT Id FROM Service_Provider_Change_Request__c WHERE RecordType.Name = 'License Purchase' LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objSPCR.Id);
        AdditionalPaymentController additionalPaymentController = new AdditionalPaymentController();
        additionalPaymentController.productSelected = 'Purchase License';
        additionalPaymentController.makeOnlinePayment();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,Additional_param2__c,
                Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        objPayInitial.Additional_param2__c = 'Purchase License';
        update objPayInitial;
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1000, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        additionalPaymentController.makePaymentAfterResponse(objResponse);

        Test.stopTest();
        
    }

    private static Service_Provider_Counsellor__c createServiceProviderCounsellor(String name, String email, string mobile, Id objSPCId) {
        Service_Provider_Counsellor__c objSPC = new Service_Provider_Counsellor__c();
        objSPC.Last_Name__c = name;
        objSPC.Email__c = email;
        objSPC.Mobile_Number__c = mobile;
        objSPC.IsActive__c = true;
        objSPC.Service_Provider__c = objSPCId;
        insert objSPC;
        return objSPC;
    }
}