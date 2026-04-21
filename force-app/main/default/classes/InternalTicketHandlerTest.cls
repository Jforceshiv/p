/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-02-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class InternalTicketHandlerTest {
    
    @TestSetup
    static void makeData(){
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'VIT Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;

        objAccount.Application_Confirmation_Number__c = '9000000002';
        update objAccount;
    }

    @isTest
    static void unitTest1() {
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Test.startTest();
        InternalTicketHandler.StudentDetails studentDetails = InternalTicketHandler.fetchRecordDetails(lead.Id);
        Test.stopTest();
        System.assertNotEquals(null, studentDetails, 'Student details should not be null');
    }

    @isTest
    static void unitTest2() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        InternalTicketHandler.StudentDetails studentDetails = InternalTicketHandler.fetchRecordDetails(acc.Id);
        Map<String,Id> queueDetails = InternalTicketHandler.fetchQueues();
        String roName = InternalTicketHandler.fetchROName(UserInfo.getUserId());
        Test.stopTest();
        System.assertNotEquals(null, studentDetails, 'Student details should not be null');
        System.assertNotEquals(null, queueDetails, 'Queue details should not be null');
    }

    @isTest
    static void unitTest3() {
        Test.startTest();
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        Case c = new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Lead__c = lead.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test177@gmail.com'
            );

        String caseId =InternalTicketHandler.createCase(c);

        Map<String, Object> reqBody = new Map<String, Object>{
            'pathOnClient' => 'testfile.txt',
            'versionData' => EncodingUtil.base64Encode(Blob.valueOf('Test file content')),
            'title' => 'TEST_LINKED_ID'
        };
        Boolean isUploaded = InternalTicketHandler.uploadFiles(new List<Map<String, Object>>{reqBody}, caseId);
        String msg = InternalTicketHandler.addCaseTeam(caseId, UserInfo.getUserId());
        Test.stopTest();
        System.assertNotEquals(null, caseId, 'Case Id should not be null');
        System.assertEquals(true, isUploaded, 'File should be uploaded successfully');
        System.assertEquals('Success', msg, 'Case team should be added successfully');

    }
}