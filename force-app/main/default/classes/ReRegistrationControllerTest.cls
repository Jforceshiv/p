/**
 * @description       : Test class for ReRegistrationController
 * @author            : Suyog Deshmukh
 * @last modified on  : 
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public with sharing class ReRegistrationControllerTest {
    
    @testSetup
    public static void setUpData(){
        // Setting up Pricebooks and Products
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('One Semester', customPB.Id, 40000, 'One Semester');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Two Semester', customPB.Id, 40000, 'Two Semester');
        
        // Setting up Account
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c='00000001';
        update objAccount;
        
        // Setting up Program with Specializations
        Program__c newProgram = new Program__c(Id = objAccount.Program__c);
        newProgram.Session_Gap__c = 6;
        newProgram.Total_Semester__c = '4';
        newProgram.Program_Speclization__c = 'Finance;Marketing';
        update newProgram;

        // Setup Batch for Specialization checks
        Batch__c objBatch = new Batch__c(
            Id = objAccount.Batch__c,
            Admission_Session_Month__c = 'July', 
            Admission_Session_Year__c = '2025'
        );
        update objBatch;
        
        // Update Product
        update new Product2(Id = pbEntry2.Product2Id, Semester__c = '2', Program__c = objAccount.Program__c);
        
        // Setting up Last Closed Won Opportunity
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '2', false, 'Closed Won');
        objOpportunity.Session_Year__c = '2025';
        objOpportunity.Session_Month__c = 'July';
        // objOpportunity.Tagged_PriceBook__c = customPB.Id;
        update objOpportunity;
        
        // Setting up Current Pending Opportunity
        Opportunity objOpportunity1 = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '3', true, 'Closed Won - Re-registration Pending');
        objOpportunity1.Session_Year__c = '2026';
        objOpportunity1.Session_Month__c = 'January';
        update objOpportunity1;

        // Creating Line Item and Payment to cover `checkClosedWonPending`
        OpportunityLineItem oppLineItem = new OpportunityLineItem(
            OpportunityId = objOpportunity1.Id,
            PricebookEntryId = pbEntry1.Id,
            Quantity = 1,
            UnitPrice = 40000
        );
        insert oppLineItem;

        // Payment__c objPayment = new Payment__c(
        //     Opportunity__c = objOpportunity1.Id,
        //     Amount__c = 40000,
        //     Payment_Status__c = 'Approved'
        // );
        // insert objPayment;
        
        // Setting up Academic Session
        Academic_Session__c objAcademicSession = new Academic_Session__c();
        objAcademicSession.Is_Active__c = true;
        objAcademicSession.Program__c = objAccount.Program__c;
        objAcademicSession.Type__c = 'Re-Registration';
        objAcademicSession.Start_Date__c = System.today().addDays(-20);
        objAcademicSession.End_Date__c = System.today().addDays(20);
        objAcademicSession.Session_Year__c = '2026';
        objAcademicSession.Session_Month__c = 'January';
        objAcademicSession.Semester__c = '3';
        insert objAcademicSession;
    }

    @IsTest
    static void testReRegistrationStandardFlow() {
        Test.startTest();
        Account objAcc = [SELECT Id FROM Account LIMIT 1];
        
        ReRegistrationController controller = new ReRegistrationController();
        controller.getRecordId();
        
        // Triggers checkReRegistrationIsOpen, checkClosedWonPending, configureSpecalisationOption
        controller.setRecordId(objAcc.Id);
        
        // Simulate Specialization selection
        controller.objReRegistration.newSlectedSpecalisation = 'Finance';
        
        // Trigger payment and closed won logic
        controller.makeReRegPayment();
        controller.makeOpportunityClosedWon();
        
        Test.stopTest();
    }

    @IsTest
    static void testAlreadyRegisteredScenario() {
        Test.startTest();
        Account objAcc = [SELECT Id FROM Account LIMIT 1];
        
        // Modify closed won opportunity to match the academic session (2026 - January)
        Opportunity closedWonOpp = [SELECT Id FROM Opportunity WHERE StageName = 'Closed Won' LIMIT 1];
        closedWonOpp.Session_Year__c = '2026';
        closedWonOpp.Session_Month__c = 'January';
        update closedWonOpp;

        ReRegistrationController controller = new ReRegistrationController();
        controller.setRecordId(objAcc.Id);
        
        // Explicitly cover the handleAlreadyRegisteredCase
        controller.handleAlreadyRegisteredCase();
        
        Test.stopTest();
    }

    @IsTest
    static void testOtherSchoolPaymentFlow() {
        Test.startTest();
        
        // Change School name to not be VIT to cover the else branch in makeReRegPayment
        Account objAcc = [SELECT Id, School__r.Name FROM Account LIMIT 1];
        
        ReRegistrationController controller = new ReRegistrationController();
        controller.setRecordId(objAcc.Id);
        
        // Forcefully change school name property
        controller.schoolName = 'Other School';
        controller.makeReRegPayment();
        
        Test.stopTest();
    }

    @IsTest
    static void testExceptionHandlingAndWrappers() {
        Test.startTest();
        Account objAcc = [SELECT Id FROM Account LIMIT 1];
        
        ReRegistrationController controller = new ReRegistrationController();
        controller.setRecordId(objAcc.Id);
        
        // Cover ErrorMessageWrapper methods
        controller.errorMessageWrapper.setErrorMessage('error', 'Test Title', 'Test Message', 'Test Event');
        controller.errorMessageWrapper.setErrorInJSON();
        controller.errorMessageWrapper.clearErrorMessage();

        // Induce an exception in makeOpportunityClosedWon by passing an invalid Opportunity ID
        controller.objReRegistration.currentOpportunityId = '006000000000000';
        controller.makeOpportunityClosedWon();

        // Induce an exception in makeReRegPayment by setting a required field to null
        controller.objReRegistration.lastClosedWonOpportunity = null; 
        controller.makeReRegPayment();
        
        Test.stopTest();
    }

    @IsTest
    static void testHelperMethodsDirectly() {
        Test.startTest();
        ReRegistrationController controller = new ReRegistrationController();
        
        // Test blank dates
        controller.checkForVITBatch('', '');
        
        // Test older dates (returns false)
        controller.checkForVITBatch('2024', 'January');
        
        // Test empty program specialization
        controller.getProgramSpecialization(null);
        
        Test.stopTest();
    }
}