/**
 * @description       : Test class for CreateDocumentOnOnboardingHandler
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 08-23-2024
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class CreateDocumentOnOnboardingHandlerTest {

    /**
    * @description method to test the checkEligibleDocumentMethod
    * @author Hrithik Gupta | 08-23-2024 
    **/
    @isTest
    static void checkEligibleDocumentTest(){

         Document__c doc1 = new Document__c(Document_Name__c = 'Doc1');
        Document__c doc2 = new Document__c(Document_Name__c = 'Doc2');     

        insert new List<Document__c>{ doc1, doc2 };
        
        Eligible_Documents__c EligibleDoc1 = new Eligible_Documents__c(Document_Name__c = 'Doc1');
        Service_Provider_Onboarding_Eligible_Doc__c SPOEligibleDoc1 = new Service_Provider_Onboarding_Eligible_Doc__c(
            Service_Provider_Type__c = 'Society',
            Eligible_Documents__c = EligibleDoc1.Id
        );
        
        Eligible_Documents__c EligibleDoc2 = new Eligible_Documents__c(Document_Name__c = 'Doc4');
        Service_Provider_Onboarding_Eligible_Doc__c SPOEligibleDoc2 = new Service_Provider_Onboarding_Eligible_Doc__c(
            Service_Provider_Type__c = 'Society',
            Eligible_Documents__c = EligibleDoc2.Id
        );

        insert new List<Service_Provider_Onboarding_Eligible_Doc__c>{ SPOEligibleDoc1, SPOEligibleDoc2 };
        
        List<Service_Provider_Onboarding_Eligible_Doc__c> lst = [SELECT Id FROM Service_Provider_Onboarding_Eligible_Doc__c WHERE Service_Provider_Type__c = 'Society'];
        System.debug('lst size-->'+lst.size());

        CreateDocumentOnOnboardingHandler.Request req = new CreateDocumentOnOnboardingHandler.Request();
        req.lstDocument = new List<Document__c>{ doc1, doc2} ;
        req.serviceProviderType = 'Society';

        Test.startTest();
        List<CreateDocumentOnOnboardingHandler.Response> responses = CreateDocumentOnOnboardingHandler.checkEligibleDocument(new List<CreateDocumentOnOnboardingHandler.Request>{ req });
        Test.stopTest();

        System.assertEquals(1, responses.size(), 'There should be one response');
    }
}