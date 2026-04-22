/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-07-2025
 * @last modified by  : SHIV GUPTA
**/
@isTest(SeeAllData=false)
public class PublicLinkForUploadedFilesTest {

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');

        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test178@gmail.com', '9000000002','WEB','VIT-MBA','VIT');
        Opportunity objopp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        Loan_Details__c objLoan = new Loan_Details__c();
        
        ObjLoan.Loan_Cancel_Letter_URL__c='';
        insert objLoan; 
           
        Case caseObj = new Case();  
        caseObj.AccountId = objAccount.Id;
        caseObj.Status = 'New';
        caseObj.Origin = 'Email';  
        insert caseObj;
    
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Penguins',
            PathOnClient = 'Penguins.jpg',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert contentVersion;    
        List<ContentDocument> documents = [
            SELECT Id, Title, LatestPublishedVersionId 
            FROM ContentDocument
        ];
        
        //create ContentDocumentLink  record 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseObj.id;
        cdl.ContentDocumentId = documents[0].Id;
        cdl.ShareType = 'V';
        insert cdl;        
    }

    @isTest
    static void unitTest1() {
        Case objCase = [SELECT Id FROM Case LIMIT 1];
        PublicLinkForUploadedFiles.FlowInputs testFlowInput = new PublicLinkForUploadedFiles.FlowInputs();
        testFlowInput.recordId = objCase.Id;

        List<PublicLinkForUploadedFiles.FlowInputs> testFlowInputsList = new List<PublicLinkForUploadedFiles.FlowInputs>();
        testFlowInputsList.add(testFlowInput);
        Test.startTest();
        PublicLinkForUploadedFiles.convertPrivateToPublic(testFlowInputsList);
        Test.stopTest();
        List<ContentDocumentLink> links = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :objCase.Id];
        List<Id> docIds = new List<Id>();
        for(ContentDocumentLink link : links) {
            docIds.add(link.ContentDocumentId);
        }
        List<ContentDistribution> distributions = [SELECT Id FROM ContentDistribution WHERE ContentDocumentId IN :docIds];
        System.assertEquals(1, distributions.size(), 'ContentDistribution should be created for the case');
    }
  @isTest
    static void unitTest2() {
        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        PublicLinkForUploadedFiles.FlowInputs testFlowInput = new PublicLinkForUploadedFiles.FlowInputs();
        testFlowInput.recordId = objAccount.Id;

        List<PublicLinkForUploadedFiles.FlowInputs> testFlowInputsList = new List<PublicLinkForUploadedFiles.FlowInputs>();
        testFlowInputsList.add(testFlowInput);
        Test.startTest();
        PublicLinkForUploadedFiles.convertPrivateToPublic(testFlowInputsList);
        Test.stopTest();
        List<ContentDocumentLink> links = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :objAccount.Id];
        List<Id> docIds = new List<Id>();
        for(ContentDocumentLink link : links) {
            docIds.add(link.ContentDocumentId);
        }
        
    }
}