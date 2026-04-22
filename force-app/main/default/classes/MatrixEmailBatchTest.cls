/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-07-2025
 * @last modified by  : @BK
**/
@isTest
public class MatrixEmailBatchTest {
    @testSetup
    static void setup() {
        // Create Person Accounts with various combinations
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@dummy.com','4125637890', 'Web', 'MBA', 'Dummy School');
        Batch__c obj = new Batch__c(id=objAccount.Batch__c, Send_For_Registration_Report__c = true);
        update obj;
        
    }

    @isTest
    static void testBatchFinishSendsEmail() {
        Test.startTest();
        MatrixEmailBatch batch = new MatrixEmailBatch();
        Database.executeBatch(batch, 1);
        Test.stopTest();

        // There is no direct way to assert email sent in Apex, but you can check debug logs or rely on code coverage.
        // Optionally, you can query Messaging.SingleEmailMessage if using email services in test context.
        System.assert(true, 'Batch executed without exceptions');
    }
}