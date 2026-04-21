/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 05-27-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public class DocumentTriggerHandlerTest {
    @IsTest
    static void testDocumentForLead(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        List<Document__c> lstNewDoc = [SELECT Id, Lead__c, Status__c, Account__c, Admission_Status__c FROM Document__c WHERE Lead__c =:objLead.Id LIMIT 1 ];
        for (Document__c objDoc : lstNewDoc) {
            Document__c doc = objDoc;
            doc.Status__c = 'Document Submitted';
            doc.Document_Url__c = 'https://example.com/doc';
        }
        update lstNewDoc;
    }
    @IsTest
    static void testDocumentForAccount(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        List<Document__c> lstNewDoc = [SELECT Id, Lead__c, Status__c, Account__c, Admission_Status__c FROM Document__c WHERE Account__c =:objAccount.Id LIMIT 1 ];
        for (Document__c objDoc : lstNewDoc) {
            Document__c doc = objDoc;
            doc.Status__c = 'Document Submitted';
            doc.Document_Url__c = 'https://example.com/doc';
        }
        update lstNewDoc;

        DocumentTriggerHandler docHandler = new DocumentTriggerHandler();
        docHandler.syncAccountProvisionalStatus(new Set<Id>{objAccount.Id});
        docHandler.updateProvisionalDocumentOnProvisionalChanges(new Set<Id>{objAccount.Id}, 'Account');
    }
}