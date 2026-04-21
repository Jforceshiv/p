/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-03-2024
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class LeadTriggerHandlerTest {
    @TestSetup
    static void makeData(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus - Web', 'MBA', 'VIT');
        objLead.FirstName = 'Test2';
        update objLead;

    }
    @IsTest
    static void testLeadTriggerHandler(){
        Test.startTest();
        Test.stopTest();
        
    }
}