/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-13-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class BatchClassForLeadDEBVerficationTest {
   
    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    **/
    @TestSetup
    static void makeData(){
       Lead objlead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
       objlead.DEB_Id__c = '092400372071';
       objlead.Full_Name_as_per_UG_Certificate__c = 'Test Name';
       objlead.Student_Verified_Name__c = 'Test Name';
       objlead.Date_of_Birth__c = Date.newInstance(2000, 2, 24);
       update objlead;

       DEB_Detail__c objDeb = new DEB_Detail__c();
       objDeb.Lead__c = objlead.Id;
       objDeb.DEB_Unique_ID__c = '8954485258';
       insert objDeb;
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
    * @author Hrithik Gupta | 01-07-2025 
    **/
    @IsTest
    static void testMethodForBatch(){
        Test.setMock(HttpCalloutMock.class,new RestMock());
        Test.startTest();
        Database.executeBatch(new BatchClassForLeadDEBVerfication(), 50);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    **/
    @IsTest
    static void testSendErrorMailOnInsertingDEBDetails(){
        BatchClassForLeadDEBVerfication batchClass = new BatchClassForLeadDEBVerfication();
        Test.startTest();
        batchClass.sendErrorMailOnInsertingDEBDetails();
        Test.stopTest();
    }
}