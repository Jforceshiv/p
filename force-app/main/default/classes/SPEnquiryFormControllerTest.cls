/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 04-30-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class SPEnquiryFormControllerTest {


    @isTest
    static void testControllerWithoutId() {
        
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', '');

        ServiceProviderEnquiryFormController controller = new ServiceProviderEnquiryFormController();
       
        Test.stopTest();
    }

    @isTest
    static void testControllerWithId() {
        // Create test record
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
        Test.startTest();
        ApexPages.currentPage().getParameters().put('id', spe.Id);

        ServiceProviderEnquiryFormController controller = new ServiceProviderEnquiryFormController();
        controller.submit();
        
        Test.stopTest();
    }
}