/**
 * @description       : 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 08-01-2025
 * @last modified by  : SHIV GUPTA
**/
@isTest
public class LeadEmailPhoneManagerHandlerTest {
    
     /**
    * @description 
    * @author HrithikGupta | 09-16-2024
    * @param 
    **/
    @isTest
    static void testGetLeadEmailPhoneDetails() {
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Service Provider', 'MBA', 'VIT');
        Test.startTest();
        LeadEmailPhoneManagerHandler.getLeadEmailPhoneDetails(objLead.Id);
        Test.stopTest();
    }
    
    
    /**
    * @description 
    * @author HrithikGupta | 09-16-2024
    * @param 
    **/
     @isTest
    static void testUpdateLeadEmailPhoneDetails() {
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Service Provider', 'MBA', 'VIT'); 
        String newEmail = 'newemail@example.com';
        String newMobilePhone = '111-222-3333';
        
        Test.startTest();
        LeadEmailPhoneManagerHandler.updateLeadEmailPhoneDetails(objLead.Id, newEmail, newMobilePhone);
        Test.stopTest();
        
    }
    @isTest
    static void testUpdateFirstVisitIfEmpty() {
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Service Provider', 'MBA', 'VIT'); 
      
      
        String newFirstServiceProviderVisit_c = '2024-09-16T00:00:00Z';
        Test.startTest();
        LeadEmailPhoneManagerHandler.updateFirstVisitIfEmpty(objLead.Id);
        Test.stopTest();

    }
    
        
    
}