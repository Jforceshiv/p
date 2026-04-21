/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 09-10-2024
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class GeneratePaymentAcknowledgeHandlerTest {

    /**
    * @description setup of data for test class
    * @author Hrithik Gupta | 09-10-2024 
    **/
    @TestSetup
    static void makeData(){
        Service_Provider_Onboarding__c SPO = GenericMethodTest.createSPOnBoarding('Test','LLP','test@gmail.com','Test');
        Payment__c payment = new Payment__c(Service_Provider_Onboarding__c = SPO.Id, Email__c = 'test@gmail.com',Merchant_Track_Id__c = '12345',Payment_Status__c = 'Payment Made',
        Transaction_ID__c = '4562525625525252', Amount__c = 5000,Payment_Mode__c = 'Online');
        insert payment;
    }

    /**
    * @description Test method for getMerchantId method
    * @author Hrithik Gupta | 09-10-2024 
    **/
    @isTest
    static void getMerchantIdTest(){
        Service_Provider_Onboarding__c objSPO = [SELECT Id,Name FROM Service_Provider_Onboarding__c WHERE Email__c = 'test@gmail.com'];
        GeneratePaymentAcknowledgeHandler.getMerchantId(objSPO.Id);
    }
}