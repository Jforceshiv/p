/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-31-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class InsertLeadHandlerTest {
    
    @testSetup
    static void setupTestData(){
        School__c school = GenericMethodTest.createSchoolBySchoolName('UMASS');
        Program__c mBAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'UMASS-Global MBA');
        Batch__c mBABatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id,mBAProgram.Id);
    }

    @isTest
    static void testInsertLead_NewLead() {

        Batch__c batch = [SELECT Id, Name, Program__c, School__c FROM Batch__c LIMIT 1];
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Lead';
        newLead.Email = 'test@gmail.com';
        newLead.MobilePhone = '1234567890';
        newLead.Batch__c = batch.Id;
        newLead.Program__c = batch.Program__c;
        newLead.School__c = batch.School__c;
        newLead.LeadSource = 'Emeritus - Web';
        Test.startTest();
        Lead insertedLead = InsertLeadHandler.insertLead(newLead);
        Test.stopTest();
        System.assertNotEquals(insertedLead.Id, null, 'Lead should be inserted successfully');
    }

    @isTest
    static void testInsertLead_ExistingWebLead() {
        
        Batch__c batch = [SELECT Id, Name, Program__c, School__c FROM Batch__c LIMIT 1];
        Lead existingLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@gmail.com', '1234567890', 'Emeritus - Web', 'MBA', 'UMASS');
        existingLead.school__c = batch.School__c;
        existingLead.program__c = batch.Program__c;
        existingLead.batch__c = batch.Id;
        existingLead.Status = 'Reborn';
        update existingLead;

        Test.startTest();
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Lead';
        newLead.Email = 'test@gmail.com';
        newLead.MobilePhone = '1234567890';
        newLead.Batch__c = batch.Id;
        newLead.Program__c = batch.Program__c;
        newLead.School__c = batch.School__c;
        newLead.LeadSource = 'Emeritus - Web';
        Lead resultLead = InsertLeadHandler.insertLead(newLead);
        Test.stopTest();
        System.assertEquals(resultLead.Id, existingLead.Id, 'Existing lead should be returned');
    }

    @isTest
    static void testInsertLead_ExistingNonWebLead1() {
        
        
        Batch__c batch = [SELECT Id, Name, Program__c, School__c FROM Batch__c LIMIT 1];
        Lead existingLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@gmail.com', '1234567890', 'Web & Partner', 'MBA', 'UMASS');
        existingLead.school__c = batch.School__c;
        existingLead.program__c = batch.Program__c;
        existingLead.Batch__c = batch.Id;
        existingLead.Status = 'Dead on Arrival';
        // existingLead.Lead_Sub_Status__c = ''
        update existingLead;

        Test.startTest();
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Lead';
        newLead.Email = 'test@gmail.com';
        newLead.MobilePhone = '1234567890';
        newLead.Batch__c = batch.Id;
        newLead.Program__c = batch.Program__c;
        newLead.School__c = batch.School__c;
        newLead.LeadSource = 'Emeritus - Web';
        Lead resultLead = InsertLeadHandler.insertLead(newLead);
        Test.stopTest();
    }

    @isTest
    static void testInsertLead_ExistingNonWebLead2() {
        
        
        Batch__c batch = [SELECT Id, Name, Program__c, School__c FROM Batch__c LIMIT 1];
        Lead existingLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@gmail.com', '1234567890', 'Web & Partner', 'MBA', 'UMASS');
        existingLead.school__c = batch.School__c;
        existingLead.program__c = batch.Program__c;
        existingLead.Batch__c = batch.Id;
        existingLead.Status = 'Frozen';
        existingLead.Lead_Sub_Status__c = 'Relocation';
        update existingLead;

        Test.startTest();
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Lead';
        newLead.Email = 'test@gmail.com';
        newLead.MobilePhone = '1234567890';
        newLead.Batch__c = batch.Id;
        newLead.Program__c = batch.Program__c;
        newLead.School__c = batch.School__c;
        newLead.LeadSource = 'Emeritus - Web';
        Lead resultLead = InsertLeadHandler.insertLead(newLead);
        Test.stopTest();
    }
    
}