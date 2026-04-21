@isTest
public class CaprionWebServiceTest {
    
    // ==========================================
    // HTTP Callout Mock Class
    // ==========================================
    public class CaprionCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            // Mocking a standard successful JSON response 
            res.setBody('{"success": true, "message": "Test successful", "status": "Approved"}');
            res.setStatusCode(200);
            return res;
        }
    }

    // ==========================================
    // Test Data Setup
    // ==========================================
    @TestSetup
    static void setupData() {

        // Create School record
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');

        SObject batch = (SObject)Type.forName('Batch__c').newInstance();
        batch.put('Id', objAccount.Batch__c);
        batch.put('Caprion_Base_Url__c', 'https://api.test.caprion.com/');
        batch.put('Caprion_Create_Lead_WebUI_Url__c', 'https://ui.test.caprion.com/');
        batch.put('Caprion_Dealer_Name__c', 'TestDealer');
        batch.put('Caprion_Secret_Key__c', 'SecretKey1234567890');
        batch.put('Caprion_SID__c', 'SID001');
        update batch;

    }

    // ==========================================
    // Test Methods
    // ==========================================
    
    @isTest
    static void testCreateLeadWebUI() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        CaprionWebService.CaprionCreateLeadWrapper wrapper = new CaprionWebService.CaprionCreateLeadWrapper();
        wrapper.opportunityId = opp.Id;
        wrapper.name = 'John Doe';
        wrapper.email = 'john.doe@example.com';
        wrapper.mobile = '9876543210';
        wrapper.loanAmount = 50000;
        wrapper.gender = 'Male';
        wrapper.houseAddress = '123 Main St';
        wrapper.city = 'Pune';
        wrapper.state = 'Maharashtra';
        wrapper.pincode = '411001';
        
        CaprionWebService service = new CaprionWebService();
        service.createLeadWebUI(wrapper);
        
        // Negative scenario to cover null checks
        wrapper.opportunityId = null;
        service.createLeadWebUI(wrapper);
    }

    @isTest
    static void testCreateLeadSeamless() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        CaprionWebService.CaprionCreateLeadWrapper wrapper = new CaprionWebService.CaprionCreateLeadWrapper();
        wrapper.opportunityId = opp.Id;
        wrapper.name = 'Jane Doe';
        wrapper.email = 'jane.doe@example.com';
        wrapper.mobile = '9876543211';
        wrapper.loanAmount = 60000;
        wrapper.gender = 'Female';
        wrapper.pan = 'ABCDE1234F';
        wrapper.dob = '1990-01-01';
        wrapper.urn = 'URN001';
        wrapper.schemeId = 'SCHEME1';

        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService service = new CaprionWebService();
        service.createLeadSeamless(wrapper);
        Test.stopTest();
    }

    @isTest
    static void testCancelCaprionLoan() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService.cancelCaprionLoan('LOAN001', 'Opportunity', opp.Id);
        Test.stopTest();
    }

    @isTest
    static void testCancelCaprionLoanByAdmissionTeam() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService.cancelCaprionLoanByAdmissionTeam('LOAN002', 'Opportunity', opp.Id);
        Test.stopTest();
    }

    @isTest
    static void testDealerApprovalForDisbursal() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService.dealerApprovalForDisbursal('LOAN003', 'Opportunity', opp.Id);
        Test.stopTest();
    }

    @isTest
    static void testDealerApprovalByAdmissionTeam() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService.dealerApprovalByAdmissionTeam('LOAN004', 'Opportunity', opp.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetLoanStatus() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CaprionCalloutMock());
        
        Test.startTest();
        CaprionWebService.getLoanStatus('LOAN005', opp.Id);
        Test.stopTest();
    }
}