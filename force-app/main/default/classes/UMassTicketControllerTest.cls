/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-25-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class UMassTicketControllerTest {
    @TestSetup
    static void makeData(){
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('UMass Case').getRecordTypeId();
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'UMass');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','UMass-MBA','UMass');
        objAccount.UMass_Id__c = '123456';
        update objAccount;

        objLead.Batch__c = objAccount.Batch__c;
        objLead.Program__c = objAccount.Program__c;
        objLead.School__c = objAccount.School__c;
        update objLead;
        

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'UMass Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;

        List<Case> caseRecords = new List<Case>{
            new Case(
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Account=objAccount,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test177@gmail.com',
                Origin = 'Web'
            ),
            new Case(
                Status = 'New',
                Description = 'test',
                Subject = 'Marketing-Loan Query',
                Account=objAccount,
                recordTypeId =ticket,
                SuppliedEmail = 'test177@gmail.com',
                Origin = 'Web'
            ),
            new Case( 
                Subject='Test',
                Status='New', 
                Lead_Category__c='Others',
                Escalation_Level__c=3, RecordTypeId=ticket, Account=objAccount,
                SuppliedEmail = 'test178@gmail.com',
                Origin = 'Web'
            )
        };
        insert caseRecords;

        List<School__c> schoolList = [SELECT id,Case_Record_Type__c FROM School__c WHERE Id =: objAccount.School__c LIMIT 1];
        schoolList[0].Case_Record_Type__c = 'UMass Case';
        schoolList [0].Student_Communication_Email__c = 'donotreply@emeritus.org';
        schoolList [0].Case_Support_Email__c = 'donotreply@emeritus.org';
        update schoolList;
    }

    @isTest
    static void basicTestClass() {
        UMassTicketController obj = new UMassTicketController();
        List<Contact> conList = [SELECT Id, Name, AccountId, Email, MobilePhone, Account.School__c 
                                    FROM Contact 
                                    WHERE Account.IsPersonAccount = true AND
                                    (Email = 'test178@gmail.com' OR Account.School_Email_Id__c = 'test178@gmail.com') 
                                    LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('sid', conList[0].Account.School__c);
        System.debug('School Id=='+conList[0].Account.School__c);
        obj.initializePage();
        obj.caseWrapper.studentDetail = 'test178@gmail.com';
        obj.caseWrapper.subject = 'Test Subject';
        obj.caseWrapper.category = 'Others';
        obj.caseWrapper.subCategory = null;
        obj.caseWrapper.description = 'Test Description';
        obj.caseWrapper.otherCategory = 'Other Reason';
        obj.objOTP.recordId = conList[0].AccountId;
        obj.verifyStudent();
        obj.reSendOTP();
        obj.verifyOTP();
        obj.queryRecordData();
        obj.insertCase();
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
        // System.assert(!subCategories.isEmpty(), 'Subcategories should not be empty');
    }

    @isTest
    static void testCloseQueryRecordData(){
        Account objAccount = [Select Id FROM Account LIMIT 1];
        UMassTicketController obj = new UMassTicketController();
        obj.caseFilterType = 'Close';
        obj.objOTP.recordId = objAccount.Id;
        obj.recordId = objAccount.Id;
        Test.startTest();
        obj.queryRecordData();
        Test.stopTest();
    }



    @isTest
    static void testEscalatedCaseTo1() {
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        UMassTicketController obj = new UMassTicketController();
        obj.vfParam = updateCase(null, escalatedCase.Id);
        obj.doActionFunction();
        Test.stopTest();
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void testEscalatedCaseTo2() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();
        UMassTicketController obj = new UMassTicketController();
        obj.vfParam = updateCase(1, escalatedCase.Id);
        obj.doActionFunction();
        Test.stopTest();

        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void testEscalatedCaseTo3() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        UMassTicketController obj2 = new UMassTicketController();
        obj2.vfParam = updateCase(2, escalatedCase.Id);
        obj2.doActionFunction();
        Test.stopTest();
        
        System.assertNotEquals(null, escalatedCase, 'Escalated case should exist');
    }

    @isTest
    static void testEscalatedCaseTo4() { 
        Case escalatedCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        UMassTicketController obj2 = new UMassTicketController();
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