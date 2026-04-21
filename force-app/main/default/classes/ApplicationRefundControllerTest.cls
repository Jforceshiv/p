/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 26-06-2025
 * @last modified by  : @BK
**/
@isTest
public class ApplicationRefundControllerTest {
    @testSetup
    static void setup() {

        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');

        // Create Refund Payment
        Refund_Payment__c refund = new Refund_Payment__c(
            Account__c = acc.Id,
            Refund_Status__c = 'Application Send to Student',
            Refund_Request_Date__c = Date.today(),
            CreatedDate = System.now(),
            Type_of_Refund__c = 'Admission Cancelled',
            Refund_Amount__c = 1000,
            Deduction__c = 100,
            Account_Holder_name__c = 'Test Holder',
            Relationship__c = 'Self',
            Type_Of_Account__c = 'Savings',
            IFSC_Code__c = 'TEST0001',
            MICR_Code__c = '123456',
            Account_Number__c = '1234567890',
            Name_of_the_Bank__c = 'Test Bank',
            Bank_Location__c = 'Test Branch',
            Cancelled_Cheque_Upload_URL__c = 'http://test.com/cheque.pdf'
        );
        insert refund;
    }

    @isTest
    static void testControllerWithValidRefundId() {
        Refund_Payment__c refund = [SELECT Id FROM Refund_Payment__c LIMIT 1];
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', refund.Id);
        ApplicationRefundController controller = new ApplicationRefundController();

        // Should populate refundDetails and neftDetails
        System.assertNotEquals(null, controller.refundDetails, 'Refund details should not be null');
        System.assertNotEquals(null, controller.neftDetails, 'NEFT details should not be null');
        Test.stopTest();
    }

    @isTest
    static void testUpdateNEFTDetails_Success() {
        Refund_Payment__c refund = [SELECT Id FROM Refund_Payment__c LIMIT 1];
        ApexPages.currentPage().getParameters().put('id', refund.Id);
        ApplicationRefundController controller = new ApplicationRefundController();

        // Set valid NEFT details
        controller.neftDetails.nameOfAccountHolder = 'Test Holder';
        controller.neftDetails.typeOfRelationship = 'Self';
        controller.neftDetails.typeOfAccount = 'Savings';
        controller.neftDetails.iFSCCode = 'TEST0001';
        controller.neftDetails.mICRCode = '123456';
        controller.neftDetails.accountNumber = '1234567890';
        controller.neftDetails.accountNumberConfirm = '1234567890';
        controller.neftDetails.nameOfTheBank = 'Test Bank';
        controller.neftDetails.bankBranch = 'Test Branch';
        controller.neftDetails.cancelChequeDocument = 'http://test.com/cheque.pdf';

        Test.startTest();
        controller.updateNEFTDetails();
        Test.stopTest();

        // Verify update
        Refund_Payment__c updated = [SELECT Refund_Status__c, Refund_Method__c FROM Refund_Payment__c WHERE Id = :refund.Id];
        System.assertEquals('Refund form Submitted', updated.Refund_Status__c, 'Refund status should be updated');
        System.assertEquals('NEFT', updated.Refund_Method__c, 'Refund method should be NEFT');
    }

    @isTest
    static void testUpdateNEFTDetails_ValidationFails() {
        Refund_Payment__c refund = [SELECT Id FROM Refund_Payment__c LIMIT 1];
        ApexPages.currentPage().getParameters().put('id', refund.Id);
        ApplicationRefundController controller = new ApplicationRefundController();

        // Leave NEFT details blank to trigger validation error
        controller.neftDetails = new ApplicationRefundController.NEFTDetails();

        Test.startTest();
        controller.updateNEFTDetails();
        Test.stopTest();

        System.assertNotEquals('', controller.errorMessage, 'Error message should be set when validation fails');
    }

    @isTest
    static void testConversionService() {
        ApplicationRefundController controller = new ApplicationRefundController();
        Date d = Date.newInstance(2024, 6, 19);
        String formatted = controller.conversionService(d);
        System.assert(formatted.contains('2024'), 'Formatted date should contain the year 2024');
    }
}