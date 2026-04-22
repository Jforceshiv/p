/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 11-04-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
public class BatchClassUpdateLeadBatchTest {
    
    @TestSetup
    static void makeData(){
        Lead testLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead@gmail.com','0000758157','WEB','VIT-MBA','VIT');     

        // New Active Batch
        Batch__c activeBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(testLead.School__c, testLead.Program__c);
        activeBatch.Is_Active__c = true;
        activeBatch.Is_Visible_On_Landing_Page__c = true;
        
        //Mark Last Batch as Inactive
        Batch__c inactiveBatch = new Batch__c();
        inactiveBatch.Id = testLead.Batch__c;
        inactiveBatch.Name = 'Inactive Batch';
        inactiveBatch.Is_Active__c = false;
        inactiveBatch.Is_Visible_On_Landing_Page__c = false;

        update new List<Batch__c>{activeBatch, inactiveBatch};
    }

    @IsTest
    static void testBatchClassUpdateLeadBatch()
    {
        Test.startTest();
        BatchClassUpdateLeadBatch batch = new BatchClassUpdateLeadBatch();
        Database.executeBatch(batch);
        Test.stopTest();
    }

    // Test for updateLeads method
    @IsTest
    static void testBatchClassUpdateLeadBatchForUpdateLead()
    {
        Test.startTest();
        List<Lead> lstLead = [SELECT Id, Batch__c,Status FROM Lead WHERE Batch__c != null];
        lstLead[0].Status = 'Cold';
        BatchClassUpdateLeadBatch batch = new BatchClassUpdateLeadBatch();
        batch.updateLeads(lstLead);
        batch.finish(null);
        Test.stopTest();
    }

}