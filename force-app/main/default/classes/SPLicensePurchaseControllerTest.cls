/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-04-2026
 * @last modified by  : @BK
**/
@isTest
public class SPLicensePurchaseControllerTest {
    @TestSetup
    static void makeData(){
        
        Service_Provider__c objSP = GenericMethodTest.createServiceProviderWithRegionalSales('testRs','testSP');
        Service_Provider_Counsellor__c objSPC = createServiceProviderCounsellor('Test User','test001@gmail.com','8850232010', objSP.Id);
        Service_Provider_User__c objSPU = new Service_Provider_User__c(Service_Provider__c = objSP.Id, User__c = UserInfo.getUserId());
        insert objSPU;

        
    }

    private static Service_Provider_Counsellor__c createServiceProviderCounsellor(String name, String email, string mobile, Id objSPCId) {
        Service_Provider_Counsellor__c objSPC = new Service_Provider_Counsellor__c();
        objSPC.Last_Name__c = name;
        objSPC.Email__c = email;
        objSPC.Mobile_Number__c = mobile;
        objSPC.IsActive__c = true;
        objSPC.Service_Provider__c = objSPCId;
        insert objSPC;
        return objSPC;
    }

    @isTest
    static void testSPLicensePurchaseController() {
        Test.startTest();
            SPLicensePurchaseController.ServiceProvider spDetails = SPLicensePurchaseController.getServiceProviderDetails(UserInfo.getUserId());
            List<Service_Provider_Counsellor__c> counsellors = spDetails.counselors;
            SPLicensePurchaseController.getCounselorIdsMappedToContacts(null, new Set<Id>{counsellors[0].Id});
            SPLicensePurchaseController.filterCounsellors(counsellors, new Set<Id>{counsellors[0].Id});

            System.assertNotEquals(0, counsellors.size(), 'Counsellors should not be empty');
            System.assertEquals('Test User', counsellors[0].Full_Name__c, 'Counsellor name should match');
        Test.stopTest();
    }

    @isTest
    static void testServiceProviderNotFoundException() {
        Test.startTest();
            Boolean exceptionThrown = false;
            try {
                // Pass a userId that does not have a Service_Provider__c record
                SPLicensePurchaseController.getServiceProviderDetails('someFakeUserId');
            } catch (AuraHandledException ex) {
                exceptionThrown = true;
            }
            System.assertEquals(true, exceptionThrown, 'AuraHandledException should be thrown when no service provider found.');
        Test.stopTest();
    }

    @isTest
    static void testBillingStartDateAndMonthsCount() {
        Test.startTest();
            License_Cycle_Config__mdt activeCycle = SPLicensePurchaseController.getActiveLicenseCycle();
            System.assertNotEquals(null, activeCycle, 'Active License Cycle should not be null');
        Test.stopTest();
    }

    @isTest
    static void testValidatePassword() {
        Test.startTest();
            Id recordTypeId = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Service Provider').getRecordTypeId();
            List<Service_Provider__c> spList = [SELECT Id, Password__c FROM Service_Provider__c WHERE RecordTypeId = :recordTypeId LIMIT 1];
            spList[0].Password__c = 'testPassword';
            update spList;

            String spId = spList[0].Id;
            String password = 'testPassword';
            Boolean isValid = SPLicensePurchaseController.validatePassword(spId, password);
            Boolean isNotValid = SPLicensePurchaseController.validatePassword(spId, null);

            System.assertEquals(true, isValid, 'Password validation failed');
            System.assertEquals(false, isNotValid, 'Password validation failed');
        Test.stopTest();
    }

    @isTest
    static void testSaveCentersDetailsForOnline() {
        Test.startTest();
            Id recordTypeId = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Service Provider').getRecordTypeId();
            List<Service_Provider__c> spList = [SELECT Id FROM Service_Provider__c WHERE RecordTypeId = :recordTypeId LIMIT 1];
            Id spId = spList[0].Id;
            Service_Provider_Counsellor__c objSPC = [SELECT Id FROM Service_Provider_Counsellor__c WHERE Service_Provider__c = :spId LIMIT 1];

            String payLoadData = '{"'+objSPC.Id+'":"User"}';
            SPLicensePurchaseController.PayLoadData payload = new SPLicensePurchaseController.PayLoadData();
            payload.centerId = spId;
            payload.numberOflicense = 1;
            payload.amount = 1000;
            payload.cpusers = payLoadData;
            payload.allocationDate = Date.today();
            payload.validityEndDate = Date.today().addMonths(6);
            payload.renewalDeadline = Date.today().addMonths(5);
            String spRId = SPLicensePurchaseController.saveCentersDetailsForOnline(payload);
            SPLicensePurchaseController.getCounsellorsFromPayload(spRId);
            
        Test.stopTest();
    }
}