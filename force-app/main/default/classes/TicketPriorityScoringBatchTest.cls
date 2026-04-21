/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class TicketPriorityScoringBatchTest {
    @testSetup
    static void setupData() {
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'VIT Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
            school.Case_Support_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;

        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        insert new Case(
                Student_Category__c = 'Quiz',
                Student_Sub_Category__c = 'Error in Quiz',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                AccountId = objAccount.Id,
                recordTypeId = ticket,
                Expected_Close_Date__c = System.today(),
                SuppliedEmail = 'test177@gmail.com',
                Priority_Score__c = 0
            );
    }

    @isTest
    static void testScheduler() {
        Test.startTest();
            Database.executeBatch(new TicketPriorityScoringBatch(), 5);
        Test.stopTest();
    }
}