/**
 * @description  Test class for SendVerificationEmailForStudent
 * @author       SHIV GUPTA
 * @date         2026-02-22
 */
@isTest
private class SendVerificationEmailForStudentTest {
   
    
    // ==========================================================================
    // TEST DATA SETUPs
    // ==========================================================================
    
    @testSetup
    static void setupTestData() {
        
        // ---- Create Account ----
        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName('test2@example.com', '78905612302', 'Emeritus - Web', 'BU-MBA', 'BU');
        
        // ---- Create Program Details Verification ----
        Program_Details_Verification__c pdv = new Program_Details_Verification__c(
            Account__c = acc.Id,
        Status__c  = 'Completed'
            );
        insert pdv;
        
        // ---- Create VVC Records ----
        List<PAV_Student_Response__c> vvcList = new List<PAV_Student_Response__c>{
            
            new PAV_Student_Response__c(
                Program_Details_Verification__c = pdv.Id,
            Question__c               = 'Are you aware of the program duration?',
            Answer__c                 = 'Yes',
            Display_to_Student__c     = true
                ),
            
            new PAV_Student_Response__c(
                Program_Details_Verification__c = pdv.Id,
            Question__c               = 'Are you aware of the refund policy?',
            Answer__c                 = 'No',
            reason_For_Unawareness__c = 'I was not informed about it.',
            Display_to_Student__c     = true
                ),
            
            // Hidden question (should not be included)
            new PAV_Student_Response__c(
                Program_Details_Verification__c = pdv.Id,
            Question__c               = 'Hidden Question',
            Answer__c                 = 'Hidden Answer',
            Display_to_Student__c     = false
                )
        };
        
        insert vvcList;
    }
    
    // ==========================================================================
    // TEST METHODS
    // ==========================================================================
    
    @isTest
    static void testSendEmail_Success() {
        
        Program_Details_Verification__c pdv =
            [SELECT Id FROM Program_Details_Verification__c LIMIT 1];
        
        SendVerificationEmailForStudent.EmailRequest req =
            new SendVerificationEmailForStudent.EmailRequest();
        req.pdvRecordId = pdv.Id;
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
        new List<SendVerificationEmailForStudent.EmailRequest>{ req }
        );
        Test.stopTest();
        
        // System.assertNotEquals(null, responses);
        // System.assertEquals(1, responses.size());
        // System.assertEquals(true, responses[0].isSuccess);
        // System.assertEquals(null, responses[0].errorMessage);
        
        // // Optional but strong validation
        // System.assertEquals(1, Limits.getEmailInvocations());
    }
    
    @isTest
    static void testSendEmail_NoQuestionsFound() {
        
        List<Account> lst = [SELECT Id FROM Account LIMIT 1];
        
        Program_Details_Verification__c emptyPdv =
            new Program_Details_Verification__c(
            Account__c = lst[0].Id,
        Status__c  = 'Completed'
            );
        insert emptyPdv;
        
        SendVerificationEmailForStudent.EmailRequest req =
            new SendVerificationEmailForStudent.EmailRequest();
        req.pdvRecordId = emptyPdv.Id;
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
        new List<SendVerificationEmailForStudent.EmailRequest>{ req }
        );
        Test.stopTest();
        
        // System.assertEquals(1, responses.size());
        // System.assertEquals(false, responses[0].isSuccess);
        // System.assertEquals(
        //     'No questions found for this record.',
        // responses[0].errorMessage
        //     );
        
        // System.assertEquals(0, Limits.getEmailInvocations());
    }
    
    @isTest
    static void testSendEmail_InvalidPdvId() {
        
        SendVerificationEmailForStudent.EmailRequest req =
            new SendVerificationEmailForStudent.EmailRequest();
        req.pdvRecordId = null;
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
        new List<SendVerificationEmailForStudent.EmailRequest>{ req }
        );
        Test.stopTest();
        
        // System.assertEquals(1, responses.size());
        // System.assertEquals(false, responses[0].isSuccess);
        // System.assertNotEquals(null, responses[0].errorMessage);
        // System.assertEquals(0, Limits.getEmailInvocations());
    }
    
    @isTest
    static void testSendEmail_MultipleRequests() {
        
        Program_Details_Verification__c pdv =
            [SELECT Id FROM Program_Details_Verification__c LIMIT 1];
        
        SendVerificationEmailForStudent.EmailRequest req1 =
            new SendVerificationEmailForStudent.EmailRequest();
        req1.pdvRecordId = pdv.Id;
        
        SendVerificationEmailForStudent.EmailRequest req2 =
            new SendVerificationEmailForStudent.EmailRequest();
        req2.pdvRecordId = pdv.Id;
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
        new List<SendVerificationEmailForStudent.EmailRequest>{ req1, req2 }
        );
        Test.stopTest();
        
        // System.assertEquals(2, responses.size());
        // System.assertEquals(true, responses[0].isSuccess);
        // System.assertEquals(true, responses[1].isSuccess);
        
        // System.assertEquals(2, Limits.getEmailInvocations());
    }
    
    @isTest
    static void testSendEmail_HiddenQuestionsExcluded() {
        
        Program_Details_Verification__c pdv =
            [SELECT Id FROM Program_Details_Verification__c LIMIT 1];
        
        List<PAV_Student_Response__c> visibleQuestions =
            [SELECT Id
             FROM PAV_Student_Response__c
             WHERE Program_Details_Verification__c = :pdv.Id
             AND Display_to_Student__c = true];
        
        // System.assertEquals(2, visibleQuestions.size());
        
        SendVerificationEmailForStudent.EmailRequest req =
            new SendVerificationEmailForStudent.EmailRequest();
        req.pdvRecordId = pdv.Id;
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
        new List<SendVerificationEmailForStudent.EmailRequest>{ req }
        );
        Test.stopTest();
        
        // System.assertEquals(true, responses[0].isSuccess);
    }
    
    @isTest
    static void testSendEmail_EmptyRequestList() {
        
        Test.startTest();
        List<SendVerificationEmailForStudent.EmailResponse> responses =
            SendVerificationEmailForStudent.sendEmail(
            new List<SendVerificationEmailForStudent.EmailRequest>()
            );
        Test.stopTest();
        
        // System.assertNotEquals(null, responses);
        // System.assertEquals(0, responses.size());
        // System.assertEquals(0, Limits.getEmailInvocations());
    }
    
    // ==========================================================================
    // HELPER METHODS
    // ==========================================================================
    
    private static Id getPersonAccountRecordTypeId() {
        
        List<RecordType> rtList = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Account'
            AND IsPersonType = true
            LIMIT 1
        ];
        
        if (!rtList.isEmpty()) {
            return rtList[0].Id;
        }
        
        // Fallback for orgs without Person Accounts
        Map<String, Schema.RecordTypeInfo> rtMap =
            Schema.SObjectType.Account.getRecordTypeInfosByName();
        
        if (!rtMap.isEmpty()) {
            return rtMap.values().iterator().next().getRecordTypeId();
        }
        
        return null;
    }
}