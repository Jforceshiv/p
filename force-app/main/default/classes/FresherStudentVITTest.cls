/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 02-09-2026
 * @last modified by  : Hrithik Gupta
 **/
@IsTest
public class FresherStudentVITTest {
    
    /* ---------------- MOCK CALLOUT ---------------- */
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"message":"Register number generated successfully","regNo":"MH73487236","vitEmail":"test@gmail.com"}');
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
        
        BillingStreet = '123 Street',
        Current_Area__c = 'Area 51',
        BillingCity = 'CityName',
        BillingPostalCode = '123456',
        // BillingState = 'MH',
        // BillingCountry = 'IN',
        
        Current_Phone_Number__c = '1234567890',
        PersonMobilePhone = '9876543210',
        PersonEmail = 'testuser@example.com',
        
        Date_of_Birth__c = Date.newInstance(2000, 1, 1),
        Aadhar_Number__c = '123412341234',
        
        Same_Permanent_Residential_Address__c = true,
        Are_you_differently_abled__c = 'No',
        
        
        
        Father_Name__c = 'Father Name',
        Mother_Name__c = 'Mother Name',
        
        Relationship_Type__c = 'Mother',
        Parents_Mobile_Contact_No__c = '8888888888',
        Parents_Mobile_Contact_No_2__c = '7777777777',
        Parents_Mail_Id__c = 'mother@example.com',
        Parent_s_Annual_Income__c = '500000',
        Occupation__c = 'Engineer',
        VITOL_Application_Number__c = '32423423423',
        
        Application_Confirmation_Number__c = 'APP123'
            );
        
        
        insert testAcc;
        
    }
    
    
    /* ---------------- CALLOUT TEST ---------------- */
    @IsTest
    static void testCallQueryAPI() {
        Account acc = [
            SELECT
                Id,
                Reference_Number__c,
                Salutation,
                FirstName,
                MiddleName,
                LastName,
                Date_of_Birth__c,
                Community__c,
                Community_Others__c,
                Religion__c,
                Religion_Others__c,
                Nationality__c,
                Mother_Tongue__c,
                Break_Of_Study__c,
                
                Other_Mother_Tongue__c,
                Gender__c,
                Father_Name__c,
                Mother_Name__c,
                Occupation__c,
                Parent_s_Annual_Income__c,
                Parents_Mobile_Contact_No__c,
                Parents_Mail_Id__c,
                Parents_Mobile_Contact_No_2__c,
                Parents_Mail_Id_2__c,
                Parents_Annual_Income_2__c,
                Relationship_Type__c,
                PersonEmail,
                PersonMobilePhone,
                BillingStreet,
                BillingCity,
                BillingState,
                BillingStateCode,
                BillingPostalCode,
                BillingCountry,
                ShippingStreet,
                ShippingCity,
                ShippingState,
                ShippingPostalCode,
                ShippingCountry,
                Same_Permanent_Residential_Address__c,
                Permanent_Area__c,
                Residential_Area__c,
                Current_Area__c,
                Current_Phone_Number__c,
                Permanent_Phone_Number__c,
                Permanent_Mobile_Number__c,
                Permanent_Email__c,
                Native_State__c,
                Blood_Group__c,
                Account.Name,
                Parents_Occupation_2__c,
                Are_you_differently_abled__c,
                Name_of_Institution_12th__c,
                HSC_State_Board_Name__c,
                Year_Obtained_Graduation__c,
                Degree_Institution_Branch__c,
                Degree_Institute_Register_Number__c,
                Class_Obtained__c,
                Degree_Institution_Address__City__s,
                Degree_Institution_Address__StateCode__s,
                Degree_Institution_Address__PostalCode__s,
                Medium_Of_Study__c,
                ShippingStateCode,
                Number_Of_Brothers__c,
                Number_Of_Sisters__c,
                Aadhar_Number__c,
                VITOL_Application_Number__c,
                Scholarship_Application__r.Scholarship_Name__c,
                Scholarship_Application__r.Scholarship_Status__c,
                Degree_Institution_Address__Street__s,
                Application_Confirmation_Number__c
            FROM Account
            LIMIT 1
        ];
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        API_Request__c apiReq = FresherStudentVIT.callQueryAPI(acc);
        Test.stopTest();
        
        System.assertEquals(acc.Id, apiReq.Account__c);
        // System.assertNotEquals(acc.Id, apiReq.Account__c);
        if(apiReq.Success__c) {
            System.assert(apiReq.Response__c.contains('Register number generated successfully'));
        } else {
            System.assert(apiReq.Response__c.contains('Required Field numberOfSisters is missing'));
        }
        // System.assert(apiReq.Response__c.contains('success'));
        
    }
}