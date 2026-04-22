/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 11-13-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest(seeAllData=false)
public class PaymentAcknowledgementControllerTest {
    
    /**
    * @description 
    * @author Hrithik Gupta | 08-24-2024 
    **/
    @testSetup
    static void setupTestData(){

        Program__c program = new Program__c(Name = 'Test Program');
        insert program;

        School__c school = new School__c(Name = 'Test School', Logo__c = 'www.test.invalid', School_Name__c = 'Test', Folder_Name__c = 'Test School');
        insert school;

        Batch__c batch = new Batch__c(Name = 'Test Batch');
        insert batch;

        Account acc = new Account(Name = 'Test Account', Reference_Number__c = '12342425475', Program__c = program.Id, Batch__c = batch.Id, School__c = school.Id);
        insert acc;

        Opportunity opp = new Opportunity(Name = 'Test Opportunity', AccountId = acc.Id,Program__c = program.Id,Batch__c = batch.Id, StageName = 'Closed Won', CloseDate = Date.today());
        insert opp;

        Lead lead = new Lead(LastName = 'Test Lead', Status = 'Open', Program__c = program.Id, Reference_Number__c = '67890', Email='test@test.com', MobilePhone='999999999');
        insert lead;

        Service_Provider_Onboarding__c onboarding = GenericMethodTest.createSPOnBoarding('Test', 'LLP', 'test@gmail.com', 'Test1');

        Payment__c payment1 = new Payment__c( Merchant_Track_Id__c = '2407864689920247161002089876', Transaction_Date__c = DateTime.now(), Transaction_ID__c = '4562525625525252', 
         Payment_Mode__c = 'Online', Amount__c = 1000, Payment_Status__c = 'Payment Made', Lead__c = lead.Id, Email__c= 'test@gmail.com' );
        insert payment1;

        Payment__c payment2 = new Payment__c( Merchant_Track_Id__c = '2407864689920247161002089876', Transaction_Date__c = DateTime.now(), Transaction_ID__c = '4562525625525252',
            Payment_Mode__c = 'Online', Amount__c = 2000, Payment_Status__c = 'Payment Made', Opportunity__c = opp.Id, Email__c= 'test@gmail.com' );
        insert payment2;

        Payment__c payment3 = new Payment__c( Merchant_Track_Id__c = '2407864689920247161002089876', Transaction_Date__c = DateTime.now(), Transaction_ID__c = '4562525625525252',
            Payment_Mode__c = 'Online', Amount__c = 3000, Payment_Status__c = 'Payment Made', Service_Provider_Onboarding__c = onboarding.Id, Email__c= 'test@gmail.com' );
        insert payment3;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 08-24-2024 
    **/
    @isTest
    static void testgetPaymentDetail(){

        Test.setCurrentPageReference(Page.paymentAcknowledgement); // Replace MyTestPage with your actual Visualforce page or Apex class
        ApexPages.currentPage().getParameters().put('merchantTrackId', '2407864689920247161002089876');

        PaymentAcknowledgementController paymentAcknowledgementController = new PaymentAcknowledgementController();

        System.assertEquals('2407864689920247161002089876', paymentAcknowledgementController.merchantTrackId);
    }


}