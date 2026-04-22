/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-02-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class AccountConfirmationHandlerTest {
    
    @testSetup
    static void setupData() {
        // Creating a test batch
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 50000, 'Semester 1 & 2');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        objAccount.Is_Mobile_Verified__c = true;
        objAccount.Document_Status__c = 'Approved';
        objAccount.Admission_Status__c = 'Application In Progress';
        objAccount.Is_Email_Verified__c = true;
        update objAccount;
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        // insert opp;
        Account objAccount1 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test1@test.com', '99999900', 'Web', 'MBA', 'VIT');
        Opportunity opp1 = GenericMethodTest.createOpportunityByAccount(objAccount1, pbEntry1, '1', false, 'Pending Payment');
        // insert opp1;
        update new Product2(Id = pbEntry2.Product2Id, Semester__c = '1;2', Program__c = objAccount.Program__c);
        update new Product2(Id = pbEntry1.Product2Id, Semester__c = '1', Program__c = objAccount.Program__c);
        update new Batch__c(Id= objAccount.Batch__c, Price_Book__c = customPB.Id);

        Account objAccountBU = GenericMethodTest.createAccountByProgramNameAndSchoolName('test11@test.com', '999990999', 'Web', 'MBA', 'BU');
        objAccountBU.Is_Mobile_Verified__c = true;
        objAccountBU.Document_Status__c = 'Approved';
        objAccountBU.Admission_Status__c = 'Application In Progress';
        objAccountBU.Is_Email_Verified__c = true;
        update objAccountBU;

        GenericMethodTest.createOpportunityByAccount(objAccountBU, pbEntry1, '1', false, 'Pending Payment');

    }

    @isTest
    static void testConfirmAccountIfAllStepsCompletedVIT() {
        // Retrieve the accounts that were created in the setup
        List<Account> accounts = [SELECT Id,ABC_ID__c,DEB_Id__c,Admission_Status__c,Application_Confirmation_Number__c,Document_Status__c,Admission_Payment_Status__c FROM Account WHERE Is_Email_Verified__c = true AND School__r.Name = 'VIT'];

        Set<Id> accountIds = new Set<Id>();
        for (Account acc : accounts) {
            acc.ABC_ID__c = '1234567890';
            acc.DEB_Id__c = '1234567890';
            acc.Full_Name_as_per_DEB__c = 'Test Test';
            acc.Document_Status__c = 'Approved';
            acc.Is_DEB_Verified__c = true;
            acc.Is_Email_Verified__c = true;
            acc.Admission_Payment_Status__c = 'Payment Made';
        }

        // Execute the method
        Test.startTest();
        // AccountConfirmationHandler.confirmAccountIfAllStepsCompleted(accountIds);
        update accounts;
        Test.stopTest();

        // // Verify that the accounts have been updated
        // accounts = [SELECT Admission_Status__c, Application_Confirmation_Number__c FROM Account WHERE Id IN :accountIds];
        // for (Account acc : accounts) {
        //     System.assertEquals('Confirmed', acc.Admission_Status__c, 'Account status should be updated to Confirmed');
        //     System.assertNotEquals(null, acc.Application_Confirmation_Number__c, 'Application Id should be generated and not null');
        // }

        // // Verify that the opportunities have been updated
        // List<Opportunity> opportunities = [SELECT StageName FROM Opportunity WHERE AccountId IN :accountIds];
        // for (Opportunity opp : opportunities) {
        //     System.assertEquals('Closed Won', opp.StageName, 'Opportunity stage should be updated to Closed Won');
        // }
    }

    @isTest
    static void testConfirmAccountIfAllStepsCompletedBU() {
        // Retrieve the accounts that were created in the setup
        List<Account> accounts = [SELECT Id,ABC_ID__c,DEB_Id__c,Admission_Status__c,Application_Confirmation_Number__c,Document_Status__c,Admission_Payment_Status__c FROM Account WHERE Is_Email_Verified__c = true AND School__r.Name = 'BU'];

        Set<Id> accountIds = new Set<Id>();
        for (Account acc : accounts) {
            acc.ABC_ID__c = '1234567890';
            acc.DEB_Id__c = '1234567890';
            acc.Full_Name_as_per_DEB__c = 'Test Test';
            acc.Document_Status__c = 'Approved';
            acc.Is_DEB_Verified__c = true;
            acc.Is_Email_Verified__c = true;
            acc.Admission_Payment_Status__c = 'Payment Made';
        }

        // Execute the method
        Test.startTest();
        // AccountConfirmationHandler.confirmAccountIfAllStepsCompleted(accountIds);
        update accounts;
        Test.stopTest();
    }

    // @isTest
    // static void testGenerateApplicationIdStartingKeyWithSessionMonthAndYear() {
    //     // Test with July
    //     String resultJuly = AccountConfirmationHandler.generateApplicationIdStartingKeyWithSessionMonthAndYear('July', '2024');
    //     System.assertEquals('241', resultJuly, 'Application ID key should be correctly generated for July');

    //     // Test with January
    //     String resultJanuary = AccountConfirmationHandler.generateApplicationIdStartingKeyWithSessionMonthAndYear('January', '2024');
    //     System.assertEquals('232', resultJanuary, 'Application ID key should be correctly generated for January');
    // }

    @isTest
    static void testFindDuplicateApplicationId() {
        // Create a dummy map with an existing application ID
        Map<String, Account> mapOfApplicationIdVsAccount = new Map<String, Account>();
        mapOfApplicationIdVsAccount.put('2411234567', new Account());

        // Test for a unique application ID
        // String uniqueAppId = AccountConfirmationHandler.findDuplicateApplicationId('2411234567', '241', mapOfApplicationIdVsAccount);
        // System.assertNotEquals('2411234567', uniqueAppId, 'Application ID should be unique and not duplicate');
    }

    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarship() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c, Batch__c, Service_Provider__r.Reports_To__r.Emeritus_Email__c, Service_Provider__r.Emeritus_Email__c, Service_Provider__r.Name FROM Account WHERE personEmail = 'test@test.com'  LIMIT 1];
        system.debug(JSON.serialize(objAcc));
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Approved';
        objScholarshipApplication.Reason__c = 'Approved';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Approved';
        update objAcc;
    }

    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarshiForInitialApprovalGranted() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c FROM Account WHERE personEmail = 'test@test.com'  LIMIT 1];
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Initial Approval Granted';
        objScholarshipApplication.Reason__c = 'Approved';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Initial Approval Granted';
        update objAcc;
    }
    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarshipForApplied() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c FROM Account WHERE personEmail = 'test@test.com'  LIMIT 1];
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Applied';
        objScholarshipApplication.Reason__c = 'Applied';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Applied';
        update objAcc;
    }
    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarshipForRejected() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c FROM Account WHERE personEmail = 'test@test.com'  LIMIT 1];
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Rejected by L1';
        objScholarshipApplication.Reason__c = 'Rejected';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Rejected by L1';
        update objAcc;
    }

    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarshipForWithdrawn() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c FROM Account WHERE personEmail = 'test@test.com'  LIMIT 1];
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Withdrawn';
        objScholarshipApplication.Reason__c = 'Withdrawn';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Withdrawn';
        update objAcc;
    }
}