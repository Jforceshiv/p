/**
 * @description       : 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 08-10-2024
 * @last modified by  : HrithikGupta
**/
@isTest
public class PaymentAdviceTestForServiceProvider {
    
    /**
    * @description 
    * @author HrithikGupta | 08-10-2024 
    **/
    @isTest
    static void getPaymentDetailTest(){
                
       Service_Provider_Onboarding__c serviceProvider = GenericMethodTest.createSPOnBoarding('Test','Trust','test@test.com','Mumbai');
        
        Payment__c payment = new Payment__c(
            Merchant_Track_Id__c = 'TEST_TRACK_ID',
            Transaction_Date__c = DateTime.now(),
            Transaction_ID__c = 'TXN123',
            Payment_Mode__c = 'Online',
            Amount__c = 100.00,
            Service_Provider_Onboarding__c = serviceProvider.Id,
            Payment_Status__c = 'Payment Approved',
            Email__c = 'Test@gmail.com'
        );
        insert payment;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('merchantTrackId', 'TEST_TRACK_ID');
        PaymentAdvice controller = new PaymentAdvice();
        Test.stopTest();
    }
}