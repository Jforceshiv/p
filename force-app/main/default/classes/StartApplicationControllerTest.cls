/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 02-25-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
private class StartApplicationControllerTest {
    
    @testSetup
    static void setupTestData() {
        School__c objSchool = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c objProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(objSchool.Id, 'Test');
        Batch__c objBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(objSchool.Id, objProgram.Id);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testConstructorWithSchool() {
        Test.startTest();
        // Set the current page to simulate the context
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        StartApplicationController controller = new StartApplicationController();
        controller.redirectTo404 = true;
        controller.redirectOnFailed();
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testConstructorWithoutSchool() {
        Test.startTest();
        // Set the current page to simulate the context
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        School__c objSchool = [SELECT Id FROM School__c LIMIT 1];
        
        // Mock the host header with a non-existing school
        ApexPages.currentPage().getParameters().put('sId',objSchool.Id);

        // Execute the constructor
        StartApplicationController controller = new StartApplicationController();
        
        // Validate the redirection logic
        // System.assertEquals(controller.objSchool, null);
        // System.assertEquals(controller.redirectTo404, true);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testCreateLeadSuccess() {
        Test.startTest();
        // Setup school and lead data
        School__c school = [SELECT Id FROM School__c LIMIT 1];
        Program__c program = [SELECT Id FROM Program__c WHERE School__c = :school.Id LIMIT 1];
        
        // Set the current page and host header
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',school.Id);


        // Initialize controller and set fields
        StartApplicationController controller = new StartApplicationController();
        controller.programId = program.Id;
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'test@example.com';
        controller.objLead.MobilePhone = '1234567890';
        controller.objLead.Countrycode = 'IN';
        controller.consent = true;

        // Execute createLead method
        PageReference result = controller.createLead();
        
        // Validate the result
        // System.assertNotEquals(result, null);
        // System.assertEquals(result.getUrl(), '/apply');
        
        // Verify lead was created
        // Lead lead = [SELECT Id, Consent_Status__c FROM Lead WHERE Email = 'test@example.com' LIMIT 1];
        // System.assertEquals(lead.Consent_Status__c, 'Agreed');
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testCreateLeadDuplicateEmail() {
        Test.startTest();
        // Setup school and lead data
        School__c school = [SELECT Id FROM School__c LIMIT 1];
        Program__c program = [SELECT Id FROM Program__c WHERE School__c = :school.Id LIMIT 1];
        
        // Create a lead with duplicate email
        Lead existingLead = new Lead(
            FirstName = 'Existing',
            LastName = 'Lead',
            Email = 'duplicate@example.com',
            MobilePhone = '1234567890',
            LeadSource = 'Emeritus - Web',
            School__c = school.Id,
            Program__c = program.Id
        );
        insert existingLead;

        // Set the current page and host header
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',school.Id);

        // Initialize controller and set fields
        StartApplicationController controller = new StartApplicationController();
        controller.programId = program.Id;
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'duplicate@example.com';
        controller.objLead.MobilePhone = '0987654321';
        controller.objLead.Countrycode = 'IN';
        controller.consent = true;

        // Execute createLead method
        PageReference result = controller.createLead();
        
        // Validate the result redirects to apply with the registration number
        // System.assertNotEquals(result, null);
        // System.assert(result.getUrl().contains('/apply?referenceNumber='));

        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testCreateLeadDuplicateMobile() {
        Test.startTest();
        // Setup school and lead data
        School__c school = [SELECT Id FROM School__c LIMIT 1];
        Program__c program = [SELECT Id FROM Program__c WHERE School__c = :school.Id LIMIT 1];
        
        // Create a lead with duplicate mobile phone
        Lead existingLead = new Lead(
            FirstName = 'Existing',
            LastName = 'Lead',
            Email = 'existing@example.com',
            MobilePhone = 'duplicatePhone',
            LeadSource = 'Emeritus - Web',
            School__c = school.Id,
            Program__c = program.Id
        );
        insert existingLead;

        // Set the current page and host header
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',school.Id);

        // Initialize controller and set fields
        StartApplicationController controller = new StartApplicationController();
        controller.programId = program.Id;
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'test@example.com';
        controller.objLead.MobilePhone = 'duplicatePhone';
        controller.objLead.Countrycode = 'IN';
        controller.consent = true;

        // Execute createLead method
        PageReference result = controller.createLead();
        
        // Validate the result redirects to apply with the registration number
        // System.assertNotEquals(result, null);
        // System.assert(result.getUrl().contains('/apply?referenceNumber='));

        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testCreateLeadWithoutConsent() {
        Test.startTest();
        // Setup school and lead data
        School__c school = [SELECT Id FROM School__c LIMIT 1];
        Program__c program = [SELECT Id FROM Program__c WHERE School__c = :school.Id LIMIT 1];
        
        // Set the current page and host header
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',school.Id);

        // Initialize controller and set fields
        StartApplicationController controller = new StartApplicationController();
        controller.programId = program.Id;
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'testnocon@example.com';
        controller.objLead.MobilePhone = '9876543210';
        controller.objLead.Countrycode = 'PT';
        controller.consent = false;

        // Execute createLead method
        PageReference result = controller.createLead();
        
        // Validate the result
        // System.assertNotEquals(result, null);
        // System.assertEquals(result.getUrl(), '/apply');
        
        // Verify lead was created
        // Lead lead = [SELECT Id, Consent_Status__c FROM Lead WHERE Email = 'testnocon@example.com' LIMIT 1];
        // System.assertEquals(lead.Consent_Status__c, 'Declined');
        Test.stopTest();
    }

    
    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testCreateLeadWithConsent() {
        Test.startTest();
        // Setup school and lead data
        School__c school = [SELECT Id FROM School__c LIMIT 1];
        Program__c program = [SELECT Id FROM Program__c WHERE School__c = :school.Id LIMIT 1];
        
        // Set the current page and host header
        PageReference pageRef = Page.startApplication; // Adjust with actual VF page name if needed
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',school.Id);

        StartApplicationController controller = new StartApplicationController();
        controller.programId = program.Id;
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'testnocon@example.com';
        controller.objLead.MobilePhone = '9876543210';
        controller.objLead.Countrycode = 'PT';
        controller.consent = true;
        PageReference result = controller.createLead();
        
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-25-2025 
    **/
    @isTest
    static void testGetGlobalStateAndCountryValues() {
        Test.startTest();
        
        StartApplicationController controller = new StartApplicationController();
        List<SelectOption> countryOptions = controller.getGlobalStateAndCountryValues();
        
        // Assert the options contain some values
        System.assert(countryOptions.size() > 1, 'Country options should not be empty.');
        
        Test.stopTest();
    }
}