/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-26-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class DEBVerificationHandlerTest {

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

    @TestSetup
    static void makeData(){
        List<Account> lstAccount = new List<Account>();
        Account objAccount1 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount1.DEB_Id__c = '092400372071';
        objAccount1.Full_Name_as_per_UG_Certificate__c = 'Test Name';
        objAccount1.Student_Verified_Name__c = 'Test Name';
        lstAccount.add(objAccount1);

        Account objAccount2 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test1@test.com', '9854121124', 'Web', 'MBA', 'VIT');
        objAccount2.DEB_Id__c = '092400372001';
        objAccount2.Full_Name_as_per_UG_Certificate__c = 'Test1 Name';
        objAccount2.Student_Verified_Name__c = 'Test1 Name';
        lstAccount.add(objAccount2);
        update lstAccount;
       
       DEB_Detail__c objDeb = new DEB_Detail__c();
       objDeb.Account__c = objAccount1.Id;
       objDeb.DEB_Unique_ID__c = '092400372071';
       insert objDeb;
    }

    @isTest
    static void testDEBVerificationHandlerBU(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class,new RestMock());
        List<Account> lstAccount = [SELECT Id,DEB_Id__c,Date_of_Birth__c,Student_Verified_Name__c FROM Account WHERE DEB_Id__c != null LIMIT 1];
        DEBVerificationHandler.Request objRequest = new DEBVerificationHandler.Request();
        objRequest.debId = '092400372071';
        objRequest.objType = 'Account';
        objRequest.recordId = lstAccount[0].Id;
        objRequest.dob = lstAccount[0].Date_of_Birth__c;
        objRequest.schoolName = 'BU';
        DEBVerificationHandler.verifyDEBID(objRequest);
        Test.stopTest();
    }

    @isTest
    static void testDEBVerificationHandlerVIT(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class,new RestMock());
        List<Account> lstAccount = [SELECT Id,DEB_Id__c,Date_of_Birth__c,Student_Verified_Name__c FROM Account WHERE DEB_Id__c != null LIMIT 1];
        DEBVerificationHandler.Request objRequest = new DEBVerificationHandler.Request();
        objRequest.debId = '092400372071';
        objRequest.objType = 'Account';
        objRequest.recordId = lstAccount[0].Id;
        objRequest.dob = lstAccount[0].Date_of_Birth__c;
        objRequest.schoolName = 'VIT';
        DEBVerificationHandler.verifyDEBID(objRequest);
        Test.stopTest();
    }
}