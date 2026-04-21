/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 26-05-2025
 * @last modified by  : @BK
**/
@isTest
public class InstantLeadServiceAPITest {

    @testSetup
    static void setup() {
        Service_Provider__c sp = GenericMethodTest.createServiceProviderWithRegionalSales('West Regional Office', 'Mumbai Vashi');
        School__c objSchool = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c objProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(objSchool.Id, 'Test Program');
        Batch__c objBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(objSchool.Id, objProgram.Id);
        insertUser();
    }

    @future
    private static void insertUser() {
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'Channel Manager'];
        Userrole role = [SELECT Id, Name FROM UserRole WHERE Name = 'Channel Manager'];
        
        User user = new User();
        user.Alias = 'standt';
        user.Email = 'test@gmail.com';
        user.EmailEncodingKey = 'UTF-8';
        user.LastName = 'Testing';
        user.LanguageLocaleKey = 'en_US';
        user.LocaleSidKey = 'en_US';
        user.ProfileId = profile.Id;
        user.TimeZoneSidKey = 'America/Los_Angeles';
        user.UserName = 'testet3141@testorg.com';
        user.userroleid  = role.Id;
        insert user;
    }

    private static void insertServiceProviderUser(Id serviceProviderId) {
         User user = [SELECT Id,Name FROM User WHERE Email = 'test@gmail.com'];
        Service_Provider_User__c objSPU = new Service_Provider_User__c();
        objSPU.Service_Provider__c = serviceProviderId;
        objSPU.User__c = user.Id;
        objSPU.Email__c = 'test@gmail.com';
        objSPU.Head__c = true;
        insert objSPU;
    }

    @isTest
    static void testCreateRecordSuccess() {
        // Prepare request data
        InstantLeadServiceAPI.RequestData req = new InstantLeadServiceAPI.RequestData();
        req.fullName = 'John';
        req.email = 'john.doe@example.com';
        req.phone = '1234567890';
        req.educationLevel = 'Bachelor';
        req.workExperience = '5-10 Years';
        req.program = 'Test Program';
        req.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name='Mumbai Vashi' LIMIT 1].Id;
        req.apiKey = 'test-api-key';

        // Serialize to JSON
        String jsonBody = JSON.serialize(req);

        // Set up REST context
        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = request;
        RestResponse response = new RestResponse();
        RestContext.response = response;

        // Call the method
        Test.startTest();
        insertServiceProviderUser(req.serviceProviderId);
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();

        System.assertEquals('success', apiResponse.status, 'Status should be success');
        System.assertNotEquals(null, apiResponse.recordId, 'RecordId should not be null');
    }

    @isTest
    static void testCreateRecordMissingField() {
        InstantLeadServiceAPI.RequestData req = new InstantLeadServiceAPI.RequestData();
        req.fullName = '';
        req.email = 'john.doe@example.com';
        req.phone = '1234567890';
        req.educationLevel = 'Bachelor';
        req.workExperience = '2 Years';
        req.specialisation = 'Test Program';
        // req.leadSource = 'Referral';
        req.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name='Mumbai Vashi' LIMIT 1].Id;
        req.apiKey = 'test-api-key';

        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = request;
        RestContext.response = new RestResponse();
        Test.startTest();
        insertServiceProviderUser(req.serviceProviderId);
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();
        System.assertEquals('error', apiResponse.status, 'Status should be error');
        System.assert(apiResponse.message.contains('fullName'), 'Should mention missing fullName');
    }

    @isTest
    static void testCreateRecordInvalidEmail() {
        InstantLeadServiceAPI.RequestData req = new InstantLeadServiceAPI.RequestData();
        req.fullName = 'John Web Doe';
        req.email = 'invalid-email';
        req.phone = '1234567890';
        req.educationLevel = 'Bachelor';
        req.workExperience = '2 Years';
        req.specialisation = 'Test Program';
        // req.leadSource = 'Referral';
        req.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name='Mumbai Vashi' LIMIT 1].Id;
        req.apiKey = 'test-api-key';

        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = request;
        RestContext.response = new RestResponse();

        Test.startTest();
        insertServiceProviderUser(req.serviceProviderId);
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();
        System.assertEquals('error', apiResponse.status, 'Status should be error');
    }

    @isTest
    static void testCreateRecordInvalidPhone() {
        InstantLeadServiceAPI.RequestData req = new InstantLeadServiceAPI.RequestData();
        req.fullName = 'John Doe';
        req.email = 'john.doe@example.com';
        req.phone = '12345';
        req.educationLevel = 'Bachelor';
        req.workExperience = '2 Years';
        req.specialisation = 'Test Program';
        // req.leadSource = 'Referral';
        req.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name='Mumbai Vashi' LIMIT 1].Id;
        req.apiKey = 'test-api-key';

        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = request;
        RestContext.response = new RestResponse();

        Test.startTest();
        insertServiceProviderUser(req.serviceProviderId);
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();
        System.assertEquals('error', apiResponse.status, 'Status should be error');
    }

    @isTest
    static void testCreateRecordAuthenticationFailure() {
        InstantLeadServiceAPI.RequestData req = new InstantLeadServiceAPI.RequestData();
        req.fullName = 'John Doe';
        req.email = 'john.doe@example.com';
        req.phone = '1234567890';
        req.educationLevel = 'Bachelor';
        req.workExperience = '2 Years';
        req.specialisation = 'Test Program';
        // req.leadSource = 'Referral';
        req.serviceProviderId = 'invalid-id';
        req.apiKey = 'invalid-key';

        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = request;
        RestContext.response = new RestResponse();

        Test.startTest();
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();
        System.assertEquals('error', apiResponse.status, 'Status should be error');
        System.assert(apiResponse.message.contains('Validation failed'), 'Should mention validation failed');
    }

    @isTest
    static void testCreateRecordInvalidJSON() {
        String invalidJson = '{"fullName":"John", "phone":"123456789"';

        // Set up REST context
        RestRequest request = new RestRequest();
        request.requestUri = '/services/apexrest/leadservice/v1';
        request.httpMethod = 'POST';
        request.requestBody = Blob.valueOf(invalidJson);
        RestContext.request = request;
        RestResponse response = new RestResponse();
        RestContext.response = response;

        // Call the method
        Test.startTest();
        InstantLeadServiceAPI.Response apiResponse = InstantLeadServiceAPI.createRecord();
        Test.stopTest();

        System.assertEquals('error', apiResponse.status, 'Status should be error');
        System.assert(apiResponse.message.contains('Invalid JSON'), 'Should mention invalid JSON');
    }
}