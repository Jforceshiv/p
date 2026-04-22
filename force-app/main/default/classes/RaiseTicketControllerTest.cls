/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 26-02-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class RaiseTicketControllerTest {
    
    @TestSetup
    static void makeData(){
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'VIT Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;
    }

    @isTest
    static void unitTest1() {
        Test.startTest();
            List<Contact> conList = [SELECT Id, Name, AccountId, Email, MobilePhone, Account.School__c 
                                    FROM Contact 
                                    WHERE Account.IsPersonAccount = true AND
                                    (Email = 'test178@gmail.com' OR Account.School_Email_Id__c = 'test178@gmail.com') 
                                    LIMIT 1];

            RaiseTicketController obj = new RaiseTicketController();
            ApexPages.currentPage().getParameters().put('sid', conList[0].Account.School__c);
            System.debug('School Id=='+conList[0].Account.School__c);
            obj.initializePage();
            obj.caseWrapper.studentDetail = 'test178@gmail.com';
            obj.caseWrapper.subject = 'Test Subject';
            obj.caseWrapper.category = 'Others';
            obj.caseWrapper.subCategory = null;
            obj.caseWrapper.description = 'Test Description';
            obj.caseWrapper.otherCategory = 'Other Reason';
            obj.verifyStudent();
            obj.reSendOTP();
            obj.verifyOTP();
            obj.insertCase();

            // System.assertEquals('', obj.errorMsg, 'Error Message should be empty after successful case creation.');
        Test.stopTest();
    }

    @isTest
    static void unitTest2() {
        Test.startTest();
            List<Contact> conList = [SELECT Id, Name, AccountId, Email, MobilePhone, Account.School__c 
                                    FROM Contact 
                                    WHERE Account.IsPersonAccount = true AND
                                    (Email = 'test178@gmail.com' OR Account.School_Email_Id__c = 'test178@gmail.com') 
                                    LIMIT 1];

            RaiseTicketController obj = new RaiseTicketController();
            ApexPages.currentPage().getParameters().put('sid', conList[0].Account.School__c);
            System.debug('School Id=='+conList[0].Account.School__c);
            obj.initializePage();
            obj.getCategories();
            obj.categoryValue = 'Others';
            obj.getSubCategories();
            System.assertEquals(false, obj.isSubCategoryExist, 'isSubCategoryExist should be false for Others category.');
        Test.stopTest();
    }
 
}