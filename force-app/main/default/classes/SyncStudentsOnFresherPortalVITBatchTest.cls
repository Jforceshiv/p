/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 29-01-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class SyncStudentsOnFresherPortalVITBatchTest {

    /* ---------------- MOCK CALLOUT ---------------- */
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"Register number generated successfully", "regNo":"MH3246723876.","vitEmail":"test@vit.edu"}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    /* ---------------- TEST SETUP ---------------- */
    @TestSetup
    static void setup() {

        
        Account testAcc = new Account(
            FirstName = 'Test',
        LastName = 'User',
        Gender__c = 'Male',
        Mother_Tongue__c = 'Hindi',
        Blood_Group__c = 'O+',
        Year_Obtained_Graduation__c = '02/2022',
        Community__c = 'Hindu',
        Reference_Number__c = 'REF123',
        Religion__c = 'Hinduism',
        Nationality__c = 'Indian',
        VITOL_Application_Number__c = '111111111',
        Admission_Status__c = 'Confirmed',
        BillingStreet = '123 Street',
        Current_Area__c = 'Area 51',
        BillingCity = 'CityName',
        BillingPostalCode = '123456',
        School__c = GenericMethodTest.createSchoolBySchoolName('VIT').Id,
        Current_Phone_Number__c = '1234567890',
        PersonMobilePhone = '9876543210',
        PersonEmail = 'testuser@example.com',
        
        Date_of_Birth__c = Date.newInstance(2000, 1, 1),
        Aadhar_Number__c = '123412341234',
        
        Same_Permanent_Residential_Address__c = true,
        Are_you_differently_abled__c = 'No',
        Is_DEB_Verified__c = true,
        Additional_Field_Filled_Date_Time__c = Datetime.now(),
        
    
        Father_Name__c = 'Father Name',
        Mother_Name__c = 'Mother Name',
        
        Relationship_Type__c = 'Mother',
        Parents_Mobile_Contact_No__c = '8888888888',
        Parents_Mobile_Contact_No_2__c = '7777777777',
        Parents_Mail_Id__c = 'mother@example.com',
        Parent_s_Annual_Income__c = '500000',
        Occupation__c = 'Engineer',
        Native_State__c = 'Maharashtra',
        
        Application_Confirmation_Number__c = 'APP123'
            );
        
        
        insert testAcc;
        
    }

    @IsTest
    static void testStartMethod() {
        
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Database.executeBatch(new SyncStudentsOnFresherPortalVITBatch(), 50);
        Test.stopTest();
        
        // System.assertEquals(acc.Id, apiReq.Account__c, 'Account Id should match in API Request');
        // System.assert(apiReq.Response__c.contains('SUCCESS'), 'Response should contain success status');
    }
}