/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-09-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest(seeAllData=false)
public class UploadDocumentTest {

    @testSetup
    static void setupTestData(){
        Service_Provider_Onboarding__c serviceProvider = GenericMethodTest.createSPOnBoarding('Test','LLP','test@gmail.com','Test');

        Document__c onboardingDocumnet = new Document__c( Status__c = 'Document Submitted', Document_Name__c = 'Lease Deed/Sale Deed', Service_Provider_Onboarding__c	= serviceProvider.Id );
        insert onboardingDocumnet;
    }

    @isTest
     static void getDocumentListTest() {
        
        Service_Provider_Onboarding__c onboarding = [SELECT Id FROM Service_Provider_Onboarding__c LIMIT 1];
        Test.startTest();
        UploadDocument.getDocumentList(onboarding.Id, 'OnBoarding');
        UploadDocument.getServiceProviderOnboaring(onboarding.Id);
        UploadDocument.updateStatus(onboarding.Id, 'Approved');
        Test.stopTest();

    }

    @isTest
    static void uploadFilesTest(){
        Document__c onboardingDocumnet = [SELECT Id FROM Document__c LIMIT 1];
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', onboardingDocumnet.Id);
        Test.startTest();
        UploadDocument.uploadFiles(filesUploaded);
        Test.stopTest();

    }

    @isTest
    static void eligibleOnBardingTest() {
        Document__c onboardingDocumnet = [SELECT Id, Document_Name__c FROM Document__c LIMIT 1];

        EligibleDocumentForOnboarding.Request request = new EligibleDocumentForOnboarding.Request();
        request.lstDocument =new List<Document__c>{onboardingDocumnet};
        request.serviceProviderType = 'LLP';
        List<EligibleDocumentForOnboarding.Request> lstRequest = new List<EligibleDocumentForOnboarding.Request>{request};
        EligibleDocumentForOnboarding.CheckEligibleDocument(lstRequest);
    }
}