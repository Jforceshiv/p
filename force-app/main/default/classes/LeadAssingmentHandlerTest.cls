/**
 * @description       : 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class LeadAssingmentHandlerTest {

    /**
    * @description 
    * @author HrithikGupta | 07-26-2024 
    **/
    @testSetup
    public static void setupTestData(){
        
        School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c mBAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'MBA');
        Program__c mCAProgram = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'MCA');
        Service_Provider__c westRS = GenericMethodTest.createSpForRegionalsales('West Regional Office');
        Service_Provider__c northRS = GenericMethodTest.createSpForRegionalsales('North Regional Office');
        Service_Provider__c HoRS = GenericMethodTest.createSpForRegionalsales('Head Office');
        HoRS.HO_Service_Provider__c = true;
        update HoRS;

        List<Lead_Routing__c> lstLeadRouting = new List<Lead_Routing__c>();
        lstLeadRouting.add(new Lead_Routing__c(Program__c = mBAProgram.Id, Regional_Sales__c = westRS.Id, Lead_Routing_Priority__c = '3',Percentage__c = 80,Start_Date_Time__c = System.now().addHours(-1),End_Date_Time__c = System.now().addHours(1)));
        lstLeadRouting.add(new Lead_Routing__c(Program__c = mBAProgram.Id, Regional_Sales__c = northRS.Id, Lead_Routing_Priority__c = '2',Lead_Routing_Type__c = 'UTM Source',UTM_Source__c = 'test',Percentage__c = 80,Start_Date_Time__c = System.now().addHours(-1),End_Date_Time__c = System.now().addHours(1)));
        lstLeadRouting.add(new Lead_Routing__c(Program__c = mBAProgram.Id, Regional_Sales__c = northRS.Id, Lead_Routing_Priority__c = '2',Lead_Routing_Type__c = 'UTM Source',UTM_Source__c = 'test',Percentage__c = 20,Start_Date_Time__c = System.now().addHours(-1),End_Date_Time__c = System.now().addHours(1)));
        lstLeadRouting.add(new Lead_Routing__c(Program__c = mBAProgram.Id, Regional_Sales__c = northRS.Id, Lead_Routing_Priority__c = '1',Lead_Routing_Type__c = 'Cities;States',Cities__c = 'Mumbai;Pune;Thane',States__c = 'Maharashtra',Percentage__c = 20,Start_Date_Time__c = System.now().addHours(-1),End_Date_Time__c = System.now().addHours(1)));

        insert lstLeadRouting;

            
        List<Lead> lstLead = new List<Lead>();        
        Lead lead1 = new Lead(LastName = 'lead1', Email = 'test1@gmail.com', Program__c = mBAProgram.Id ,  MobilePhone = '9090909590',City = 'Mumbai',LeadSource = 'Emeritus-WEB', UTM_Source__c = 'test', Service_Provider__c = westRS.Id );
        lstLead.add(lead1);
        Lead lead2 = new Lead(LastName = 'lead2', Email = 'test2@gmail.com', Program__c = mBAProgram.Id ,  MobilePhone = '9090909790',City = 'Mumbai',LeadSource = 'Emeritus-WEB', UTM_Source__c = 'test', Service_Provider__c = westRS.Id);
        lstLead.add(lead2);
        Lead lead3 = new Lead(LastName = 'lead3', Email = 'test3@gmail.com', Program__c = mBAProgram.Id ,  MobilePhone = '9090909490',City = 'Mumbai',LeadSource = 'Emeritus-WEB', UTM_Source__c = 'test', Service_Provider__c = northRS.Id);
        lstLead.add(lead3);
        Lead lead4 = new Lead(LastName = 'lead4', Email = 'test4@gmail.com', Program__c = mCAProgram.Id ,  MobilePhone = '9090909290',City = 'Mumbai',LeadSource = 'Emeritus-WEB', Service_Provider__c = westRS.Id);
        lstLead.add(lead4);

        insert lstLead;
        
        
    } 

    /**
    * @description 
    * @author HrithikGupta | 07-26-2024 
    **/
    @isTest
    static void laedAssingmentToServiceProviderTest(){
        Test.startTest();
        Program__c MBA = [SELECT Id FROM Program__c WHERE Name = 'MBA'];
        Program__c MCA = [SELECT Id FROM Program__c WHERE Name = 'MCA'];
        Lead lead = new Lead(FirstName = 'Test1',LastName = 'Test', Email = 'test5@gmail.com',  Program__c = MBA.Id ,City='Mumbai',  MobilePhone = '9090909010',LeadSource = 'Emeritus - Web',UTM_Source__c = 'test');
        List<Lead> lstLead = new List<Lead>();
        lstLead.add(lead);
        LeadAssingmentHandler leadAssingmentHandler = new LeadAssingmentHandler();
        leadAssingmentHandler.assignLeadToServiceProvider(lstLead);
        Test.stopTest();
    }
    
 
}