/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 11-12-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class TicketPriorityScoringHandlerTest {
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

        insert new Ticket_Priority_Calendar__c(
            RecordTypeId = Schema.SObjectType.Ticket_Priority_Calendar__c.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId(),
            Category__c = 'Quiz',
            Sub_Category__c = 'Error in Quiz',
            Cycle_Weight__c = 100,
            Start_Date__c = Date.today().addDays(-1),
            End_Date__c = Date.today().addDays(10)
        );
    }

    @isTest
    static void testNewCaseTicketPriorityScoringInsert() {
        List<Account> accounts = [SELECT Id FROM Account LIMIT 1];
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        Test.startTest();
            List<Case> caseList = new List<Case>{
                new Case(
                    Student_Category__c = 'Quiz',
                    Student_Sub_Category__c = 'Error in Quiz',
                    Status = 'New',
                    Description = 'test',
                    Subject = 'Product-test',
                    AccountId = accounts[0].Id,
                    recordTypeId = ticket,
                    Expected_Close_Date__c = System.today().addDays(2),
                    SuppliedEmail = 'test177@gmail.com',
                    Priority_Score__c = 0
                ),
                new Case(
                    Student_Category__c = 'Quiz',
                    Student_Sub_Category__c = 'Extension request For Quiz',
                    Status = 'New',
                    Description = 'test',
                    Subject = 'Product-test',
                    AccountId = accounts[0].Id,
                    recordTypeId = ticket,
                    Expected_Close_Date__c = System.today(),
                    SuppliedEmail = 'test177@gmail.com',
                    Priority_Score__c = 0
                )
            };
            insert caseList;
            System.assertNotEquals(null, caseList[0].Priority_Score__c, 'Priority_Score__c should be set on insert');
        Test.stopTest();
    }

    @isTest
    static void testNewCaseTicketPriorityScoringUpdate() {
        List<Account> accounts = [SELECT Id FROM Account LIMIT 1];
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        Test.startTest();
            Case c = new Case(
                    Student_Category__c = 'Quiz',
                    Student_Sub_Category__c = 'Error in Quiz',
                    Status = 'New',
                    Description = 'test',
                    Subject = 'Product-test',
                    AccountId = accounts[0].Id,
                    recordTypeId = ticket,
                    Expected_Close_Date__c = System.today(),
                    SuppliedEmail = 'test177@gmail.com',
                    Priority_Score__c = 0,
                    Priority = 'Low'
                );
            insert c;

            c.Expected_Close_Date__c = System.today().addDays(-5);
            update c;
            System.assertNotEquals(null, c.Priority_Score__c, 'Priority_Score__c should be set on update');
        Test.stopTest();
    }
}