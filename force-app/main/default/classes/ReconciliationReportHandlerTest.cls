/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 01-07-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
public class ReconciliationReportHandlerTest {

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
        Opportunity objOpportunity1 = GenericMethodTest.createOpportunityByAccount(objAccount,pbEntry1,'1',false,'Closed Won');
        Opportunity objOpportunity2 = GenericMethodTest.createOpportunityByAccount(objAccount,pbEntry1,'2',false,'Closed Won');

        
        List<Payment__c>  lstPayment = new List<Payment__c>();
        Payment__c payment1 = new Payment__c(Account__c = objAccount.Id,Amount__c = 5000,Product__c = pbEntry1.Product2Id,Payment_Status__c = 'Payment Made',Email__c='test@test.com',
                                            Opportunity__c = objOpportunity1.Id,Online_Payment_Id__c = 'OP123',Payment_Transaction_Mode__c = 'Credit Card',Transaction_ID__c = 'TX123',Payment_Gateway_Name__c = 'VTOP');
        lstPayment.add(payment1);
        Payment__c payment2 = new Payment__c(Product__c = pbEntry2.Product2Id,Account__c = objAccount.Id,Amount__c = 1200,Payment_Status__c = 'Payment Made',Email__c='test@test.com',Opportunity__c = objOpportunity2.Id,
                                            Online_Payment_Id__c = 'OP123',Payment_Transaction_Mode__c = 'Credit Card',Transaction_ID__c = 'TX123',Payment_Gateway_Name__c = 'Razorpay');
        lstPayment.add(payment2);
        insert lstPayment;

        Refund_Payment__c refundPayment = new Refund_Payment__c(Account__c = objAccount.Id, Refund_Amount__c = 500, Refund_Status__c = 'Payment Refunded',Refund_Percentage__c = 10,Type_of_Refund__c = 'Excess Refund');
        insert refundPayment;

        Reconciliation_Data__c recData = new Reconciliation_Data__c();
        recData.Account__c = objAccount.Id;
        recData.Account_Id__c = objAccount.Id;
        insert recData;
    }

    @isTest
    static void testGetReconciliationReport() {
        List<Account> lst = [SELECT id,School__c,Program__c FROM Account];
        // String schoolId = 'All';
        // String programId = 'All';
        // String fromDate = DateTime.now().addMonths(-12).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        // String toDate = DateTime.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');

        // // Create RequestWrapper JSON
        // String searchFilter = '{"programId":"'+schoolId+'", "schoolId":"'+programId+'", "fromMonthYear":"'+fromDate+'", "toMonthYear":"'+toDate+'"}';

        String schoolId = 'All';
        String programId = 'All';

        // Format the Date objects into Strings
        String fromDate = DateTime.now().addMonths(-12).format('yyyy-MM-dd'); // Format the Date into a String
        String toDate = DateTime.now().format('yyyy-MM-dd');  // Format the Date into a String

        // Create the JSON string
        String searchFilter = '{"programId":"'+schoolId+'", "schoolId":"'+programId+'", "fromMonthYear":"'+fromDate+'", "toMonthYear":"'+toDate+'", "isCreatedDate": false}';

        // Print the final JSON string for verification
        System.debug(searchFilter);

        Test.startTest();
        List<ReconciliationReportHandler.DataWrapper> result = ReconciliationReportHandler.getReconciliationReport(searchFilter);
        Test.stopTest();

        // Assertions
        System.assertEquals(1, result.size(), 'Expected one account in the result');
        ReconciliationReportHandler.DataWrapper data = result[0];
        System.assertEquals('Mumbai-Thane', data.serviceProvider, 'Service provider should match');
        System.assertEquals('VIT', data.school, 'School should match');
        System.assertEquals('VIT-Data Science', data.program, 'Program should match');
        System.assertEquals(5000, data.grossCollections, 'Gross collections should match');
        System.assertEquals(1200, data.admissionFees, 'Admission fees should match');
    }

    @isTest
    static void testRequestWrapper() {

        Test.startTest();
        ReconciliationReportHandler.RequestWrapper request = new ReconciliationReportHandler.RequestWrapper();
        request.programId = 'All';
        request.schoolId = 'All';
        request.fromMonthYear = System.today().addMonths(-12);
        request.toMonthYear = System.today();
        request.isCreatedDate = false;
        Test.stopTest();

    }

    @isTest
    static void testUpdateReconciliationData() {
        List<Reconciliation_Data__c> lstRecData = [SELECT Id FROM Reconciliation_Data__c LIMIT 1];
        List<Id> lstIds = new List<Id>();
        for(Reconciliation_Data__c recData : lstRecData) {
            lstIds.add(recData.Id);
        }
        Test.startTest();
        ReconciliationReportHandler.updateReconciliationData(lstIds);
        Test.stopTest();
    }
}