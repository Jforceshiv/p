/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-02-2026
 * @last modified by  : @BK
**/
public without sharing class InternalTicketHandler {

    

    @AuraEnabled(cacheable=true)
    public static StudentDetails fetchRecordDetails(Id recordId){
        StudentDetails studentDetails = new StudentDetails();
        try {
            List<Lead> lstLead = [SELECT Id, Name, Email, School__r.Case_Record_Type__c, OwnerId, 
                    Service_Provider__c, Service_Provider__r.OwnerId, Service_Provider__r.RecordType.Name FROM Lead 
                    WHERE Id = :recordId AND isConverted = false LIMIT 1];
            
            if(lstLead.isEmpty()){
                List<Contact> lstcon = [SELECT Id, Name, Email, Account.Name, AccountId, Account.School__r.Case_Record_Type__c, 
                        Account.Service_Provider__c, Account.Service_Provider__r.OwnerId, Account.Service_Provider__r.RecordType.Name,
                        Account.Application_Confirmation_Number__c, Account.Admission_Status__c  FROM Contact 
                        WHERE AccountId = :recordId AND Account.IsPersonAccount = true LIMIT 1];

                if(lstcon.isEmpty()){
                    throw new AuraHandledException('No match found for the provided record Id');
                }

                studentDetails.isStudent = String.isNotBlank(lstcon[0].Account.Application_Confirmation_Number__c);
                studentDetails.studentName = lstcon[0].Name;
                studentDetails.email = lstcon[0].Email;
                studentDetails.accountId = lstcon[0].AccountId;
                studentDetails.contactId = lstcon[0].Id;
                String recordTypeName = lstcon[0].Account.School__r.Case_Record_Type__c;
                if(String.isBlank(recordTypeName)){
                    throw new AuraHandledException('No Case Record Type found on School');
                }
                studentDetails.ownerId = getCaseOwnerId(studentDetails.isStudent, lstcon[0]);
                studentDetails.caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
            } else {
                studentDetails.isStudent = false;
                studentDetails.studentName = lstLead[0].Name;
                studentDetails.email = lstLead[0].Email;
                studentDetails.leadId = lstLead[0].Id;
                String recordTypeName = lstLead[0].School__r.Case_Record_Type__c;
                if(String.isBlank(recordTypeName)){
                    throw new AuraHandledException('No Case Record Type found on School');
                }
                if(lstLead[0].Service_Provider__c != null) {
                    studentDetails.ownerId = getOwnerId(lstLead[0].Service_Provider__c, lstLead[0].Service_Provider__r.RecordType.Name);
                    studentDetails.ownerId = studentDetails.ownerId == null ? lstLead[0].Service_Provider__r.OwnerId : studentDetails.ownerId;
                }
                studentDetails.caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return studentDetails;
    }

    private static String getCaseOwnerId(Boolean isStudent, Contact con) {
        String ownerId = null;
        if(isStudent) {
            List<Group> grpList = [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Name = 'Support & Services' LIMIT 1];
            if(!grpList.isEmpty()) {
                return grpList[0].Id;
            }
        } else {
            if(con.Account.Service_Provider__c != null) {
                ownerId = getOwnerId(con.Account.Service_Provider__c, con.Account.Service_Provider__r.RecordType.Name);
                ownerId = ownerId == null ? con.Account.Service_Provider__r.OwnerId : ownerId;
            }
        }
        return ownerId;
    }

    private static String getOwnerId(Id serviceProviderId, String recordTypeName) {
        String ownerId = null;
        Id spId = serviceProviderId;
        if (serviceProviderId != null) {
            if(recordTypeName == 'Service Provider') {
                List<Service_Provider__c> sp = [SELECT Id, Reports_To__c FROM Service_Provider__c WHERE Id = :serviceProviderId LIMIT 1];
                spId = sp.isEmpty() ? serviceProviderId : sp[0].Reports_To__c;
            } 
            List<Service_Provider_User__c> SPUsers = [SELECT Id, User__c FROM Service_Provider_User__c WHERE Service_Provider__c = :spId AND RO_User__c = true LIMIT 1];
            if (!SPUsers.isEmpty()) {
                ownerId = SPUsers[0].User__c;
            }
        }
        return ownerId;
    }

    /**
    * @description 
    * @author @BK | 06-03-2025 
    * @param objCase 
    * @return String 
    **/
    @AuraEnabled
    public static String createCase(Case objCase){
        try {
            insert objCase;
            return objCase.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description 
    * @author @BK | 06-03-2025 
    * @param files 
    * @param caseId 
    * @return boolean 
    **/
    @AuraEnabled
    public static boolean uploadFiles(List<Map<String, Object>> files, Id caseId){
        system.debug('Case Id '+files);
        Boolean isSuccess = false;
        try {
            List<ContentVersion> relatedDocuments = new List<ContentVersion>();
            for (Map<String, Object> file : files) {
                String fileJson = JSON.serialize(file);
                RelatedFile relatedDocument = (RelatedFile) JSON.deserialize(fileJson, relatedFile.class);
                ContentVersion contentVersionFile = new ContentVersion();
                contentVersionFile.PathOnClient = relatedDocument.pathOnClient;
                contentVersionFile.Title = relatedDocument.title;
                contentVersionFile.VersionData = relatedDocument.versionData;
                contentVersionFile.FirstPublishLocationId = caseId;
                relatedDocuments.add(contentVersionFile);
            }
            Database.saveResult[] srFiles = Database.insert(relatedDocuments);
            for (Database.SaveResult saveResult : srFiles) {
                isSuccess = saveResult.isSuccess();
            }
            createContentDistribution(relatedDocuments);
            return isSuccess;
        } catch (Exception error) {
            System.debug('Error ==>'+ error.getMessage());
            System.debug('Error Line No :==>'+ error.getLineNumber());
            return false;
        }
    }

    /**
    * @description 
    * @author @BK | 06-03-2025 
    * @param lstDocs 
    **/
    public static void createContentDistribution(List<ContentVersion> lstDocs) {
        List<ContentDistribution> lstOfDistributionToInsert = new List<ContentDistribution>();
        List<Id> contentVersionIds = new List<Id>();
        for (ContentVersion files : lstDocs) {
            ContentDistribution newDist = new ContentDistribution();
            newDist.ContentVersionId = files.id;
            newDist.Name = files.Title;
            newDist.PreferencesNotifyOnVisit = false;
            newDist.PreferencesAllowViewInBrowser = true;
            newDist.PreferencesAllowOriginalDownload=true;
            system.debug('createContentDistribution creted');
            lstOfDistributionToInsert.add(newDist);
            contentVersionIds.add(files.Id);
        }
        insert lstOfDistributionToInsert;
        System.debug(lstOfDistributionToInsert);
    }

    @AuraEnabled(cacheable=true)
    public static Map<String,Id> fetchQueues(){
        Map<String,Id> queueMap = new Map<String,Id>();
        try {
            List<Queue_Config__mdt> queueConfigs = [SELECT MasterLabel FROM Queue_Config__mdt WHERE Active__c = true];
            Set<String> queueNames = new Set<String>();
            
            for(Queue_Config__mdt config : queueConfigs) {
                queueNames.add(config.MasterLabel);
            }
            
            List<Group> grpList = [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Name IN :queueNames];
            
            for(Group grp : grpList){
                queueMap.put(grp.Name, grp.Id);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return queueMap;
    }

    @AuraEnabled
    public static String addCaseTeam(String caseId, String userId){
        try {
            List<CaseTeamRole> roles = [SELECT Id FROM CaseTeamRole WHERE Name = 'Editor' LIMIT 1];
            if(roles.isEmpty()) {
                throw new AuraHandledException('No Case Team Role found');
            } 
            Id editorRoleId = roles[0].Id;
            CaseTeamMember teamMember = new CaseTeamMember(
                ParentId   = caseId,
                MemberId   = userId,
                TeamRoleId = editorRoleId
            );
            insert teamMember;
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String fetchROName(String userId){
        try {
            List<Service_Provider_User__c> roList = [SELECT Id, Name, Service_Provider__r.Reports_To__r.Name FROM Service_Provider_User__c WHERE User__c = :userId];
            if(!roList.isEmpty()) {
                return roList[0].Service_Provider__r.Reports_To__r.Name;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return null;
    }

    private class RelatedFile {
        private String pathOnClient;
        private String title;
        private Blob versionData;
    }

    public class StudentDetails {
        @AuraEnabled public String studentName;
        @AuraEnabled public String email;
        @AuraEnabled public String accountId;
        @AuraEnabled public String contactId;
        @AuraEnabled public String leadId;
        @AuraEnabled public String caseRecordTypeId;
        @AuraEnabled public Boolean isStudent;
        @AuraEnabled public String ownerId;
    }
}