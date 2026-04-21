@isTest
public class SFTPGeneratePdfUMassWebServiceTest {

    public class SFTPGeneratePdfUMassMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"publicUrl": "https://sftp.umass.edu/generated/test.pdf"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testCompleteFlow() {
        // 1. Setup Test Data
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');

        Work_Experience__c work = new Work_Experience__c(
            Account__c = objAccount.Id,
            Company_Name__c = 'Tech Corp',
            Job_Title__c = 'Developer',
            Job_Function__c = 'Administration',
            Currently_Working__c = true,
            Work_Experience_In_Month__c = 24
        );
        insert work;
        
        // Document Setup
        Document__c doc = new Document__c(
            Account__c = objAccount.Id,
            Document_Url__c = 'https://docs.com/ug.pdf',
            Status__c = 'Document Approved'
            // Add Program_Eligible_Documents__r lookup if required in your org
        );
        insert doc;

        // 2. Set the Mock
        Test.setMock(HttpCalloutMock.class, new SFTPGeneratePdfUMassMock());

        // 3. Execute logic
        Test.startTest();
        
        // Test direct calculation methods
        SFTPGeneratePdfUMassWebService.calculateGPA(0.85);
        SFTPGeneratePdfUMassWebService.convertDateInToDateTime(Date.today());
        SFTPGeneratePdfUMassWebService.convertStrOfMMDDYYYYInToDateTime('12/25/2023');
        
        // Test main service logic
        // Re-query account to get formula fields/lookups if needed
        Account queriedAcc = [SELECT Id, Name, FirstName, LastName, Preferred_First_Name__c, Former_Last_Name__c,
                              PersonMobilePhone, Degree_granting_Institution__c, Degree_granting_Institution_Others__c,
                              State_of_Graduation__c, Course_Name_Graduation__c, Country_Of_Graduation__c,
                              Program_of_Study_Graduation__c, Year_Obtained_Graduation__c, Graduation_Marks__c,
                              Gender__c, Date_of_Birth__c, Gender_Identity__c, Is_this_a_Mobile_Phone__c,
                              BillingCity, BillingState, Ethnicity__c, Country_Dialing_Code__c, BillingCountry,
                              BillingStreet, BillingPostalCode, Are_you_a_citizen_of_India__c, English_Language_Proficiency__c,
                              Document_Issuing_Country__c, Undergraduate_Cumulative_Percentage__c, GPA_Conservation__c,
                              UMass_Id__c FROM Account WHERE Id = :objAccount.Id];
        
        SFTPGeneratePdfUMassWebService.createApplication(queriedAcc);
        
        // Test Queueable logic
        SFTPGeneratePdfUMassWebService.calloutSFTPGeneratePdfUMassWebService(objAccount.Id);
        
        Test.stopTest();
    }
    
    // @isTest
    // static void testErrorScenarios() {
    //     // Test edge cases for coverage
    //     SFTPGeneratePdfUMassWebService.calculateGPA(null);
    //     SFTPGeneratePdfUMassWebService.calculateGPA(0.05); // Outside map range
        
    //     // Triggering the catch block in generatePDF by passing null
    //     SFTPGeneratePdfUMassWebService.generatePDF(null);
    // }
}