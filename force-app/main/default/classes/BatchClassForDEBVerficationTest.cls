/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-13-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public without sharing class BatchClassForDEBVerficationTest {

    /**
    * @description 
    * @author Hrithik Gupta | 12-26-2024 
    **/
    @TestSetup
    static void makeData(){
       Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
       objAccount.DEB_Id__c = '092400372071';
       objAccount.Full_Name_as_per_UG_Certificate__c = 'Test Name';
       objAccount.Student_Verified_Name__c = 'Test Name';
       update objAccount;
        
       Batch__c objBatch = [SELECT Id,DEB_Verification__c,Is_Active__c FROM Batch__c WHERE Id =: objAccount.Batch__c];
       objBatch.DEB_Verification__c = true;
       objBatch.Is_Active__c = true;
       objBatch.Student_Confirmation_Requirements__c = 'DEB Verification';
       update objBatch;
    }

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson = '{"Message": "Data retrival successful.","Status": "Process Success","Resource": [{"StudentID": "372071","Program": "","email": "gupta.arpita2511@gmail.com","stdname": "Arpita Gupta","fathername": "","mobile": "8757763760","cdate": "Sep 20 2024  7:22PM","institutename": "","InstituteID": "","ipaddress": "192.168.10.37","programcode": "092400372071","mode": "Online(OL)","AdmissionDate": "28-09-2024","AdmissionDetails": "NA","UniversityName": "NARSEE MONJEE INSTITUTE Of MANAGEMENT STUDIES (NMIMS)","CourseName": "Bachelor of Business Administration in Marketing","ABCID": "681011133060","DEBUniqueID": "092400372071","Gender": "Female","DOB": "26/02/2006","_list": null}]}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            return res;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-26-2024 
    **/
    @IsTest
    static void testMethodForBatch(){
        Test.setMock(HttpCalloutMock.class,new RestMock());
        Test.startTest();
        Database.executeBatch(new BatchClassForDEBVerfication(), 50);
        Test.stopTest();
    }

    @IsTest
    static void testMethodForBatch2(){
        List<Account> lstAccount = [SELECT Id,DEB_Id__c,Date_of_Birth__c,Student_Verified_Name__c FROM Account WHERE DEB_Id__c != null AND Date_of_Birth__c != null LIMIT 1];
        DEB_Detail__c objDeb = new DEB_Detail__c();
        objDeb.Account__c = lstAccount[0].Id;
        objDeb.DEB_Unique_ID__c = '8954485258';
        objDeb.Date_of_Birth__c = lstAccount[0].Date_of_Birth__c;
        insert objDeb;

        Test.setMock(HttpCalloutMock.class,new RestMock());
        Test.startTest();
        Database.executeBatch(new BatchClassForDEBVerfication(), 50);
        Test.stopTest();
    }

    /**
    * @description
    * @author Hrithik Gupta | 12-27-2024 
    **/
    @IsTest
    static void testSendErrorMailOnInsertingDEBDetails(){
        List<Account> lstAccount = [SELECT Id,DEB_Id__c,Date_of_Birth__c,Student_Verified_Name__c,Name FROM Account WHERE DEB_Id__c != null AND Date_of_Birth__c != null LIMIT 1];
        BatchClassForDEBVerfication batchClass = new BatchClassForDEBVerfication();
        batchClass.lstFailedRecords = new List<String>{lstAccount[0].Id};
        batchClass.mapOfAccountIdVsAccount = new Map<Id,Account>{lstAccount[0].Id => lstAccount[0]};
        Test.startTest();
        batchClass.sendErrorMailOnInsertingDEBDetails();
        Test.stopTest();
    }
}