/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-17-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class UMASSOnlinembaControllerTest {
    
    /**
    * @description 
    * @author Hrithik Gupta | 12-27-2024 
    **/
    @testSetup
    static void setupTestData(){
       School__c school = GenericMethodTest.createSchoolBySchoolName('UMASS');
       Program__c mBAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'UMASS-Global MBA');
       Batch__c mBABatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id,mBAProgram.Id);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-27-2024 
    **/
    @isTest
    static void testHandleSubmit_Success() {
        Test.startTest();
        
        Test.setCurrentPage(Page.master_of_business_administration); 
        ApexPages.currentPage().getParameters().put('utm_campaign', 'Test Campaign');
        ApexPages.currentPage().getParameters().put('utm_content', 'Test Content');
        ApexPages.currentPage().getParameters().put('utm_medium', 'Test Medium');
        ApexPages.currentPage().getParameters().put('utm_placement', 'Test Placement');
        ApexPages.currentPage().getParameters().put('utm_source', 'Test Source');
        ApexPages.currentPage().getParameters().put('utm_term', 'Test Term');
        ApexPages.currentPage().getParameters().put('utm_campaign_id', '12345');
        ApexPages.currentPage().getParameters().put('utm_adset_id', '67890');
        ApexPages.currentPage().getParameters().put('utm_ad_id', '112233');
        ApexPages.currentPage().getParameters().put('utm_exp', 'Test Exp');
        ApexPages.currentPage().getParameters().put('utm_intent', 'Test Intent');
        ApexPages.currentPage().getParameters().put('utm_medium_insead', 'Test Insead');
        ApexPages.currentPage().getParameters().put('gclid', 'gclid_value');
        
        UMASSOnlinembaController controller=new UMASSOnlinembaController();
        controller.objLead = new Lead();
        controller.objLead.FirstName = 'Test';
        controller.objLead.LastName = 'Lead';
        controller.objLead.Email = 'emailId@gmail.com';
        
        // Assert lead creation
        PageReference result = controller.handleSubmit();
               
        Test.stopTest();
    }

    @isTest
    static void UMASSOnlinembaControllerhandleWithRegistrationNumber(){
        PageReference pageRef = Page.PaymentAcknowledgement;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('referenceNumber', '24078646899');
        Test.startTest();
        UMASSOnlinembaController VLPC=new UMASSOnlinembaController();
        VLPC.objLead=new Lead();
        Test.stopTest();
    }

    @isTest
    static void testGetGlobalStateAndCountryValues() {
        Test.startTest();
        
        UMASSOnlinembaController controller = new UMASSOnlinembaController();
        List<SelectOption> countryOptions = controller.getGlobalStateAndCountryValues();
        
        // Assert the options contain some values
        System.assert(countryOptions.size() > 1, 'Country options should not be empty.');
        
        Test.stopTest();
    }

    @isTest
    static void testGetWorkExperience() {
        Test.startTest();
        
        UMASSOnlinembaController controller = new UMASSOnlinembaController();
        List<SelectOption> experienceOptions = controller.getWorkExperience();
        controller.init();
        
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
        
        UMASSOnlinembaController controller = new UMASSOnlinembaController();
        List<SelectOption> graduationYearOptions = controller.getGraduationYearExpectedGraduationYear();
        controller.init();
        
        // Assert the options contain some values
        System.assert(graduationYearOptions.size() > 1, 'Graduation Year options should not be empty.');
        
        Test.stopTest();
    }

    
}