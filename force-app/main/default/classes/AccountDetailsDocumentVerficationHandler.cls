/**
 * @description       : Handel the document Verification section 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-06-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class AccountDetailsDocumentVerficationHandler {

    
    /**
    * @description Gets student details
    * @author Hrithik Gupta | 08-23-2024 
    * @param recordId
    * @return AccountDetails
    **/
    @AuraEnabled(cacheable=true)
    public static AccountDetails getAccountDetails(Id recordId){
        AccountDetails accountDetails=new AccountDetails();
        try {
            List<Account> lstAccount = [Select Id,Reference_Number__c,FirstName,LastName,Program__c,Service_Provider__c,Date_of_Birth__c,Father_Name__c,Undergraduate_Cumulative_Percentage__c,
            Mother_Name__c,School__c,Year_Obtained_12th__c,HSC_Education_Board__c,Name_of_Institution_12th__c,Location_of_Institution_12th__c,GPA_Conservation__c,Are_you_a_citizen_of_India__c,
            Year_Obtained_10th__c,SSC_Education_Board__c,Name_of_Institution_10th__c,Location_of_Institution_10th__c,School__r.Name,Service_Provider__r.Name,Program__r.Name,Program__r.Program_Name__c,
            Course_Name_Graduation__c,Total_Duration_in_Years_Graduation__c,Year_Obtained_Graduation__c,Degree_granting_Institution__c,	Community__c,Community_Others__c,Full_Name_as_per_UG_Certificate__c,
            Graduation_Marks__c,Have_you_Completed_Post_Graduation__c,Course_Name_Post_Graduation__c,Total_Duration_in_Years_Post_Graduation__c,Degree_granting_Institution_Post_Graduat__c,Year_Obtained_Post_Graduation__c
            from Account where Id=: recordId LIMIT 1];

            System.debug('###lstAccount[0]:'+lstAccount[0]);

            if (lstAccount.size()>0) {
                accountDetails.accountId=lstAccount[0].Id;
                accountDetails.registrationNo=lstAccount[0].Reference_Number__c;
                accountDetails.firstName=lstAccount[0].FirstName;
                accountDetails.lastName=lstAccount[0].LastName;
                DateTime dOB = DateTime.newInstance(lstAccount[0].Date_of_Birth__c.year(),lstAccount[0].Date_of_Birth__c.month(),lstAccount[0].Date_of_Birth__c.day());
                accountDetails.personBirthdate=dOB.format('dd/MM/yyyy');
                accountDetails.fatherName=lstAccount[0].Father_Name__c;
                accountDetails.motherName=lstAccount[0].Mother_Name__c;
                accountDetails.fullNameUGCertificate = lstAccount[0].Full_Name_as_per_UG_Certificate__c;
                accountDetails.schoolName=lstAccount[0].School__r.Name;
                accountDetails.serviceProvider=lstAccount[0].Service_Provider__r.Name;
                accountDetails.programName=lstAccount[0].Program__r.Program_Name__c;
                if(lstAccount[0].Program__r != null && lstAccount[0].Program__r.Program_Name__c != null){
                    Set<String> setOfProgramName = new Set<String>(label.Bachelor_Program.split(';'));
                    String programName = lstAccount[0].Program__r.Name;
                    accountDetails.isBachelorProgram = setOfProgramName.contains(programName);
                }   
                accountDetails.yearOfCompletion10=lstAccount[0].Year_Obtained_10th__c;
                accountDetails.nameOfStateBoard10=lstAccount[0].SSC_Education_Board__c;
                accountDetails.nameOfSchool10=lstAccount[0].Name_of_Institution_10th__c;
                accountDetails.locationOfSCCSchool=lstAccount[0].Location_of_Institution_10th__c;
                accountDetails.yearOfCompletion12=lstAccount[0].Year_Obtained_12th__c;
                accountDetails.nameOfStateBoard12=lstAccount[0].HSC_Education_Board__c;
                accountDetails.nameOfSchool12=lstAccount[0].Name_of_Institution_12th__c;
                accountDetails.locationOfSchool=lstAccount[0].Location_of_Institution_12th__c;
                accountDetails.nameOfInstitutionGraduation=lstAccount[0].Degree_granting_Institution__c;
                accountDetails.courseNameGraduation=lstAccount[0].Course_Name_Graduation__c;
                accountDetails.totalGraduationYear=lstAccount[0].Total_Duration_in_Years_Graduation__c;
                accountDetails.yearObtainedGraduation=lstAccount[0].Year_Obtained_Graduation__c;
                accountDetails.graduationMarks=lstAccount[0].Graduation_Marks__c;
                accountDetails.completedPostGraduation=lstAccount[0].Have_you_Completed_Post_Graduation__c;
                accountDetails.courseNamePostGraduation=lstAccount[0].Course_Name_Post_Graduation__c;
                accountDetails.totalPostGraduationYear=lstAccount[0].Total_Duration_in_Years_Post_Graduation__c;
                accountDetails.nameOfInstitutionPostGraduation=lstAccount[0].Degree_granting_Institution_Post_Graduat__c;
                accountDetails.yearObtainedPostGraduation=lstAccount[0].Year_Obtained_Post_Graduation__c;
                accountDetails.community = lstAccount[0].Community__c =='Others' ? lstAccount[0].Community_Others__c : lstAccount[0].Community__c;
                accountDetails.gPA = lstAccount[0].GPA_Conservation__c;
                accountDetails.cGPA = lstAccount[0].Undergraduate_Cumulative_Percentage__c;
                accountDetails.areYouCitizenOfIndia = lstAccount[0].Are_you_a_citizen_of_India__c;
            }
                  
        } catch (Exception e) {
            System.debug(e);
        }
        return accountDetails;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-28-2024 
    * @param recordId 
    * @return List<WorkExperienceDetails> 
    **/
    @AuraEnabled(cacheable=true)
    public static List<WorkExperienceDetails> getWorkExperienceDetails(Id recordId){
        List<WorkExperienceDetails> lstWorkExperienceDetails=new List<WorkExperienceDetails>();
        try {
            
            List<Work_Experience__c> lstWorkExperience = [Select Id,Company_Name__c,Job_Function__c,Job_Title__c,Work_Experience_In_Month__c from Work_Experience__c where Account__c=: recordId];    

            if (lstWorkExperience.size()>0) {
                
                for (Work_Experience__c workExperience : lstWorkExperience) {
                    WorkExperienceDetails workExperienceDetail=new WorkExperienceDetails();
                    workExperienceDetail.workExperienceId=workExperience.Id;
                    workExperienceDetail.companyName=workExperience.Company_Name__c;
                    workExperienceDetail.jobFunction=workExperience.Job_Function__c;
                    workExperienceDetail.jobTitle=workExperience.Job_Title__c;
                    workExperienceDetail.monthOfExperience=workExperience.Work_Experience_In_Month__c;
                    lstWorkExperienceDetails.add(workExperienceDetail);
                } 
            }
                  
        } catch (Exception e) {
            System.debug(e);
        }
        System.debug('lstWorkExperienceDetails-->'+lstWorkExperienceDetails);
        System.debug('lstWorkExperienceDetails.size()-->'+lstWorkExperienceDetails.size());
        return lstWorkExperienceDetails;
    }
   
   @AuraEnabled
    public static Work_Experience__c  saveWorkExperience(String recordId,String wxId,Integer monthVal,String counsellorName) {
       Work_Experience__c workExperience=new Work_Experience__c();
       workExperience.Id=wxId;
    //    workExperience.Account__c=recordId;
       workExperience.Work_Experience_In_Month__c=monthVal;
       
       if(counsellorName != null && counsellorName != ''){
        workExperience.Admission_Counsellor__c = counsellorName;   
        Work_Experience__c wx = [SELECT Account__c FROM Work_Experience__c WHERE Id=:wxId];
        Account account = new Account();
        account.Id = wx.Account__c;         
        account.Admission_Counsellor__c	 = counsellorName;
        update account;
        }    
       upsert workExperience;  
       return workExperience;  
    }
@AuraEnabled
public static Account saveGraduate(String recordId,Decimal graduationMarks,String counsellorName) {
    Decimal graduationMarksRounded = graduationMarks.setScale(2);
    Account acc=new Account();
    acc.Id=recordId;
    acc.Graduation_Marks__c = graduationMarksRounded;
    acc.Admission_Counsellor__c	= counsellorName;
    upsert acc;
    return acc;
}
    
    public class AccountDetails{
        @AuraEnabled
        public String accountId {get; set;}
        @AuraEnabled
        public String registrationNo {get; set;}
        @AuraEnabled
        public String firstName {get; set;}
        @AuraEnabled
        public String lastName {get; set;}
        @AuraEnabled
        public String programName {get; set;}
        @AuraEnabled
        public String serviceProvider {get; set;}
        @AuraEnabled
        public String personBirthdate {get; set;}
        @AuraEnabled
        public String fatherName {get; set;}
        @AuraEnabled
        public String motherName {get; set;}
        @AuraEnabled
        public String schoolName {get; set;}
        @AuraEnabled 
        public String yearOfCompletion12 {get; set;}
        @AuraEnabled 
        public String nameOfStateBoard12 {get; set;}
        @AuraEnabled
        public String nameOfSchool12 {get; set;}
        @AuraEnabled 
        public String locationOfSchool {get; set;}
        @AuraEnabled
        public String nameOfInstitutionGraduation {get; set;}
        @AuraEnabled
        public String courseNameGraduation {get; set;}
        @AuraEnabled
        public String totalGraduationYear {get; set;}
        @AuraEnabled
        public String yearObtainedGraduation {get; set;}
        @AuraEnabled
        public Decimal graduationMarks {get; set;}
        @AuraEnabled
        public Boolean completedPostGraduation {get; set;}
        @AuraEnabled
        public String courseNamePostGraduation {get; set;}
        @AuraEnabled
        public String totalPostGraduationYear {get; set;}
        @AuraEnabled 
        public String nameOfInstitutionPostGraduation {get; set;}
        @AuraEnabled
        public String yearObtainedPostGraduation {get; set;}
        @AuraEnabled
        public String community {get; set;}
        @AuraEnabled
        public String fullNameUGCertificate {get;set;}
        @AuraEnabled
        public Decimal gPA{get;set;}
        @AuraEnabled
        public Decimal cGPA {get;set;}
        @AuraEnabled
        public Boolean isBachelorProgram{get; set;}
        @AuraEnabled 
        public String yearOfCompletion10 {get; set;}
        @AuraEnabled 
        public String nameOfStateBoard10 {get; set;}
        @AuraEnabled
        public String nameOfSchool10 {get; set;}
        @AuraEnabled 
        public String locationOfSCCSchool {get; set;}
        @AuraEnabled
        public String areYouCitizenOfIndia {get; set;}
        }

    public class WorkExperienceDetails{
        @AuraEnabled
        public String workExperienceId {get; set;}
        @AuraEnabled
        public String companyName {get; set;}
        @AuraEnabled
        public String jobFunction {get; set;}
        @AuraEnabled
        public String jobTitle {get; set;}
        @AuraEnabled
        public Decimal monthOfExperience {get; set;}
    }
    
}