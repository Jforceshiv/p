/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-02-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class CreateCasePageControllerTest {

    @TestSetup
    static void makeData(){
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<Case> lstToInsert = new List<Case>();
        lstToInsert.add(new Case(Subject='Test', Status='New', Lead_Category__c='Need More Information',  Lead_Sub_Category__c = 'Regarding Program',Escalation_Level__c=0, RecordTypeId=ticket, Lead__c = objLead.Id, SuppliedEmail = objLead.Email));
        lstToInsert.add(new Case(Subject='Test', Status='Closed',Lead_Sub_Category__c='Regarding Program', Lead_Category__c='Need More Information', RecordTypeId=ticket, Account=acc, SuppliedEmail = acc.PersonEmail));
        lstToInsert.add(new Case(Subject='Test', Status='Closed',Lead_Sub_Category__c='Regarding Program', Lead_Category__c='Need More Information', RecordTypeId=ticket, Account=acc, SuppliedEmail = acc.PersonEmail));
        lstToInsert.add(new Case(Lead_Category__c = 'Need More Information', Lead_Sub_Category__c = 'Regarding Program',  Status = 'New',  Description = 'test',Subject = 'Product-test',  Lead__c = objLead.Id, recordTypeId =ticket, SuppliedEmail = objLead.Email));
        insert lstToInsert;
    }

    @isTest
    static void unitTest1() {
        CreateCasePageController controller = new CreateCasePageController();
        Case caseRecords = [SELECT Id ,CaseNumber, Subject ,Description ,Lead_Category__c, Lead_Sub_Category__c, CreatedDate, Status, Expected_Close_Date__c,ClosedDate,RecordType.Name FROM Case LIMIT 1];
        Test.startTest();
        controller.setCaseId(caseRecords.Id);
        Id returnedId = controller.getCaseId();
        Test.stopTest();
        System.assertEquals(caseRecords.Id, returnedId, 'Case Id should match');
    }

    @isTest
    static void unitTest2() {
        Case caseRecords = [SELECT Id ,CaseNumber, Subject ,Description ,Lead_Category__c, Lead_Sub_Category__c, CreatedDate, Status, Expected_Close_Date__c,ClosedDate,RecordType.Name FROM Case LIMIT 1];
        CreateCasePageController controller = new CreateCasePageController();
        controller.objComment = new CreateCasePageController.CaseCommentDetail();
        controller.objComment.comment='Test';
        controller.objComment.actionType='AddComment';
        Test.startTest();
        controller.setCaseId(caseRecords.Id);
        controller.addCaseComment();
        Test.stopTest();
        // Assert that a CaseComment was added
        List<CaseComment> comments = [SELECT Id, CommentBody FROM CaseComment WHERE CommentBody = 'Test'];
        System.assert(!comments.isEmpty(), 'CaseComment should be inserted');
        System.assertEquals('Test', comments[0].CommentBody, 'Comment body should match');
    }
    
    @isTest
    static void unitTest3() {
        CreateCasePageController controller = new CreateCasePageController();
        controller.objComment = new CreateCasePageController.CaseCommentDetail();
        controller.objComment.reasonForReOpen='Not happy with the resolution';
        Case c=[SELECT Id, Status FROM Case LIMIT 1];
        controller.setCaseId(c.Id);
        Test.startTest();
        controller.reopenTicket();
        controller.closeTicket();
        controller.escalateTicket();
        Test.stopTest();
        // Assert that the case status was updated
        Case updatedCase = [SELECT Id, Status FROM Case WHERE Id = :c.Id];
        System.assertEquals('Closed', updatedCase.Status, 'Case should be closed after closeTicket');
    }
}