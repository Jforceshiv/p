/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-03-2025
 * @last modified by  : Suyog Deshmukh
**/

@isTest
private class SPPaymentReportControllerTest {

    @TestSetup
    static void makeData() {
        
        Service_Provider__c objSP = GenericMethodTest.createSpForRegionalsales('TestingSP');
        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com', '9854120124', 'Emeritus - Web', 'MBA', 'VIT');

        update(new Account(Id = account.Id , Service_Provider__c = objSP.Id ));

        SP_Payment_Share__c objSPPS = GenericMethodTest.createSPPaymentShareBySchoolAndMonthAndYearAndSP(account.School__c, account.Service_Provider__c, 'January', '2025');
        SP_Payment_Transaction__c objSPPT =GenericMethodTest.createSPPaymentTransition(objSPPS, account, Date.newInstance(2025, 1, 31), 'VIT', 44000, 'Admission Commission - Credit');
        Service_Provider_Invoice__c objSPI = GenericMethodTest.createServiceProviderInvoiceBySpPaymentShare(objSPPS);
    
    }

    @isTest
    static void test_SPPaymentReportControllerWhereProgramIdAndSchoolIdIsALL() {

        Service_Provider__c objSP = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1];

        Test.setCurrentPage(Page.SPPaymentReport); 
        ApexPages.currentPage().getParameters().put('Info', objSP.Id);
        ApexPages.currentPage().getParameters().put('sId', 'ALL');
        ApexPages.currentPage().getParameters().put('prgId', 'ALL');
        ApexPages.currentPage().getParameters().put('from', '2024-01');
        ApexPages.currentPage().getParameters().put('to', '2024-12');

        SPPaymentReportController controller = new SPPaymentReportController();
    }

    @isTest
    static void test_SPPaymentReportControllerWhereSchoolIdIsALL() {

        Service_Provider__c objSP = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1];
        School__c objSchool = [SELECT Id FROM School__c WHERE Name = 'VIT' LIMIT 1];

        Test.setCurrentPage(Page.SPPaymentReport); 
        ApexPages.currentPage().getParameters().put('Info', objSP.Id);
        ApexPages.currentPage().getParameters().put('sId', objSchool.Id);
        ApexPages.currentPage().getParameters().put('prgId', 'ALL');
        ApexPages.currentPage().getParameters().put('from', '2024-01');
        ApexPages.currentPage().getParameters().put('to', '2024-12');

        SPPaymentReportController controller = new SPPaymentReportController();
    }

    @isTest
    static void test_SPPaymentReportController() {

        Service_Provider__c objSP = [SELECT Id FROM Service_Provider__c WHERE Name = 'TestingSP' LIMIT 1];
        School__c objSchool = [SELECT Id FROM School__c WHERE Name = 'VIT' LIMIT 1];
        Program__c objProgram = [SELECT Id FROM Program__c WHERE Name = 'MBA' LIMIT 1];

        Test.setCurrentPage(Page.SPPaymentReport); 
        ApexPages.currentPage().getParameters().put('Info', objSP.Id);
        ApexPages.currentPage().getParameters().put('sId', objSchool.Id);
        ApexPages.currentPage().getParameters().put('prgId', objProgram.Id);
        ApexPages.currentPage().getParameters().put('from', '2024-01');
        ApexPages.currentPage().getParameters().put('to', '2024-12');

        SPPaymentReportController controller = new SPPaymentReportController();
    }
}