/**
 * @description       : 
 * @author            : SHIV GUPTA
 * @group             : 
 * @last modified on  : 05-09-2025
 * @last modified by  : SHIV GUPTA
**/
@isTest(SeeAllData=false)
public class VideoVerificationControllerTest {

  
       //Create Access Token
       private class RestMockI implements HttpCalloutMock {
        RestMockI() {
        }
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson ='{"access_token":"ytfdfghjhjjj","token_type":"bearer","expires_in":3600,"scope":"test"}';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(200);
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            System.debug('token===>' + responseMap.get('access_token'));
            return res;
        }
    }

    // Delete
    private class RestMockII implements HttpCalloutMock {
        RestMockII() {
        }
        public HTTPResponse respond(HTTPRequest req) {
            String fullJson ='';
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(fullJson);
            res.setStatusCode(204);
            return res;
        }
    }

    @testSetup
    public static void setUpData(){
        //Account
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com','7890909090','Emeritus - Web','VIT-MBA','VIT');

        //Schedule Time Slot
        // String gsRecordTypeID = Schema.SObjectType.Schedule_Time_Slot__c.getRecordTypeInfosByName().get('Video Call').getRecordTypeId();
        Schedule_Time_Slot__c objSlot = new Schedule_Time_Slot__c(Start_time__c = Time.newInstance(9,0,0,0), End_time__c = Time.newInstance(19,0,0,0), IsActive__c=true, Per_Call_Schedule_Minutes__c = 15, Start_date__c=System.today().addDays(-2), End_date__c=System.today().addDays(5), Recurrence__c = 'Daily',  Zoom_Id__c = 'SupportTeam02@Emeritus.org',Selected_Counselors__c = 'Me;Raj');
        insert objSlot;

        //Video Verification
        Video_Verification__c objVcc = new Video_Verification__c( Call_Date__c = System.today().addDays(2), Time_Range__c = '9 AM - 10 AM', Schedule_Time_Slot__c=objSlot.id, Account__c = objAccount.Id, Status__c = 'In Progress');
        objVcc.Schedule_Call_Time__c = System.now().addDays(2); // Future Date
        objVcc.Call_Date__c = Date.today().addDays(2);
        objVcc.Meeting_Id__c = '12345';
        insert objVcc;
        
        Program__c testProgram = new Program__c(Name = 'VIT-MBA');
        insert testProgram;



        Video_Verification_Question__c testQuestion1 = new Video_Verification_Question__c(
            Question__c = 'What is your name?',
            isDynamic__c = true,
            Title__c = 'Identity Verification'
        );
        insert testQuestion1;

        Video_Verification_Question__c testQuestion2 = new Video_Verification_Question__c(
            Question__c = 'Where do you live?',
            isDynamic__c = false,
            Title__c = 'Location Verification'
        );
        insert testQuestion2;

        // Create VVC_Map_Question__c records to link them
        VVC_Map_Question__c mapQuestion1 = new VVC_Map_Question__c(
            Program__c = testProgram.Id,
            Video_Verification_Question__c = testQuestion1.Id,
            Is_Active__c=true
        );
        VVC_Map_Question__c mapQuestion2 = new VVC_Map_Question__c(
            Program__c = testProgram.Id,
            Video_Verification_Question__c = testQuestion2.Id,
             Is_Active__c=true
        );
        insert mapQuestion2;
             insert mapQuestion1;

    }
    


    @isTest 
    static void testGetStudentImage() {
        Account objAccount = [SELECT Id,OwnerId FROM Account LIMIT 1];
        Video_Verification__c objVcc = [SELECT Id FROM Video_Verification__c LIMIT 1];
        //Opportunity objOpp = [SELECT Id FROM Opportunity LIMIT 1];
        Map<String,String> map1 = new Map<String,String>(); 
        map1.put('test','Ans');
        map1.put('Does the student photo in our database match the person on the video call?','Yes, the photo matches – Proceed with questionnaire');
        Test.startTest();
        
        //VideoVerificationController.VideoWrapper result = VideoVerificationController.queryRecordData(objAccount.Id);
        VideoVerificationController.VideoWrapper result2 = VideoVerificationController.createStudentDataStore(true, objAccount.Id, objVcc.Id,map1,'test');
        VideoVerificationController.VideoWrapper accData=VideoVerificationController.getAccountData(objAccount.Id);
        String image = VideoVerificationController.getStudentImage(objAccount.Id);
        //List<VVCQuestionWrapper>=VideoVerificationController.getStudentQuestionByProgram(objAccount.Id);
          
        List<VideoVerificationController.VVCQuestionWrapper> result = VideoVerificationController.getStudentQuestionByProgram(objAccount.Id);

        // Assert the results
     

        // Check specific values
        System.assertEquals('What is your name?', result[1].question, 'First question should match');
        System.assertEquals('Where do you live?', result[0].question, 'Second question should match');
        Test.stopTest();
    }
    @isTest 
    static void testSetObjectId() {

        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
            VideoVerificationController objnmReg = new VideoVerificationController();
            VideoVerificationController.ObjWrapper wrapper = new VideoVerificationController.ObjWrapper();

            //objnmReg.getVideoCallTime = new List<SelectOption>();
            objnmReg.getVideoCallDate = new List<SelectOption>();

            wrapper.meetingDate = String.valueOf(System.today().addDays(1));
            wrapper.meetingTime = '6:00 PM - 7:00 PM';
            objnmReg.setObjectId(objAccount.Id);
        
            objnmReg.getVideoCallDate();
            objnmReg.getVideoCallTimeRange();
            objnmReg.getVideoCallTime();
            objnmReg.SaveDetail();
        Test.stopTest();
    }
    @isTest 
    static void testSetObjectIdWithRestMock() {

        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Test.startTest();
            VideoVerificationController objnmReg = new VideoVerificationController();
            VideoVerificationController.ObjWrapper wrapper = new VideoVerificationController.ObjWrapper();
    
            //objnmReg.getVideoCallTime = new List<SelectOption>();
            objnmReg.getVideoCallDate = new List<SelectOption>();

            wrapper.meetingDate = String.valueOf(System.today().addDays(1));
            wrapper.meetingTime = '6:00 PM - 7:00 PM';
            objnmReg.setObjectId(objAccount.Id);
            objnmReg.getVideoCallDate();
            objnmReg.getVideoCallTimeRange();
            objnmReg.getVideoCallTime();
            objnmReg.getVideoTranscript();
            objnmReg.SaveDetail();
            //objnmReg.checkValidityOfMeeting();
            Test.setMock(HttpCalloutMock.class, new RestMockI());
            // objnmReg.getStudentRating();
        Test.stopTest();
    }
  @isTest
  static void testCheckReschedule() {

        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        Video_Verification__c objVcc = [SELECT Id FROM Video_Verification__c LIMIT 1];
        
         
        Test.startTest();
      VideoVerificationController objnmReg = new VideoVerificationController();
       Test.setMock(HttpCalloutMock.class, new RestMockI());
                    
       objnmReg.checkReschedule();
        objnmReg.getCallSchedulingPage();
        objnmReg.SaveDetail();
            
      Test.stopTest();
    }
  
 
}