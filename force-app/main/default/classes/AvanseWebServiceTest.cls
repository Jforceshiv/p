/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 06-23-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData = false)
public class AvanseWebServiceTest {
    
    //Create Lead
    public class RestMock implements HttpCalloutMock{
        RestMock(){
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            // Can assert that the request is correct here
            // Generate a typical response
            String fullJson = '{"status":true,"information":{"code":"201","message":"Created successfully"},"data":{"application_no":"AVTESTP8642","application_status":"In-Progress","link":"https://avanseuat.kelltontech.net/create-user?ct=eyJjdCI6IktpQ3BOaGwzWjlYTjlaTWJLU1QrRkRwRldOa3ZQTVh2VHB1K1ZBR0NTQ3gxSGROUWxNTFpQbXNPYzEwUVwvNXVMYXhyTVdEZWlcL21PcnJSMnFudFViVVdpOWRGTHJFWlorXC83N250RUlselJEcFFzVEhzcHM4Y3g3eERKaGFucjFUdjlSWjN2T1wvTWkwVlVNQmxGR0tqdE94V1A5RlY2N1VvT0EyN1wvK1MrSlZ3bzNRUlFyRDZJODhBTzFRR0F0djMwVXdDdzJORjE0aUs5YjNiXC91N3RqQWJ3TXNJRzJRelpxMmgzYWxHRlwvNTdmU2NqY1VcLzRkc1JMNFRwK2UwN3NBM0NiTkF1N3FTYXZEaFJ3T1lJMWJNUVdPbERiVjZEWmdRK05qZkhyb1wvdm56OUJvK1ppSTNOYWFQcEZycDlNcStrTlZ1MG9JdEdIRGE0M1dpREk2TVV4Wkh3bkg0bHJUODc2bm50bk5KNGFpd1EyMHRsRTA4WnZOd040VUFJenp6cSIsIml2IjoiNDQ4OTI4YWYxNjk2YWNlNDEwZjQyMjFmZjI5YjdlYzciLCJzIjoiZTFjYmRlMmQzY2U2NGY4OSJ9","applicant_data":{"loan_amount":50000,"discount":100000,"down_payment_value":0}}}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(201);
            return res;
        }
    }

    //Cancel Lead
    public class RestMockII implements HttpCalloutMock{   
        RestMockII(){ 
        }   
        public HttpResponse respond(HttpRequest req)    
        {   
            String fullJson = '{"status":true,"information":{"code":"204","message":"Resource updated successfully"},"data":[]}';    
            HttpResponse resp = new HttpResponse(); 
            resp.setHeader('Content-Type','application/json'); 
            resp.setBody(fullJson);    
            resp.setStatusCode(200);    
            return resp;    
        }   
    }

    public class RestMockIV implements HttpCalloutMock{   
        RestMockIV(){ 
        }   
        public HttpResponse respond(HttpRequest req)    
        {   
            String fullJson = '{"status":true,"information":{"code":"201","message":"Created successfully"},"data":{"dsa_code":"dsa1234"}}';    
            HttpResponse resp = new HttpResponse(); 
            resp.setHeader('Content-Type','application/json'); 
            resp.setBody(fullJson);    
            resp.setStatusCode(200);    
            return resp;    
        }   
    }

    //List Of Course Code
    // public class RestMockIII implements HttpCalloutMock{   
    //     RestMockIII(){ 
    //     }   
    //     public HttpResponse respond(HttpRequest req)    
    //     {   
    //         String fullJson = '{"status":true,"information":{"code":"200","message":"Data fetch successfully"},"data":[{"course_code":"AVCC1056","course_name":"Course name","course_fees":98001,"description":"test MBA course mapped with test","course_duration":12,"partner_name":"dhirajY"}]}';    
    //         HttpResponse resp = new HttpResponse(); 
    //         resp.setHeader('Content-Type','application/json'); 
    //         resp.setBody(fullJson);    
    //         resp.setStatusCode(200);    
    //         return resp;    
    //     }   
    // }

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');
    }
    
    @isTest
    static void createNewLoanApplication() {
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        AvanseWebService.AvanseCreateNewLeadWrapper objAvanseCreateNewLead = new AvanseWebService.AvanseCreateNewLeadWrapper();
        objAvanseCreateNewLead.orderId = '2882992919';
        objAvanseCreateNewLead.courseCode = '124345';
        objAvanseCreateNewLead.loanPlanCode = '12345';
        objAvanseCreateNewLead.email = 'test123@gmail.com';
        objAvanseCreateNewLead.expectedLoanAmount = 50000;
        objAvanseCreateNewLead.firstName = 'Test';
        objAvanseCreateNewLead.lastName = 'Test';
        objAvanseCreateNewLead.mobileNumber = '8087759958';
        objAvanseCreateNewLead.studentName = 'Test';
        objAvanseCreateNewLead.opportunityId = objOpp.Id;
        Test.startTest();
            RestMock rest = new RestMock();
            Test.setMock(HttpCalloutMock.class,rest );
            AvanseWebService objAvanseWebService = new AvanseWebService();
            objAvanseWebService.createNewLead(objAvanseCreateNewLead);
        Test.stopTest();
    }

    @isTest
    static void cancelAvanseLoan() {
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        Test.startTest();
            RestMockII rest1 = new RestMockII();
            Test.setMock(HttpCalloutMock.class,rest1 );
            
            AvanseWebService.cancelAvanseLoan('53356636','Opportunity',objOpp.Id);
            AvanseWebService.cancelAvanseLoanByAdmissionTeam('53356636','Opportunity',objOpp.Id);
        Test.stopTest();
    }

    @isTest
    static void updateAvanseLoan() {
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        Test.startTest();
            RestMockII rest2 = new RestMockII();
            Test.setMock(HttpCalloutMock.class,rest2 );
            AvanseWebService.updateAvanseLoanStatus('AVTESTP8687','Opportunity',objOpp.Id);
            AvanseWebService.updateAvanseLoanStatusByAdmissionTeam('AVTESTP8687','Opportunity',objOpp.Id);

        Test.stopTest();
    }

    @isTest
    static void createDSATest() {
        Test.startTest();
            RestMockIV rest4 = new RestMockIV();
            Test.setMock(HttpCalloutMock.class,rest4 );
            AvanseWebService objAvanseWebService = new AvanseWebService();
            objAvanseWebService.createDSACode('test123@gmail.com','9284511528','test');
        Test.stopTest();
    }


    // @isTest
    // static void getListOfCourseCode() {
    //     Lead objLead = [SELECT Id FROM Lead LIMIT 1];        
    //     String id = objLead.Id;
    //     Test.startTest();
    //         RestMockIII rest3 = new RestMockIII();
    //         Test.setMock(HttpCalloutMock.class,rest3 );
    //         AvanseWebService objAvanseWebService = new AvanseWebService();
    //         objAvanseWebService.getListOfProgramCode('5443456','Lead',id);
    //     Test.stopTest();
    // }


}