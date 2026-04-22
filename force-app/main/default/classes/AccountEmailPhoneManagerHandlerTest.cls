/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-22-2024
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class AccountEmailPhoneManagerHandlerTest {

    /**
    * @description 
    * @author Hrithik Gupta | 10-22-2024 
    **/
    @isTest
    static void testGetAccountEmailPhoneDetails() {
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus - WEB', 'MBA', 'VIT');
        Test.startTest();
        AccountEmailPhoneManagerHandler.getAccountEmailPhoneDetails(objAccount.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-22-2024 
    **/
    @isTest
    static void testUpdateAccountEmailPhoneDetails() {
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Emeritus - WEB', 'MBA', 'VIT');
        String newEmail = 'newemail@example.com';
        String newMobilePhone = '111-222-3333';
        
        Test.startTest();
        AccountEmailPhoneManagerHandler.updateAccountEmailPhoneDetails(objAccount.Id, newEmail, newMobilePhone);
        Test.stopTest();
        
    }
}