/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 29-01-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class StudentDetailsBatchVITTest {

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Tuition Fee');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Tuition Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Application_Confirmation_Number__c = '0000000001'; 
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Gender__c = 'Male';
        objAccount.Is_DEB_Verified__c = true;
        objAccount.Additional_Field_Filled_Date_Time__c = Datetime.now();
        update objAccount;
        update new Batch__c(Id= objAccount.Batch__c, Price_Book__c = customPB.Id);
        update new Product2(Id=pbEntry.Product2Id, Available_for_New_Admission__c = true, Program__c = objAccount.Program__c, Semester__c='1');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount,pbEntry,'1',false,'Closed Won');
        
        List<Payment__c> lstPayment = new List<Payment__c>();
        lstPayment.add(new Payment__c(Account__c = objAccount.Id,
            Amount__c = 1000,
            Product__c = pbEntry.Product2Id,
            Payment_Status__c = 'Payment Made',
            Email__c='test@test.com',
            Opportunity__c = objOpportunity.Id,
            Online_Payment_Id__c = 'OP123',
            Payment_Transaction_Mode__c = 'Credit Card',
            Transaction_ID__c = 'TX123'
        ));

        lstPayment.add(new Payment__c(Account__c = objAccount.Id,
            Amount__c = 1000,
            Product__c = pbEntry2.Product2Id,
            Payment_Status__c = 'Payment Made',
            Email__c='test@test.com',
            Opportunity__c = objOpportunity.Id,
            Online_Payment_Id__c = 'OP123',
            Payment_Transaction_Mode__c = 'Credit Card',
            Transaction_ID__c = 'TX123'
        ));
        
        insert lstPayment;
    }
    
    @isTest
    static void testStartMethod() {
        Test.startTest();
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"status":"SUCCESS", "message":"Successfullyadded.","vitolApplicationNumber":2510000004}');

        // Mocking the HTTP callout
        HttpCalloutMock mock = new StudentDetailsBatchVITTest.MockHttpResponseGenerator(mockResponse);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Database.executeBatch(new StudentDetailsBatchVIT(), 50);
        Test.stopTest();
    }
    
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private HttpResponse mockResponse;

        public MockHttpResponseGenerator(HttpResponse response) {
            mockResponse = response;
        }

        public HttpResponse respond(HttpRequest req) {
            return mockResponse;
        }
    }
}