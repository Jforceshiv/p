/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 11-19-2025
 * @last modified by  : SHIV GUPTA
AAAAAAAAA**/
public without sharing class VideoVerificationController {
    public Account objAccount {get; set;}
    public Opportunity objOpp {get; set;}
    public List<SelectOption> getVideoCallDate {get;set;}
    public List<SelectOption> videoCallTime {get;set;}
    public List<SelectOption> videoCallTimeRange {get;set;}
    public String strSecToShow {get; set;}
    public String message {get;set;}
    public Map<String, List<Map<String,String>>> mapOfDateVsTimeRange {get;set;}
    public ObjWrapper wrapper {get; set;}
    public String scheduleTimeSlotId {get; set;}
    public String objectId;
    public String objectType;
    public Boolean isStatusVerified{get; set;}
    public Boolean isDataFetched;
    public String formStatus {get; set;}
    public Video_Verification__c objSlotBooked {get; set;}
    public String callDate {get;set;}
    public String callTime {get;set;}
    public String sectionHeader {get;set;}
    public String meetingUrl {get;set;}
    public Boolean isReschedule {get;set;}
    public Boolean showReScheduleButton {get;set;}
    public Boolean showJoinButton {get;set;}
    public Datetime newTime {get;set;}
    public String cancelDate {get;set;}
    public List<Video_Verification__c> lstVVCTranscript {get;set;}
    public String vvcJunctionId {get;set;}
    public String validityDate {get;set;}
    public Boolean isVideoVerificationEnabled {get;set;}
    public Boolean isSlotAvailable {get;set;}
    public String cancelDate2 {get;set;}
    public Boolean isDebVerified {get;set;}
    public Map<Id,List<VVC_Store__c>> mapOfIdAndQuestion {get;set;}
    public List<VVC_Store__c> lstQuestion {get;set;}
    public Map<String,List<String>> mapOfKeyVsTime {get;set;}
    public VideoCallWrapper objVideoCall {get;set;}
    
    public VideoVerificationController(){
        objAccount = null;
        objOpp = null;
        objSlotBooked = new Video_Verification__c();
        isSlotAvailable = false;
        mapOfDateVsTimeRange = new Map<String, List<Map<String,String>>>();
        mapOfIdAndQuestion = new Map<Id,List<VVC_Store__c>>();
        lstQuestion = new List<VVC_Store__c>();
        strSecToShow = '';
        message = '';
        scheduleTimeSlotId = '';
        isDataFetched = false;
        formStatus = '';
        callDate = '';
        callTime = '';
        sectionHeader = '';
        meetingUrl = '';
        showReScheduleButton = false;
        showJoinButton= false;
        newTime = null;
        cancelDate = '';
        lstVVCTranscript = new List<Video_Verification__c>();
        vvcJunctionId = '';
        validityDate = '';
        isReschedule = false;
        isVideoVerificationEnabled = false;
        cancelDate2 = '';
        isStatusVerified=false;
        isDebVerified = false;
        mapOfKeyVsTime = new Map<String,List<String>>();
        objVideoCall = new VideoCallWrapper();
        
    }
    
    
    
    public Id getObjectId() {
        //System.debug('get Id');
        return this.objectId;
    }
    
    
    public void setObjectId(Id objectId) {
        //system.debug('setObjectId --> ' );
        this.objectId = objectId;
        if(String.isNotBlank(this.objectId) && !isDataFetched) {
            queryRecordData(objectId);
            getSchedulingVVCCall(this.objectId);
            isDataFetched = true;
        }
    }
    
    
    public String getObjectType() {
        // System.debug('get type');
        return this.objectType;
    }
    
    public void setObjectType(String objectType) {
        //System.debug('set type');
        this.objectType = objectType;
    }
    
    
    public void ErrorMessage(String msg,String secToShow){
        message = msg;
        strSecToShow = secToShow;
    }
    
    
    public void queryRecordData(Id recordId){
        List<Account> lstAccount = [SELECT Id, isVideoCallVerified__c,School__r.Name, FirstName, LastName,PersonEmail,Admission_Status__c,Document_Status__c,Account.Batch__r.Brochure_Link__c,Is_Email_Verified__c,Admission_Payment_Status__c,PersonMobilePhone,OwnerId,School__r.Brand_Color__c FROM Account WHERE Id=:recordId LIMIT 1];
        List<Schedule_Time_Slot__c> lstScheduling = [SELECT Id,Start_time__c,End_time__c,Total_Counselors__c,Per_Call_Schedule_Minutes__c,Start_date__c,End_date__c,Recurrence__c,Custom_Schedule_Days__c FROM Schedule_Time_Slot__c WHERE  IsActive__c=true AND End_date__c>=TODAY];
        //List<DEB_Detail__c> lstDebDetails = [SELECT Id, Is_Active__c FROM DEB_Detail__c WHERE Is_Active__c=true AND Account__c=:recordId ORDER BY CreatedDate DESC LIMIT 1];
        isSlotAvailable = lstScheduling.size() > 0 ? true : false;
        if(lstAccount.size() > 0){
            objAccount = lstAccount[0];
            if(objAccount.Is_Email_Verified__c==true&&objAccount.Admission_Payment_Status__c=='Payment Made'&&objAccount.Document_Status__c=='Approved'&&objAccount.Admission_Status__c=='Application in progress'){
                isStatusVerified=true;
            }
            else{
                isStatusVerified=false;
            }
            
            //isDebVerified = (lstDebDetails.size() > 0 && String.isNotBlank(objAccount.DEBID__c)) || (objAccount.nm_Nationality__c != 'Indian' && objAccount.nm_Nationality__c != 'India') || objAccount.nm_Domicile__c != 'India' ? true : false;
            wrapper = new ObjWrapper(objAccount);
            //List<Opportunity> lstOpp = [SELECT Id,Applied_For_Loan__c,Loan_Type__c,Tenure__c,Loan_Amount__c,Is_Re_Registration_Payment__c,nm_Session__c,nm_Year__c,nm_Semester__c,nm_Category__c,StageName FROM Opportunity WHERE AccountId=: objAccount.Id AND Is_Re_Registration_Payment__c=false AND (nm_Category__c='Admission' OR nm_Category__c='Lateral Admission') LIMIT 1];
            //objOpp = lstOpp.size() > 0 ? lstOpp[0] : new Opportunity();
            //isVideoVerificationEnabled = objOpp != null && (objAccount.nm_StudentStatus__c == 'Admission form & documents Approved' || objAccount.nm_StudentStatus__c == 'Admission Form & Documents Provisional') && (objOpp.StageName == 'Closed') ? true : false;
            // isVideoVerificationEnabled = true;
            isDataFetched = true;
            formStatus = objAccount.isVideoCallVerified__c ? 'Verified' : '';
            getVVCQuestion();
            //System.debug('video verified start...');
            List<Video_Verification__c> lstVVC = getScheduledVVC();
            //System.debug('video verified end...');
            if (lstVVC.size() > 0) {
                if (formStatus == 'Verified' || objSlotBooked.Status__c == 'Completed' || objSlotBooked.Status__c == 'In Progress') {
                    //getListTask();
                    for (Video_Verification__c objVVC : lstVVC) {
                        if (objVVC.Status__c == 'Completed') {
                            // objVVC.Schedule_Call_Time__c=objVVC.Schedule_Call_Time__c.addHours(5).addMinutes(30);
                            objVVC.Schedule_Call_Time__c=objVVC.Schedule_Call_Time__c;
                            //System.debug('Video_Verification---->'+objVVC);
                            lstVVCTranscript.add(objVVC);
                        }
                    }
                }
                //System.debug(' objRating--->' + JSON.serialize(objRating));
            }
            
            if (!objAccount.isVideoCallVerified__c) {
                if (lstVVC.size() > 0) {
                    formStatus = lstVVC[0].Status__c == 'In Progress' ? 'Slot Booked' : lstVVC[0].Status__c == 'Completed' && !objAccount.isVideoCallVerified__c ? 'Not Verified' : '';
                }
                else {
                    formStatus = 'Pending';
                }
            }
            if (formStatus == 'Slot Booked') {
                DateTime currentDt = System.now().addHours(24);
                DateTime joinTimeDt = objSlotBooked.Schedule_Call_Time__c.addMinutes(-5);
                DateTime currentTimeDt= System.now();
                showReScheduleButton =  true;
                //showJoinButton = joinTimeDt<currentTimeDt  ? true : false;
                showJoinButton = true;
                //System.debug('>>>>>');
                //System.debug(currentDt + ' ' + objSlotBooked.Schedule_Call_Time__c + ' ' + objSlotBooked.Call_date__c);
            }
            sectionHeader = formStatus == 'Pending' ? 'BOOK YOUR SLOT FOR VIDEO VERIFICATION CALL' : formStatus == 'Slot Booked' || formStatus == 'Not Verified' ? 'SLOT DETAILS FOR VIDEO VERIFICATION CALL' : formStatus == 'Verified' ? 'VIDEO VERIFICATION FORM DETAILS' : '';
        } else {
            return;
        }
        // System.debug('wrapper ==>');
        //System.debug(wrapper);
    }
    
    
    public List<Video_Verification__c> getScheduledVVC() {
        //System.debug('getScheduledVVC start...');
        List<Video_Verification__c> lstVVC = [Select Id, is_Call_Cancel__c,Not_Joined__c, Schedule_Call_Time__c, Zoom_Url__c, Meeting_Id__c, Call_Scheduled_Time__c,Schedule_Time_Slot__c, Call_Date__c, Time_Range__c, Status__c, Video_Call_Scheduled_Key__c FROM Video_Verification__c WHERE Schedule_Time_Slot__c != null AND Status__c In ('In Progress','Completed') AND Account__c=:objAccount.Id Order by CreatedDate Desc];
        if (lstVVC.size() > 0) {
            objSlotBooked = lstVVC[0];
            System.debug('calldate time---->' + objSlotBooked.Schedule_Call_Time__c);
            // String callDateTime = ((objSlotBooked.Schedule_Call_Time__c).addHours(5).addMinutes(30)).format('yyyy/MM/dd hh:mm a');
            String callDateTime = ((objSlotBooked.Schedule_Call_Time__c).format('yyyy/MM/dd hh:mm a'));
            callDate = callDateTime.split(' ')[0];
            calltime = callDateTime.split(' ')[1] + ' ' + callDateTime.split(' ')[2];
            meetingUrl = String.valueOf(objSlotBooked.Zoom_Url__c);
            formatDateTime(objSlotBooked.Schedule_Call_Time__c);
        }
        return lstVVC;
    }
    
    public void getVVCQuestion() {
        // System.debug('objAccount.Id-->'+objAccount.Id);
        List<VVC_Store__c>  lstQuestion = [SELECT Id,Answer__c,Question__c,Video_Verification__c,Display_to_Student__c FROM VVC_Store__c WHERE Video_Verification__r.Account__c=: objAccount.Id And Display_to_Student__c=true  order by CreatedDate ASC];
        //System.debug('lstQuestion.size()-->'+lstQuestion.size());
        if (lstQuestion.size() > 0) {
            for (VVC_Store__c obj : lstQuestion) {
                if (obj.Display_to_Student__c) {
                    List<VVC_Store__c> lst = mapOfIdAndQuestion.containsKey(obj.Video_Verification__c) ? mapOfIdAndQuestion.get(obj.Video_Verification__c) : new List<VVC_Store__c>();
                    lst.add(obj);
                    // System.debug('lst-->'+lst);
                    mapOfIdAndQuestion.put(obj.Video_Verification__c,lst);
                }
                
            }
        }
    }
    
    
    
    
    
    public void getVideoTranscript() {
         System.debug('vvcJunctionId-->' + vvcJunctionId);
        if (String.isNotBlank(vvcJunctionId)) {
            //  System.debug('LST Question is stared');
            lstQuestion = mapOfIdAndQuestion.containsKey(vvcJunctionId) ? mapOfIdAndQuestion.get(vvcJunctionId) : new List<VVC_Store__c>();
            
             System.debug('lstQuestion-->'+lstQuestion);
        }
        else {
            lstQuestion = null;
        }
    }
    
    public void getSchedulingVVCCall(Id recordId){
        objVideoCall.mapOfKeyVsSlotAssigned = new Map<String,Integer>();
        objVideoCall.mapOfTimeRangeVsAssignedStudent = new Map<String,Integer>();
        if(objAccount != null){
            try {
                List<Video_Verification__c> lstVVCCall = [Select Id, Schedule_Call_Time__c, Schedule_Time_Slot__c, Call_Date__c, Time_Range__c, Status__c, Video_Call_Scheduled_Key__c, Call_Scheduled_Time__c FROM Video_Verification__c WHERE Schedule_Time_Slot__c != null AND Status__c = 'In Progress' AND Call_Date__c >= TODAY];
                for(Video_Verification__c objVVC : lstVVCCall) {
                    Set<String> status = new Set<String>{'In Progress'};
                    //  System.debug('Video Verification call-->'+ JSON.serialize(objVVC));
                    String mapKey = objVVC.Video_Call_Scheduled_Key__c +'_'+ objVVC.Call_Scheduled_Time__c;
                    //   System.debug('mapKey----->' + mapKey);
                    //To store student count for time range
                    Integer assignedStudents = objVideoCall.mapOfTimeRangeVsAssignedStudent.containsKey(objVVC.Video_Call_Scheduled_Key__c) ? objVideoCall.mapOfTimeRangeVsAssignedStudent.get(objVVC.Video_Call_Scheduled_Key__c) : 0;
                    assignedStudents++;
                    objVideoCall.mapOfTimeRangeVsAssignedStudent.put(objVVC.Video_Call_Scheduled_Key__c,assignedStudents);
                    //To store student count for particular time slot
                    Integer studentCount = objVideoCall.mapOfKeyVsSlotAssigned.containsKey(mapKey) ? objVideoCall.mapOfKeyVsSlotAssigned.get(mapKey) : 0;
                    studentCount++;
                    objVideoCall.mapOfKeyVsSlotAssigned.put(mapKey, studentCount);
                }
                // To get map of Date Vs TimeRange
                mapOfDateVsTimeRange = getSchedulingList();
                // System.debug('mapOfDateVsTimeRange--->' + JSON.serialize(mapOfDateVsTimeRange));
            } catch (Exception err) {
                // System.debug('Error Message ==>'+err.getMessage());
                // System.debug('Error Line No.==>'+err.getLineNumber());
            }
        }
    }
    
    /**
     * @description
     * @author @vickysahu | 07-02-2024
     * @return PageReference
     **/
    public PageReference getCallSchedulingPage() {
        formStatus = 'Pending (Needs Re-booking)';
        sectionHeader = 'VIDEO VERIFICATION FORM DETAILS';
        isReschedule = true;
        return null;
    }
    
    
    /**
     * @description
     * @author @vickysahu | 07-02-2024
     * @return PageReference
     **/
    public PageReference checkValidityOfMeeting() {
        try {
            
            PageReference pg =new PageReference(meetingUrl);
            pg.setRedirect(true);
            return pg;
            
        } catch (Exception e) {
            //  System.debug('Exception--->' + e);
        }
        
        return null;
    }
    
    
    public Map<String,List<Map<String,String>>> getSchedulingList() {
        Map<String,List<Map<String,String>>> mapOfDateVsTimeRange = new Map<String, List<Map<String,String>>>();
        try {
            List<Schedule_Time_Slot__c> lstScheduling = [
                SELECT Id,Start_time__c,End_time__c,Total_Counselors__c,Selected_Counselors__c,Per_Call_Schedule_Minutes__c,Start_date__c,End_date__c,Recurrence__c,Custom_Schedule_Days__c,Zoom_Id__c FROM Schedule_Time_Slot__c WHERE  IsActive__c=true AND End_date__c>=TODAY];
            //  System.debug('Schedule_Time_Slot--->'+lstScheduling);
            for (Schedule_Time_Slot__c objSlot : lstScheduling) {
                Date startDate = objSlot.Start_date__c >= System.today() ? objSlot.Start_date__c : System.today();
                Date endDate = objSlot.End_date__c;
                Integer councellorCount = objSlot.Selected_Counselors__c.contains(';') ? objSlot.Selected_Counselors__c.split(';').size() : 1;
                councellorCount = String.isBlank(objSlot.Selected_Counselors__c) ? 0 : councellorCount;
                //Max allowed per time range according to councellor available in schedule time slot
                Integer maxAllowedPerTimeRange = Integer.valueOf(councellorCount * (60 / objSlot.Per_Call_Schedule_Minutes__c));
                //Max allowed per time range according to Available ZoomId in schedule time slot
                Integer zoomIdAvailable = String.isNotBlank(objSlot.Zoom_Id__c) ? Integer.valueOf(objSlot.Zoom_Id__c.split(';').size() * (60 / objSlot.Per_Call_Schedule_Minutes__c)) : 0;
                //Max count
                //Integer SelectedCounselors =
                List<String> workingDays = new List<String>{'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'};
                List<String> customDays = objSlot.Custom_Schedule_Days__c!=null && objSlot.Custom_Schedule_Days__c!='' ? objSlot.Custom_Schedule_Days__c.split(';') : workingDays;
                if(startDate < endDate) {
                    while (startDate <= endDate) {
                        DateTime dt = startDate;
                        String weekOfDay = dt.format('EEEE');
                        if(objSlot.Recurrence__c == 'Daily' || (objSlot.Recurrence__c == 'Monday to Saturday' && workingDays.contains(weekOfDay)) || (objSlot.Recurrence__c == 'Custom' && customDays.contains(weekOfDay))) {
                            mapOfDateVsTimeRange = getDateWithTimeRange(startDate,objSlot,mapOfDateVsTimeRange,maxAllowedPerTimeRange,zoomIdAvailable);
                        }
                        startDate = startDate.addDays(1);
                    }
                } else {
                    DateTime dt = startDate;
                    String weekOfDay = dt.format('EEEE');
                    if(objSlot.Recurrence__c == 'Daily' || (objSlot.Recurrence__c == 'Monday to Saturday' && workingDays.contains(weekOfDay)) || (objSlot.Recurrence__c == 'Custom' && customDays.contains(weekOfDay))) {
                        mapOfDateVsTimeRange = getDateWithTimeRange(startDate,objSlot,mapOfDateVsTimeRange,maxAllowedPerTimeRange,zoomIdAvailable);
                    }
                }
            }
        } catch (Exception err) {
            // System.debug('Error Message ==>'+err.getMessage());
            // System.debug('Error Line No: ==>'+err.getLineNumber());
        }
        return mapOfDateVsTimeRange;
    }
    
    
    public Map<String,List<Map<String,String>>> getDateWithTimeRange(Date startDate,Schedule_Time_Slot__c objSlot, Map<String,List<Map<String,String>>> mapOfDateVsTimeRange, Integer maxAllowedPerTimeRange, Integer zoomIdAvailable) {
        try {
            
            Datetime startDateTime = startDate <=System.today() ?Datetime.newInstance(startDate, Time.newInstance(System.now().hour() + 1, 0, 0, 0)) : Datetime.newInstance(startDate, objSlot.Start_time__c);
            //  System.debug('startDateTime---> ' + startDateTime);
            Datetime endDateTime = Datetime.newInstance(startDate, objSlot.End_time__c);
            // System.debug('mapOfDateVsTimeRange--->'+mapOfDateVsTimeRange);
            List<Map<String,String>> lstTimeRange = mapOfDateVsTimeRange.containsKey(String.valueOf(startDate)) ? mapOfDateVsTimeRange.get(String.valueOf(startDate)) : new List<Map<String,String>>();
            while (startDateTime < endDateTime) {
                Time rangeStartTime = startDateTime.time();
                // System.debug('rangeStartTime--->' + rangeStartTime);
                String timeRange = timeRangeFormat(startDateTime, startDateTime.addHours(+1));
                Time rangeEndTime = startDateTime.time().addHours(1);
                String mapKey = startDate.year() + '-' + String.valueOf(startDate.month()).leftPad(2, '0') + '-' + String.valueOf(startDate.day()).leftPad(2, '0') + '_' + timeRange + '_' + String.valueOf(objSlot.id).left(15);
                // System.debug('mapkey created-->'+ mapkey);
                
                Boolean isTimeRangeExists = true;
                for (Object mapOfTimeRangeAndIdObject : lstTimeRange) {
                    Map<String,String> mapOfTimeRangeAndIdAlready = (Map<String,String>) mapOfTimeRangeAndIdObject;
                    for(String keyValue : mapOfTimeRangeAndIdAlready.keySet()) {
                        if (keyValue == 'timeRange' && timeRange == mapOfTimeRangeAndIdAlready.get(keyValue)) {
                            isTimeRangeExists = false;
                        }
                    }
                }
                
                if (isTimeRangeExists &&
                    ((!objVideoCall.mapOfTimeRangeVsAssignedStudent.containsKey(mapKey))
                    || (objVideoCall.mapOfTimeRangeVsAssignedStudent.containsKey(mapKey) && maxAllowedPerTimeRange > objVideoCall.mapOfTimeRangeVsAssignedStudent.get(mapKey)
                && zoomIdAvailable > objVideoCall.mapOfTimeRangeVsAssignedStudent.get(mapKey)))) {
                    
                    Map<String,String> mapOfTimeRangeAndId = new Map<String,String>();
                    mapOfTimeRangeAndId.put('timeRange', timeRange);
                    mapOfTimeRangeAndId.put('schedulingId', objSlot.Id);
                    getSlotFromTimeRange(rangeStartTime,rangeEndTime,objSlot,mapkey);
                    
                    lstTimeRange.add(mapOfTimeRangeAndId);
                    // System.debug('lstTimeRange ==================>');
                    // System.debug(lstTimeRange);
                }
                
                // System.debug('max-->' + maxAllowedPerTimeRange);
                startDateTime = startDateTime.addHours(1);
            }
            // System.debug('mapOfKeyVsTime date----> ' + JSON.serialize(mapOfKeyVsTime));
            if(lstTimeRange.size() > 0) {
                mapOfDateVsTimeRange.put(String.valueOf(startDate), lstTimeRange);
            }
        } catch (Exception e) {
            // System.debug('Error Message ==>'+e.getMessage());
            // System.debug('Error Line No: ==>'+e.getLineNumber());
        }
        return mapOfDateVsTimeRange;
    }
    
    
    
    
    public List<SelectOption> getVideoCallDate() {
        getSchedulingVVCCall(this.objectId);
        List<SelectOption> lstDate = new List<SelectOption>();
        lstDate.add(new SelectOption('', 'Select Date'));
        //System.debug('Select Option: ' + lstDate)
        if(mapOfDateVsTimeRange != null && !mapOfDateVsTimeRange.isEmpty()) {
            for (String callDate : mapOfDateVsTimeRange.keySet()) {
                lstDate.add(new SelectOption(callDate, callDate));
            }
        }
        //  System.debug('meeting date --> ' + lstDate);
        return lstDate;
    }
    
    
    public void getVideoCallTimeRange() {
        List<SelectOption> lstTimeSlot = new List<SelectOption>();
        lstTimeSlot.add(new SelectOption('', 'Select Time Range'));
        // System.debug('wrapper.meetingDate---->'  + wrapper.meetingDate);
        List<Map<String,String>> lstTimeRange = mapOfDateVsTimeRange.containsKey(wrapper.meetingDate) ? mapOfDateVsTimeRange.get(wrapper.meetingDate) : new List<Map<String,String>>();
        if(lstTimeRange.size()>0){
            for (Map<String, String> timeRange : lstTimeRange) {
                for (String mapKey : timeRange.keySet()) {
                    if(mapKey == 'timeRange') {
                        lstTimeSlot.add(new SelectOption(timeRange.get(mapKey), timeRange.get(mapKey)));
                    }
                }
            }
        }
        //  System.debug('metting time --> ' + lstTimeSlot);
        videoCallTime = new List<SelectOption>();
        videoCallTime.add(new SelectOption('', 'Select Time'));
        videoCallTimeRange = lstTimeSlot;
    }
    
    public void getVideoCallTime() {
        //  System.debug('videocalltime');
        List<SelectOption> lstTimeOption = new List<SelectOption>();
        lstTimeOption.add(new SelectOption('', 'Select Time'));
        scheduleTimeSlotId = '';
        Boolean checkTimeRange = getScheduleTimeSlotId(false);
        // System.debug('checkTimeRange--->' + checkTimeRange + 'scheduleTimeSlotId--->' + scheduleTimeSlotId);
        if (String.isNotBlank(scheduleTimeSlotId) && checkTimeRange) {
            String mapkey = wrapper.meetingDate +'_'+ wrapper.meetingTimeRange +'_'+ String.valueOf(scheduleTimeSlotId).left(15);
            //   System.debug('mapkey---->' + mapkey);
            List<String> lstTime = mapOfKeyVsTime.containsKey(mapkey) ? mapOfKeyVsTime.get(mapkey) : new List<String>();
            for (String timeSlot : lstTime) {
                lstTimeOption.add(new SelectOption(timeSlot,timeSlot));
            }
            //  System.debug('lstTimeOption---->' + lstTimeOption);
        }
        videoCallTime = lstTimeOption;
    }
    
    
    public Static String timeRangeFormat(Datetime startDateTime, DateTime endDateTime) {
        Integer getStartHour = startDateTime.hour();
        Integer getEndHour = endDateTime.hour();
        String startHour = getStartHour > 12 ? getStartHour - 12 + ' pm' :
            getStartHour == 12 ? '12 pm' :
            getStartHour == 0 ? '12 am' :
            getStartHour + ' am';
        String endHour = getEndHour> 12 ? getEndHour - 12 + ' pm' :
            getEndHour == 12 ? '12 pm' :
            getEndHour == 0 ? '12 am' :
            getEndHour + ' am';
        return startHour + ' - ' + endHour;
    }
    
    //  public PageReference saveDetails(){
        //     // alert('Hello');
        //      System.debug('Hello 13');
        //      ErrorMessage('Something Went Wrong Hello 13','PopUpError');
        //      return null;
    //  }
    public PageReference saveDetail(){
        //  System.debug('saveDetail--->');
        try{
            // System.debug('Saving account..'+wrapper);
            VideoCallSchedulingHandler objHandler = new VideoCallSchedulingHandler();
            Video_Verification__c objVVC = new Video_Verification__c();
            // System.debug('wrapper.meetingDate--->'+wrapper.meetingDate);
            //  System.debug('wrapper.meetingTime--->'+wrapper.meetingDate);
            //  System.debug('wrapper.meetingTimeRange--->'+wrapper.meetingDate);
            
            if(checkForSlotAvalialbility() && String.isNotBlank(wrapper.meetingDate) && String.isNotBlank(wrapper.meetingTime) && String.isNotBlank(wrapper.meetingTimeRange)){
                //      System.debug('acc-->'+ objAccount);
                objVVC.Account__c = objAccount.Id;
                objVVC.Call_Date__c = Date.valueOf(wrapper.meetingDate);
                objVVC.Time_Range__c = wrapper.meetingTimeRange;
                objVVC.Schedule_Time_Slot__c = scheduleTimeSlotId;
                objVVC.Mobile_Number__c = wrapper.phoneNumber;
                objVVC.Student_Name__c = wrapper.firstName + ' ' +  wrapper.lastName;
                objVVC.Student_Email__c = wrapper.email;
                objVVC.Student_School__c = objAccount.School__r.Name;
                //objVVC.Opportunity__c = objOpp.Id;
                objVVC.OwnerId = objAccount.OwnerId;
                // System.debug('VVC_Junction__c-->'+ JSON.serialize(objVVC));
                //   System.debug('wrapper-->'+JSON.serialize(wrapper));
                String msg = objHandler.scheduleMeeting(objVVC,isReschedule,wrapper.meetingTime);
                //string msg;
                if(String.isNotBlank(msg)) {
                    ErrorMessage(msg,'PopUpError');
                }
                else {
                    wrapper.isCallScheduled = true;
                    List<Video_Verification__c> lstVVCRecord = getScheduledVVC();
                    formStatus = 'Slot Booked';
                    sectionHeader = 'SLOT DETAILS FOR VIDEO VERIFICATION CALL';
                    DateTime currentDt = System.now().addHours(24);
                    DateTime joinTimeDt = objSlotBooked.Schedule_Call_Time__c.addMinutes(-5);
                    DateTime currentTimeDt= System.now();
                    message = 'Your Video Verification meeting has been scheduled successfully.';
                    strSecToShow = 'Success';
                    showReScheduleButton = true;
                    //showJoinButton = joinTimeDt<currentTimeDt  ? true : false;
                    showJoinButton = true;
                }
            }
            else{
                ErrorMessage('The selected slot is not available.','PopUpError');
            }
            
        }catch(Exception e) {
            System.debug('System error '+e);
            ErrorMessage('Something Went Wrong','PopUpError');
        }
        return null;
    }
    
    @AuraEnabled(Cacheable=true)
    public static String getStudentImage(String recordId){
        String imageUrl = '';
        try {
            List<Document__c> lstDocument = [SELECT Document_Url__c FROM Document__c WHERE  Account__r.Id=:recordId And Document_Name__c = 'Colored Passport Size Photo' LIMIT 1];
            if (lstDocument.size() > 0) {
                imageUrl = lstDocument[0].Document_Url__c;
                //    System.debug('document image'+lstDocument[0].Document_Url__c);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return imageUrl;
    }
    
    @AuraEnabled(Cacheable=true)
    public static VideoWrapper getAccountData(String recordId){
        VideoWrapper wrapper = new VideoWrapper();
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
        List<Payment__c> lstPayment=new List<Payment__c>();
        List<Account> lstAccount = [SELECT Program__r.Name,Id,Date_of_Birth__c,Program__r.Program_Name__c,School__r.Name,Specialization__c,Batch__r.End_Date__c,Batch__r.Start_Date__c,Batch__r.Application_End_Date__c,School__r.Brand_Color__c FROM Account WHERE Account.Id = :recordId LIMIT 1];
        // System.debug('wrapper.acc'+wrapper.acc);
        if(lstAccount.size()>0){
            lstLoanDetails = [SELECT Id ,Loan_Amount__c ,Down_Payment_Made__c ,Is_Applied_For_Financial_Support__c ,Applied_For_Loan__c ,Loan_Application_Cancelled__c ,Tenure__c ,Loan_Type__c FROM Loan_Details__c WHERE Opportunity__r.AccountId= :recordId And Loan_Order_Status__c='DISBURSED' LIMIT 1];
            lstPayment=[SELECT Payment_Status__c,Product__c,Amount__c  FROM Payment__c where Account_Id__c	= :recordId And Payment_Status__c='Payment Made' And Product__r.Product_Name__c='Application Fee' ];
            wrapper.acc = lstAccount[0];
            
            if(lstLoanDetails.size()>0){
                wrapper.loan = lstLoanDetails[0];
            }
            if(lstPayment.size()>0){
                wrapper.appPayment = lstPayment[0];
            }
        }
        
        return Wrapper;
    }
    
    
    
    //get student question
    @AuraEnabled(Cacheable=true)
    public static List<VVCQuestionWrapper> getStudentQuestionByProgram(String recordId) {
        // List of Maps to store the data
        List<VVCQuestionWrapper> questionList = new List<VVCQuestionWrapper>();
        String programName = '';
        
        try {
            // Query Account to get the Program Name
            List<Account> lstAccount = [SELECT Program__r.Name FROM Account WHERE Account.Id = :recordId LIMIT 1];
            List<VVC_Map_Question__c> programWiseQuestion;
            
            // If the Account is found and has Program Name
            if (lstAccount.size() > 0) {
                programName = lstAccount[0].Program__r.Name;
                
                // Query related VVC_Map_Question__c records
                programWiseQuestion = [SELECT Video_Verification_Question__r.isDynamic__c,
                                               Video_Verification_Question__r.Title__c,
                                               Video_Verification_Question__r.Question__c,
                                               Program__c
                                        FROM VVC_Map_Question__c
                                        WHERE Program__r.Name = :programName And Is_Active__c=true ORDER BY Name ASC];
                
                // If questions are found, add them to the list
                //000System.debug()
                if (!programWiseQuestion.isEmpty()) {
                    for (VVC_Map_Question__c record : programWiseQuestion) {
                        questionList.add( new VVCQuestionWrapper(
                            record.Video_Verification_Question__r.Question__c,
                        record.Video_Verification_Question__r.isDynamic__c,
                        record.Video_Verification_Question__r.Title__c));
                    }
                }
            }
        } catch (Exception e) {
            // Handle exceptions and return the error message
            throw new AuraHandledException(e.getMessage());
        }
        return questionList;
    }
    
    @AuraEnabled
    public static VideoWrapper createStudentDataStore(Boolean verify,String recordId,String vvcId,Map<String,String> mapOfQuestionAndAns,String userName){
        VideoWrapper wrapperVideo = new VideoWrapper();
        List<VVC_Store__c> lstResponse = new List<VVC_Store__c>();
        List<Task> lstTask = new List<Task>();
        //System.debug('verify--->'+verify);
        //System.debug('recordId--->'+recordId);
        //System.debug('vvcId--->'+vvcId);
        //System.debug('mapOfQuestionAndAns--->'+mapOfQuestionAndAns);
        //System.debug('userName--->'+userName);
        wrapperVideo.msg = '';
        try {
            //System.debug('mapOfQuestionAndAns-->' + mapOfQuestionAndAns);
            //System.debug('Obj Student Rating--->' );
            if (mapOfQuestionAndAns != null ) {
                for (String key : mapOfQuestionAndAns.keySet()) {
                    if (String.isNotBlank(mapOfQuestionAndAns.get(key))) {
                        VVC_Store__c objQuest = new VVC_Store__c();
                        objQuest.Question__c =  key;
                        objQuest.Answer__c = mapOfQuestionAndAns.get(key);
                        objQuest.Account__c = recordId;
                        objQuest.Display_to_Student__c = key == 'comments' || key == 'Does the students photo in our database match the person on this video call?' ? false : true;
                        objQuest.Video_Verification__c = vvcId;
                        // objQuest.ownerId = ownerId;
                        lstResponse.add(objQuest);
                    }
                }
                
                if(lstResponse.isEmpty()){
                    wrapperVideo.msg = 'Please provide the answers for the questions';
                    return wrapperVideo;
                }
                
                insert lstResponse;
                
                Video_Verification__c objJunc = new Video_Verification__c();
                objJunc.Id = vvcId;
                objJunc.is_video_call_verified__c = verify == true ? true : false;
                objJunc.Status__c = 'Completed';
                objJunc.Agent_Joined_Status__c = 'Joined';
                objJunc.Completed_By_Agent__c = userName;
                update objJunc;
                
                if(!verify) {
                    wrapperVideo.msg = 'Record created Successfully!';
                    return wrapperVideo;
                }
                
                Account objAccount = new Account();
                objAccount.Id = recordId;
                objAccount.isVideoCallVerified__c = true;
                objAccount.Video_Verification_Date_Time__c = System.now();
                update objAccount;
                wrapperVideo.msg = 'Account updated Successfully!';
            }
            
        }
        catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return wrapperVideo;
    }
    
    /*
    description : Method to check for the scheduling time slots
        param: Id recordId
        return: Boolean
         */
    public Boolean checkForSlotAvalialbility(){
        //System.debug('recordId-->'+ this.objectId);
        getSchedulingVVCCall(this.objectId);
        scheduleTimeSlotId = '';
        return getScheduleTimeSlotId(true);
    }
    
    public Boolean getScheduleTimeSlotId(Boolean checkAvaliability) {
        Boolean status = false;
        //System.debug('mapOfDateVsTimeRange.isEmpty()--->' + mapOfDateVsTimeRange.isEmpty() + wrapper.meetingDate);
        if(mapOfDateVsTimeRange != null && !mapOfDateVsTimeRange.isEmpty() && wrapper.meetingDate!=null){
            List<Map<String,String>> lstTimeRange = mapOfDateVsTimeRange.containsKey(wrapper.meetingDate) ? mapOfDateVsTimeRange.get(wrapper.meetingDate) : new List<Map<String,String>>();
            //System.debug('timeRange-->'+JSON.serialize(lstTimeRange));
            if(lstTimeRange.size()>0){
                for(Map<String, String> timeRange : lstTimeRange) {
                    if(timeRange.containsKey('timeRange') && timeRange.get('timeRange') == wrapper.meetingTimeRange){
                        status = true;
                        scheduleTimeSlotId = timeRange.get('schedulingId');
                    }
                }
            }
        }
        if (!checkAvaliability) {
            return status;
        }
        
        String mapkey = wrapper.meetingDate +'_'+ wrapper.meetingTimeRange +'_'+ String.valueOf(scheduleTimeSlotId).left(15);
        // System.debug('mapkey2---->' + mapkey);
        List<String> lstTime = mapOfKeyVsTime.containsKey(mapkey) ? mapOfKeyVsTime.get(mapkey) : new List<String>();
        status = lstTime.size() > 0 && lstTime.contains(wrapper.meetingTime) ? true : false;
        return status;
    }
    public void getSlotFromTimeRange(Time rangeStartTime,Time rangeEndTime,Schedule_Time_Slot__c objSlot,String mapKey) {
        // String timeRange = mapKey.split('_')[1];
        // Time extractedTime = startDateTime.time();
        // String formattedTime = startDateTime.format('hh:mm a'); // Replace time zone as needed
        // System.debug('Formatted Time: ' + formattedTime);
        List<String> lstOfTimeSlot = new List<String>();
        Time startTime = objSlot.Start_time__c;
        Time endtime = objSlot.End_time__c;
        Date today = Date.today();
        //System.debug('todayDate'+today);
        lstOfTimeSlot = mapOfKeyVsTime.containsKey(mapKey) ? mapOfKeyVsTime.get(mapKey) : new List<String>();
        //System.debug('lstOfTimeSlot--->'+lstOfTimeSlot);
        String mapKeyForTime = mapKey +'_'+ rangeStartTime;
        //System.debug('rangeStartTime-->' + rangeStartTime + ' startTime-->' + startTime + ' rangeEndTime--->' + rangeEndTime + ' endtime-->' + endtime);
        //System.debug('mapKeyForTime---->' + mapKeyForTime);
        Integer zoomIdCount = objSlot.Zoom_Id__c.contains(';') ? objSlot.Zoom_Id__c.split(';').size() : 1;
        //System.debug('objSlot.Zoom_Id__c.split().size()---->' +objSlot.Zoom_Id__c.split(';').size());
        Boolean isTimeValid = checkTimeDifferenceIsValid(rangeStartTime,rangeEndTime,endtime,Integer.valueOf(objSlot.Per_Call_Schedule_Minutes__c));
        //Integer totalTimeDifference = getDateTimeDifference(rangeStartTime,endtime);
        //System.debug('Difference in minutes: ' + isTimeValid);
        //System.debug('Integer.valueOf(objSlot.Per_Call_Schedule_Minutes__c)---->' + Integer.valueOf(objSlot.Per_Call_Schedule_Minutes__c));
        while (rangeStartTime >= startTime && rangeStartTime < rangeEndTime && rangeStartTime < endtime && isTimeValid) {
            if (!objVideoCall.mapOfKeyVsSlotAssigned.containsKey(mapKeyForTime)) {
                //System.debug('mapKeyForTime12---->' + mapKeyForTime);
            }
            if (!objVideoCall.mapOfKeyVsSlotAssigned.containsKey(mapKeyForTime)
                || (objVideoCall.mapOfKeyVsSlotAssigned.containsKey(mapKeyForTime) && objVideoCall.mapOfKeyVsSlotAssigned.get(mapKeyForTime) < zoomIdCount && objVideoCall.mapOfKeyVsSlotAssigned.get(mapKeyForTime) < objSlot.Total_Counselors__c))
            {
                Datetime dateTimeSlot = Datetime.newInstance(today, rangeStartTime);
                //System.debug('dateTimeSlot--->' + dateTimeSlot);
                
                // Format the Datetime to display time in 12-hour format with AM/PM
                String formattedTime = dateTimeSlot.format('hh:mm a');
                if (!lstOfTimeSlot.contains(formattedTime)) {
                    lstOfTimeSlot.add(formattedTime);
                }
            }
            rangeStartTime = rangeStartTime.addMinutes(Integer.valueOf(objSlot.Per_Call_Schedule_Minutes__c));
            mapKeyForTime = mapKey + '_' + rangeStartTime;
            isTimeValid = checkTimeDifferenceIsValid(rangeStartTime,rangeEndTime,endtime,Integer.valueOf(objSlot.Per_Call_Schedule_Minutes__c));
            //System.debug('Difference in minutes: ' + isTimeValid);
        }
        mapOfKeyVsTime.put(mapKey,lstOfTimeSlot);
        //System.debug('lstTimeSot--->' + JSON.serialize(lstOfTimeSlot));
        //System.debug('mapOfKeyVsTime---->' + JSON.serialize(mapOfKeyVsTime));
    }
    public Boolean checkTimeDifferenceIsValid(Time startTime,Time endTime,Time dayEndTime,Integer callMinutes) {
        Boolean isTimeValid = false;
        // Convert both times to seconds
        Integer startSeconds = startTime.hour() * 3600 + startTime.minute() * 60 + startTime.second();
        Integer endSeconds = endTime.hour() * 3600 + endTime.minute() * 60 + endTime.second();
        Integer dayEndSeconds = dayEndTime.hour() * 3600 + dayEndTime.minute() * 60 + dayEndTime.second();
        // Get difference in minutes
        Integer slotMinutesDiff = Integer.valueOf((endSeconds - startSeconds) / 60);
        Integer dayMinutesDiff = Integer.valueOf((dayEndSeconds - startSeconds) / 60);
        isTimeValid = slotMinutesDiff >= callMinutes && dayMinutesDiff >= callMinutes ? true : false;
        return isTimeValid;
    }
    
    public void checkReschedule() {
        //System.debug('reschedule');
        DateTime currentDt = System.now();
        if (objSlotBooked.Schedule_Call_Time__c > currentDt || objSlotBooked.Call_Date__c < Date.today()) {
            ZoomWebService objService = new ZoomWebService();
            String token = objService.getAccessToken();
            Boolean isDeleted = objService.deleteMeeting(objSlotBooked.Meeting_Id__c, token);
            if (Test.isRunningTest()) {
                isDeleted = true;
            }
            if (isDeleted) {
                objSlotBooked.Status__c = 'Not Connected';
                objSlotBooked.ZoomId_Key__c = '';
                objSlotBooked.Agent_Key__c = '';
                objSlotBooked.is_Call_Cancel__c = true;
                update objSlotBooked;
                
                objSlotBooked = new Video_Verification__c();
                formStatus = 'Pending (Needs Re-booking)';
                sectionHeader = 'VIDEO VERIFICATION FORM DETAILS';
                wrapper.meetingTimeRange = '';
                wrapper.meetingDate = '';
                wrapper.meetingTime = '';
                message = 'Meeting Cancel Successfully. You can Re-Schedule!';
                strSecToShow = 'Success';
                isReschedule = true;
            }
            else {
                ErrorMessage('Try Again! Unable to cancel meeting','PopUpError');
            }
        }
        else {
            ErrorMessage('You cannot Re-Schedule meeting, Scheduled Meeting is less than 24 hours.','PopUpError');
        }
        
    }
    
    
    public void formatDateTime(Datetime callDateTime) {
        //System.debug('callDateTime--->' + callDateTime);
        Datetime now = System.now();
        newTime = callDateTime.addMinutes(5);
        //System.debug(newTime);
    }
    
    public class ObjWrapper {
        
        public objWrapper(){
            this.firstName = firstName;
            this.lastName = lastName;
            this.phoneNumber = phoneNumber;
            this.email = email;
            this.school = school;
            this.meetingDate = meetingDate;
            this.meetingTimeRange = meetingTimeRange;
            this.meetingTime = meetingTime;
            this.errorMsg = '';
            this.isCallScheduled = false;
        }
        
        public ObjWrapper(Account acc){
            if(acc!=null) {
                firstName = acc.FirstName;
                lastName = acc.LastName;
                phoneNumber = acc.PersonMobilePhone;
                email = acc.PersonEmail;
                school = acc.School__c;
            }
        }
        
        public String firstName{get;set;}
        public String lastName{get;set;}
        public String phoneNumber{get;set;}
        public String email{get;set;}
        public String school{get;set;}
        public String meetingDate{get;set;}
        public String meetingTimeRange{get;set;}
        public String meetingTime{get;set;}
        public String errorMsg {get;set;}
        public Boolean isCallScheduled {get;set;}
    }
    
    public class VideoCallWrapper {
        public Map<String,Integer> mapOfTimeRangeVsAssignedStudent {get;set;}
        public Map<String,Integer> mapOfKeyVsSlotAssigned {get;set;}
        
        public VideoCallWrapper() {
            mapOfTimeRangeVsAssignedStudent = new Map<String,Integer>();
            mapOfKeyVsSlotAssigned = new Map<String,Integer>();
        }
    }
    
    public class VVCQuestionWrapper{
        @AuraEnabled public String Question{get;set;}
        @AuraEnabled public Boolean isDynamic{get;set;}
        @AuraEnabled public String Title{get;set;}
        
        public VVCQuestionWrapper(String Question, Boolean isDynamic,String Title){
            this.Question=Question;
            this.isDynamic=isDynamic;
            this.Title=Title;
        }
    }
    
    
    public class VideoWrapper {
        @AuraEnabled
        public Account acc {get;set;}
        
        @AuraEnabled
        public Loan_Details__c loan {get;set;}
        
        @AuraEnabled
        public Payment__c appPayment {get;set;}
        
        // @AuraEnabled
    // public} String cancelDate {get;set;}
    
    // @AuraEnabled
    // public String cancelDate2 {get;set;
        
        @AuraEnabled
        public String validityDate {get;set;}
        
        @AuraEnabled
        public String msg {get;set;}
        
        // @AuraEnabled
        // public String ratingId {get;set;}
        
        // @AuraEnabled
        // public Map<String,Cancelation_Date__c> mapOfConditionVsCancellationDate {get;set;}
    }
}