/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-17-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class VTOPWebhookTest {

    @testSetup
    public static void setUpData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('One Semester', customPB.Id, 40000, 'One Semester');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Two Semester', customPB.Id, 40000, 'Two Semester');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.VITOL_Application_Number__c='00000001';
        update objAccount;
        Program__c newProgram = new Program__c(Id = objAccount.Program__c);
        newProgram.Session_Gap__c = 6;
        newProgram.Total_Semester__c = '4';
        update newProgram;
        update new Product2(Id = pbEntry2.Product2Id, Semester__c = '2', Program__c = objAccount.Program__c);
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Closed Won');
        objOpportunity.Session_Year__c = '2025';
        objOpportunity.Session_Month__c = 'July';
        update objOpportunity;
        // Opportunity objOpportunity1 = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '2', true, 'Pending Payment');
    }

    @isTest
    static void testTrackAvanseStausApproved1(){
        Test.startTest();    
        String myJSON = '{\n    \"transactionId\": \"2510130002202050061sfsdf\",\n    \"gateWayTranctionId\": \"2510130002PAYTM1234sdfsdf5\",\n    \"gateWayName\": \"Paytm\",\n    \"transationDateTime\":\"1751619560715\",\n    \"clientStatus\": 1,\n    \"message\": \"Success\",\n    \"responseMsg\": \"Payment successful\",\n    \"paymentMode\": \"UPI\",\n    \"responseCode\": \"801\",\n    \"applicationConfirmationNumber\": \"00000001\",\n    \"paymentAmount\": 40000,\n    \"feeType\": 1,\n    \"feePercentage\": 0,\n    \"programme\": \"MBA\",\n    \"receiptantName\": \"Arulselvan K\",\n    \"emailId\": \"test@test.com\",\n    \"admissionYear\": \"2025\"\n  }';
        RequestData(myJSON,'POST');
        VTOPWebhook.trackAvanseLoansStatus();
        Test.stopTest();
    }

    public static void RequestData(String myJson,String requestMethod) {
        RestResponse response = new RestResponse();
        RestRequest request = new RestRequest();
        request.requestURI = System.Label.Site_Url+'services/apexrest/VTOPWebhook/V1/';
        request.httpMethod = requestMethod;
        Blob headerValue = Blob.valueOf(Label.Basic_Auth_Username + ':' + Label.Basic_Auth_Password );
        String expectedAuth = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        request.addHeader('AuthorizationToken', expectedAuth);
        request.requestBody = Blob.valueof(myJSON);
        RestContext.request = request;
        RestContext.response = response;

    }
}