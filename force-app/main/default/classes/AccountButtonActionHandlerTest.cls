/**
 * @description       : Test class for show account details on document verification page
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest(seeAllData=false)
public class AccountButtonActionHandlerTest {

    /**
    * @description Setup the data required for all the test methods
    * @return void
    * @author HrithikGupta | 07-23-2024 
    **/
    @testSetup
    static void setupTestData(){
        Program__c program = new Program__c(Name = 'TestProgram');
        insert program; 

        Service_Provider__c service = new Service_Provider__c(Name = 'TestService', Email__c = 'test@gmail.com');
        insert service;

        school__c school= new school__c(Name = 'VIT',School_Name__c = 'Test_School', Folder_Name__c = 'test');
        insert school;

        Account account = new Account( Reference_Number__c = '12345678900987',FirstName = 'Test',LastName = 'Test',Program__c = program.Id ,Service_Provider__c = service.Id,
       school__c = school.Id,Year_Obtained_12th__c = '2018',HSC_Education_Board__c = 'State',
        Name_of_Institution_12th__c = 'College',Location_of_Institution_12th__c = 'Thane',Course_Name_Graduation__c = 'BSC',Degree_granting_Institution__c = 'Mumbai - University',
        Total_Duration_in_Years_Graduation__c = '3' ,Year_Obtained_Graduation__c = '3' ,Graduation_Marks__c = 64.0 ,Have_you_Completed_Post_Graduation__c = true ,
        Course_Name_Post_Graduation__c = 'MSC',Total_Duration_in_Years_Post_Graduation__c = '2' ,Degree_granting_Institution_Post_Graduat__c = 'Mumbai - University',
        Year_Obtained_Post_Graduation__c = '2' );
        insert account;
    }

    /**
    * @description Mehtod to test getAccountDetails
    * @return void
    * @author HrithikGupta | 07-23-2024 
    **/
    @isTest
    static void getAccountDetailsTest(){
        Test.startTest();
        Account account = [select Id from Account WHERE Reference_Number__c = '12345678900987' LIMIT 1];
        AccountButtonActionHandler.AccountDetails accountDetails = AccountButtonActionHandler.getAccountDetails(account.Id);
        //AccountButtonActionHandler.AccountDetails accountDetails = AccountButtonActionHandler.getAccountDetails(account.Id);
        Test.stopTest();
        
        System.assertEquals('12345678900987', accountDetails.referenceNumber);
    }
}