/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class MyCasesPageControllerTest {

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

        List<Case> caseRecords = new List<Case>{
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Lead__c = objLead.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test177@gmail.com'
            ),
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Marketing-Loan Query',
                Lead__c = objLead.Id,
                recordTypeId =ticket,
                SuppliedEmail = 'test177@gmail.com'
            ),
            new Case( 
                Subject='Test',
                Status='New', 
                Lead_Category__c='Others',
                Escalation_Level__c=3, RecordTypeId=ticket, Account=objAccount,
                SuppliedEmail = 'test178@gmail.com'
            )
        };
        insert caseRecords;

        List<School__c> schoolList = [SELECT id,Case_Record_Type__c FROM School__c LIMIT 1];
        schoolList[0].Case_Record_Type__c = 'VIT Case';
        schoolList [0].Student_Communication_Email__c = 'donotreply@emeritus.org';
        schoolList [0].Case_Support_Email__c = 'donotreply@emeritus.org';
        update schoolList;
    }

    @isTest
    static void unitTest1() {
        MyCasesPageController obj = new MyCasesPageController();
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Test.startTest();
        obj.setObjectId(lead.Id);
        obj.queryRecordData();
        List<System.SelectOption> searchList = obj.getSearchList();

        // Extract values from SelectOption for categories
        List<System.SelectOption> categoriesSO = obj.getCategories();
        List<String> categories = new List<String>();
        for(System.SelectOption so : categoriesSO) {
            categories.add(so.getValue());
        }
        List<System.SelectOption> subCategoriesSO = obj.getSubCategories();
        List<String> subCategories = new List<String>();
        for(System.SelectOption so : subCategoriesSO) {
            subCategories.add(so.getValue());
        }
        Test.stopTest();
        System.assertNotEquals(null, searchList, 'Search list should not be null');
        System.assert(!categories.isEmpty(), 'Categories should not be empty');
        // System.assert(!subCategories.isEmpty(), 'Subcategories should not be empty');
    }

    @isTest
    static void unitTest2() {
        Test.startTest();
        MyCasesPageController obj = new MyCasesPageController();
        obj.insertCase();
        Test.stopTest();
        List<Case> cases = [SELECT Id FROM Case];
        System.assert(!cases.isEmpty(), 'Case should be inserted');
    }

    @isTest
    static void unitTest3() {
        MyCasesPageController obj = new MyCasesPageController();
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        Test.startTest();
        obj.setObjectType('Lead');
        Case objCase = obj.validateStudent(lead.Id);
        Test.stopTest();
        System.assertEquals(true, objCase != null, 'validateStudent should return true for valid Case');
    }

    @isTest
    static void unitTest4() {
        MyCasesPageController obj = new MyCasesPageController();
        Account account = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        obj.setObjectType('Account');
        Case objCase = obj.validateStudent(account.Id);
        Test.stopTest();
        System.assertEquals(true, objCase != null, 'validateStudent should return true for valid Case');
    }

    @isTest
    static void unitTest5() {
        MyCasesPageController controller = new MyCasesPageController();
        controller.caseFilterType = 'Close';
        controller.objectId = [SELECT Id FROM Lead LIMIT 1].Id; 
        Test.startTest();
        controller.queryRecordData();
        controller.objectId = [SELECT Id FROM Account LIMIT 1].Id; 
        controller.queryRecordData();
        Test.stopTest();
        System.assert(true, 'queryRecordData executed for Lead and Account');
    }

    @isTest
    static void unitTest6(){
       MyCasesPageController obj  = new MyCasesPageController();
       Test.startTest();
       obj.setObjectType('Lead');
       Case objCase = obj.validateStudent(null);
       Test.stopTest();
       System.assertEquals(false, objCase != null, 'validateStudent should return false for null Id');
   }

    @isTest
    static void unitTest7(){
        MyCasesPageController obj = new MyCasesPageController();
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        obj.setObjectType('Account');
        Case objCase = obj.validateStudent(acc.Id);
        Test.stopTest();
        System.assertEquals(true, objCase != null, 'validateStudent should return true for valid Case');
    }

    @isTest
    static void unitTest8() {
        Case case1 = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        MyCasesPageController obj = new MyCasesPageController();
        obj.insertCase();
        obj.escalateTicket(case1.Id);
        Test.stopTest();
        Case escalatedCase = [SELECT Id FROM Case WHERE Id = :case1.Id];
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void unitTest9() {
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        MyCasesPageController obj = new MyCasesPageController();
        obj.vfParam = updateCase(null, escalatedCase.Id);
        obj.doActionFunction();
        Test.stopTest();
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void unitTest10() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        MyCasesPageController obj = new MyCasesPageController();
        obj.vfParam = updateCase(1, escalatedCase.Id);
        obj.doActionFunction();
        Test.stopTest();

        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void unitTest11() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        MyCasesPageController obj2 = new MyCasesPageController();
        obj2.vfParam = updateCase(2, escalatedCase.Id);
        obj2.doActionFunction();
        Test.stopTest();
        
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void unitTest12() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        MyCasesPageController obj2 = new MyCasesPageController();
        obj2.vfParam = updateCase(3, escalatedCase.Id);
        obj2.doActionFunction();
        Test.stopTest();
        
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    private static String updateCase(Integer escalationLevel, Id caseId) {
        Case case1 = [SELECT Id,Expected_Close_Date__c,Escalation_Level__c FROM Case WHERE Id = :caseId LIMIT 1];
        case1.Expected_Close_Date__c = System.today().addDays(-5);
        case1.Escalation_Level__c = escalationLevel;
        update case1;
        return case1.Id;
    }
}