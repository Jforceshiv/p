/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 06-19-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public with sharing class PropelldWebServiceTracker {
    public PropelldWebServiceTracker() {

    }
    private class RestMockCreate implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{ "Code": 0, "Message": "SUCCESS", "Errors": [],"PayLoad": { "QuoteId": "18999a51-f1f1-47ad-8846-b7060708357a","RedirectionUrl": "https://pp.propelld.com/application-creation/quote/18999a51-f1f1-47ad-8846-b7060708357a"}}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }
    private class RestMockUpdate implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '[{"type": "field","value": "N","msg": "Approved status should be present and should be boolean","path": "Approved","location": "body"}]';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    @TestSetup
    static void setUpData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
    }

    @isTest
    public static void testCreateNewLoanApplication(){
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Application Fee'  LIMIT 1];
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        School__c school = GenericMethodTest.createSchoolBySchoolName('TEST');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, objPricebook, '1', false, 'Pending Payment');
        Batch__c objBatch = new Batch__c();
        objBatch.Id = objAccount.Batch__c;
        objBatch.Propelld_Client_Id__c = 'testClientId';
        objBatch.Propelld_Secret_Key__c = 'testClientSecret';
        objBatch.Propelld_URL__c = 'https://testurl.com';
        update objBatch;

        Test.setMock(HttpCalloutMock.class, new RestMockCreate());
        PropelldWebService pws = new PropelldWebService();
        pws.createNewLoanApplication('O45581','EmailAddress','firstName','lastName','1234567890','callbackUrlBase', 1500,3,200000,'1445','4744',objOpportunity.Id, false);
    }

    @isTest
    public static void testUpdateStatusByQuoteId(){
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Application Fee'  LIMIT 1];
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        School__c school = GenericMethodTest.createSchoolBySchoolName('TEST');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, objPricebook, '1', false, 'Pending Payment');
        Batch__c objBatch = new Batch__c();
        objBatch.Id = objAccount.Batch__c;
        objBatch.Propelld_Client_Id__c = 'testClientId';
        objBatch.Propelld_Secret_Key__c = 'testClientSecret';
        objBatch.Propelld_URL__c = 'https://testurl.com';
        update objBatch;
        Loan_Details__c objLoanDetail = GenericMethodTest.createLoanDetails(objOpportunity.Id, '150000', 'Propelld', '1234567890', true, false, objOpportunity.Product__c);
        Test.setMock(HttpCalloutMock.class, new RestMockUpdate());
        PropelldWebService.updateStatusByQuoteId(objLoanDetail.Loan_Order_Id__c,true,objOpportunity.Id);
    }

}