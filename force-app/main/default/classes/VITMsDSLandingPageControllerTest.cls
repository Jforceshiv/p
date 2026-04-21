/**
 * @description       : Test class for VITMsDSLandingPageController
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 12-17-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class VITMsDSLandingPageControllerTest {
    /**
    * @description Setting Up the data for test class
    * @author HrithikGupta | 08-20-2024
    **/
    @testSetup
    static void setupTestData(){
       School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
       Program__c msDSProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'VIT-Data Science');
       Batch__c msDSBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id,msDSProgram.Id);
       school.SMS_API_Code_Feed_Id__c = '395522';
       update school;
    }

    /**
    * @description Test method for VITMsDSLandingPageController Handel Sumbit Method 
    * @author HrithikGupta | 08-20-2024 
    **/
    @isTest
    static void testHandleSubmit_Success() {
        
        VITMsDSLandingPageController controller=new VITMsDSLandingPageController();
        controller.objLead = new Lead();
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'emailId123@gmail.com';
        controller.objLead.Countrycode = 'IN';
        controller.objLead.Country_Dialing_Code__c = '+91';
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
    * @description Test method for VITMsDSLandingPageController with registration number 
    * @author HrithikGupta | 08-20-2024
    **/
    @isTest
    static void VITMsDSLandingPageControllerhandleWithRegistrationNumber(){
        PageReference pageRef = Page.PaymentAcknowledgement;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('registrationNo', '24078646899');
        Test.startTest();
        VITMsDSLandingPageController VLPC=new VITMsDSLandingPageController();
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
        
        VITMsDSLandingPageController controller = new VITMsDSLandingPageController();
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
        
        VITMsDSLandingPageController controller = new VITMsDSLandingPageController();
        List<SelectOption> experienceOptions = controller.getWorkExperience();
        
        // Assert the options contain some values
        System.assert(experienceOptions.size() > 1, 'Work experience options should not be empty.');
        
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-14-2025 
    **/
    @isTest
    static void testGetGraduationYearExpectedGraduationYear() {
        Test.startTest();
        
        VITMsDSLandingPageController controller = new VITMsDSLandingPageController();
        List<SelectOption> graduationYearOptions = controller.getGraduationYearExpectedGraduationYear();
        
        // Assert the options contain some values
        System.assert(graduationYearOptions.size() > 1, 'Graduation Year options should not be empty.');
        
        Test.stopTest();
    }
}