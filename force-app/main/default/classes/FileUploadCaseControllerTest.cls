/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 14-07-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class FileUploadCaseControllerTest {
   
    @TestSetup
    static void makeData(){

        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<Case> caseRecords = new List<Case>{
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Lead__c = objLead.Id,
                recordTypeId =ticket
            ),
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Marketing-Loan Query',
                Lead__c = objLead.Id,
                recordTypeId =ticket
            ),
            new Case( 
                Subject='Test',
                Status='New', 
                Lead_Category__c='Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Escalation_Level__c=3, 
                RecordTypeId=ticket, 
                Account=objAccount
            )
        };
        insert caseRecords;
    }

    @isTest
    static void unitTest1(){
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        FileUploadCaseController.uploadFile('doc1.pdf','Regarding Program',c.Id);
        Test.stopTest();

        // Assert that a ContentVersion was created for the file upload
        List<ContentVersion> uploadedFiles = [SELECT Id, Title, FirstPublishLocationId FROM ContentVersion WHERE Title = 'doc1.pdf' AND FirstPublishLocationId = :c.Id];
        System.assert(!uploadedFiles.isEmpty(), 'ContentVersion should be created for uploaded file');
        System.assertEquals(c.Id, uploadedFiles[0].FirstPublishLocationId, 'Uploaded file should be linked to the correct case');
    }
}