/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 04-29-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class SFTPUMASSWebServiceHandlerTest {
    @TestSetup
    static void makeData(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'UMASS');
        objAccount.Undergraduate_Cumulative_Percentage__c = 40;
        update objAccount;
    }

    @IsTest
    static void testCallSFTPWebService(){
        List<Account> lstAcc = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        SFTPUMASSWebServiceHandler.calloutSFTPUMASSWebService(lstAcc[0].Id);
        Test.stopTest();
        
    }

    @IsTest
    static void testSFTPWebhook(){
        List<Account> lstAcc = [SELECT Id FROM Account LIMIT 1];
        String jsonBody = '{ "applicationDate": "2024-11-02","fileName": "Admissions report Report_20240916140011.csv","data": [{"emeritusId": "'+ lstAcc[0].Id+'","appId": "79b10c07-c143-4e20-bcbd-6b019896512e","id": "B00736734","name": "., Bittu","latestDecision": "RA","latestDecisionDesc": "Admit Regular","latestDecisionDate": "12/26/2024","studentLevel": "GR","applicationDate": "4/2/2024","campus": "EI","program": "MBA.BUAD.ZZ","username": "bittu","umassEmail": "bittu@mail.umassglobal.edu" } ] }';
        Test.startTest();
        requestData(jsonBody, 'POST');
        SFTPUMASSVerificationWebhookHandler.verifySFTP();
        Test.stopTest();
    }

    @IsTest
    static void testSFTPWebhookWithEmptyJSON(){
        List<Account> lstAcc = [SELECT Id FROM Account LIMIT 1];
        String jsonBody = '{ "applicationDate": "2024-11-02","fileName": "Admissions report Report_20240916140011.csv","data": [] }';
        Test.startTest();
        requestData(jsonBody, 'POST');
        SFTPUMASSVerificationWebhookHandler.verifySFTP();
        Test.stopTest();
    }

    @IsTest
    static void testSFTPWebhookWithIncorrectId(){
        List<Account> lstAcc = [SELECT Id FROM Account LIMIT 1];
        String jsonBody = '{ "applicationDate": "2024-11-02","fileName": "Admissions report Report_20240916140011.csv","data": [{"emeritusId": "001H400ASecE","appId": "79b10c07-c143-4e20-bcbd-6b019896512e","id": "B00736734","name": "., Bittu","latestDecision": "RA","latestDecisionDesc": "Admit Regular","latestDecisionDate": "12/26/2024","studentLevel": "GR","applicationDate": "4/2/2024","campus": "EI","program": "MBA.BUAD.ZZ","username": "bittu","umassEmail": "bittu@mail.umassglobal.edu" } ] }';
        Test.startTest();
        requestData(jsonBody, 'POST');
        SFTPUMASSVerificationWebhookHandler.verifySFTP();
        Test.stopTest();
    }

    public static void requestData(String myJson,String requestMethod) {
        RestResponse response = new RestResponse();
        RestRequest request = new RestRequest();
        request.requestURI = label.Site_Url+'services/apexrest/UMASSSFTPVerification/';
        request.httpMethod= requestMethod;
        request.requestBody = Blob.valueof(myJSON);
        RestContext.request = request;
        RestContext.response = response;
      }
}