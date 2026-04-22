/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 04-30-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest(SeeAllData=false)
public class AvanseWebhookAPITest {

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
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');
        Loan_Details__c objLoanDetail = GenericMethodTest.createLoanDetails(objOpportunity.Id, '150000', 'Avanse', '1234567890', true, false, objOpportunity.Product__c);
        insert new Tenure__c(Interest_Rate__c=objLoanDetail.Interest_Rate__c, IsActive__c = true, Loan_Plan_Code__c = '1243475', Loan_Type__c = 'Avanse', Product__c = objLoanDetail.Product__c, Program__c = objAccount.Program__c, Subvention_rate__c = 10, Tenure__c = objLoanDetail.Tenure__c  );


    }

    @isTest
    static void testTrackAvanseStausError(){
        String loanId = '1234567890';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"MUMDP00996457","disb_amount":49500,"kyc_details":[{"email":"Testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":100000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"6 months No Cost","student_session":null,"admission_number":7181979408,"in_progress_timestamp":"2024-09-14 18:40:58","disbursement_timestamp":"2024-09-16T00:00:00","ops_approved_timestamp":"2024-09-16 10:44:49","ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-15 17:20:59","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-15 21:20:49","credit_under_approval_timestamp":"2024-09-14 19:03:52"},"status":"active","application_no":"","application_stage":"Pre-Disbursal","application_status":"Disbursed","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
            SendEmailHandler.sendErrorEmailToSFDCDeveloper('subject', 'body');
        Test.stopTest();
    }

    // For Lead level

    @isTest
    static void testTrackAvanseStausApproved(){
        String loanId = 'AVTESTP8686';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"DELDP00996029","disb_amount":30000,"kyc_details":[{"email":"testuser@gmail.com","status":"approval_pending","applicant_type":"APPLICANT"}],"loan_amount":30000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"6 months No Cost","student_session":null,"admission_number":7181977383,"in_progress_timestamp":"2024-09-12 19:59:09","disbursement_timestamp":null,"ops_approved_timestamp":null,"ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-12 20:29:04","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 12:58:27","credit_under_approval_timestamp":"2024-09-12 20:29:04"},"status":"active","application_no":"'+loanId+'","application_stage":"Payment details","application_status":"Ops Under Approval","application_sub_stage":"Payment details"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausRejected(){
        String loanId = 'AVTESTP8686';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":6127,"roi":0,"fees":300000,"tenure":9,"adv_emi":6127,"lan_number":"DELDP00996029","disb_amount":30000,"kyc_details":[{"email":"Testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":30000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"24 months No Cost","student_session":null,"admission_number":7181977383,"in_progress_timestamp":"2024-09-12 19:59:09","disbursement_timestamp":null,"ops_approved_timestamp":null,"ops_rejected_timestamp":"2024-09-13 14:44:50","credit_approved_timestamp":"2024-09-12 20:29:04","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 12:58:27","credit_under_approval_timestamp":"2024-09-12 20:29:04"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Rejected","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausDisbursed(){
        String loanId = 'AVTESTP8686';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"MUMDP00996457","disb_amount":30000,"kyc_details":[{"email":"Testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":30000,"utr_details": [{"utr_no":"AXISCN0744193575","utr_timestamp": "2024-09-14T17:52:07"}],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"6 months No Cost","student_session":null,"admission_number":7181977383,"in_progress_timestamp":"2024-09-14 18:40:58","disbursement_timestamp":"2024-09-16T00:00:00","ops_approved_timestamp":"2024-09-16 10:44:49","ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-15 17:20:59","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-15 21:20:49","credit_under_approval_timestamp":"2024-09-14 19:03:52"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Disbursed","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    // for account level

    @isTest
    static void testTrackAvanseStausApproved1(){
        String loanId = 'AVTESTP8688';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
      String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"DELDP00996029","disb_amount":360000,"kyc_details":[{"email":"testuser@gmail.com","status":"approval_pending","applicant_type":"APPLICANT"}],"loan_amount":360000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"6 months No Cost","student_session":null,"admission_number":7181977382,"in_progress_timestamp":"2024-09-12 19:59:09","disbursement_timestamp":null,"ops_approved_timestamp":null,"ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-12 20:29:04","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 12:58:27","credit_under_approval_timestamp":"2024-09-12 20:29:04"},"status":"active","application_no":"'+loanId+'","application_stage":"Payment details","application_status":"Ops Under Approval","application_sub_stage":"Payment details"}';
      RequestData(myJSON,'POST');
      AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausRejected1(){
        String loanId = 'AVTESTP8688';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":6127,"roi":0,"fees":300000,"tenure":9,"adv_emi":6127,"lan_number":"DELDP00996029","disb_amount":360000,"kyc_details":[{"email":"Testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":360000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"24 months No Cost","student_session":null,"admission_number":7181977382,"in_progress_timestamp":"2024-09-12 19:59:09","disbursement_timestamp":null,"ops_approved_timestamp":null,"ops_rejected_timestamp":"2024-09-13 14:44:50","credit_approved_timestamp":"2024-09-12 20:29:04","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 12:58:27","credit_under_approval_timestamp":"2024-09-12 20:29:04"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Rejected","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausDisbursed1(){
        String loanId = 'AVTESTP8688';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"MUMDP00996457","disb_amount":360000,"kyc_details":[{"email":"Testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":360000,"utr_details":[],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"12 months No Cost","student_session":null,"admission_number":7181977382,"in_progress_timestamp":"2024-09-14 18:40:58","disbursement_timestamp":"2024-09-16T00:00:00","ops_approved_timestamp":"2024-09-16 10:44:49","ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-15 17:20:59","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-15 21:20:49","credit_under_approval_timestamp":"2024-09-14 19:03:52"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Disbursed","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausDisbursedForMBADistance(){
        String loanId = 'AVTESTP8689';
        Loan_Details__c objLoanDetail = [SELECT Id FROM Loan_Details__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"DELDP00996238","disb_amount":100000,"kyc_details":[{"email":"testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":100000,"utr_details":[{"utr_no":"AXISCN0744193573","utr_timestamp":"2024-09-14T17:52:07"}],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"18 months No Cost","student_session":null,"admission_number":7181979408,"in_progress_timestamp":"2024-09-13 17:54:34","disbursement_timestamp":"2024-09-14T00:00:00","ops_approved_timestamp":"2024-09-14 12:08:27","ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-13 18:15:25","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 19:37:25","credit_under_approval_timestamp":"2024-09-13 18:15:25"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Disbursed","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
        Test.stopTest();
    }

    @isTest
    static void testTrackAvanseStausDisbursedForMBADistance2(){
        String loanId = 'AVTESTP8690';
        Loan_Details__c objLoanDetail = [SELECT Id, Opportunity__c, Product__c FROM Loan_Details__c LIMIT 1];
        Tenure__c objTenure = [SELECT Id, Subvention_Rate__c FROM Tenure__c LIMIT 1];
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Id__c = loanId);
        Test.startTest();    
            String myJSON = '{"data":{"emi":8666,"roi":0,"fees":300000,"tenure":9,"adv_emi":8666,"lan_number":"DELDP00996238","disb_amount":100000,"kyc_details":[{"email":"testuser@gmail.com","status":"approved","applicant_type":"APPLICANT"}],"loan_amount":100000,"utr_details":[{"utr_no":"AXISCN0744193570","utr_timestamp":"2024-09-14T17:52:07"}],"mode_of_course":null,"processing_fee":0,"subvention_fee":27843,"loan_plan_title":"9 months No Cost","student_session":null,"admission_number":7181979481,"in_progress_timestamp":"2024-09-13 17:54:34","disbursement_timestamp":"2024-09-14T00:00:00","ops_approved_timestamp":"2024-09-14 12:08:27","ops_rejected_timestamp":null,"credit_approved_timestamp":"2024-09-13 18:15:25","credit_rejected_timestamp":null,"partner_application_number":null,"ops_under_approval_timestamp":"2024-09-13 19:37:25","credit_under_approval_timestamp":"2024-09-13 18:15:25"},"status":"active","application_no":"'+loanId+'","application_stage":"Pre-Disbursal","application_status":"Disbursed","application_sub_stage":"E-Sign Doc Status"}';
            RequestData(myJSON,'POST');
            AvanseWebhookAPI.trackAvanseLoansStatus();
            AvanseWebhookAPI.updateSubventionPaymentOnOppLineItems(objLoanDetail.Opportunity__c, objLoanDetail.Product__c, '30000', objTenure);
        Test.stopTest();
    }

    public static void RequestData(String myJson,String requestMethod) {
        RestResponse response = new RestResponse();
        RestRequest request = new RestRequest();
        request.requestURI = System.Label.Site_Url+'services/apexrest/AvanseWebhookAPI/V1/';
        request.httpMethod = requestMethod;
        request.requestBody = Blob.valueof(myJSON);
        RestContext.request = request;
        RestContext.response = response;
    }
}