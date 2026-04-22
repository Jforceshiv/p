/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 01-13-2026
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassForDEBVerfication implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable, Database.Stateful{
    
    Map<Id,Set<String>> mapofAccountVSDEBId = new Map<Id,Set<String>>();
    List<DEB_Detail__c> lstDEBDetails = new List<DEB_Detail__c>();
    List<DEB_Detail__c> lstExistingDEBDetails = new List<DEB_Detail__c>();
    public List<String> lstFailedRecords = new List<String>();
    List<Account> lstAccountToUpdate = new List<Account>();
    public Map<Id,Account> mapOfAccountIdVsAccount = new Map<Id,Account>();

    /**
    * @description 
    * @author Hrithik Gupta | 12-26-2024 
    * @param sc 
    **/
    public void execute(SchedulableContext sc) {
        BatchClassForDEBVerfication b = new BatchClassForDEBVerfication();
        Database.executebatch(b, 50);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-26-2024 
    * @param batchableContext
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext batchableContext) { 
        System.debug('BatchClassForDEBVerfication Batch Class Started');
        this.lstExistingDEBDetails = [SELECT Id,Account__c,DEB_Unique_ID__c,ABCID__c,Date_of_Birth__c,Student_Name__c,Account__r.Student_Verified_Name__c,Account__r.Name,Account__r.Date_of_Birth__c FROM DEB_Detail__c WHERE Account__c!=null AND DEB_Unique_ID__c!=null AND Account__r.Batch__r.Is_Active__c=true];
        List<Id> excludeAccountIds = new List<Id>();
        for(DEB_Detail__c objDeb : this.lstExistingDEBDetails){
            Set<String> setDEBId = mapofAccountVSDEBId.containsKey(objDeb.Account__c) ? mapofAccountVSDEBId.get(objDeb.Account__c) : new Set<String>();
            setDEBId.add(objDeb.DEB_Unique_ID__c);
            this.mapofAccountVSDEBId.put(objDeb.Account__c,setDEBId);
            if(objDeb.Date_of_Birth__c == null || String.isBlank(objDeb.Student_Name__c) || String.isBlank(objDeb.Account__r.Student_Verified_Name__c) || (objDeb.Date_of_Birth__c != objDeb.Account__r.Date_of_Birth__c) || !objDeb.Account__r.Student_Verified_Name__c.equalsIgnoreCase(objDeb.Student_Name__c)){
                excludeAccountIds.add(objDeb.Account__c);
            }
        }

        String query = 'SELECT Id,Student_Verified_Name__c,Name,DEB_Id__c,Date_of_Birth__c,Full_Name_as_per_UG_Certificate__c,Is_DEB_API_Failed__c,School__r.Name FROM Account WHERE DEB_Id__c!=null AND DEB_Id__c!=\'\' AND Is_DEB_Verified__c=false AND Is_DEB_API_Failed__c=false AND Batch__r.Student_Confirmation_Requirements__c INCLUDES (\'DEB Verification\') AND Batch__r.Is_Active__c=true AND Id NOT IN :excludeAccountIds LIMIT 50';
        return Database.getQueryLocator(query);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-26-2024 
    * @param batchableContext 
    * @param scope 
    **/
    public void execute(Database.BatchableContext batchableContext, List<SObject> scope) {

        try {
            for(SObject obj : scope){
                Account account = (Account)obj;
                System.debug('mapofAccountVSDEBId-->'+this.mapofAccountVSDEBId);
    
                if(!mapofAccountVSDEBId.containsKey(account.Id) || !mapofAccountVSDEBId.get(account.Id).contains(account.DEB_Id__c)){
                    DEBStudentDetailsWrapper response = DEBUGCWebServiceHandler.getStudentDetails(account.DEB_Id__c, account.Id,account.School__r.Name);
                    // System.debug('DEBUGC response-->'+response);
    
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
                            Account__c = account.Id
                        );
                        this.lstDEBDetails.add(objDEBDetails);
                        this.mapOfAccountIdVsAccount.put(account.Id,account);
                    } else {
                        // If the response is null or empty, mark the account as failed
                        this.lstAccountToUpdate.add(new Account(Id = account.Id, Is_DEB_API_Failed__c = true));
                    }
                } else if(account.DEB_Id__c != null && mapofAccountVSDEBId.containsKey(account.Id) && mapofAccountVSDEBId.get(account.Id).contains(account.DEB_Id__c)){
                    this.mapOfAccountIdVsAccount.put(account.Id,account);
                } 
            }
        } catch (Exception e) {
            System.debug('Error while creating records-->'+e.getMessage());
            System.debug('Error while creating records-->'+e.getStackTraceString());
        }

    }

    /**
    * @description
    * @author Hrithik Gupta | 12-26-2024
    * @param batchableContext
    **/
    public void finish(Database.BatchableContext batchableContext) {

        if(this.lstDEBDetails.size() > 0){
            System.debug('lstDEBDetails-->'+this.lstDEBDetails);
            Database.SaveResult[] lstResult = Database.insert(this.lstDEBDetails, false);
            for(Integer i=0; i < lstDEBDetails.size(); i++){
                DataBase.SaveResult result = lstResult[i];
                if(result.isSuccess() && this.lstDEBDetails[i].Account__c != null && this.mapOfAccountIdVsAccount.containsKey(this.lstDEBDetails[i].Account__c)){
                    Account objacc = this.mapOfAccountIdVsAccount.get(this.lstDEBDetails[i].Account__c);
                    Boolean debVerification = false;
                    if(String.isNotBlank(this.lstDEBDetails[i].Student_Name__c) && String.isNotBlank(objacc.Student_Verified_Name__c) && objacc.Student_Verified_Name__c.equalsIgnoreCase(this.lstDEBDetails[i].Student_Name__c) && objacc.Date_of_Birth__c == this.lstDEBDetails[i].Date_of_Birth__c){
                        debVerification = true;
                    }
                    this.lstAccountToUpdate.add( new Account(Id = this.lstDEBDetails[i].Account__c,ABC_ID__c = this.lstDEBDetails[i].ABCID__c,Is_DEB_Verified__c = debVerification, Full_Name_as_per_DEB__c = this.lstDEBDetails[i].Account__r.Student_Verified_Name__c));
                }else{
                    System.debug('Error while creating records-->'+result.getErrors());
                    this.lstFailedRecords.add(this.lstDEBDetails[i].Account__c);
                }
            }
        }

        if(this.lstExistingDEBDetails.size() > 0){
            System.debug('lstExistingDEBDetails-->'+this.lstExistingDEBDetails);
            for (DEB_Detail__c debDetail : this.lstExistingDEBDetails) {
                if(debDetail.Account__c==null || !this.mapOfAccountIdVsAccount.containsKey(debDetail.Account__c)){
                    continue;
                }
                Account objacc = this.mapOfAccountIdVsAccount.get(debDetail.Account__c);
                Boolean debVerification = false;
                if(String.isNotBlank(debDetail.Student_Name__c) && String.isNotBlank(objacc.Student_Verified_Name__c) && objacc.Student_Verified_Name__c.equalsIgnoreCase(debDetail.Student_Name__c) && objacc.Date_of_Birth__c == debDetail.Date_of_Birth__c ){
                    debVerification = true;
                }
                this.lstAccountToUpdate.add(new Account(Id = debDetail.Account__c,ABC_ID__c = debDetail.ABCID__c,Is_DEB_Verified__c = debVerification,Full_Name_as_per_DEB__c = debDetail.Student_Name__c));
            }
        }

        if(this.lstAccountToUpdate.size() > 0){
            updateAccounts(this.lstAccountToUpdate);
        }

        if(this.lstFailedRecords.size() > 0){
            sendErrorMailOnInsertingDEBDetails();
        }

        System.debug('Finished ==>');
    }

    private void updateAccounts(List<Account> lstAccountToUpdate) {
        try {
            Database.SaveResult[] lstResult = Database.update(lstAccountToUpdate, false);
            for (Integer i = 0; i < lstAccountToUpdate.size(); i++) {
                Database.SaveResult result = lstResult[i];
                if (!result.isSuccess()) {
                    System.debug('Error while updating accounts-->' + result.getErrors());
                }
            }
        } catch (Exception e) {
            System.debug('Error while updating accounts-->'+e.getMessage());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-27-2024 
    **/
    public void sendErrorMailOnInsertingDEBDetails() {
        String recordList = '';
        if(lstFailedRecords != null && lstFailedRecords.size() > 0) {
            for(String s: lstFailedRecords) {
                Account acc = mapOfAccountIdVsAccount.get(s);
                recordList += (recordList == '' ? '' : ',\n') + (acc != null ? acc.Student_Verified_Name__c + ' (' + s + ')' : s);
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
}