/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-13-2026
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassForLeadDEBVerfication implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable, Database.Stateful {

    Map<Id,Set<String>> mapofLeadVSDEBId = new Map<Id,Set<String>>();
    List<DEB_Detail__c> lstDEBDetails = new List<DEB_Detail__c>();
    List<String> lstFailedRecords = new List<String>();
    List<Lead> lstLeadToUpdate = new List<Lead>();
    Map<Id,Lead> mapofLeadIdVSLead = new Map<Id,Lead>();
    
    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    * @param sc 
    **/
    public void execute(SchedulableContext sc) {
        BatchClassForLeadDEBVerfication b = new BatchClassForLeadDEBVerfication();
        Database.executebatch(b, 50);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    * @param batchableContext 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext batchableContext) { 
        System.debug('BatchClassForLeadDEBVerfication Batch Class Started');
        List<DEB_Detail__c> lstDEBDetails = [SELECT Id,Lead__c,DEB_Unique_ID__c FROM DEB_Detail__c WHERE Lead__c != null AND DEB_Unique_ID__c != null AND Lead__r.Is_DEB_Verified__c = false];
        
        for(DEB_Detail__c objDeb : lstDEBDetails){
            Set<String> setDEBId = mapofLeadVSDEBId.containsKey(objDeb.Lead__c) ? mapofLeadVSDEBId.get(objDeb.Lead__c) : new Set<String>();
            setDEBId.add(objDeb.DEB_Unique_ID__c);
            this.mapofLeadVSDEBId.put(objDeb.Lead__c,setDEBId);
        }

        String query = 'SELECT Id,Student_Verified_Name__c,Name,DEB_Id__c,Date_of_Birth__c,Full_Name_as_per_UG_Certificate__c,School__r.Name FROM Lead WHERE Date_of_Birth__c != null AND Student_Verified_Name__c != null AND DEB_Id__c != null AND Is_DEB_Verified__c = false AND School__r.Name = \'VIT\' AND IsConverted = false LIMIT 1000';
        return Database.getQueryLocator(query);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    * @param batchableContext 
    * @param scope 
    **/
    public void execute(Database.BatchableContext batchableContext, List<SObject> scope) {

        try {
            for(SObject obj : scope){
                Lead lead = (Lead)obj;
    
    
                System.debug('mapOfLeadIdVsLead-->'+this.mapOfLeadIdVsLead);
    
                if(lead.DEB_Id__c != null && ( !mapofLeadVSDEBId.containsKey(lead.Id) || !mapofLeadVSDEBId.get(lead.Id).contains(lead.DEB_Id__c) )){
                    DEBStudentDetailsWrapper response = DEBUGCWebServiceHandler.getStudentDetails(lead.DEB_Id__c, lead.Id,lead.School__r.Name);
                    System.debug('DEBUGC response-->'+response);
    
                    if(response != null && response.Resource != null && response.Resource.size() > 0  ){
                        
                        DEBStudentDetailsWrapper.Resource resource = response.Resource[0];
                        DEB_Detail__c objDEBDetails = new DEB_Detail__c(
                            Student_ID__c = resource.StudentID,
                            Program__c = resource.Program,
                            Email__c = resource.email,
                            Student_Name__c = resource.stdname,
                            Father_Name__c = resource.fathername,
                            Mobile__c = resource.mobile,
                            DEB_Created_Date__c = resource.cdate,
                            Institute_Name__c = resource.institutename,
                            Institute_Id__c = resource.InstituteID,
                            IpAddress__c = resource.ipaddress,
                            Program_Code__c = resource.programcode,
                            Mode__c = resource.mode,
                            Admission_Date__c = DebVerificationHandler.parseDates(resource.AdmissionDate),
                            Admission_Details__c = resource.AdmissionDetails,
                            University_Name__c = resource.UniversityName,
                            Course_Name__c = resource.CourseName,
                            ABCID__c = resource.ABCID,
                            DEB_Unique_ID__c = resource.DEBUniqueID,
                            Gender__c = resource.Gender,
                            Date_of_Birth__c = DebVerificationHandler.parseDates(resource.DOB),
                            Is_Active__c = true,
                            Lead__c = lead.Id
                        );
                        this.lstDEBDetails.add(objDEBDetails);
                        this.mapofLeadIdVSLead.put(lead.Id,lead);
                    }
                } 
            }
        } catch (Exception e) {
            System.debug('Error while creating records-->'+e.getMessage());
            
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    * @param batchableContext 
    **/
    public void finish(Database.BatchableContext batchableContext) {

        if(this.lstDEBDetails.size() > 0){
            System.debug('lstDEBDetails-->'+this.lstDEBDetails);
            Database.SaveResult[] lstResult = Database.insert(this.lstDEBDetails, false);
            for(Integer i=0; i < lstDEBDetails.size(); i++){
                DataBase.SaveResult result = lstResult[i];
                if(result.isSuccess()){
                    Lead objlead = this.mapofLeadIdVSLead.get(this.lstDEBDetails[i].Lead__c);
                    Boolean debVerification = false;
                    // if((objlead.Full_Name_as_per_UG_Certificate__c.equalsIgnoreCase(this.lstDEBDetails[i].Student_Name__c) || objlead.Name.equalsIgnoreCase(this.lstDEBDetails[i].Student_Name__c)) && objlead.Date_of_Birth__c == this.lstDEBDetails[i].Date_of_Birth__c ){
                    if( String.isNotBlank(objlead.Student_Verified_Name__c) && objlead.Student_Verified_Name__c.equalsIgnoreCase(this.lstDEBDetails[i].Student_Name__c) && objlead.Date_of_Birth__c == this.lstDEBDetails[i].Date_of_Birth__c ){
                           debVerification = true;
                    }
                    this.lstLeadToUpdate.add( new Lead(Id = this.lstDEBDetails[i].Lead__c,ABC_ID__c = this.lstDEBDetails[i].ABCID__c,Is_DEB_Verified__c = debVerification,	Full_Name_as_per_DEB__c = this.lstDEBDetails[i].Student_Name__c));
                }else{
                    System.debug('Error while creating records-->'+result.getErrors());
                    this.lstFailedRecords.add(this.lstDEBDetails[i].Lead__c);
                }
            }
        }

        if(this.lstLeadToUpdate.size() > 0){
            update this.lstLeadToUpdate;
        }

        if(this.lstFailedRecords.size() > 0){
            sendErrorMailOnInsertingDEBDetails();
        }

        System.debug('Finished ==>');
    }


    /**
    * @description 
    * @author Hrithik Gupta | 01-07-2025 
    **/
    public void sendErrorMailOnInsertingDEBDetails() {
        String recordList = '';
        if(lstFailedRecords!=null && lstFailedRecords.size()>0)
        {
            for(String s: lstFailedRecords) {
            recordList += (recordList==''?'':',\n')+s;
        }
        
        }
        //Send an email to the User after your batch completes
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        OrgWideEmailAddress owe = [SELECT id,Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'Emeritus Noreply' LIMIT 1];
        string[] toAddress = 'hrithik.gupta@emeritus.org , suyog.deshmukh@emeritus.org'.split(','); 
        mail.setToAddresses(toAddress);
        mail.setSubject('Error in Batch Class : DEB Verfication Batch Class');
        
        String mailBody = 'Hi Team,\n\n'+
        'Here are the lists of failed records List:\n'+
          recordList +'\n\n'+
       
        'Thanks & Regards' +'\n'+
        'Emeritus';
        mail.setPlainTextBody(mailBody);
        mail.setOrgWideEmailAddressId(owe.id);   
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }


}