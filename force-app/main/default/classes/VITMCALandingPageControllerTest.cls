/**
 * @description       : Test class for VITMCALandingPageController
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 12-17-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class VITMCALandingPageControllerTest {
  
    /**
    * @description Setting Up the data for test class
    * @author HrithikGupta | 08-20-2024
    **/
    @testSetup
    static void setupTestData(){
       School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
       Program__c mCAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'VIT-MCA');
       Batch__c mCABatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id,mCAProgram.Id);
    }

    /**
    * @description Test method for VITMCALandingPageController Handel Sumbit Method 
    * @author HrithikGupta | 08-20-2024 
    **/
    @isTest
    static void testHandleSubmit_Success() {
        
        VITMCALandingPageController controller=new VITMCALandingPageController();
        controller.objLead = new Lead();
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'emailId123@gmail.com';
        controller.objLead.Countrycode = 'IN';
        controller.objLead.MobilePhone = '9999999999';
        controller.objLead.City = 'Mumbai';
        
        Test.startTest();
        PageReference resultPage = controller.handleSubmit();
        controller.sentOTP();
        controller.reSendOTP();
        controller.verifyOTP();
        Test.stopTest();
    }

    /**
    * @description Test method for VITMCALandingPageController with registration number 
    * @author HrithikGupta | 08-20-2024
    **/
    @isTest
    static void VITMCALandingPageControllerhandleWithRegistrationNumber(){
        PageReference pageRef = Page.PaymentAcknowledgement;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('registrationNo', '24078646899');
        Test.startTest();
        VITMCALandingPageController VLPC=new VITMCALandingPageController();
        VLPC.objLead=new Lead();
        Test.stopTest();
    }

    /**
    * @description Test method getGlobalStateAndCountryValues Method 
    * @author HrithikGupta | 08-20-2024
    **/
    @isTest
    static void testGetGlobalStateAndCountryValues() {
        Test.startTest();
        
        VITMCALandingPageController controller = new VITMCALandingPageController();
        List<SelectOption> countryOptions = controller.getGlobalStateAndCountryValues();
        
        // Assert the options contain some values
        System.assert(countryOptions.size() > 1, 'Country options should not be empty.');
        
        Test.stopTest();
    }

    /**
    * @description Test method getWorkExperience Method 
    * @author HrithikGupta | 08-20-2024
    **/
    @isTest
    static void testGetWorkExperience() {
        Test.startTest();
        
        VITMCALandingPageController controller = new VITMCALandingPageController();
        List<SelectOption> experienceOptions = controller.getWorkExperience();
        
        // Assert the options contain some values
        System.assert(experienceOptions.size() > 1, 'Work experience options should not be empty.');
        
        Test.stopTest();
    }

    @isTest
    static void testGetGraduationYearExpectedGraduationYear() {
        Test.startTest();
        
        VITMCALandingPageController controller = new VITMCALandingPageController();
        List<SelectOption> graduationYearOptions = controller.getGraduationYearExpectedGraduationYear();
        
        // Assert the options contain some values
        System.assert(graduationYearOptions.size() > 1, 'Graduation Year options should not be empty.');
        
        Test.stopTest();
    }
}