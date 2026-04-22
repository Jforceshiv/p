/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-06-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public with sharing class ApplicationFormBUControllerTest {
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
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'BU');
        GenericMethodTest.createErrorCatalog('400','SYSTEM_Exception','SYSTEM_Exception','ApplicationPaymentController.configurePaymentOptions');
        Program_Eligible_Documents__c  programEligibleDoc = GenericMethodTest.createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(objLead.Program__c, true, 'test', 'test');
        Program_Scholarship__c programScholarship = GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objLead.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', objLead.Id, null, 'www.google.com');
        insert new Work_Experience__c(Lead__c = objLead.Id);
        update new Program_Eligible_Documents__c(Id = programEligibleDoc.Id,Max_File_Size__c = '1028');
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
            ApplicationFormBUController applicationFormController = new ApplicationFormBUController();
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
            applicationFormController.postalCode = '560001';
            applicationFormController.updateAddressDetails();
            applicationFormController.nextPage();
            applicationFormController.getDocumentType();
            applicationFormController.consentDateTime();
            applicationFormController.verifyDEBID();
            applicationFormController.updateSaveNameVerify();
            applicationFormController.redirectURL = 'PageNotFound';
            applicationFormController.redirectOnFailed();
            applicationFormController.logOut();
            
            Cookie sessionId = ApexPages.currentPage().getCookies().get('JSESSIONID');
            String sessionToken = sessionId != null ? sessionId.getValue() : null;
            // System.assertNotEquals(null, sessionToken, 'Invalid Session');
        }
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