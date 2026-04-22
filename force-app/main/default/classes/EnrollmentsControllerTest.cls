/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-11-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class EnrollmentsControllerTest {

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            
            // Handle GCS Upload (Simple string return) or DEB JSON Response
            if (req.getEndpoint().contains('storage.googleapis.com') || req.getMethod() == 'POST') {
                res.setBody('https://storage.googleapis.com/test-bucket/test-file.pdf');
                res.setStatusCode(200);
            } else {
                String fullJson = '{"Message":"Data retrival successful.","Status":"Process Success","Resource":[{"StudentID":"372071","ABCID":"681011133060","DEBUniqueID":"092400372071","Gender":"Female","DOB":"26/02/2006"}]}';
                res.setBody(fullJson);
                res.setStatusCode(200);
            }
            return res;
        }
    }

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
    }
    @IsTest
    static void leadRelated(){
        Test.startTest();
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        GenericMethodTest.createErrorCatalog('400','SYSTEM_Exception','SYSTEM_Exception','ApplicationPaymentController.configurePaymentOptions');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objLead.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', objLead.Id, null, 'www.google.com');
        insert new Work_Experience__c(Lead__c = objLead.Id);
        insert new Payment__c(Lead__c=objLead.Id, Payment_Status__c = 'Payment Made', Merchant_Track_Id__c = '1234', Email__c = 'test@test.com', Amount__c = 1200, Product__c = product.Id, Transaction_Date__c = Datetime.now());
        SessionManager objSession = new SessionManager();
        PageReference pageRef = Page.ApplicationForm;
        Test.setCurrentPage(pageRef);
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', programScholarship.Id);
        Map<String, Object> mapOfObject = new Map<String, Object>{programScholarship.Id => filesUploaded};

        if(generateSession('Lead')) {
            EnrollmentsController enrollmentsController = new EnrollmentsController();
            enrollmentsController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsController.initializePage();
            enrollmentsController.redirectURL = 'test';
            enrollmentsController.uploadImageToBackend();
            enrollmentsController.redirectOnFailed();
            enrollmentsController.getDocumentType();
            enrollmentsController.saveDocumentDeclaration();
            enrollmentsController.logOut();
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
        Test.stopTest();
    }

    @IsTest
    static void accountRelated(){
        Test.startTest();
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Application Fee'  LIMIT 1];
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, objPricebook, '1', false, 'Pending Payment');
        Program_Eligible_Documents__c programeligibleDocument = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        Error_Catalog__c objErrorCatalog = GenericMethodTest.createErrorCatalog('400', 'Something went wrong.', 'SYSTEM_EXCEPTION', 'Something went wrong.');
        insert new Work_Experience__c(Account__c = objAccount.Id);
        SessionManager objSession = new SessionManager();
        PageReference pageRef = Page.ApplicationForm;
        Test.setCurrentPage(pageRef);

        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', programeligibleDocument.Id);
        Map<String, Object> mapOfObject = new Map<String, Object>{programeligibleDocument.Id => filesUploaded};
        Loan_Details__c objLoanDetail = GenericMethodTest.createLoanDetails(objOpportunity.Id, '150000', 'Avanse', '1234567890', true, false, objOpportunity.Product__c);
        LoanApplicationHelper.LoanWrapper objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(objAccount, objOpportunity.Id);

        if(generateSession('Account')) {
            EnrollmentsController enrollmentsController = new EnrollmentsController();
            
            enrollmentsController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsController.uploadImageToBackend();
            Account objAccountDeb = new Account();
            objAccountDeb.DEB_Id__c = '123456789789';
            enrollmentsController.objAccountDeb = objAccountDeb;
            enrollmentsController.initializePage();
            enrollmentsController.getDEBIDVerifiedDetails();
            enrollmentsController.callLoanApplicationRequest();
            enrollmentsController.callLoanCancellationApplicationRequest();
            enrollmentsController.redirectToPaymentPage();
            enrollmentsController.saveDocumentDeclaration();
            enrollmentsController.calloutVerifyDEBId('st', Date.today(), objAccount.Id);
            enrollmentsController.clearDEBVerification();
            enrollmentsController.updateAccountForDebChange();
            enrollmentsController.verifyDEBID();

            enrollmentsController.checkPaymentOptionAvailable(objAccount.Id);
            // enrollmentsController.redirectToApplicationFormPagePage();
            enrollmentsController.saveAbcId();
            enrollmentsController.saveDEBId();
            enrollmentsController.saveAcademicTrack();
            enrollmentsController.callScholarshipWithdrawnRequest();
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
        Test.stopTest();
    }

    @IsTest
    static void testUploadImageToBackend() {
        // 1. Setup Mock for Google Cloud Storage Upload
        Test.setMock(HttpCalloutMock.class, new RestMock());

        // 2. Fetch data created in @TestSetup
        // Lead objLead = [SELECT Id, Program__c, School__c, Reference_Number__c FROM Lead LIMIT 1];
        // Program_Scholarship__c sch = [SELECT Id FROM Program_Scholarship__c LIMIT 1];
        
        // // 3. Create Program Eligible Document to populate mapOfDocLinkIdVsDocRelated
        // Eligible_Document__c ed = new Eligible_Document__c(Document_Name__c = 'Aadhar Card');
        // insert ed;
        
        // Program_Eligible_Documents__c ped = new Program_Eligible_Documents__c(
        //     Program__c = objLead.Program__c,
        //     Eligible_Documents__c = ed.Id,
        //     Is_Additional_Document__c = false
        // );
        // insert ped;

        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAccount.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', null, objAccount.Id, 'www.google.com');
        Error_Catalog__c objErrorCatalog = GenericMethodTest.createErrorCatalog('400', 'Something went wrong.', 'SYSTEM_EXCEPTION', 'Something went wrong.');

        Program_Eligible_Documents__c ped = [SELECT Id, Program__c FROM Program_Eligible_Documents__c LIMIT 1];
        Program_Scholarship__c sch = [SELECT Id FROM Program_Scholarship__c LIMIT 1];


   
        Program_Eligible_Documents__c objPED = GenericMethodTest.createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(ped.Program__c, false, 'Additional - DEB Mismatch Name', 'Additional - DEB Mismatch Name');
        objPED.Is_Additional_Document__c = true;
        update objPED;
                                    
        system.debug(objPED);
        // 4. Initialize Session and Controller
        generateSession('Account');
        EnrollmentsController controller = new EnrollmentsController();
        controller.initializePage();
        
        // 5. Simulate the JSON string sent from the UI for both a standard doc and a scholarship doc
        // The keys must match the IDs in the controller's maps
        Map<String, Object> fileData = new Map<String, Object>();
        fileData.put('fileName', 'testFile.pdf');
        fileData.put('base64Data', 'Base64Content'); // Simplified for test
        fileData.put('contentType', 'application/pdf');
        fileData.put('checkIfDocumentIsMarkedAsProvisional', false);

        Map<String, Object> uploadMap = new Map<String, Object>();
        uploadMap.put(ped.Id, fileData); // For regular document
        uploadMap.put(sch.Id, fileData); // For scholarship document
        uploadMap.put(objPED.Id, fileData); // For additional document

        controller.uplodadedDocumentString = JSON.serialize(uploadMap);

        // 6. Execute method
        Test.startTest();
        controller.uploadImageToBackend();
        Test.stopTest();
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
}