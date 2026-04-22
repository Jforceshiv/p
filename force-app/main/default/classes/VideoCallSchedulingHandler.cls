/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 08-19-2025
 * @last modified by  : Hrithik Gupta
**/
public class VideoCallSchedulingHandler {
   
    public List<Video_Verification__c> lstOfScheduledCalls = new List<Video_Verification__c>();
    Schedule_Time_Slot__c objScheduling = new Schedule_Time_Slot__c();
    Map<String,Integer> mapNameVsCount = new Map<String,Integer>();
    Map<String,List<String>> mapOfKeyVsLstOfCouncellors = new Map<String,List<String>>();
    List<String> lstZoomIds = new List<String>();
    String msg = '';
    private String token = '';

   
    public String scheduleMeeting(Video_Verification__c objVVC,Boolean isReschedule,String callTime) {
        ZoomWebService objService = new ZoomWebService();
        objScheduling = [SELECT Id,Start_time__c,End_time__c,Total_Counselors__c,Per_Call_Schedule_Minutes__c,Start_date__c,End_date__c,Selected_Counselors__c,Zoom_Id__c FROM Schedule_Time_Slot__c WHERE  IsActive__c=true AND End_date__c>=TODAY AND Id =:objVVC.Schedule_Time_Slot__c LIMIT 1];  
        token = objService.getAccessToken();
        getCallDateTime(objVVC,callTime);
        getExisitingCalls(objVVC,callTime);
       
        

        System.debug('Video Call record===>' + JSON.serialize(objVVC));
        String agentKey = objVVC.Schedule_Call_Time__c + '_' + objVVC.Agent_Name__c;
        String  zoomIdKey = objVVC.Schedule_Call_Time__c + '_' + objVVC.Zoom_User_Id__c;
        System.debug('agentKey====>' + agentKey);
        System.debug('zoomIdKey====>' + zoomIdKey);
        List<Video_Verification__c> lst = [SELECT Id,Schedule_Call_Time__c,Zoom_User_Id__c,Agent_Key__c,ZoomId_Key__c FROM Video_Verification__c WHERE Agent_Key__c =:agentKey OR ZoomId_Key__c =:zoomIdKey];
        if(objVVC != null && lst.size() == 0) {
            List<Video_Verification__c> lstVVC = [SELECT Id FROM Video_Verification__c WHERE Status__c='In Progress' AND Call_Date__c>=TODAY AND Account__c=:objVVC.Account__c];
            if (lstVVC.size() > 0) {
                msg = 'Slot is alerady Booked';
                return msg;
            }
            callApiToCreateMeeting(objVVC,isReschedule);
        }
        else {
            System.debug('slot is full try another slot');
            msg = 'Slot is full.Kindly try another slot';
        }
        return msg;
    }

    public void getCallDateTime(Video_Verification__c objVVC,String callTime) {
        // Parse the time string to extract hours, minutes, and AM/PM
        List<String> timeParts = callTime.split(':');
        Integer hour = Integer.valueOf(timeParts[0]);
        Integer minute = Integer.valueOf(timeParts[1].substring(0, 2));
        Boolean isPM = callTime.contains('PM');

        // Adjust hour for 12-hour to 24-hour conversion
        if (hour == 12 && !isPM) {
            hour = 0; // 12 AM case
        } else if (isPM && hour != 12) {
            hour += 12; // PM case but not 12 PM
        }

        // Create a Time object
        Time timeValue = Time.newInstance(hour, minute, 0, 0);

        // Combine the Date and Time into a Datetime
        objVVC.Schedule_Call_Time__c = Datetime.newInstance(objVVC.Call_Date__c, timeValue);

        System.debug('Datetime Value: ' + objVVC.Schedule_Call_Time__c);
    }

    public void getExisitingCalls(Video_Verification__c objVVC,String callTime) { 
        lstOfScheduledCalls = [SELECT id,Time_Range__c,Student_Name__c,Schedule_Time_Slot__c,Account__c,Mobile_Number__c,Call_Date__c,Zoom_User_Id__c,Schedule_Time_Slot__r.Per_Call_Schedule_Minutes__c,Schedule_Time_Slot__r.Total_Counselors__c,Status__c,Schedule_Call_Time__c,Video_Call_Scheduled_Key__c,Schedule_Time_Slot__r.Selected_Counselors__c,Agent_Name__c FROM Video_Verification__c WHERE  Call_Date__c=:objVVC.Call_Date__c AND Time_Range__c=:objVVC.Time_Range__c AND Schedule_Call_Time__c!=null AND Status__c = 'In Progress']; 
        System.debug('lstOfScheduledCalls ==>'+lstOfScheduledCalls.size());
        List<String> lstCouncellorsInSTS = new List<String>();
        lstCouncellorsInSTS = String.isNotBlank(objScheduling.Selected_Counselors__c) ? objScheduling.Selected_Counselors__c.split(';') : new List<String>();
    
        getInitializedCousellors();
        lstZoomIds = shuffleList(objScheduling.Zoom_Id__c);
    
        for(Video_Verification__c obj : lstOfScheduledCalls) {
            String mapkey = obj.Time_Range__c +'_'+obj.Schedule_Call_Time__c;
            System.debug('mapkey---->' + mapkey);
            List<String> lstCouncellors = new List<String>();
            lstCouncellors = mapOfKeyVsLstOfCouncellors.containsKey(mapkey) ? mapOfKeyVsLstOfCouncellors.get(mapkey) : new List<String>();
            lstCouncellors.add(obj.Agent_Name__c);
            mapOfKeyVsLstOfCouncellors.put(mapkey,lstCouncellors);
            Integer count = 0;
            //count = mapNameVsCount.containsKey(obj.Agent_Name__c) ? mapNameVsCount.get(obj.Agent_Name__c) : 0;
            if (lstCouncellorsInSTS.size() > 0 && lstCouncellorsInSTS.contains(obj.Agent_Name__c)) {
                count = mapNameVsCount.get(obj.Agent_Name__c);
                mapNameVsCount.put(obj.Agent_Name__c, count+1);
                System.debug('mapNameVsCount---->' + JSON.serialize(mapNameVsCount));
            }
            if (objVVC.Call_Date__c == obj.Call_Date__c && objVVC.Schedule_Call_Time__c == obj.Schedule_Call_Time__c && lstZoomIds.contains(obj.Zoom_User_Id__c)) {
                lstZoomIds.remove(lstZoomIds.indexOf(obj.Zoom_User_Id__c));
            }
            System.debug('objVVC.Call_Date__c---->' + objVVC.Call_Date__c + 'obj.Call_Date__c--->' + obj.Call_Date__c + 'objVVC.Schedule_Call_Time__c--->' + objVVC.Schedule_Call_Time__c + 'obj.Schedule_Call_Time__c--->' + obj.Schedule_Call_Time__c);
        }
        List<CounsellorCountWrapper> lstWrapper = new List<CounsellorCountWrapper>();
        for(String cs: mapNameVsCount.keyset()) {
            lstWrapper.add(new CounsellorCountWrapper(cs, mapNameVsCount.get(cs)));  
        }
        lstWrapper.sort();
        System.debug('lstWrapper====>' + lstWrapper);
        assignAvailableZoomIdAndCouncellors(lstWrapper,objVVC);
    }

    public void assignAvailableZoomIdAndCouncellors(List<CounsellorCountWrapper> lstWrapper,Video_Verification__c objVVC) {
        for (CounsellorCountWrapper objWrapper : lstWrapper) {
            String mapKey = objVVC.Call_Date__c +'_'+ objVVC.Schedule_Call_Time__c;
            System.debug('mapKey1---->' + mapKey);
            objVVC.Agent_Name__c = '';
            if (mapOfKeyVsLstOfCouncellors.containsKey(mapKey)) {
                List<String> lstCouncellors = new List<String>();
                lstCouncellors = mapOfKeyVsLstOfCouncellors.get(mapKey);
                Boolean checkForCouncellor = lstCouncellors.contains(objWrapper.counselor) ? true : false;
                if (checkForCouncellor) {
                    continue;
                } 
            }
            objVVC.Agent_Name__c = objWrapper.counselor;
            break;
        }
        assignAvailableZoomId(objVVC);
    }

    public void assignAvailableZoomId(Video_Verification__c objVVC) {
        if (String.isNotBlank(objVVC.Agent_Name__c)) {
            Map<String,ScheduledMettingsWrapper> mapOfZoomIdVsWrapper = new Map<String,ScheduledMettingsWrapper>();
            ZoomWebService objWebService = new ZoomWebService();
            for(String zoomId : lstZoomIds) {
                String minDate = objVVC.Call_Date__c.year() + '-' + String.valueOf(objVVC.Call_Date__c.month()).leftPad(2, '0') + '-' + String.valueOf(objVVC.Call_Date__c.day()).leftPad(2, '0');
                ScheduledMettingsWrapper objScheduled = mapOfZoomIdVsWrapper.containsKey(zoomId) ? mapOfZoomIdVsWrapper.get(zoomId) : objWebService.getListOfScheduledMeetings(minDate,minDate,300,zoomId,token);
                System.debug('objScheduled===>' + objScheduled);
                if(objScheduled != null && objScheduled.page_size > 0) {
                    List<ScheduledMettingsWrapper.Meetings> lstMeetingsData = objScheduled.meetings;
                    Boolean isMeetingScheduled = false;
                    Datetime callStartTime = objVVC.Schedule_Call_Time__c;
                    Datetime callEndTime = objVVC.Schedule_Call_Time__c.addMinutes(Integer.valueOf(objScheduling.Per_Call_Schedule_Minutes__c));
                    System.debug('taskStartTime===>' + callStartTime.format('yyyy-MM-dd HH:mm:ss') + ' ' + 'taskEndTime===>' + callEndTime.format('yyyy-MM-dd HH:mm:ss'));
                    if(!mapOfZoomIdVsWrapper.containsKey(zoomId)) {
                        mapOfZoomIdVsWrapper.put(zoomId, objScheduled);
                    }
                    if(lstMeetingsData != null) {
                        for(ScheduledMettingsWrapper.Meetings meeting : lstMeetingsData) {
                            String dateStr = meeting.start_time;
                            Datetime meetingStartTime = (DateTime)JSON.deserialize('"' + dateStr + '"', DateTime.class);
                            // DateTime meetingStartTime = dateTime.valueOf(dateStr.replace('T',' '));
                            Datetime meetingEndTime = meetingStartTime.addMinutes(meeting.duration);
                            System.debug('meetingStartTime===>' + meetingStartTime.format('yyyy-MM-dd HH:mm:ss') + ' ' + 'meetingEndTime===>' + meetingEndTime.format('yyyy-MM-dd HH:mm:ss'));
    
                            if ((callStartTime >= meetingStartTime && callStartTime < meetingEndTime) || (meetingStartTime < callEndTime && meetingEndTime >= callEndTime)) {
                                isMeetingScheduled = true;
                                break;
                            }
                        }
                    }
                    
                    if (!isMeetingScheduled) {
    
                        System.debug('Scheduling a meeting...');
                        objVVC.Zoom_User_Id__c = zoomId;
                    
                        break;
                    }
                }
            } 
        }
    }

    
    public void callApiToCreateMeeting(Video_Verification__c objVVC,Boolean isReschedule) {
    
        String scheduleStartDateTme = '';
        String scheduleEndDateTme = '';
        String topic = 'Video Verification';
        String agenda = 'Video Verification Survey';
       
        Integer duration = Integer.valueOf(objScheduling.Per_Call_Schedule_Minutes__c);
        System.debug('objVVC===>'+objVVC);
        System.debug('objVVC.Schedule_Call_Time__c ===>'+objVVC.Schedule_Call_Time__c);
        System.debug('objVVC.Agent_Name__c'+objVVC.Agent_Name__c);
        System.debug('objVVC.Zoom_User_Id__c===>'+objVVC.Zoom_User_Id__c);
        //String.isNotBlank(objVVC.Zoom_User_Id__c) please enter this String.isNotBlank(objVVC.Zoom_User_Id__c) in if condition
        System.debug('objVVC.Meeting_Id__c--->'+objVVC.Meeting_Id__c);
        if(objVVC != null && objVVC.Schedule_Call_Time__c != null && String.isNotBlank(objVVC.Agent_Name__c) && String.isNotBlank(objVVC.Zoom_User_Id__c)) {
            scheduleStartDateTme = objVVC.Schedule_Call_Time__c.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\''); 
            System.debug('scheduleStartDateTme--->'+scheduleStartDateTme);
        
            
            ZoomWebService objWebService = new ZoomWebService();
            Map<String,String> mapOfJoinURLS = objWebService.createMeeting(scheduleStartDateTme,topic,agenda,objVVC.Zoom_User_Id__c,false,duration,'cloud',token);
            if(mapOfJoinURLS.containsKey('Error')) {
                System.debug('Create Zoom Meeting Failed');
                objVVC.Schedule_Call_Time__c = null;
                msg = 'Some thing went wrong, Please Try Again!';
            }else{
                objVVC.Zoom_Url__c = mapOfJoinURLS.get('join_url');
                objVVC.Host_Joining_Link__c = mapOfJoinURLS.get('start_url');
                objVVC.Meeting_Id__c = mapOfJoinURLS.get('meetingid');
                objVVC.Zoom_User_Id__c = mapOfJoinURLS.get('ZoomUserId');
                String scheduledTime = (String) mapOfJoinURLS.get('start_time');
                Datetime dt = (DateTime)JSON.deserialize('"' + scheduledTime + '"', DateTime.class);
                System.debug('dt==>'+dt); 
                // Datetime dtAdjusted = dt.addHours(-5).addMinutes(-30);
                Datetime dtAdjusted = dt;
                objVVC.Schedule_Call_Time__c = dtAdjusted;
                //objVVC.Agent_Name__c = studentDetails.councellorName;
                objVVC.Call_duration__c = Decimal.valueOf(mapOfJoinURLS.get('duration'));
                objVVC.Status__c = 'In Progress';
                
            }
        }
        else {
            System.debug('Slot is full, try another');
            msg = 'Slot is full.Kindly try another slot.';
        }
               

        if(objVVC != null && String.isNotBlank(objVVC.Zoom_Url__c)) {
            try {
                 
                String agentKey = scheduleStartDateTme + '_' + objVVC.Agent_Name__c;
                String  zoomIdKey = scheduleStartDateTme + '_' + objVVC.Zoom_User_Id__c;
                System.debug('agentKey====>' + agentKey);
                System.debug('zoomIdKey====>' + zoomIdKey);
                List<Video_Verification__c> lst = [SELECT Id,Schedule_Call_Time__c,Call_Scheduled_Time__c,Zoom_User_Id__c FROM Video_Verification__c WHERE Agent_Key__c = :agentKey OR ZoomId_Key__c = :zoomIdKey];
                System.debug('Video Verification lst'+lst.size());
               System.debug('video verification lst data'+lst);
                if(lst.size() > 0) {
                    System.debug('Slot is full try another Slot');
                    callDeleteZoomMeeting(objVVC);
                    msg = 'Slot is full.Kindly try another slot.';
                    return;
                }
                objVVC.Agent_Key__c = agentKey;
                objVVC.ZoomId_Key__c = zoomIdKey;
                System.debug('objVVC===>'+objVVC);
                insert objVVC;

        
                
            } catch (Exception e) {
                System.debug(e.getTypeName() + ' - ' + e.getCause() + ': ' + e.getMessage());
                callDeleteZoomMeeting(objVVC);
                System.debug('Insert Failed====>' + e.getMessage());
                msg = 'Slot is full.Kindly try another slot.';
                return;
            }
            Map<String, Object> params = new Map<String, Object>();
            params.put('objVVC', objVVC);
            params.put('isReschedule', isReschedule);
            Flow.Interview.Send_Email_to_Student_Slot_Booked objFlow = new Flow.Interview.Send_Email_to_Student_Slot_Booked(params);
            objFlow.start();
            
        }
    }

   
    public void callDeleteZoomMeeting(Video_Verification__c objVVC) {
        // To delete the failed zoom meetings.
        if(objVVC != null && String.isNotBlank(objVVC.Meeting_Id__c)) {
            ZoomWebService obj = new ZoomWebService();
            Boolean status = obj.deleteMeeting(objVVC.Meeting_Id__c,token);
            String str = status == true ? 'Successfully deleted Meeting' : 'Failed to delete Meeting';
            System.debug('Zoom Delete status===>' + str);
        }
    }

    
    public List<String> shuffleList(String shuffleStr) {
        List<String> lstOfStr = new List<String>();
        System.debug('shuffleStr--->' + shuffleStr);
        if (shuffleStr.contains(';')) {
            lstOfStr = shuffleStr.split(';'); // Assign the result of split
        } else {
            lstOfStr.add(shuffleStr); // Add the single string to the list
            return lstOfStr;
        }
        Integer n = lstOfStr.size();
        Integer i = 0;

        while (i < n) {
            Integer j = i + (Math.random() * (n - i)).intValue();
            // Swap elements at indices i and j
            String temp = lstOfStr[i];
            lstOfStr[i] = lstOfStr[j];
            lstOfStr[j] = temp;
            i++;
        }
        return lstOfStr;
    }

    
    public void getInitializedCousellors() {
        List<String> lstCouncellors = shuffleList(objScheduling.Selected_Counselors__c);
        for(String coun : lstCouncellors) {
            mapNameVsCount.put(coun, 0);
        }
        System.debug('mapNameVsCount---->' + JSON.serialize(mapNameVsCount));
    }

        public class CounsellorCountWrapper implements Comparable {
        public String counselor;
        public Integer counter;
        public CounsellorCountWrapper(String counselor, Integer counter) {
            this.counselor = counselor;
            this.counter = counter;
        }
        public Integer compareTo(Object other) {
            return counter-((CounsellorCountWrapper)other).counter;
        }
    }
}