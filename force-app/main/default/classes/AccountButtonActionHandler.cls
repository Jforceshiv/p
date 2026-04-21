/**
 * @description       : Handel the document Verification button on the university site
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 02-25-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class AccountButtonActionHandler {
    /**
    * @description Use to get the account details
    * @author HrithikGupta | 07-20-2024 
    * @param recordId 
    * @return AccountDetails 
    **/
    @AuraEnabled(cacheable=true)
    public static AccountDetails getAccountDetails(Id recordId){
        AccountDetails accountDetails=new AccountDetails();
        try {
            
            List<Account> lstAccount = [Select Id,Reference_Number__c,FirstName,LastName,Program__r.Name,Service_Provider__r.Name,Date_of_Birth__c,Father_Name__c,
            Mother_Name__c,School__r.Name,Year_Obtained_12th__c,HSC_Education_Board__c,Name_of_Institution_12th__c,Location_of_Institution_12th__c,
            Course_Name_Graduation__c,Degree_granting_Institution__c,Total_Duration_in_Years_Graduation__c,Year_Obtained_Graduation__c,
            Graduation_Marks__c,Have_you_Completed_Post_Graduation__c,Course_Name_Post_Graduation__c,Total_Duration_in_Years_Post_Graduation__c,Degree_granting_Institution_Post_Graduat__c,Year_Obtained_Post_Graduation__c
            from Account where Id=: recordId LIMIT 1];
            if (lstAccount.size()>0) {
                accountDetails.referenceNumber=lstAccount[0].Reference_Number__c;
                accountDetails.FirstName=lstAccount[0].FirstName;
                accountDetails.LastName=lstAccount[0].LastName;
                accountDetails.personBirthdate=lstAccount[0].Date_of_Birth__c;
                accountDetails.FatherName=lstAccount[0].Father_Name__c;
                accountDetails.MotherName=lstAccount[0].Mother_Name__c;
                accountDetails.schoolName=lstAccount[0].School__r.Name;
                accountDetails.programName=lstAccount[0].Program__r.Name;
                accountDetails.serviceProvider=lstAccount[0].Service_Provider__r.Name;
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
            }
                  
        } catch (Exception e) {
            System.debug(e);
        }
        return accountDetails;
    }
    public class AccountDetails{
        @AuraEnabled
        public String referenceNumber {get; set;}
        @AuraEnabled
        public String firstName {get; set;}
        @AuraEnabled
        public String lastName {get; set;}
        @AuraEnabled
        public String programName {get; set;}
        @AuraEnabled
        public String serviceProvider {get; set;}
        @AuraEnabled
        public Date personBirthdate {get; set;}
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
        
    }
}