@isTest
public class ChangeRequestTriggerHandlerTest {
    
    @testSetup
    static void setupData() {
        // Create a test Account to link to the Change Requests
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c='00000001';
        update objAccount;
    }

    @isTest
    static void testInsertApproved() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        
        // Directly inserting a record with 'Approved' status to cover handleAfterInsert
        Change_Request__c crInsert = new Change_Request__c(
            Account__c = acc.Id,
            Type_of_Request__c = 'Specialisation Change - VIT',
            Status__c = 'Approved',
            New_Program_Specialisation__c = 'Finance'
        );
        insert crInsert;
        
        Test.stopTest();
    }

    @isTest
    static void testUpdateToApproved() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        // Insert a record with 'New' status first
        Change_Request__c crUpdate = new Change_Request__c(
            Account__c = acc.Id,
            Type_of_Request__c = 'Specialisation Change - VIT',
            Status__c = 'New',
            New_Program_Specialisation__c = 'HR'
        );
        insert crUpdate;
        
        Test.startTest();
        
        // Update the status to 'Approved' to cover handleAfterUpdate
        crUpdate.Status__c = 'Approved';
        update crUpdate;
        
        Test.stopTest();
    }

    @isTest
    static void testNegativeScenarios() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        
        // Insert with a different Type_of_Request__c
        Change_Request__c crDiffType = new Change_Request__c(
            Account__c = acc.Id,
            Type_of_Request__c = 'Other Change',
            Status__c = 'Approved',
            New_Program_Specialisation__c = 'Operations'
        );
        insert crDiffType;
        
        // Insert with a blank New_Program_Specialisation__c
        Change_Request__c crBlankSpec = new Change_Request__c(
            Account__c = acc.Id,
            Type_of_Request__c = 'Specialisation Change - VIT',
            Status__c = 'Approved',
            New_Program_Specialisation__c = ''
        );
        insert crBlankSpec;
        
        // Insert with a non-Approved status, then update to another non-Approved status
        Change_Request__c crNotApproved = new Change_Request__c(
            Account__c = acc.Id,
            Type_of_Request__c = 'Specialisation Change - VIT',
            Status__c = 'New',
            New_Program_Specialisation__c = 'IT'
        );
        insert crNotApproved;
        
        crNotApproved.Status__c = 'Disapproved';
        update crNotApproved;
        
        Test.stopTest();
    }
}