/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-11-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public without sharing class UploadInvoiceControllerTest {
    @TestSetup
    static void makeData(){

        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com', '9854120124', 'Emeritus - Web', 'MBA', 'VIT');

        SP_Payment_Share__c objSPPS = GenericMethodTest.createSPPaymentShareBySchoolAndMonthAndYearAndSP(account.School__c, account.Service_Provider__c, 'January', '2025');
        SP_Payment_Transaction__c objSPPT =GenericMethodTest.createSPPaymentTransition(objSPPS, account, Date.newInstance(2025, 1, 31), 'VIT', 44000, 'Admission Commission - Credit');
        Service_Provider_Invoice__c objSPI = GenericMethodTest.createServiceProviderInvoiceBySpPaymentShare(objSPPS);

    }

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{ "name" :"test.jpg"}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @IsTest
    static void testGetInvoiceDetails(){
        Service_Provider_Invoice__c objSPI = [SELECT Id FROM Service_Provider_Invoice__c LIMIT 1 ];
        Test.startTest();
        UploadInvoiceController.getInvoiceDetails(objSPI.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @IsTest
    static void testGetInvoiceDetailsWithIncorrectId(){
        
        Test.startTest();
            try{
                UploadInvoiceController.getInvoiceDetails('test');
            }catch(Exception e){
                System.debug(e.getMessage());
            }
            Test.stopTest();       
        
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @IsTest
    static void testUploadInvoiceForInvoice(){
        Service_Provider_Invoice__c objSPI = [SELECT Id FROM Service_Provider_Invoice__c LIMIT 1 ];
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', objSPI.Id);

        Test.setMock(HttpCalloutMock.class, new RestMock());
        Test.startTest();
        UploadInvoiceController.uploadFile(JSON.serialize(filesUploaded),'invoiceLink');
        Test.stopTest();     
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @IsTest
    static void testUploadInvoiceForCreditNote(){
        Service_Provider_Invoice__c objSPI = [SELECT Id FROM Service_Provider_Invoice__c LIMIT 1 ];
        Map<String, Object> filesUploaded = new Map<String, Object>();
        filesUploaded.put('pathOnClient', 'test');
        filesUploaded.put('title', 'test');
        filesUploaded.put('versionData', Blob.valueOf('test'));
        filesUploaded.put('recordId', objSPI.Id);
        
        Test.setMock(HttpCalloutMock.class, new RestMock());
        Test.startTest();
        UploadInvoiceController.uploadFile(JSON.serialize(filesUploaded),'creditNote');
        Test.stopTest();     
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-11-2025 
    **/
    @isTest
    static void testUpdateInvoice(){
        Service_Provider_Invoice__c objSPI = [SELECT Id FROM Service_Provider_Invoice__c LIMIT 1 ];
        Test.startTest();
        UploadInvoiceController.updateInvoice(objSPI.Id, 'www.google.com', true);
        Test.stopTest();
    }

    @isTest
    static void testUpdateInvoiceWhereIdisNull(){
        Test.startTest();
        UploadInvoiceController.updateInvoice(null, 'www.google.com', true);
        Test.stopTest();
    }
}