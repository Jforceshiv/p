/**
 * @description       : 
 * @author            : @Ravi
 * @group             : 
 * @last modified on  : 07-24-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
public class PropelldWebhookAPITest {
  
    private class RestMock implements HttpCalloutMock {
        RestMock() {
        }
        public HTTPResponse respond(HTTPRequest req) {
            // Can assert that the request is correct here
            // Generate a typical response
            String fullJson = '';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    @testSetup
    public static void setUpData(){
        Test.setMock(HttpCalloutMock.class, new RestMock());

        Pricebook2 customPB2 = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB2.Id, 30000, 'Semester 1');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('tes@test.com', '9854120125', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Closed Won');
        update new Program__c(Id = objAccount.Program__c, SP_Share_Percentage__c = 35, SP_Number_Of_Share__c = 2, SP_First_Month_Percentage__c = 60);
        insert new OpportunityLineItem(OpportunityId= objOpportunity.Id, Quantity = 1, PriceBookEntryId = pbEntry1.Id, UnitPrice = 40000);

        Loan_Details__c loanDetail2 = new Loan_Details__c(
            Lead__c = null, 
            Opportunity__c =objOpportunity.Id , 
            EMI__c = 15000,
            Down_Payment_Made__c = true,
            Loan_Type__c = 'Propelld',
            Tenure__c = '12',
            Loan_Id__c = '1234567890',
            Loan_Last_update_status_date__c = Date.today(),
            Loan_Order_Id__c = '',
            Loan_Amount__c = '500000',
            Loan_Application_Approved__c = false,
            Loan_Application_Cancelled__c = false,
            Loan_Order_Status__c = '',
            Interest_Rate__c=0.00,
            Subvention_rate__c=9.00,
            Product__c = pbEntry1.Product2Id
        );
        insert loanDetail2;

        Tenure__c objTenure = new Tenure__c(
            Loan_Type__c = 'Propelld', 
            Program__c = objAccount.Program__c, 
            Tenure__c = '12', 
            Product__c =pbEntry1.Product2Id,
            IsActive__c = true,
            Subvention_rate__c=9.00,
            Interest_Rate__c=0.00
        );
        insert objTenure;

    }


    @isTest
    static void trackPropelldStatustest() { 
        Test.startTest();       
        String myJSON = '{"Event":"application.loan.disbursed","Entities":["Application","Borrowers","Loan","Disbursement"],"Payload":{"Application":{"ApplicationId":666,"QuoteId":"","Status":"DISBURSED","CourseId":510,"CourseName":"VIT-MBA","Notes":null,"ReferenceNumber":"07181977383"},"Borrowers":{"Applicant":{"Name":"Jane Doe","Mobile":"9999999999","Email":"jane.doe@test.com"},"CoApplicants":[{"Name":"John Doe","Mobile":"9999999998","Email":"john.doe@test.com"}]},"Loan":{"LoanAmount":80000,"AppliedLoanAmount":80000 ,"TotalTenor":15,"MoratoriumPeriod":0,"DiscountedCourseFee":86000},"Disbursement":[{"TranchNumber":1,"DisbursementAmount":20000,"DisbursementDate":"2020-01-31","DisbursementReference":"AXISCN0037824784"}]},"CreatedOn":"2020-04-09 05:45:52"}';
        RequestData(myJSON,'POST');
        PropelldWebhookAPI.TrackPropelldStatus();
    Test.stopTest();
    }
    
        @isTest
    static void trackPropelldErrorTest(){
        Test.startTest();    
            String myJSON = '{"QuoteId": "5bc56066-0444-44c0-96a9-0963ada2b864","Approved": false}';
            RequestData(myJSON,'POST');
            PropelldWebhookAPI.TrackPropelldStatus();
       
        Test.stopTest();
    }
    
    @isTest
    static void trackPropelldStausDisbursedTest(){
        Test.startTest();    
            String myJSON = '{"Event":"application.loan.disbursed","Entities":["Application","Borrowers","Loan","Disbursement"],"Payload":{"Application":{"ApplicationId":666,"QuoteId":"1234567890","Status":"DISBURSED","CourseName":"VIT-MBA","Notes":null,"ReferenceNumber":"07181979408"},"Borrowers":{"Applicant":{"Name":"Jane Doe","Mobile":"9999999999","Email":"jane.doe@test.com"},"CoApplicants":[{"Name":"John Doe","Mobile":"9999999998","Email":"john.doe@test.com"}]},"Loan":{"LoanAmount":80000,"AppliedLoanAmount":80000 ,"TotalTenor":9,"MoratoriumPeriod":0,"DiscountedCourseFee":86000},"Disbursement":[{"TranchNumber":1,"DisbursementAmount":20000,"DisbursementDate":"2020-01-31","DisbursementReference":"AXISCN0037824784"}]},"CreatedOn":"2020-04-09 05:45:52"}';
            RequestData(myJSON,'POST');
            PropelldWebhookAPI.TrackPropelldStatus();
        Test.stopTest();
    }
    
     @isTest
    static void trackPropelldStausRejectedTest(){
        Test.startTest();    
            String myJSON = '{"Event":"application.status.change","Entities":["Application","Borrowers","Loan"],"Payload":{"Application":{"ApplicationId":666,"QuoteId":"1234567890","Status":"REJECTED","CourseId":510,"CourseName":"VIT-MBA","Notes":null,"ReferenceNumber":"07181977382"},"Loan":{"LoanAmount":100000,"AppliedLoanAmount":100000,"TotalTenor":12},"Borrowers":{"Applicant":{"Name":"Jane Doe","Mobile":"9999999999","Email":"jane.doe@test.com"},"CoApplicants":[{"Name":"John Doe","Mobile":"9999999998","Email":"john.doe@test.com"}]}},"CreatedOn":"2020-04-09 05:42:14"}';
            RequestData(myJSON,'POST');
            PropelldWebhookAPI.TrackPropelldStatus();
        Test.stopTest();
    }
    
       @isTest
    static void trackPropelldStausApprovedTest(){
        Test.startTest();    
            String myJSON = '{"Code":0,"Message":"SUCCESS","Errors":[{"Location":"body","Param":"FirstName","Msg":"FirstName should be present","Code":1,"Message":"Failed Creation"}],"Event":"application.loan.disbursed","Entities":["Application","Loan","Borrowers","Disbursement"],"Payload":{"Application":{"ApplicationId":666,"QuoteId":"1234567890","Status":"APPROVED","CourseId":541,"CourseName":"VIT-MBA","Notes":null,"ReferenceNumber":"07181977382"},"Loan":{"LoanAmount":500000,"AppliedLoanAmount":500000,"TotalTenor":12,"MoratoriumPeriod":6,"DiscountedCourseFee":65000},"Borrowers":{"Applicant":{"Name":"Jane Doe","Mobile":"9999999999","Email":"jane.doe@test.com"},"CoApplicants":[{"Name":"John Doe","Mobile":"9999999999","Email":"john.doe@test.com"}]},"Disbursement":[{"TranchNumber":1,"DisbursementAmount":50000,"DisbursementDate":"2019-08-20","DisbursementReference":"AIASDO311144141"}]},"CreatedOn":"2019-08-06 18:00:00"}';
            RequestData(myJSON,'POST');
            PropelldWebhookAPI.TrackPropelldStatus();
        Test.stopTest();
    }

    @isTest
    static void trackPropelldStausDISBURSALREQUESTEDTest(){
        Test.startTest();    
            String myJSON = '{"Code":0,"Message":"SUCCESS","Errors":[{"Location":"body","Param":"FirstName","Msg":"FirstName should be present","Code":1,"Message":"Failed Creation"}],"Event":"application.loan.disbursed","Entities":["Application","Loan","Borrowers","Disbursement"],"Payload":{"Application":{"ApplicationId":666,"QuoteId":"1234567890","Status":"DISBURSAL_REQUESTED","CourseId":541,"CourseName":"VIT-MBA","Notes":null,"ReferenceNumber":"07181977382"},"Loan":{"LoanAmount":500000,"AppliedLoanAmount":500000,"TotalTenor":12,"MoratoriumPeriod":6,"DiscountedCourseFee":65000},"Borrowers":{"Applicant":{"Name":"Jane Doe","Mobile":"9999999999","Email":"jane.doe@test.com"},"CoApplicants":[{"Name":"John Doe","Mobile":"9999999999","Email":"john.doe@test.com"}]},"Disbursement":[{"TranchNumber":1,"DisbursementAmount":50000,"DisbursementDate":"2019-08-20","DisbursementReference":"AIASDO311144141"}]},"CreatedOn":"2019-08-06 18:00:00"}';
            RequestData(myJSON,'POST');
            PropelldWebhookAPI.TrackPropelldStatus();
        Test.stopTest();
    }

    
    
    public static void RequestData(String myJson, String requestMethod) {
        RestResponse response = new RestResponse();
        RestRequest request = new RestRequest();
        request.requestURI = System.Label.Site_Url+'services/apexrest/PropelldGatewayAPI/V1.1';
        request.httpMethod = requestMethod;
        request.requestBody = Blob.valueof(myJSON);
        RestContext.request = request;
        RestContext.response = response;
    }
    
       @isTest
    static void trackcreatePropelldPaymentTest(){
        Test.startTest();    
           Opportunity objOpportunity = [SELECT Id FROM Opportunity LIMIT 1];
           Product2 objProduct = [SELECT Id FROM Product2 LIMIT 1];
           PropelldWebhookAPI.createPropelldPayment(objOpportunity.Id,'utr','Opportunity',1200.00,objProduct.Id);
        Test.stopTest();
    }

}