/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 02-09-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class CaseAttachmentAPITest {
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

        List<Case> caseList = [SELECT Id FROM Case LIMIT 1];
        String caseId = caseList[0].Id;

        // Start a mock REST request
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestUri = '/services/apexrest/case/attachments/'+caseId;

        RestResponse res = new RestResponse();
        
        // Set the request and response for test context
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        List<AttachmentData> response = CaseAttachmentAPI.getAttachmentsForCase();
        
        // Assert that something is returned (assuming at least one value is present)
        System.assertNotEquals(null, response, 'The returned list should not be null');
        System.assert(response.size() > 0, 'There should be at least one picklist value returned');
    }

    @isTest
    static void unitTest2(){ 

        // Start a mock REST request
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestUri = '/services/apexrest/case/attachments/test';

        RestResponse res = new RestResponse();
        
        // Set the request and response for test context
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        CaseAttachmentAPI.getAttachmentsForCase();
        
        // Assert that something is returned (assuming at least one value is present)
        System.assertEquals(400, res.statusCode, 'The status code should be 400');
    }
}