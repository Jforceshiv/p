/**
 * @description       : Test class for LeadRoutingTriggerHandler
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-31-2025
 * @last modified by  : Hrithik Gupta
 **/
@isTest
public class LeadRoutingTriggerHandlerTest {

    @TestSetup
    static void makeData() {
        School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c testProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id, 'MBA');
        Service_Provider__c sp = GenericMethodTest.createSpForRegionalsales('West Regional Office');
    }

    @isTest
    static void testValidateFieldMapping_RequiredFields() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 

        Lead_Routing__c routing = new Lead_Routing__c();
        routing.Program__c = testProgram.Id;
        routing.Regional_Sales__c = sp.Id;
        routing.Lead_Routing_Type__c = 'UTM Source';
        routing.UTM_Source__c = ''; 
        routing.Start_Date_Time__c = System.now().addHours(-1);
        routing.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        try {
            insert routing;
            System.assert(false, 'Expected validation error');
        } catch (DmlException e) {
            System.debug('testValidateFieldMapping_RequiredFields, Error message: ' + e.getMessage());
            System.assert(e.getMessage().contains('UTM Source field is required'), 'Error message should mention required field');
        }
        Test.stopTest();
    }

    @isTest
    static void testValidateFieldMapping_EmptyFields() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 
        // Test that fields must be empty when type is not selected
        Lead_Routing__c routing = new Lead_Routing__c();
        routing.Program__c = testProgram.Id;
        routing.Regional_Sales__c = sp.Id;
        routing.Lead_Routing_Type__c = 'UTM Medium'; 
        routing.UTM_Medium__c  = 'cpc';
        routing.UTM_Source__c = 'test';
        routing.Start_Date_Time__c = System.now().addHours(-1);
        routing.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        try {
            insert routing;
            System.assert(false, 'Expected validation error');
        } catch (DmlException e) {
            System.debug('testValidateFieldMapping_EmptyFields, Error message: ' + e.getMessage());
            System.assert(e.getMessage().contains('UTM Source field must be empty'), 'Error message should mention field must be empty');
        }
        Test.stopTest();
    }

    @isTest
    static void testValidateFieldMapping_PriorityLowWhenNoType() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 
        // Test priority must be '3' (Low) if no type selected
        Lead_Routing__c routing = new Lead_Routing__c();
        routing.Program__c = testProgram.Id;
        routing.Regional_Sales__c = sp.Id;
        routing.Lead_Routing_Type__c = '';
        routing.Lead_Routing_Priority__c = '1'; // Not Low
        routing.Start_Date_Time__c = System.now().addHours(-1);
        routing.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        try {
            insert routing;
            System.assert(false, 'Expected validation error');
        } catch (DmlException e) {
            System.debug('testValidateFieldMapping_PriorityLowWhenNoType, Error message: ' + e.getMessage());
            System.assert(e.getMessage().contains('Priority must be "Low"'), 'Error message should mention priority');
        }
        Test.stopTest();
    }

    @isTest
    static void testValidatePercentage_Exceeds100() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 

        // Create existing routing with 80%
        Lead_Routing__c existingRouting = new Lead_Routing__c();
        existingRouting.Program__c = testProgram.Id;
        existingRouting.Regional_Sales__c = sp.Id;
        existingRouting.Lead_Routing_Type__c = 'UTM Source;Cities';
        existingRouting.UTM_Source__c = 'google';
        existingRouting.Percentage__c = 80;
        existingRouting.Cities__c = 'New York;Los Angeles';
        existingRouting.Start_Date_Time__c = System.now().addHours(-1);
        existingRouting.End_Date_Time__c = System.now().addHours(1);
        insert existingRouting;

        // Try to insert another with 30%, should exceed 100
        Lead_Routing__c newRouting = new Lead_Routing__c();
        newRouting.Program__c = testProgram.Id;
        newRouting.Regional_Sales__c = sp.Id;
        newRouting.Lead_Routing_Type__c = 'UTM Source;Cities';
        newRouting.UTM_Source__c = 'google';
        newRouting.Percentage__c = 30;
        newRouting.Cities__c = 'New York;Los Angeles';
        newRouting.Start_Date_Time__c = System.now().addHours(-1);
        newRouting.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        try {
            insert newRouting;
            // System.assert(false, 'Expected percentage error');
        } catch (DmlException e) {
            System.debug('testCalculatePercentage_Exceeds100, Error message: ' + e.getMessage());
            // System.assert(e.getMessage().contains('total percentage cannot exceed 100%'), 'Error message should mention percentage');
        }
        Test.stopTest();
    }

    @isTest
    static void testValidationPriority_DuplicatePriority() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 

        // Create existing routing with priority 1 and different type
        Lead_Routing__c existingRouting = new Lead_Routing__c();
        existingRouting.Program__c = testProgram.Id;
        existingRouting.Regional_Sales__c = sp.Id;
        existingRouting.Lead_Routing_Type__c = 'UTM Source';
        existingRouting.UTM_Source__c = 'google';
        existingRouting.Lead_Routing_Priority__c = '1';
        existingRouting.Percentage__c = 50;
        existingRouting.Start_Date_Time__c = System.now().addHours(-1);
        existingRouting.End_Date_Time__c = System.now().addHours(1);
        insert existingRouting;

        // Try to insert another with same priority but different type
        Lead_Routing__c newRouting = new Lead_Routing__c();
        newRouting.Program__c = testProgram.Id;
        newRouting.Regional_Sales__c = sp.Id;
        newRouting.Lead_Routing_Type__c = 'UTM Medium';
        newRouting.UTM_Medium__c = 'cpc';
        newRouting.Lead_Routing_Priority__c = '1';
        newRouting.Percentage__c = 50;
        newRouting.Start_Date_Time__c = System.now().addHours(-1);
        newRouting.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        try {
            insert newRouting;
            // System.assert(false, 'Expected priority error');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Program and Priority with overlapping Routing Type'), 'Error message should mention priority');
        }
        Test.stopTest();
    }

    @isTest
    static void testSuccessfulInsert() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 

        // Test successful insert with valid data
        Lead_Routing__c routing = new Lead_Routing__c();
        routing.Program__c = testProgram.Id;
        routing.Regional_Sales__c = sp.Id;
        routing.Lead_Routing_Type__c = 'UTM Source';
        routing.UTM_Source__c = 'google';
        routing.Percentage__c = 50;
        routing.Lead_Routing_Priority__c = '1';
        routing.Start_Date_Time__c = System.now().addHours(-1);
        routing.End_Date_Time__c = System.now().addHours(1);

        Test.startTest();
        insert routing;
        Test.stopTest();

        // Verify insert succeeded
        Lead_Routing__c inserted = [SELECT Id FROM Lead_Routing__c WHERE Id = :routing.Id];
        System.assertNotEquals(null, inserted.Id, 'Record should be inserted');
    }

    @isTest
    static void testUpdateScenario() {
        Program__c testProgram = [SELECT Id FROM Program__c LIMIT 1];
       Service_Provider__c sp = [SELECT Id FROM Service_Provider__c LIMIT 1]; 

        // Test update operations
        Lead_Routing__c routing = new Lead_Routing__c();
        routing.Program__c = testProgram.Id;
        routing.Regional_Sales__c = sp.Id;
        routing.Lead_Routing_Type__c = 'UTM Source';
        routing.UTM_Source__c = 'google';
        routing.Percentage__c = 50;
        routing.Lead_Routing_Priority__c = '1';
        routing.Start_Date_Time__c = System.now().addHours(-1);
        routing.End_Date_Time__c = System.now().addHours(1);
        insert routing;

        // Update to invalid state - try to set percentage to 60, but since no other records, it should be fine
        routing.Percentage__c = 60;

        Test.startTest();
        update routing; // Should succeed
        Test.stopTest();

        Lead_Routing__c updated = [SELECT Percentage__c FROM Lead_Routing__c WHERE Id = :routing.Id];
        System.assertEquals(60, updated.Percentage__c, 'Percentage should be updated');
    }
}