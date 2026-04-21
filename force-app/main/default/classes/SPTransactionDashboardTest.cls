/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-03-2025
 * @last modified by  : Suyog Deshmukh
**/

@isTest
private class SPTransactionDashboardTest {

    @TestSetup
    static void makeData() {

        
        Service_Provider__c objSP = GenericMethodTest.createSpForRegionalsales('TestingSP');
        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com', '9854120124', 'Emeritus - Web', 'MBA', 'VIT');

        update(new Account(Id = account.Id , Service_Provider__c = objSP.Id ));

        SP_Payment_Share__c objSPPS = GenericMethodTest.createSPPaymentShareBySchoolAndMonthAndYearAndSP(account.School__c, account.Service_Provider__c, 'January', '2025');
        SP_Payment_Transaction__c objSPPT =GenericMethodTest.createSPPaymentTransition(objSPPS, account, Date.newInstance(2025, 1, 31), 'VIT', 44000, 'Admission Commission - Credit');
        Service_Provider_Invoice__c objSPI = GenericMethodTest.createServiceProviderInvoiceBySpPaymentShare(objSPPS);

        insertUser();
    
    }

    @future
    public static void insertUser() {
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'Channel Manager'];
        Userrole role = [SELECT Id, Name FROM UserRole WHERE Name = 'Channel Manager'];
        
        User user = new User();
        user.Alias = 'standt';
        user.Email = 'test@gmail.com';
        user.EmailEncodingKey = 'UTF-8';
        user.LastName = 'Testing';
        user.LanguageLocaleKey = 'en_US';
        user.LocaleSidKey = 'en_US';
        user.ProfileId = profile.Id;
        user.TimeZoneSidKey = 'America/Los_Angeles';
        user.UserName = 'testet3141@testorg.com';
        user.userroleid  = role.Id;
        insert user;
    }


    @isTest
    static void testValidatePassword(){
         Service_Provider__c objSP = [SELECT Id, Name FROM Service_Provider__c WHERE Name = 'TestingSP'];
        User user = [SELECT Id,Name FROM User WHERE Email = 'test@gmail.com'];
        
        Service_Provider_User__c objSPU = new Service_Provider_User__c();
        objSPU.Service_Provider__c = objSP.Id;
        objSPU.User__c = user.Id;
        objSPU.Email__c = 'test@gmail.com';
        insert objSPU;
        
        Test.startTest();
        SPTransactionDashboardHandler.validatePassword(user.Id, 'password');
        Test.stopTest();
    }

    @isTest
    static void testGetServiceProviderDeatilsByServiceProvider(){
        Service_Provider__c objSP = [SELECT Id, Name FROM Service_Provider__c WHERE Name = 'TestingSP'];
        User user = [SELECT Id,Name FROM User WHERE Email = 'test@gmail.com'];
        
        Service_Provider_User__c objSPU = new Service_Provider_User__c();
        objSPU.Service_Provider__c = objSP.Id;
        objSPU.User__c = user.Id;
        objSPU.Head__c = true;
        objSPU.Email__c = 'test@gmail.com';
        insert objSPU;

        Test.startTest();
        SPTransactionDashboardHandler.getServiceProviderDeatils(user.Id,'Service Provider Community User');
        Test.stopTest();
    }

    @isTest
    static void testGetServiceProviderDeatilsByRegionalSales(){
        Service_Provider__c objSP = [SELECT Id, Name FROM Service_Provider__c WHERE Name = 'TestingSP'];
        User user = [SELECT Id,Name FROM User WHERE Email = 'test@gmail.com'];
        
        Service_Provider_User__c objSPU = new Service_Provider_User__c();
        objSPU.Service_Provider__c = objSP.Id;
        objSPU.User__c = user.Id;
        objSPU.Head__c = true;
        objSPU.Email__c = 'test@gmail.com';
        insert objSPU;

        Test.startTest();
        SPTransactionDashboardHandler.getServiceProviderDeatils(user.Id,'Regional Office');
        Test.stopTest();
    }

    @isTest
    static void testGetServiceProviderDeatilsByFinanceTeam(){
       Service_Provider__c objSP = [SELECT Id, Name FROM Service_Provider__c WHERE Name = 'TestingSP'];
        User user = [SELECT Id,Name FROM User WHERE Email = 'test@gmail.com'];
        
        Service_Provider_User__c objSPU = new Service_Provider_User__c();
        objSPU.Service_Provider__c = objSP.Id;
        objSPU.User__c = user.Id;
        objSPU.Head__c = true;
        objSPU.Email__c = 'test@gmail.com';
        insert objSPU;
        
        Test.startTest();
        SPTransactionDashboardHandler.getServiceProviderDeatils(user.Id,'Finance Team');
        Test.stopTest();
    }

    @isTest
    public static void testGetSchoolList() {
        Test.startTest();
        List<SPTransactionDashboardHandler.OptionsWrapper> result = SPTransactionDashboardHandler.getSchoolList();
        Test.stopTest();

        System.assertNotEquals(result.size(), 0, 'School list should be returned');
    }

    @isTest
    public static void testGetProgramList() {

        Account objacc = [SELECT School__r.Id FROM Account WHERE PersonEmail = 'test@gmail.com' LIMIT 1];

        Test.startTest();
        List<SPTransactionDashboardHandler.OptionsWrapper> result = SPTransactionDashboardHandler.getProgramList(objacc.School__r.Id);
        Test.stopTest();

        System.assertNotEquals(result.size(), 0, 'Program list should be returned');
    }

    @isTest
    public static void testGetPaymentDetailsWhereSchoolIdIsAll() {
        
        SPTransactionDashboardHandler.PaymentWrapper paymentWrapper = new SPTransactionDashboardHandler.PaymentWrapper();
        paymentWrapper.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1].Id;
        paymentWrapper.schoolId = 'ALL';
        paymentWrapper.programId = 'ALL';
        paymentWrapper.fromMonthYear = '2025-01';
        paymentWrapper.toMonthYear = '2025-12';
        String wrapperJson = JSON.serialize(paymentWrapper); 

        Test.startTest();
        List<SP_Payment_Transaction__c> result = SPTransactionDashboardHandler.getPaymentDetails(wrapperJson);
        Test.stopTest();

        // System.assertNotEquals(result.size(), 0, 'Payment details should be returned');
    }

    @isTest
    public static void testGetPaymentDetailsWhereProgramIdIsAll() {
        
        SPTransactionDashboardHandler.PaymentWrapper paymentWrapper = new SPTransactionDashboardHandler.PaymentWrapper();
        Account objacc = [SELECT School__r.Id FROM Account WHERE PersonEmail = 'test@gmail.com' LIMIT 1];
        paymentWrapper.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1].Id;
        paymentWrapper.schoolId = objacc.School__r.Id;
        paymentWrapper.programId = 'ALL';
        paymentWrapper.fromMonthYear = '2025-01';
        paymentWrapper.toMonthYear = '2025-12';
        String wrapperJson = JSON.serialize(paymentWrapper); 

        Test.startTest();
        List<SP_Payment_Transaction__c> result = SPTransactionDashboardHandler.getPaymentDetails(wrapperJson);
        Test.stopTest();
    }

    @isTest
    public static void testGetPaymentDetails() {
        
        SPTransactionDashboardHandler.PaymentWrapper paymentWrapper = new SPTransactionDashboardHandler.PaymentWrapper();
        Account objacc = [SELECT School__r.Id,Program__r.Id FROM Account WHERE PersonEmail = 'test@gmail.com' LIMIT 1];
        paymentWrapper.serviceProviderId = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1].Id;
        paymentWrapper.schoolId = objacc.School__r.Id;
        paymentWrapper.programId = objacc.Program__r.Id;
        paymentWrapper.fromMonthYear = '2025-01';
        paymentWrapper.toMonthYear = '2025-12';
        String wrapperJson = JSON.serialize(paymentWrapper); 

        Test.startTest();
        List<SP_Payment_Transaction__c> result = SPTransactionDashboardHandler.getPaymentDetails(wrapperJson);
        Test.stopTest();
    }

}