/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 11-07-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class CheckPhotoMatchingPercentageTest {

    private class FaceCompareCalloutMockWith200StatusCode implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"match_confidence_percent":79.55}');
            res.setStatusCode(200);
            return res;
        }
    }

    private class FaceCompareCalloutMockWith400StatusCode implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"match_confidence_percent":79.55}');
            res.setStatusCode(400);
            return res;
        }
    }

    @TestSetup
    static void makeData(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        List<Document__c> lstDocument = new List<Document__c>();
        Document__c objDocument1 = new Document__c();
        objDocument1.Account__c = objAccount.Id;
        objDocument1.Document_Name__c = 'Colored Passport Size Photo';
        objDocument1.Document_Url__c = 'https://test.com/photo1.jpg';
        lstDocument.add(objDocument1);
        Document__c objDocument2 = new Document__c();
        objDocument2.Account__c = objAccount.Id;
        objDocument2.Document_Name__c = 'Photo ID Proof';
        objDocument2.Document_Url__c = 'https://test.com/photo2.jpg';
        lstDocument.add(objDocument2);
        insert lstDocument;
    }

    @isTest
    static void testPhotoMatchingPercentageFor200StatusCode(){
        
        Test.setMock(HttpCalloutMock.class, new FaceCompareCalloutMockWith200StatusCode());

        Account objAccount = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
        Decimal result = CheckPhotoMatchingPercentage.photoMatchingPercentage(objAccount.Id);
        System.debug('result=='+result);
        Test.stopTest();
    }

    @isTest
    static void testPhotoMatchingPercentageFor400StatusCode(){
        
        Test.setMock(HttpCalloutMock.class, new FaceCompareCalloutMockWith400StatusCode());

        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        Decimal result = CheckPhotoMatchingPercentage.photoMatchingPercentage(objAccount.Id);
        System.debug('result=='+result);
        Test.stopTest();
    }

    @IsTest
    static void testcallFaceCompareAPIbyFLow(){
        Test.setMock(HttpCalloutMock.class, new FaceCompareCalloutMockWith200StatusCode());
        CheckPhotoMatchingPercentage.InputVariables input = new CheckPhotoMatchingPercentage.InputVariables();
        input.recordId = [SELECT Id FROM Account LIMIT 1].Id;
        input.coloredPasswordPhotoUrl = 'https://test.com/photo1.jpg';
        input.photoIdUrl = 'https://test.com/photo2.jpg';
        List <CheckPhotoMatchingPercentage.InputVariables> inputList = new List<CheckPhotoMatchingPercentage.InputVariables>();
        inputList.add(input);
        Test.startTest();
        CheckPhotoMatchingPercentage.callFaceCompareAPIbyFLow(inputList);
        Test.stopTest();
    }
}