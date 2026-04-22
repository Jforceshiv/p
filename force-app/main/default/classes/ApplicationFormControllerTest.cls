/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-08-2025
 * @last modified by  : @BK
**/
@isTest
public without sharing class ApplicationFormControllerTest {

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
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        GenericMethodTest.createErrorCatalog('400','SYSTEM_Exception','SYSTEM_Exception','ApplicationPaymentController.configurePaymentOptions');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objLead.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', objLead.Id, null, 'www.google.com');
        insert new Work_Experience__c(Lead__c = objLead.Id);
    }
    @IsTest
    static void methodName(){
        Test.setMock(HttpCalloutMock.class, new RestMock());
        Program_Scholarship__c programScholarship = [SELECT Id FROM Program_Scholarship__c LIMIT 1];
        List<Lead> lstLead = [SELECT id FROM Lead LIMIT 1];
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
            ApplicationFormController applicationFormController = new ApplicationFormController();
            applicationFormController.calloutVerfyDEBId('fdgdfgdfgfdg', Date.today(), lstLead[0].Id);
            applicationFormController.uplodadedDocumentString = JSON.serialize(mapOfObject);
            applicationFormController.createScholarshipApplication();
            applicationFormController.updateWorkExperience();
            applicationFormController.formSubmit();
            applicationFormController.withdrawOnNoScholarship();
            applicationFormController.uploadImageToBackend();
            applicationFormController.addExperience();
            applicationFormController.removeExperience();
            applicationFormController.getWorkExperienceSalary();
            applicationFormController.getWorkExperienceJobFunction();
            applicationFormController.saveDocumentDeclaration();
            applicationFormController.getDEBIDVerifiedDetails();
            applicationFormController.nextPage();
            applicationFormController.getDocumentType();
            applicationFormController.consentDateTime();
            applicationFormController.verifyDEBID();
            applicationFormController.redirectURL = 'PageNotFound';
            applicationFormController.redirectOnFailed();
            applicationFormController.logOut();
            applicationFormController.postalCode = '400071';
            applicationFormController.updateAddressDetails();
            
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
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

        Program_Eligible_Documents__c ped = [SELECT Id, Program__c FROM Program_Eligible_Documents__c LIMIT 1];
        Program_Scholarship__c sch = [SELECT Id FROM Program_Scholarship__c LIMIT 1];


   
        Program_Eligible_Documents__c objPED = GenericMethodTest.createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(ped.Program__c, false, 'Additional - DEB Mismatch Name', 'Additional - DEB Mismatch Name');
        objPED.Is_Additional_Document__c = true;
        update objPED;
                                    
        system.debug(objPED);
        // 4. Initialize Session and Controller
        generateSession('Lead');
        ApplicationFormController controller = new ApplicationFormController();
        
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