/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-30-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class ApplicationFormforSPCRControllerTest {

  @testSetup
    public static void setUpData(){
        Service_Provider__c objSP = GenericMethodTest.createServiceProviderWithRegionalSales('testRs','testSP');
        Service_Provider_Onboarding__c objSPO = GenericMethodTest.createSPOnBoarding('testSPOnboard', 'LLP','test@email.com','TESTRS');
        objSP.Service_Provider_Onboarding__c = objSPO.Id;
        update objSP;
        Eligible_Documents__c eligibleDoc = new Eligible_Documents__c(
           	Document_Name__c = 'Test Document'
        );
        SP_Change_Request_Eligible_Docs__c spcrEligibleDoc = new SP_Change_Request_Eligible_Docs__c(
            Type_of_Change__c = 'Address Change',
            Eligible_Document__c = eligibleDoc.Id
        );
        insert spcrEligibleDoc;
        insert eligibleDoc;
        Service_Provider_Change_Request__c spcr = new Service_Provider_Change_Request__c(
            Type_of_Change__c = 'Address Change',
            Email__c = 'test@test.com',
            Service_Provider__c = objSP.Id
        );
        insert spcr;
        Document__c doc = new Document__c(
            Service_Provider_Change_Request__c = spcr.Id
        );
        insert doc;
    }  

    @isTest
    public static void testhandleSubmit() {

        Service_Provider_Change_Request__c spcr = [SELECT Id, Service_Provider__c FROM Service_Provider_Change_Request__c LIMIT 1];
        Document__c doc = [SELECT Id FROM Document__c LIMIT 1];
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', doc.Id);
        Map<String, Object> mapOfObject = new Map<String, Object>{doc.Id => filesUploaded};

        ApexPages.currentPage().getParameters().put('Id',spcr.Id);
        ApplicationFormforSPCRController controller = new ApplicationFormforSPCRController();
        controller.uplodadedDocumentString = JSON.serialize(mapOfObject);
        controller.handleSubmit();
        controller.uploadImageToBackend();
        controller.submitDocuments(); 
    }
}