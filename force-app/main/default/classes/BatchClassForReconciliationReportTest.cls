/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-07-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class BatchClassForReconciliationReportTest {
    @testSetup
    static void setupTestData() {

        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 5000, 'Tuition Fee');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'VIT-Data Science', 'VIT');
        objAccount.Application_Confirmation_Number__c = '0000000001'; 
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Admission_Confirmation_Date__c = Date.today();

        update objAccount;
        update new Batch__c(Id= objAccount.Batch__c, Price_Book__c = customPB.Id);
        update new Product2(Id=pbEntry1.Product2Id, Available_for_New_Admission__c = true, Program__c = objAccount.Program__c, Semester__c='1');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount,pbEntry1,'1',false,'Closed Won');
        
        List<Payment__c>  lstPayments = new List<Payment__c>();
        Payment__c payment1 = new Payment__c(Account__c = objAccount.Id, Amount__c = 5000, Product__c = pbEntry1.Product2Id, Payment_Status__c = 'Payment Made', Email__c='test@test.com',
                                        Opportunity__c = objOpportunity.Id, Online_Payment_Id__c = 'OP123', Payment_Transaction_Mode__c = 'Credit Card', Transaction_ID__c = 'TX123', Payment_Gateway_Name__c = 'VTOP');
        lstPayments.add(payment1);

        Payment__c payment2 = new Payment__c(Product__c = pbEntry2.Product2Id, Account__c = objAccount.Id, Amount__c = 1200, Payment_Status__c = 'Payment Made', Email__c='test@test.com',
                                        Opportunity__c = objOpportunity.Id, Online_Payment_Id__c = 'OP123', Payment_Transaction_Mode__c = 'Credit Card', Transaction_ID__c = 'TX123', Payment_Gateway_Name__c = 'Razorpay');
        lstPayments.add(payment2);
        insert lstPayments;

        Reconciliation_Data__c recData = new Reconciliation_Data__c(Account__c = objAccount.Id,Account_Id__c = objAccount.Id);
        insert recData;
    }

    @IsTest
    static void testMethodForBatch(){
    
        Test.startTest();
        Database.executeBatch(new BatchClassForReconciliationReport(), 50);
        Test.stopTest();
        
    }

    @IsTest
    static void testMethodForExecute(){
    
        Test.startTest();
        BatchClassForReconciliationReport batchClass = new BatchClassForReconciliationReport();
        batchClass.execute(null);
        Test.stopTest();
        
    }
}