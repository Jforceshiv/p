/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-31-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class UploadDigitalAssetDocumentControllerTest {

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{"Message":"Data retrival successful.","Status":"Process Success","Resource":[{"StudentID":"372071","Program":"","email":"gupta.arpita2511@gmail.com","stdname":"Arpita Gupta","fathername":"","mobile":"8757763760","cdate":"Sep 20 2024  7:22PM","institutename":"","InstituteID":"","ipaddress":"192.168.10.37","programcode":"092400372071","mode":"","AdmissionDate":"","AdmissionDetails":"","UniversityName":"","CourseName":"","ABCID":"681011133060","DEBUniqueID":"092400372071","Gender":"Female","DOB":"26/02/2006","_list":null}]}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
            
        }
    }
    
    @TestSetup
    static void makeData(){
        Service_Provider__c sp = GenericMethodTest.createServiceProviderWithRegionalSales('WEST','Test SP');
        Service_Provider__c ro = GenericMethodTest.createSpForRegionalsales('RO User');
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
       
        User user = new User();
        user.Alias = 'standt';
        user.Email = 'test@gmail.com';
        user.EmailEncodingKey = 'UTF-8';
        user.LastName = 'Testing';
        user.LanguageLocaleKey = 'en_US';
        user.LocaleSidKey = 'en_US';
        user.ProfileId = profile.Id;
        user.TimeZoneSidKey = 'America/Los_Angeles';
        user.UserName = 'testet3141@testorg.com';
        insert user;

        User roUser = new User();
        roUser.Alias = 'rotest';
        roUser.Email = 'ro@gmail.com';
        roUser.EmailEncodingKey = 'UTF-8';
        roUser.LastName = 'ROTesting';
        roUser.LanguageLocaleKey = 'en_US';
        roUser.LocaleSidKey = 'en_US';
        roUser.ProfileId = profile.Id;
        roUser.TimeZoneSidKey = 'America/Los_Angeles';
        roUser.UserName = 'roTesting@gmail.com';
        insert roUser;


        Service_Provider_User__c spUser = new Service_Provider_User__c();
        spUser.Service_Provider__c = sp.Id;
        spUser.User__c = user.Id;
        spUser.Email__c = 'test@gmail.com';
        spUser.Head__c = true;
        insert spUser;

        Service_Provider_User__c roUserSPU = new Service_Provider_User__c();
        roUserSPU.Service_Provider__c = ro.Id;
        roUserSPU.User__c = roUser.Id;
        roUserSPU.Email__c = 'ro@gmail.com';
        roUserSPU.Head__c = true;
        insert roUserSPU;

        update new Service_Provider__c(Id = sp.Id, Reports_To__c = ro.Id);

        SP_Digital_Asset__c digitalAsset = new SP_Digital_Asset__c(
            Status__c = 'Draft',
            Service_Provider__c = sp.Id
        );
        insert digitalAsset;

        digitalAsset.Status__c = 'Submitted';
        digitalAsset.Sales_Review_User_Queue__c = roUser.Id;
        update digitalAsset;
    }

    @isTest
    static void testUploadDigitalAssetDocument(){
        SP_Digital_Asset__c digitalAsset = [SELECT Id FROM SP_Digital_Asset__c LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new RestMock());
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', digitalAsset.Id);
        Test.startTest();
        
        UploadDigitalAssetDocumentController.isDocumentUploadAllowed(digitalAsset.Id);
        String jsonString = JSON.serialize(filesUploaded);
        String result = UploadDigitalAssetDocumentController.uploadDigitalAssetDocument(jsonString);
        Test.stopTest();
    }      

    @isTest
    static void testGetPendingApprovalForRecordAndUpdateApprovalStatus(){
        SP_Digital_Asset__c digitalAsset = [SELECT Id FROM SP_Digital_Asset__c LIMIT 1];
        digitalAsset.Status__c = 'Submitted';
        update digitalAsset;
        Test.setMock(HttpCalloutMock.class, new RestMock());

        Test.startTest();
        ProcessInstanceWorkitem workItem = UploadDigitalAssetDocumentController.getPendingApprovalForRecord(digitalAsset.Id);
        if(workItem == null){
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(digitalAsset.Id);
            Approval.process(req);
        }
        ProcessInstanceWorkitem workItem1 = UploadDigitalAssetDocumentController.getPendingApprovalForRecord(digitalAsset.Id);
        UploadDigitalAssetDocumentController.isReviewRequest(digitalAsset.Id);
        
        if (workItem1 != null) {
            UploadDigitalAssetDocumentController.updateApprovalStatus(digitalAsset.Id, workItem1.Id, 'Approve', 'All good', 'http://testurl.com');
        }
        Test.stopTest();
    }

    @isTest
    static void testIsDocumentUploadAllowed(){
        SP_Digital_Asset__c digitalAsset = [SELECT Id FROM SP_Digital_Asset__c LIMIT 1];
        digitalAsset.Status__c = 'Draft';
        update digitalAsset;
        Test.startTest();
        UploadDigitalAssetDocumentController.isDocumentUploadAllowed(digitalAsset.Id);
        Test.stopTest();
    }

      
    @isTest
    static void testIsReviewRequest(){
        SP_Digital_Asset__c digitalAsset = [SELECT Id FROM SP_Digital_Asset__c LIMIT 1];
        
        Test.startTest();
        ProcessInstanceWorkitem workItem = UploadDigitalAssetDocumentController.getPendingApprovalForRecord(digitalAsset.Id);
        if(workItem == null){
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(digitalAsset.Id);
            Approval.process(req);
        }
        ProcessInstanceWorkitem workItem1 = UploadDigitalAssetDocumentController.getPendingApprovalForRecord(digitalAsset.Id);
        digitalAsset.Status__c = 'Marketing Approved';
        update digitalAsset;
        UploadDigitalAssetDocumentController.isReviewRequest(digitalAsset.Id);
        
        if (workItem1 != null) {
            UploadDigitalAssetDocumentController.updateApprovalStatus(digitalAsset.Id, workItem1.Id, 'Approve', 'All good', 'http://testurl.com');
        }
        Test.stopTest();
    }

}