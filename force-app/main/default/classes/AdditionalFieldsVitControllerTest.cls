@isTest
public without sharing class AdditionalFieldsVitControllerTest {
    @TestSetup
    static void makeData(){
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
    }

    @IsTest
    static void methodName(){
        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
        AdditionalFieldsVitController AdditionalFieldsVitController = new AdditionalFieldsVitController();
        AdditionalFieldsVitController.getRecordId();
        AdditionalFieldsVitController.setRecordId(objAccount.Id);
        AdditionalFieldsVitController.saveAdditionalDetails();

        AdditionalFieldsVitController.postalCode = '410203';
        AdditionalFieldsVitController.updateAddressDetails();

        Test.stopTest();
    }
}