/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-11-2025
 * @last modified by  : Hrithik Gupta
**/

@isTest
private class ServiceProviderInvoiceTest {

    @TestSetup
    static void makeData(){

        Service_Provider__c objSP = GenericMethodTest.createSpForRegionalsales('TestingSP');

        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com', '9854120124', 'Emeritus - Web', 'MBA', 'VIT');

        update (new Account(Id = account.Id , Service_Provider__c = objSP.Id ));

        SP_Payment_Share__c objSPPS = GenericMethodTest.createSPPaymentShareBySchoolAndMonthAndYearAndSP(account.School__c, account.Service_Provider__c, 'January', '2025');
        SP_Payment_Transaction__c objSPPT =GenericMethodTest.createSPPaymentTransition(objSPPS, account, Date.newInstance(2025, 1, 31), 'VIT', 44000, 'Admission Commission - Credit');
        Service_Provider_Invoice__c objSPI = GenericMethodTest.createServiceProviderInvoiceBySpPaymentShare(objSPPS);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-30-2024 
    **/
    @isTest
    static void testGetServiceProviderInvoice(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        Test.startTest();
        ServiceProviderInvoiceDetail.getServiceProviderInvoice(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetServiceProviderCreditNote(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        Test.startTest();
        ServiceProviderInvoiceDetail.getServiceProviderCreditNote(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testCheckCreditNoteApplicable(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        Test.startTest();
        ServiceProviderInvoiceDetail.checkCreditNoteApplicable(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetInvoiceLinkWhereLinkIsNull(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        Test.startTest();
        DownloadSPInvoiceHandler.getInvoiceLink(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetInvoiceLinkWhereLinkIsNotNull(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        update (new Service_Provider_Invoice__c (Id = objSPI.Id , Invoice_Link__c = 'www.test.com'));
        Test.startTest();
        DownloadSPInvoiceHandler.getInvoiceLink(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetInvoiceLinLinkWhereRecordIdIsIncorrect(){

        Test.startTest();
        try{
            DownloadSPInvoiceHandler.getInvoiceLink('test');
        }catch(Exception e){
            System.debug('Errror'+e.getMessage());
        }
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetCreditNoteLinkWhereLinkIsNull(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        Test.startTest();
        DownloadSPInvoiceHandler.getCreditNoteLink(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetCreditNoteLinkWhereLinkIsNotNull(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];
        update (new Service_Provider_Invoice__c (Id = objSPI.Id ,Credit_Note_Link__c = 'www.test.com'));
        Test.startTest();
        DownloadSPInvoiceHandler.getCreditNoteLink(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testGetCreditNoteLinkWhereRecordIdIsIncorrect(){

        Test.startTest();
        try{
            DownloadSPInvoiceHandler.getCreditNoteLink('test');
        }catch(Exception e){
            System.debug('Error: '+e.getMessage());
        }
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testServiceProviderInvoiceController(){

        Service_Provider_Invoice__c objSPI = [SELECT Id ,Name FROM Service_Provider_Invoice__c LIMIT 1];

        PageReference pageRef = Page.ServiceProviderInvoice;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('id', String.valueOf(objSPI.Id));

        Test.startTest();
        ServiceProviderInvoiceController objSPIC = new ServiceProviderInvoiceController();
        Test.stopTest();
    }
}