/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 18-07-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class CaseRelatedActivityControllerTest {
    @TestSetup
    static void makeData(){

        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c WHERE Name = 'VIT' LIMIT 1];
        schoolLst[0].Case_Record_Type__c = 'VIT Case';
        schoolLst[0].Student_Communication_Email__c = 'admissions@vitonline.in';
        update schoolLst;

        List<Case> lstToInsert = new List<Case>();
        Case c1 = new Case(Subject='Test', Status='New', Lead_Category__c='Need More Information',  Lead_Sub_Category__c = 'Regarding Program',Escalation_Level__c=0, RecordTypeId=ticket, Lead__c = objLead.Id);
        lstToInsert.add(c1);
        Case c2 = new Case(Subject='Test', Status='Closed', Lead_Sub_Category__c='Regarding Program', Lead_Category__c='Need More Information', RecordTypeId=ticket, Account=acc);
        lstToInsert.add(c2);
        Case c3 = new Case(Subject='Test', Status='Closed', Lead_Sub_Category__c='Regarding Program', Lead_Category__c='Need More Information', RecordTypeId=ticket, Account=acc);
        lstToInsert.add(c3);
        Case c4 = new Case(Lead_Category__c = 'Need More Information', Lead_Sub_Category__c = 'Regarding Program',  Status = 'New',  Description = 'test',Subject = 'Product-test',  Lead__c = objLead.Id, recordTypeId =ticket );
        lstToInsert.add(c4);
        insert lstToInsert;

        CaseComment cc = new CaseComment(CommentBody='Test', ParentId=lstToInsert[0].Id);
        insert cc;

        ContentVersion cvf = new ContentVersion(Title='Doc1', FirstPublishLocationId=c1.Id, PathOnClient='Doc1.pdf', VersionData=Blob.valueOf('Test Content Version Data'));
        insert cvf;
        
        ContentDistribution newDist = new ContentDistribution();
        newDist.ContentVersionId = cvf.id;
        newDist.Name = cvf.Title;
        newDist.PreferencesNotifyOnVisit = false;
        newDist.PreferencesAllowViewInBrowser = true;
        newDist.PreferencesAllowOriginalDownload=true;
        insert newDist;
    }

    @isTest
    static void unitTest1(){
        CaseRelatedActivityController controller = new CaseRelatedActivityController();
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Case c = [SELECT Id, Status, Lead_Category__c, Lead_Sub_Category__c, Lead__c, recordTypeId FROM Case WHERE Lead__c=:lead.Id LIMIT 1];
        Test.startTest();
        Id beforeSet = controller.getCaseId();
        controller.setCaseId(c.Id);
        Id afterSet = controller.getCaseId();
        Test.stopTest();
        System.assertEquals(c.Id, afterSet, 'After setCaseId, getCaseId should return the correct Id');
        System.assert(beforeSet == null || beforeSet != c.Id, 'Before setCaseId, getCaseId should not return the test case Id');
    }

    @isTest
    static void unitTest2(){
        CaseRelatedActivityController controller = new CaseRelatedActivityController();
        Test.startTest();
        Id caseId = controller.getCaseId();
        Test.stopTest();
        System.assertEquals(null, caseId, 'getCaseId should return null if not set');
    }
}