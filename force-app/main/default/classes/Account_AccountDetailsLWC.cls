/**
 * @description       : 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 10-09-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class Account_AccountDetailsLWC {
   
    // @AuraEnabled(cacheable=true)
    // public static AccontDetails getAccountDetails(Id recordId){
    //     AccontDetails accountDetails=new AccontDetails();
    //     try {
            
    //         List<Account> lstAccount = [Select Id,Reference_Number__c,FirstName,LastName,Program__c,Service_Provider__c,Date_of_Birth__c,school__c,
    //         Year_Obtained_12th__c,HSC_Education_Board__c,Name_of_Institution_12th__c,Location_of_Institution_12th__c,
    //         Course_Name_Graduation__c,Degree_granting_Institution__c,Total_Duration_in_Years_Graduation__c,Year_Obtained_Graduation__c,
    //         Graduation_Marks__c,Have_you_Completed_Post_Graduation__c,Course_Name_Post_Graduation__c,Total_Duration_in_Years_Post_Graduation__c,Degree_granting_Institution_Post_Graduat__c,Year_Obtained_Post_Graduation__c
    //         from Account where Id=: recordId LIMIT 1];
    //         if (lstAccount.size()>0) {

    //             accountDetails.referenceNumber=lstAccount[0].Reference_Number__c;
    //             accountDetails.FirstName=lstAccount[0].FirstName;
    //             accountDetails.LastName=lstAccount[0].LastName;
    //             accountDetails.personBirthdate=lstAccount[0].Date_of_Birth__c;
    //             // accountDetails.parentName=lstAccount[0].Father_Mother_Name__c;

    //             List<school__c> lstSchool=[Select Name From school__c where Id=: lstAccount[0].school__c LIMIT 1];
    //             if (lstSchool.size()>0) {
    //                 accountDetails.schoolName=lstSchool[0].Name;
    //             }

    //             List<Program__c> lstProgram=[Select Program_Name__c From Program__c where Id=: lstAccount[0].Program__c LIMIT 1];
    //             if (lstProgram.size()>0) {
    //                 accountDetails.programName=lstProgram[0].Program_Name__c;
    //             }

    //             List<Service_Provider__c> lstServiceProvider=[Select Name From Service_Provider__c where Id=: lstAccount[0].Service_Provider__c LIMIT 1];
    //             if (lstServiceProvider.size()>0) {
    //                 accountDetails.serviceProvider=lstServiceProvider[0].Name;
    //             }

    //                 accountDetails.yearOfCompletion12=lstAccount[0].Year_Obtained_12th__c;
    //                 accountDetails.nameOfStateBoard12=lstAccount[0].HSC_Education_Board__c;
    //                 accountDetails.nameofSchool12=lstAccount[0].Name_of_Institution_12th__c;
    //                 accountDetails.locationOfSchool=lstAccount[0].Location_of_Institution_12th__c;
    //                 accountDetails.nameOfInstutuationGraduation=lstAccount[0].Degree_granting_Institution__c;
    //                 accountDetails.courseNameGraduation=lstAccount[0].Course_Name_Graduation__c;
    //                 accountDetails.totalGraduaionYear=lstAccount[0].Total_Duration_in_Years_Graduation__c;
    //                 accountDetails.yearObtainedGraduation=lstAccount[0].Year_Obtained_Graduation__c;
    //                 accountDetails.graduationMarks=lstAccount[0].Graduation_Marks__c;
    //                 accountDetails.completedPostGraduation=lstAccount[0].Have_you_Completed_Post_Graduation__c;
    //                 accountDetails.courseNamePostGraduation=lstAccount[0].Course_Name_Post_Graduation__c;
    //                 accountDetails.totalPostGraduaionYear=lstAccount[0].Total_Duration_in_Years_Post_Graduation__c;
    //                 accountDetails.nameOfInstutuationPostGraduation=lstAccount[0].Degree_granting_Institution_Post_Graduat__c;
    //                 accountDetails.yearObtainedPostGraduation=lstAccount[0].Year_Obtained_Post_Graduation__c;
                    
    //         }
                  
    //     } catch (Exception e) {
    //         System.debug(e);
    //     }
    //     return accountDetails;
    // }
    // class AccontDetails{
    //     @AuraEnabled
    //     public String referenceNumber {get; set;}
    //     @AuraEnabled
    //     public String FirstName {get; set;}
    //     @AuraEnabled
    //     public String LastName {get; set;}
    //     @AuraEnabled
    //     public String programName {get; set;}
    //     @AuraEnabled
    //     public String serviceProvider {get; set;}
    //     @AuraEnabled
    //     public Date personBirthdate {get; set;}
    //     @AuraEnabled
    //     public String parentName {get; set;}
    //     @AuraEnabled
    //     public String schoolName {get; set;}
    //     @AuraEnabled 
    //     public String yearOfCompletion12 {get; set;}
    //     @AuraEnabled 
    //     public String nameOfStateBoard12 {get; set;}
    //     @AuraEnabled
    //     public String nameofSchool12 {get; set;}
    //     @AuraEnabled 
    //     public String locationOfSchool {get; set;}
    //     @AuraEnabled
    //     public String nameOfInstutuationGraduation {get; set;}
    //     @AuraEnabled
    //     public String courseNameGraduation {get; set;}
    //     @AuraEnabled
    //     public String totalGraduaionYear {get; set;}
    //     @AuraEnabled
    //     public String yearObtainedGraduation {get; set;}
    //     @AuraEnabled
    //     public Decimal graduationMarks {get; set;}
    //     @AuraEnabled
    //     public Boolean completedPostGraduation {get; set;}
    //     @AuraEnabled
    //     public String courseNamePostGraduation {get; set;}
    //     @AuraEnabled
    //     public String totalPostGraduaionYear {get; set;}
    //     @AuraEnabled 
    //     public String nameOfInstutuationPostGraduation {get; set;}
    //     @AuraEnabled
    //     public String yearObtainedPostGraduation {get; set;}
        
      
        

    // }
}