/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 19-11-2025
 * @last modified by  : @BK
**/
@isTest
public class CaseEmailSenderTest {

    @TestSetup
    static void setup() {
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'VIT Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
            school.Case_Support_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;

        List<Contact> lstCT = [SELECT id FROM Contact WHERE AccountId = :objAccount.Id LIMIT 1];

        insert new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                ContactId = lstCT[0].Id,
                IsStudent__c = true,
                AccountId = objAccount.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test177@gmail.com'
            );


        List<Program__c> programList = [SELECT Id, HOD_Email__c FROM Program__c WHERE Id = :objAccount.Program__c LIMIT 1];
        programList[0].HOD_Email__c = 'hod@test.in';
        update programList;
    }

    @IsTest
    static void testSendEmailSuccess() {
        // Fetch the case
        Case testCase = [
            SELECT Id, Account.Program__r.HOD_Email__c, Account.School__r.Name
            FROM Case LIMIT 1
        ];

        Test.startTest();
        Boolean result = CaseEmailSender.sendEmail(testCase.Id, 'Test body', 'test@gmail.com', System.today().addDays(5));
        Test.stopTest();

        System.assertEquals(true, result, 'Email should be sent successfully');

        // Validate Case Status Update
        Case updated = [SELECT Status FROM Case WHERE Id = :testCase.Id LIMIT 1];
        System.assertEquals('Sent to University', updated.Status, 'Case status should be updated to Sent to University');

        // Validate EmailMessage Created
        EmailMessage em = [
            SELECT Id, Subject, TextBody, ToAddress, CcAddress
            FROM EmailMessage
            WHERE ParentId = :testCase.Id
            LIMIT 1
        ];

        System.assert(em.Subject.contains('Product-test'), 'Subject should match Case');
        System.assert(em.ToAddress.contains('hod@test.in'), 'HOD Email should be present');
        System.assertNotEquals(null, em.CcAddress, 'CC should not be empty');
    }

    @IsTest
    static void testMissingHodEmailThrowsError() {
        // Remove HOD Email
        List<Program__c> ps = [SELECT Id, HOD_Email__c FROM Program__c];
        for (Program__c p : ps) {
            p.HOD_Email__c = null;
        }
        update ps;

        Case c = [SELECT Id FROM Case LIMIT 1];

        try {
            Test.startTest();
            CaseEmailSender.sendEmail(c.Id, 'Test body', 'test@gmail.com', System.today().addDays(5));
            Test.stopTest();
            System.assert(false, 'Should have thrown an AuraHandledException');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Script-thrown exception'), 'Expected HOD Email not found exception');
        }
    }

    @IsTest
    static void testMissingBodyThrowsError() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        try {
            Test.startTest();
            CaseEmailSender.sendEmail(c.Id, '', 'test@gmail.com', System.today().addDays(5));
            Test.stopTest();
            System.assert(false, 'Should have thrown missing body exception');
        } catch (AuraHandledException e) {
            System.debug('Error Message: ' + e.getMessage());
            System.assert(e.getMessage().contains('Script-thrown exception'), 'Expected missing body exception');
        }
    }

    @IsTest
    static void testFetchCaseDetails() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Case objC = CaseEmailSender.getCaseDetail(c.Id);
        Test.stopTest();
        System.assertEquals(c.Id, objC.Id, 'Fetched Case ID should match');
        
    }
}