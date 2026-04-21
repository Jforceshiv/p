/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 20-11-2025
 * @last modified by  : @BK
**/
@isTest
private class CaseReplyHandlerTest {

    // Utility method to create test attachments
    private static Messaging.InboundEmail.BinaryAttachment createAttachment() {
        Messaging.InboundEmail.BinaryAttachment att = 
            new Messaging.InboundEmail.BinaryAttachment();
        att.body = Blob.valueOf('Test file content');
        att.fileName = 'testAttachment.txt';
        return att;
    }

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
    }

    @isTest
    static void testInboundEmailWithMatchingCase() {
        
        Case c = [SELECT Id, CaseNumber, Status, Internal_Comments__c 
                  FROM Case LIMIT 1];

        // 2. Build Inbound Email with CaseNumber in subject
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.subject = 'Regarding your case ' + c.CaseNumber;
        email.plainTextBody = 
            'Hello Team,\nIssue resolved.\n\nOn Wed, something wrote: old history';
        email.fromAddress = 'hod@test.com';
        email.toAddresses = new String[] {'support@test.com'};
        email.ccAddresses = new String[] {'cc1@test.com', 'cc2@test.com'};
        email.binaryAttachments = new Messaging.InboundEmail.BinaryAttachment[]{
            createAttachment()
        };

        // 3. Envelope
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        env.fromAddress = 'hod@test.com';

        // 4. Invoke handler
        CaseReplyHandler handler = new CaseReplyHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);

        System.assertEquals(true, result.success, 'Handler should succeed');

        // 5. Validate Case update
        Case updated = [SELECT Id, Status, Internal_Comments__c 
                        FROM Case WHERE Id = :c.Id LIMIT 1];

        System.assertEquals('University Response Received', updated.Status, 
            'Case status should be updated');
        System.assert(updated.Internal_Comments__c.contains('Issue resolved'),
            'Latest reply should be stored without old history');
        System.assert(!updated.Internal_Comments__c.contains('On Wed'),
            'Old email history should be removed');

        // 6. Validate EmailMessage record
        EmailMessage em = [
            SELECT Id, Incoming, FromAddress, ToAddress, CcAddress, Subject 
            FROM EmailMessage 
            WHERE ParentId = :c.Id 
            LIMIT 1
        ];

        System.assertEquals(true, em.Incoming, 'EmailMessage should be marked as Incoming');
        System.assertEquals('hod@test.com', em.FromAddress, 'FromAddress should match');
        System.assert(em.Subject.contains(c.CaseNumber), 'Subject should contain Case Number');

        // 7. Validate attachment creation
        List<Attachment> links = [
            SELECT Id, ParentId 
            FROM Attachment 
            WHERE ParentId = :c.Id
        ];
        System.assert(links.size() > 0, 'Attachments should be linked to case');
    }


    @isTest
    static void testInboundEmailNoCaseFound() {
        // 1. No Case created

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        email.subject = 'No valid case number';
        email.plainTextBody = 'Hello test';
        email.fromAddress = 'abc@test.com';

        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        env.fromAddress = 'abc@test.com';

        CaseReplyHandler handler = new CaseReplyHandler();
        Messaging.InboundEmailResult result = handler.handleInboundEmail(email, env);

        System.assertEquals(true, result.success, 
            'Handler should succeed even if no case is found');

        // Ensure no EmailMessage created
        System.assertEquals(0, 
            [SELECT COUNT() FROM EmailMessage], 
            'No EmailMessage should be created when case is not found');
    }


    @isTest
    static void testExtractLatestReply() {
        String body = 
            'Hello Team,\nIssue resolved.\n\n' +
            'On Wed, someone wrote:\n' +
            '> old reply\n' +
            'From: old@test.com\n';

        String result = CaseReplyHandler.extractLatestReply(body);

        System.assertEquals('Hello Team,\nIssue resolved.', result,
            'Method should remove old email history');
    }
}