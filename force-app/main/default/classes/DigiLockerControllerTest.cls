/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-06-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class DigiLockerControllerTest {

    @TestSetup
    static void makeData(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test1.com', '9854120125', 'Web', 'MCA', 'BU');
    }


    @IsTest
    static void testDigiLockerMethods(){
        Lead objLead = [SELECT Id FROM Lead LIMIT 1];
        Program_Eligible_Documents__c programDoc = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        Test.startTest();
        generateSession('Lead');
        Test.setMock(HttpCalloutMock.class, new DigiLockerMockSuccessResponse());
        DigiLockerController DigiLockerController = new DigiLockerController();
        DigiLockerController.getReturnUrl();
        DigiLockerController.setReturnUrl('www.google.com');
        DigiLockerController.getObjectType();
        DigiLockerController.setObjectType('Lead');
        DigiLockerController.getRecordId();
        DigiLockerController.setRecordId(objLead.Id);
        DigiLockerController.initializeDigiLockerSession();
        DigiLockerController.fetchDocumentsFromDigiLocker();
        Test.setMock(HttpCalloutMock.class, new DigiLockerMockListDocumentsResponse());
        DigiLockerController.getDigiLockerDocuments();
        // Test.setMock(HttpCalloutMock.class, new DigiLockerMockGetDocumentResponse());
        
        Map<String, String> testMap = new Map<String, String>{
            programDoc.Id => 'digilocker_doc_123'
        };
        DigiLockerController.jsonMapOfProgramSchIdVsDigiId = JSON.serialize(testMap);
        DigiLockerController.fetchDocumentAndUploadToBucket();
        DigiLockerController.saveDocumentDeclaration();

        
        Test.stopTest();
        
    }

    @IsTest
    static void testDigiLockerMethodsForAccount(){
        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Program_Eligible_Documents__c programDoc = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        Test.startTest();
        generateSession('Account');
        Test.setMock(HttpCalloutMock.class, new DigiLockerMockSuccessResponse());
        DigiLockerController DigiLockerController = new DigiLockerController();
        DigiLockerController.getReturnUrl();
        DigiLockerController.setReturnUrl('www.google.com');
        DigiLockerController.getObjectType();
        DigiLockerController.setObjectType('Account');
        DigiLockerController.getRecordId();
        DigiLockerController.setRecordId(objAccount.Id);
        DigiLockerController.initializeDigiLockerSession();
        DigiLockerController.fetchDocumentsFromDigiLocker();
        Test.setMock(HttpCalloutMock.class, new DigiLockerMockListDocumentsResponse());
        DigiLockerController.getDigiLockerDocuments();
        // Test.setMock(HttpCalloutMock.class, new DigiLockerMockGetDocumentResponse());
        
        Map<String, String> testMap = new Map<String, String>{
            programDoc.Id => 'digilocker_doc_123'
        };
        DigiLockerController.jsonMapOfProgramSchIdVsDigiId = JSON.serialize(testMap);
        DigiLockerController.fetchDocumentAndUploadToBucket();
        DigiLockerController.saveDocumentDeclaration();
        DigiLockerController.getDocumentType('aadhar');
        DigiLockerController.getDocumentType('passport');
        DigiLockerController.getDocumentType('test');

        
        Test.stopTest();
        
    }

    @isTest
    static void testDigiLockerMethodForClasses(){
        DigiLockerRequest DigiLockerRequest = new DigiLockerRequest();
        DigiLockerResponse DigiLockerResponse = new DigiLockerResponse();
        DigiLockerListDocumentsResponse DigiLockerListDocumentsResponse = new DigiLockerListDocumentsResponse();
    }

    public static Boolean generateSession(String type) {
        SessionManager objManager = new SessionManager();
        if(type == 'Lead') {
            List<Lead> lstLead = [SELECT id FROM Lead LIMIT 1];
            return objManager.loginSuccessFull(lstLead[0].Id,'Lead', null);
        } else {
            List<Account> lstAccount = [SELECT id FROM Account LIMIT 1];
            return objManager.loginSuccessFull(lstAccount[0].Id,'Account', null);
        }
        
    }

    private class DigiLockerMockSuccessResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true, "status_code": 200 ,"data": {"client_id": "test-client-123", "url": "https://test.digilocker.gov.in/auth", "token": "test-token-123", "expiry_seconds": 3600}}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    // Mock class for list documents response
    private class DigiLockerMockListDocumentsResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true, "data": {"documents": [{"name": "Aadhaar Card", "doc_type": "identity", "file_id": "digilocker_aadhaar_123", "issuer": "UIDAI"}, {"name": "PAN Card", "doc_type": "identity", "file_id": "digilocker_pan_123", "issuer": "Income Tax"}]}}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    // Mock class for get document response
    private class DigiLockerMockGetDocumentResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/pdf');
            res.setBodyAsBlob(Blob.valueOf('Test PDF Content'));
            res.setStatusCode(200);
            return res;
        }
    }
}