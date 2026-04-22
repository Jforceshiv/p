/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
@isTest
private class FileProxyServiceTest {

    @TestSetup
    static void makeData(){
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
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
    static void testDownloadFileSuccess() {
        
        List<ContentVersion> cvList = [SELECT Id FROM ContentVersion LIMIT 1];

        // The system automatically creates a ContentDocument and links it to the ContentVersion.
        // We need the ContentVersion Id for the REST call.
        Id contentVersionId = cvList[0].Id;

        // --- 2. MOCK: Set up REST Context ---
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
        
        // Simulate the URL mapping: /services/apexrest/download/ContentVersionId
        request.requestURI = '/services/apexrest/download/' + contentVersionId;
        request.httpMethod = 'GET';
        RestContext.request = request;
        RestContext.response = response;

        // --- 3. EXECUTE: Call the service ---
        Test.startTest();
        FileProxyService.downloadFile();
        Test.stopTest();

        // --- 4. ASSERT: Verify the Results ---
        
        String expectedMimeType = 'application/pdf';
        String actualMimeType = response.headers.get('Content-Type');
        System.assertEquals(expectedMimeType, actualMimeType, 'Content-Type header is incorrect.');
    }
}