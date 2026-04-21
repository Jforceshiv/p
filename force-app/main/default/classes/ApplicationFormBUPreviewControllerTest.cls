/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 09-02-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class ApplicationFormBUPreviewControllerTest {

    @IsTest
    static void leadRelated(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objLead.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Applied', objLead.Id, null, 'www.google.com');
        insert new Work_Experience__c(Lead__c = objLead.Id);
        PageReference pageRef = Page.ApplicationFormBUPreview;
        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationFormBUPreviewController applicationFormBUPreviewController = new ApplicationFormBUPreviewController();
    }

    @IsTest
    static void accountRelated(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Program_Eligible_Documents__c programeligibleDocument = [SELECT Id FROM Program_Eligible_Documents__c LIMIT 1];
        insert new Work_Experience__c(Account__c = objAccount.Id);
        PageReference pageRef = Page.ApplicationFormBUPreview;
        ApexPages.currentPage().getParameters().put('id',objAccount.Id);
        ApplicationFormBUPreviewController applicationFormBUPreviewController = new ApplicationFormBUPreviewController();
    }

}