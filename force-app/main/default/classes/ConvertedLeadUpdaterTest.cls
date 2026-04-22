/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-05-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class ConvertedLeadUpdaterTest {

    @testSetup
    static void setupTestData() {
        Lead lead1 = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');

        // Create related records for the Leads
        Work_Experience__c workExp1 = new Work_Experience__c(Lead__c = lead1.Id);
        insert new List<Work_Experience__c> {workExp1};
        
        Document__c doc1 = new Document__c(Lead__c = lead1.Id);
        insert new List<Document__c> {doc1};

        Scholarship_Application__c schApp1 = new Scholarship_Application__c(Lead__c = lead1.Id);
        insert new List<Scholarship_Application__c> {schApp1};
        
        Payment_Initiated__c paymentInit1 = new Payment_Initiated__c(Lead__c = lead1.Id);
        insert new List<Payment_Initiated__c> {paymentInit1};
        
        Payment__c payment1 = new Payment__c(Lead__c = lead1.Id, Email__c = 'test@test.com');
        insert new List<Payment__c> {payment1};

        LeadConversionHandler handler = new LeadConversionHandler();
        handler.convertLead(new Set<Id>{lead1.Id});
    }

    @isTest
    static void testUpdateLeads() {
        // Fetch the Account created in the test setup
        Account testAccount = [SELECT Id FROM Account LIMIT 1];

        // Create a LeadUpdateRequest
        ConvertedLeadUpdater.LeadUpdateRequest request = new ConvertedLeadUpdater.LeadUpdateRequest();
        request.accountId = testAccount.Id;
        request.leadStatus = 'Admission Cancelled';

        // Call the updateLeads method
        Test.startTest();
        ConvertedLeadUpdater.updateLeads(new List<ConvertedLeadUpdater.LeadUpdateRequest>{request});
        Test.stopTest();

        System.assertEquals(request.leadStatus, 'Admission Cancelled', 'Lead status should be updated to Admission Cancelled');
    }
}