/**
 * @description       : Test class for VITMBALandingPageController
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 12-17-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class VITMBALandingPageControllerTest {

    /**
    * @description Setting Up the data for test class
    * @author HrithikGupta | 08-20-2024
    **/
    @testSetup
    static void setupTestData(){
       School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
       Program__c mBAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'VIT-MBA');
       Batch__c mBABatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id,mBAProgram.Id);
    }

    /**
    * @description Test method for VITMBALandingPageController Handel Sumbit Method 
    * @author HrithikGupta | 08-20-2024 
    **/
    @isTest
    static void testHandleSubmit_Success() {
        VITMBALandingPageController controller = new VITMBALandingPageController();
        controller.objLead = new Lead();
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'emailId123@gmail.com';
        controller.objLead.Countrycode = 'IN';
        controller.objLead.Country_Dialing_Code__c = '+91';
        controller.objLead.MobilePhone = '7010820933';
        controller.objLead.City = 'Mumbai';
        
        Test.startTest();
        PageReference resultPage = controller.handleSubmit();
        controller.sentOTP();
        controller.reSendOTP();
        controller.verifyOTP();
        Test.stopTest();
    }

    /**
    * @description Test method for VITMBALandingPageController with registration number 
    * @author HrithikGupta | 08-20-2024
    **/
    @isTest
    static void VITMBALandingPageControllerhandleWithRegistrationNumber(){
        PageReference pageRef = Page.PaymentAcknowledgement;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('referenceNumber', '24078646899');
        Test.startTest();
        VITMBALandingPageController VLPC=new VITMBALandingPageController();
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
        
        VITMBALandingPageController controller = new VITMBALandingPageController();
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
        
        VITMBALandingPageController controller = new VITMBALandingPageController();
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
        
        VITMBALandingPageController controller = new VITMBALandingPageController();
        List<SelectOption> graduationYearOptions = controller.getGraduationYearExpectedGraduationYear();
        
        // Assert the options contain some values
        System.assert(graduationYearOptions.size() > 1, 'Graduation Year options should not be empty.');
        
        Test.stopTest();
    }

}