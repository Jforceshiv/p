/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-11-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class GlobalErrorHandlerTest {
    @testSetup
    static void makeData() {
        insert new Error_Catalog__c(
            Error_Name__c = 'TEST_ERROR',
            Error_Category__c = 'Validation',
            Error_Code__c = 'ERR001',
            Error_Message__c = 'This is a test error message.'
        );

        insert new Error_Catalog__c(
            Error_Name__c = 'SYSTEM_EXCEPTION',
            Error_Category__c = 'System',
            Error_Code__c = 'SYS001',
            Error_Message__c = 'A system error occurred.'
        );

        GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead@test.com', '9854120124', 'Web', 'MBA', 'VIT');
    }

     @isTest
    static void testHandleError_WithValidCatalog() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        String result = GlobalErrorHandler.handleError('TEST_ERROR', 'Test Context', 'Test Source', acc.Id);
    }

    @isTest
    static void testHandleError_WithInvalidCatalog() {
        String result = GlobalErrorHandler.handleError('UNKNOWN_ERROR', 'Test Context', 'Test Source', null);
    }

    @isTest
    static void testHandleException() {
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        try {
            // Generate a system exception
            Integer x = 1 / 0;
        } catch (Exception e) {
            String result = GlobalErrorHandler.handleException(e, 'Divide by Zero Test', 'Test Method', lead.Id);
            System.assert(result.contains('SYS001'), 'System error code should be used');
        }
    }

    @isTest
    static void testHandleExceptionWithErrorCatalog() {
        try {
            // Trigger a null pointer exception
            String test = null;
            test.contains('fail');
        } catch (Exception e) {
            Error_Catalog__c ec = GlobalErrorHandler.handleExceptionWithErrorCatalog(e, 'Null Pointer Test', 'Test Method', null);
            System.assertNotEquals(null, ec, 'Should return system exception catalog');
        }
    }

    @isTest
    static void testCreateErrorLog_WithLead() {
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        GlobalErrorHandler.handleError('TEST_ERROR', 'Context for Lead', 'Source', lead.Id);
        List<Error_Log__c> logs = [SELECT Id, Lead__c FROM Error_Log__c WHERE Lead__c = :lead.Id];
        System.assert(!logs.isEmpty(), 'Error log should be created for Lead');
    }

    @isTest
    static void testCreateErrorLog_WithAccount() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        GlobalErrorHandler.handleError('TEST_ERROR', 'Context for Account', 'Source', acc.Id);
        List<Error_Log__c> logs = [SELECT Id, Account__c FROM Error_Log__c WHERE Account__c = :acc.Id];
        System.assert(!logs.isEmpty(), 'Error log should be created for Account');
    }

}