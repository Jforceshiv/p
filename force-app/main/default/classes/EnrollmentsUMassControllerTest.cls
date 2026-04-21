/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 04-30-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class EnrollmentsUMassControllerTest {
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        
    }
    @IsTest
    static void leadRelated(){
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'UMASS');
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
            EnrollmentsUMassController enrollmentsUMassController = new EnrollmentsUMassController();
            enrollmentsUMassController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsUMassController.redirectURL = 'test';
            enrollmentsUMassController.uploadImageToBackend();
            enrollmentsUMassController.redirectOnFailed();
            enrollmentsUMassController.logOut();
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
    }

    @IsTest
    static void accountRelated(){
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Application Fee'  LIMIT 1];
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'UMASS');
        School__c school = GenericMethodTest.createSchoolBySchoolName('TEST');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, objPricebook, '1', false, 'Pending Payment');
        Program_Eligible_Documents__c programeligibleDocument = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        insert new Work_Experience__c(Account__c = objAccount.Id);
        EnrollmentsUMassController enrollmentsUMassController = new EnrollmentsUMassController();
        enrollmentsUMassController.objSchool=school;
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
            // EnrollmentsUMassController enrollmentsUMassController = new EnrollmentsUMassController();
            enrollmentsUMassController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsUMassController.uploadImageToBackend();
             enrollmentsUMassController.checkPaymentOptionAvailable(objAccount.Id);
             enrollmentsUMassController.callLoanApplicationRequest();
             enrollmentsUMassController.callLoanCancellationApplicationRequest();

            enrollmentsUMassController.redirectToPaymentPage();
            enrollmentsUMassController.redirectToApplicationFormPagePage();
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
    }

    @IsTest
    static void accountRelated2(){
        Test.startTest();
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Application Fee'  LIMIT 1];

        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'UMASS');
        objAccount.Document_Status__c = 'Approved';
        update objAccount;

        School__c school = GenericMethodTest.createSchoolBySchoolName('TEST');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, objPricebook, '1', false, 'Pending Payment');
        Program_Eligible_Documents__c programeligibleDocument = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        insert new Work_Experience__c(Account__c = objAccount.Id);
        
        PageReference pageRef = Page.ApplicationForm;
        Test.setCurrentPage(pageRef);
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', programeligibleDocument.Id);
        Map<String, Object> mapOfObject = new Map<String, Object>{programeligibleDocument.Id => filesUploaded};

        if(generateSession('Account')) {
            EnrollmentsUMassController enrollmentsUMassController = new EnrollmentsUMassController();
            enrollmentsUMassController.objSchool=school;
        }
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