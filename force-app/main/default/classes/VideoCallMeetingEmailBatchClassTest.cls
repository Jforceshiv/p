@isTest(SeeAllData=false)
public class VideoCallMeetingEmailBatchClassTest {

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

    @TestSetup
    static void makeData(){
        //Account
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@gmail.com','7890909090','Emeritus - Web','VIT-MBA','VIT');

        //Schedule Time Slot
        //String gsRecordTypeID = Schema.SObjectType.Schedule_Time_Slot__c.getRecordTypeInfosByName().get('Video Call').getRecordTypeId();
        Schedule_Time_Slot__c objSlot = new Schedule_Time_Slot__c(Start_time__c = Time.newInstance(9,0,0,0), End_time__c = Time.newInstance(19,0,0,0), IsActive__c=true, Per_Call_Schedule_Minutes__c = 15, Start_date__c=System.today().addDays(-2), End_date__c=System.today().addDays(5), Recurrence__c = 'Daily',  Zoom_Id__c = 'SupportTeam01@Emeritus.org;SupportTeam02@Emeritus.org',Selected_Counselors__c = 'You;Raj');
        insert objSlot;
       
        //video verification
        List<Video_Verification__c> lstVcc = new List<Video_Verification__c>();
        Video_Verification__c objVcc = new Video_Verification__c(Zoom_User_Id__c = 'SupportTeam01@Emeritus.org', Schedule_Time_Slot__c = objSlot.Id, Call_Date__c = System.today(), Time_Range__c = '9 am - 10 am', Account__c = objAccount.Id, Status__c = 'In Progress');
        objVcc.Schedule_Call_Time__c = System.now().addMinutes(45);
        objVcc.Agent_Name__c = 'You';
        objVcc.Meeting_Id__c = '1234';
        lstVcc.add(objVcc);
        
        Video_Verification__c objVcc2 = new Video_Verification__c(Zoom_User_Id__c = 'SupportTeam02@Emeritus.org', Schedule_Time_Slot__c = objSlot.Id, Call_Date__c = System.today(), Time_Range__c = '9 am - 10 am', Status__c = 'In Progress');
        objVcc2.Schedule_Call_Time__c = System.now().addMinutes(70);
        objVcc2.Agent_Name__c = 'Raj';
        objVcc2.Meeting_Id__c = '4553';
        lstVcc.add(objVcc2);

        Video_Verification__c objVcc3 = new Video_Verification__c(Zoom_User_Id__c = 'SupportTeam01@Emeritus.org', Schedule_Time_Slot__c = objSlot.Id, Call_Date__c = System.today(), Time_Range__c = '9 am - 10 am', Account__c = objAccount.Id, Status__c = 'In Progress');
        objVcc3.Schedule_Call_Time__c = System.now().addMinutes(90);
        objVcc3.Agent_Name__c = 'You';
        objVcc3.Meeting_Id__c = '7897';
        lstVcc.add(objVcc3);

        insert lstVcc;

        
    }

    @isTest     
    static void unitTest1(){ 
       
        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMockI());
            VideoCallMeetingEmailBatchClass batchClass = new VideoCallMeetingEmailBatchClass();
            Database.executeBatch(batchClass,90);
        Test.stopTest();
    }

}