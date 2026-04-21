/**
 * @description       : Test class for show account details on document verification page
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 11-28-2024
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class AccountDetailsforDocumentVerficationTest {

    /**
    * @description Mehtod to test getAccountDetails
    * @return void
    * @author HrithikGupta | 07-23-2024 
    **/
    @isTest
    static void getAccountDetailsTest(){
        Test.startTest();
        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus-WEB', 'VIT-MBA', 'VIT');
        AccountDetailsDocumentVerficationHandler.getAccountDetails(account.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-28-2024 
    **/
    @isTest
    static void getWorkExperienceDetailsTest(){

        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus-WEB', 'VIT-MBA', 'VIT');

        Work_Experience__c workExperience = new Work_Experience__c();
        workExperience.Company_Name__c = 'TEST';
        workExperience.Job_Function__c = 'Information Systems/Technology';
        workExperience.Job_Title__c = 'Test Position';
        workExperience.Work_Experience_In_Month__c = 22 ;
        workExperience.Account__c = account.Id;
    
        insert workExperience;
        
        Test.startTest();
        
        AccountDetailsDocumentVerficationHandler.getWorkExperienceDetails(account.Id);
        Test.stopTest();
    }
}