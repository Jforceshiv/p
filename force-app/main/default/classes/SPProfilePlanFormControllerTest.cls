/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 04-28-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class SPProfilePlanFormControllerTest {
    @testSetup
    static void setup() {
        // Create test data
        Channel_Manager__c cm = new Channel_Manager__c(Name = 'Test',Email__c='test@gmauil.com',Mobile_Number__c = '1234567890');
        insert cm;
        Service_Provider_Enquiry__c spe = new Service_Provider_Enquiry__c(
            
            Competition_Understanding__c = '<table><tr><td>Comp 1</td><td>Detail 1</td></tr></table>',
            Team_Members_Planned__c = '<table><tr><td>Team 1</td><td>Detail 1</td></tr></table>',
            Sales_Marketing_Team__c = '<table><tr><td>Sales</td><td>Detail</td></tr></table>',
            Enrollment_Planned__c = '<table><tr><td>Enroll</td><td>Plan</td></tr></table>',
            Enquiries_Planned__c = '<table><tr><td>Enquiry</td><td>Plan</td></tr></table>',
            Indicative_Promotion_Budget__c = '<table><tr><td>Promo</td><td>Budget</td></tr></table>',
            Email__c = 'test@gmial.com',
            First_Name__c = 'TEST',
            Last_Name__c = 'Test',
            Zone__c = 'North',
            Source__c = 'Digital',
            Mobile_Number__c = '1234567890',
            Channel_Manager__c = cm.Id
        );
        insert spe;

        Test.setFixedSearchResults(new List<Id>{spe.Id});
    }

    @isTest
    static void testControllerWithRecordId() {
        Service_Provider_Enquiry__c spe = [SELECT Id FROM Service_Provider_Enquiry__c LIMIT 1];

        Test.startTest();
        ApexPages.currentPage().getParameters().put('SPEId', spe.Id);

        SPProfilePlanFormController controller = new SPProfilePlanFormController();
        
        // Trigger save method
        controller.save();
        
        // Call picklist methods
        controller.getYesNo();
        controller.getAge();
        controller.getStream();
        controller.getWhoWillManage();
        controller.getNatureOfIndustry();
        controller.getFunctionOfTeam();
        controller.getAnnualHouseholdIncome();
        controller.getInvestmentCapability();
        controller.getTimeLineOption();
        Test.stopTest();
    }

    @isTest
    static void testGetTableValueJSON() {
        String html = '<table><tr><td>Value1</td><td>Value2</td></tr></table>';
        String jsonOutput = SPProfilePlanFormController.getTabelValueJSON(html);
    }

    @isTest
    static void testControllerWithoutRecordId() {
        Test.startTest();
        SPProfilePlanFormController controller = new SPProfilePlanFormController();
        Test.stopTest();
    }
    
    @isTest
    static void testControllerWithId() {
        Service_Provider_Enquiry__c spe = [SELECT Id FROM Service_Provider_Enquiry__c LIMIT 1];
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', spe.Id);

        SPProfilePlanFormController controller = new SPProfilePlanFormController();
        controller.submit();
        
        Test.stopTest();
    }
}