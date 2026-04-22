/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-09-2025
 * @last modified by  : Suyog Deshmukh
**/
@IsTest
public with sharing class WelcomeLetterControllerTest {
    @TestSetup
    static void makeData(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'BU');
    }

    @IsTest
    static void method1(){
        Account objAccount = [SELECT Id, School__c FROM Account LIMIT 1];
        Test.startTest();
        WelcomeLetterController objWelcomeLetterController = new WelcomeLetterController();
        objWelcomeLetterController.recordId = objAccount.Id;
        objWelcomeLetterController.schoolName = 'BU';
        objWelcomeLetterController.getRecordId();
        objWelcomeLetterController.setRecordId(objAccount.Id);
        objWelcomeLetterController.sentWelcomeLetter();
        Test.stopTest();
        
    }
}