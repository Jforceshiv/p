/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-26-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class EnrollmentsBUControllerTest {
   @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
    }
    @IsTest
    static void leadRelated(){
        Test.startTest();
        Product2 product = [SELECT Id FROM Product2 LIMIT 1];
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'BU');
        GenericMethodTest.createErrorCatalog('400','SYSTEM_Exception','SYSTEM_Exception','ApplicationPaymentController.configurePaymentOptions');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objLead.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', objLead.Id, null, 'www.google.com');
        insert new Work_Experience__c(Lead__c = objLead.Id);
        insert new Payment__c(Lead__c=objLead.Id, Payment_Status__c = 'Payment Made', Merchant_Track_Id__c = '1234', Email__c = 'test@test.com', Amount__c = 1200, Product__c = product.Id, Transaction_Date__c = Datetime.now());
        SessionManager objSession = new SessionManager();
        PageReference pageRef = Page.ApplicationForm;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sid', objLead.School__c);
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', programScholarship.Id);
        Map<String, Object> mapOfObject = new Map<String, Object>{programScholarship.Id => filesUploaded};

        if(generateSession('Lead')) {
            EnrollmentsBUController enrollmentsController = new EnrollmentsBUController();
            enrollmentsController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsController.initializePage();
            enrollmentsController.redirectURL = 'test';
            enrollmentsController.uploadImageToBackend();
            enrollmentsController.redirectOnFailed();
            enrollmentsController.getDocumentType();
            enrollmentsController.getWorkExperienceSalary();
            enrollmentsController.saveDocumentDeclaration();
            enrollmentsController.getWorkExperienceJobFunction();
            enrollmentsController.redirectToApplicationFormPage();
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
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'BU');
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
            EnrollmentsBUController enrollmentsController = new EnrollmentsBUController();
            
            enrollmentsController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            enrollmentsController.uploadImageToBackend();
            Account objAccountDeb = new Account();
            objAccountDeb.DEB_Id__c = '123456789789';
            Account objAccountAbcId = new Account();
            objAccountAbcId.ABC_ID__c = '123456789789';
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
            enrollmentsController.callScholarshipWithdrawnRequest();
            enrollmentsController.verifyDEBID();
            enrollmentsController.nextPage();
            enrollmentsController.submitMyApplication();
            enrollmentsController.updateWorkExperience();
            enrollmentsController.removeExperience();
            enrollmentsController.withdrawOnNoScholarship();

            enrollmentsController.checkPaymentOptionAvailable(objAccount.Id);
            // enrollmentsController.redirectToApplicationFormPagePage();
            enrollmentsController.saveAbcId();
            enrollmentsController.saveDEBId();

            enrollmentsController.objOTP.OtpMode = 'E';
            enrollmentsController.sentOTP();
            enrollmentsController.reSendOTP();
            enrollmentsController.objOTP.enterEmailOtp = '5555';
            enrollmentsController.verifyOTP();
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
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