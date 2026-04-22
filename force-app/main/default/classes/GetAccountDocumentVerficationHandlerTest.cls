/**
 * @description       : Test class for GetAccountDocumentforVerficationHandler
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-12-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class GetAccountDocumentVerficationHandlerTest {
    /**
    * @description Setup the data required for all the test methods
    * @author HrithikGupta | 07-23-2024 
    **/
    @testSetup
    static void setupTestData(){

        Account account =  GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus-WEB', 'VIT-MBA', 'VIT');

        Document__c document1 = new Document__c( Document_Name__c = 'Test Document 1', Document_Url__c = 'https://example.com/document1',Status__c = 'Document Created', Account__c = account.Id);
        Document__c document2 = new Document__c(Document_Name__c = 'Test Document 2',Document_Url__c = 'https://example.com/document2',Status__c = 'Document Submitted',Account__c = account.Id);
        insert new List<Document__c>{ document1, document2 };
        Program_Scholarship__c programScholarship1 = new Program_Scholarship__c(Discount__c = 10,Scholarship_Name__c = 'Test1');
        Program_Scholarship__c programScholarship2 = new Program_Scholarship__c(Discount__c = 10,Scholarship_Name__c = 'Test2');
        insert new List<Program_Scholarship__c>{ programScholarship1, programScholarship2 };
        Scholarship_Application__c scholarshipApplication1 = new Scholarship_Application__c(Account__c = account.Id, Scholarship_Status__c = 'Applied',Program_Scholarship__c = programScholarship1.Id,Document_Url__c= 'https://example.com/document2');
        Scholarship_Application__c scholarshipApplication2 = new Scholarship_Application__c(Account__c = account.Id, Scholarship_Status__c = 'Approved',Program_Scholarship__c = programScholarship2.Id,Document_Url__c= 'https://example.com/document2');
        insert new List<Scholarship_Application__c> { scholarshipApplication1, scholarshipApplication2 };
    }

    /**
    * @description Test GetDocumentName Method
    * @author HrithikGupta | 07-23-2024 
    **/
    // @isTest
    // static void testGetDocumentNames(){
    //     Test.startTest();
    //     Account account = [SELECT Id FROM Account WHERE PersonMobilePhone = '9854120124' LIMIT 1];
    //     GetAccountDocumentforVerficationHandler.getDocumentNames(account.Id);
    //     Test.stopTest();
    // }

    /**
    * @description Test GetDocumentName Method without account
    * @author HrithikGupta | 07-23-2024 
    **/
    @isTest
    static void testGetDocuments_CheckNull(){
        Test.startTest();
        GetAccountDocumentforVerficationHandler.getDocuments(null);
        Test.stopTest();
    }

    /**
    * @description Test GetDocumentName Method with wrong account Id
    * @author HrithikGupta | 07-23-2024 
    **/
    @isTest
    static void testGetDocuments_ExceptionHandling(){
        Test.startTest();
        GetAccountDocumentforVerficationHandler.getDocuments('a00dM00000DF51bQAD');
        Test.stopTest();
    }

    /**
    * @description Test GetDocumentRecord Method 
    * @author HrithikGupta | 07-23-2024 
    **/
    // @isTest
    // static void testGetDocumentRecordforGeneralDocument() {
    //     Test.startTest();
    //     Document__c document = [SELECT Id FROM Document__c WHERE Document_Name__c = 'Test Document 1'];
    //     GetAccountDocumentforVerficationHandler.getDocumentRecord(document.Id,'General-Document');
    //     Test.stopTest();
    // }

    
    /**
    * @description 
    * @author Hrithik Gupta | 10-16-2024 
    **/
    // @isTest
    // static void testGetDocumentRecordforScholarshipDocumentwithApplied() {
    //     Test.startTest();
    //     Scholarship_Application__c scholarshipApplication = [SELECT Id FROM Scholarship_Application__c WHERE Scholarship_Name__c = 'Test1'];
    //     GetAccountDocumentforVerficationHandler.getDocumentRecord(scholarshipApplication.Id,'Scholarship-Document');
    //     Test.stopTest();
    // }

    /**
    * @description 
    * @author Hrithik Gupta | 10-16-2024 
    **/
    // @isTest
    // static void testGetDocumentRecordforScholarshipDocumentwithApproved() {
    //     Test.startTest();
    //     Scholarship_Application__c scholarshipApplication = [SELECT Id FROM Scholarship_Application__c WHERE Scholarship_Name__c = 'Test2'];
    //     GetAccountDocumentforVerficationHandler.getDocumentRecord(scholarshipApplication.Id,'Scholarship-Document');
    //     Test.stopTest();
    // }

    /**
    * @description  Test GetDocumentRecord Method without account
    * @author HrithikGupta | 07-23-2024 
    **/
    // @isTest
    // static void testGetDocumentRecord_CheckNull() {
    //     Test.startTest();
    //     GetAccountDocumentforVerficationHandler.getDocumentRecord(null,'General-Document');
    //     Test.stopTest();
    // }

    /**
    * @description  Test GetDocumentRecord Method with wrong account Id
    * @author HrithikGupta | 07-23-2024 
    **/
    // @isTest
    // static void testGetDocumentRecord_ExceptionHandling() {
    //     Test.startTest();
    //     GetAccountDocumentforVerficationHandler.getDocumentRecord('001dM00000Jn3jOQAR','General-Document');
    //     Test.stopTest();
    // }

    /**
    * @description  Test Update Document Details Method 
    * @author HrithikGupta | 08-21-2024 
    **/
    // @isTest
    // static void testUpdateDocumentDetailsforGeneralDocument(){
    //     Test.startTest();
    //     Document__c document = [SELECT Id,Status__c,Reason__c,Name FROM Document__c WHERE Document_Name__c = 'Test Document 1'];
    //     GetAccountDocumentforVerficationHandler.DocumentDetail docDetail = new GetAccountDocumentforVerficationHandler.DocumentDetail();
    //     docDetail.documentStatus = 'Query Raised to L1';
    //     docDetail.reason = 'Testing';
    //     docDetail.documentName = document.Name;
    //     docDetail.documentId = document.Id;
    //     docDetail.documentType = 'General-Document';
    //     GetAccountDocumentforVerficationHandler.updateDocumentDetails(docDetail);
    //     Test.stopTest();
    // }

    // /**
    // * @description 
    // * @author Hrithik Gupta | 10-16-2024 
    // **/
    // @isTest
    // static void testUpdateDocumentDetailsforScholarshipDocumentwithDocumentApproved(){
    //     Test.startTest();
    //     Scholarship_Application__c scholarshipApplication = [SELECT Id FROM Scholarship_Application__c WHERE Scholarship_Name__c = 'Test1'];
    //     GetAccountDocumentforVerficationHandler.DocumentDetail docDetail = new GetAccountDocumentforVerficationHandler.DocumentDetail();
    //     docDetail.documentStatus = 'Query Raised to L1';
    //     docDetail.reason = 'Testing';
    //     docDetail.documentId = scholarshipApplication.Id;
    //     docDetail.documentType = 'Scholarship-Document';
    //     GetAccountDocumentforVerficationHandler.updateDocumentDetails(docDetail);
    //     Test.stopTest();
    // }

    // /**
    // * @description 
    // * @author Hrithik Gupta | 10-16-2024 
    // **/
    // @isTest
    // static void testUpdateDocumentDetailsforScholarshipDocumentwithDocumentRejected(){
    //     Test.startTest();
    //     Scholarship_Application__c scholarshipApplication = [SELECT Id FROM Scholarship_Application__c WHERE Scholarship_Name__c = 'Test1'];
    //     GetAccountDocumentforVerficationHandler.DocumentDetail docDetail = new GetAccountDocumentforVerficationHandler.DocumentDetail();
    //     docDetail.documentStatus = 'Document Approved';
    //     docDetail.reason = 'Testing';
    //     docDetail.documentId = scholarshipApplication.Id;
    //     docDetail.documentType = 'Scholarship-Document';
    //     GetAccountDocumentforVerficationHandler.updateDocumentDetails(docDetail);
    //     Test.stopTest();
    // }

    // /**
    // * @description  Test Update Document Details Method without document
    // * @author HrithikGupta | 08-21-2024 
    // **/
    // @isTest
    // static void testUpdateDocumentDetails_CheckNull() {
    //     Test.startTest();
    //     GetAccountDocumentforVerficationHandler.DocumentDetail docDetail = new GetAccountDocumentforVerficationHandler.DocumentDetail();
    //     docDetail.documentStatus = 'Document Approved';
    //     docDetail.reason = 'Testing';
    //     docDetail.documentId = null;
    //     docDetail.documentType = 'Scholarship-Document';
    //     GetAccountDocumentforVerficationHandler.updateDocumentDetails(docDetail);
    //     Test.stopTest();
    // }
    
    /**
    * @description 
    * @author Hrithik Gupta | 01-29-2025 
    **/
    @isTest
    static void testGetDEBDetails(){
        Test.startTest();
        Account account = [SELECT Id FROM Account WHERE PersonMobilePhone = '9854120124' LIMIT 1];
        GetAccountDocumentforVerficationHandler.getDEBDetails(account.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-29-2025 
    **/
    @isTest
    static void testUpdateDEBs(){
        Test.startTest();
        Account account = [SELECT Id FROM Account WHERE PersonMobilePhone = '9854120124' LIMIT 1];
        GetAccountDocumentforVerficationHandler.updateDEB(account.Id,'DEB Verified','Testing');
        Test.stopTest();
    }

    @isTest
    static void testUpdateDocumentsDetailsWithNull(){
        List<GetAccountDocumentforVerficationHandler.DocumentsDetails> lstDocumentsDetails = new List<GetAccountDocumentforVerficationHandler.DocumentsDetails>();
        Test.startTest();
        GetAccountDocumentforVerficationHandler.updateDocumentsDetails(lstDocumentsDetails);
        Test.stopTest();
    }

    @isTest
    static void testGetDocumentsAndUpdateDocumentsDetails1(){
        Test.startTest();
        Account account = [SELECT Id FROM Account WHERE PersonMobilePhone = '9854120124' LIMIT 1];
        List<GetAccountDocumentforVerficationHandler.DocumentsDetails> lstDocumentsDetails = new List<GetAccountDocumentforVerficationHandler.DocumentsDetails>();

        lstDocumentsDetails = GetAccountDocumentforVerficationHandler.getDocuments(account.Id);

        for (GetAccountDocumentforVerficationHandler.DocumentsDetails documentsDetails : lstDocumentsDetails) {
            if(documentsDetails.documentType == 'General-Document'){
                documentsDetails.documentStatus = 'Raise Query to L1';
                documentsDetails.admissionCounsellor = 'Ashlesha Waghmare';
            }else{
                documentsDetails.documentStatus = 'Raise Query to L1';
                documentsDetails.admissionCounsellor = 'Ashlesha Waghmare';
            }
        }

        GetAccountDocumentforVerficationHandler.updateDocumentsDetails(lstDocumentsDetails);
        Test.stopTest();
    }


    @isTest
    static void testGetDocumentsAndUpdateDocumentsDetails2(){
        Test.startTest();
        Account account = [SELECT Id FROM Account WHERE PersonMobilePhone = '9854120124' LIMIT 1];
        update new Account(Id = account.Id,Query_Raised__c = true);
        List<GetAccountDocumentforVerficationHandler.DocumentsDetails> lstDocumentsDetails = new List<GetAccountDocumentforVerficationHandler.DocumentsDetails>();

        lstDocumentsDetails = GetAccountDocumentforVerficationHandler.getDocuments(account.Id);

        for (GetAccountDocumentforVerficationHandler.DocumentsDetails documentsDetails : lstDocumentsDetails) {
            if(documentsDetails.documentType == 'General-Document'){
                documentsDetails.documentStatus = 'Document Approved';
                documentsDetails.admissionCounsellor = 'Ashlesha Waghmare';
            }else{
                documentsDetails.documentStatus = 'Document Approved';
                documentsDetails.admissionCounsellor = 'Ashlesha Waghmare';
            }
        }

        GetAccountDocumentforVerficationHandler.updateDocumentsDetails(lstDocumentsDetails);
        Test.stopTest();
    }

}