/**
 * @description       : Helper class for Landing Page - Provides utility methods for program, batch, and scholarship details
 * @author            : Hrithik Gupta
 * @group             : Landing Page Services
 * @last modified on  : 12-11-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class LandingPageHelper {

    /**
    * @description Retrieves program details by program name
    * @author Hrithik Gupta | 12-11-2025 
    * @param programName The name of the program to retrieve
    * @return Program__c Program object with details or empty Program__c if not found
    **/
    public static Program__c getProgramDetails(String programName){
        if (String.isBlank(programName)) {
            System.debug(LoggingLevel.WARN, 'getProgramDetails: programName is blank');
            return new Program__c();
        }
        Program__c program = new Program__c();
        try {
            List<Program__c> lstProgram = [SELECT Id, Name, School__c, School__r.Id, School__r.Name, 
                                             School__r.SMS_API_Code_Feed_Id__c 
                                            FROM Program__c WHERE Name = :programName LIMIT 1];
            if (!lstProgram.isEmpty()) {
                program = lstProgram[0];
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getProgramDetails: ' + e.getMessage());
        }
        return program;
    }

    /**
    * @description Retrieves active and visible batch details for a given program
    * @author Hrithik Gupta | 12-11-2025 
    * @param programId The ID of the program
    * @return Batch__c Batch object with details or empty Batch__c if not found
    **/
    public static Batch__c getBatchDetails(Id programId){
        if (programId == null) {
            System.debug(LoggingLevel.WARN, 'getBatchDetails: programId is null');
            return new Batch__c();
        }
        Batch__c batch = new Batch__c();
        try {
            List<Batch__c> lstBatch = [SELECT Id, Start_Date__c, Application_Start_Date__c, Application_End_Date__c, Name,
                                        Last_Payment_Date_Previous_Batch__c, Content_LP_based_Payment_Date_prev_batch__c,
                                        Admission_Session_Month__c, Admission_Session_Year__c  
                                        FROM Batch__c WHERE Is_Active__c = true AND Is_Visible_On_Landing_Page__c = true 
                                        AND Program__c = :programId ORDER BY CreatedDate DESC LIMIT 1];
            if (!lstBatch.isEmpty()) {
                batch = lstBatch[0];
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getBatchDetails: ' + e.getMessage());
        }
        return batch;
    }

    /**
    * @description Retrieves all batch options for a given batch
    * @author Hrithik Gupta | 12-11-2025 
    * @param batchId The ID of the batch
    * @return List<Batch_Option__c> List of batch options sorted by creation date
    **/
    public static List<Batch_Option__c> getBatchOptions(Id batchId){
        List<Batch_Option__c> lstBatchOptions = new List<Batch_Option__c>();
        if (batchId == null) {
            System.debug(LoggingLevel.WARN, 'getBatchOptions: batchId is null');
            return lstBatchOptions;
        }
        try {
            lstBatchOptions = [SELECT Id, Name, Batch_Timings__c, Batch_Start_Date__c 
                                FROM Batch_Option__c WHERE Batch__c = :batchId ORDER BY CreatedDate ASC];
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getBatchOptions: ' + e.getMessage());
        }
        return lstBatchOptions;
    }

    /**
    * @description Retrieves scholarship details visible on landing page for a given program
    * @author Hrithik Gupta | 12-11-2025 
    * @param programId The ID of the program
    * @return List<Program_Scholarship__c> List of scholarship details
    **/
    public static List<Program_Scholarship__c> getScholarshipDetails(Id programId){
        List<Program_Scholarship__c> lstScholarships = new List<Program_Scholarship__c>();
        if (programId == null) {
            System.debug(LoggingLevel.WARN, 'getScholarshipDetails: programId is null');
            return lstScholarships;
        }
        try {
            lstScholarships = [SELECT Id, Scholarship_Name__c, Scholarship_Description__c, Discount__c, Document_Required__c 
                                FROM Program_Scholarship__c WHERE Is_Visible_On_Landing_Page__c = true 
                                AND Program__c = :programId];
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getScholarshipDetails: ' + e.getMessage());
        }
        return lstScholarships;
    }

    /**
    * @description Retrieves country dropdown options based on school name and allowed countries label
    * @author Hrithik Gupta | 12-11-2025 
    * @param schoolName The name of the school (used to determine country filtering)
    * @return List<SelectOption> List of country options for dropdown
    **/
    public static List<SelectOption> getGlobalStateAndCountryValues(String schoolName){
        List<SelectOption> options = new List<SelectOption>();
        try {
            Schema.DescribeFieldResult fieldResult = Lead.Countrycode.getDescribe();
            List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
            
            // Parse allowed countries from label
            List<String> countryLst = String.isNotBlank(Label.Country_Allowed_In_UMass) ? 
                                      Label.Country_Allowed_In_UMass.split(';') : new List<String>();
            Boolean selectAllCountry = countryLst.size() == 1 && countryLst[0] == 'false' ? true : false;
            Set<String> setOfAllowedCountry = new Set<String>(countryLst);
            options.add(new SelectOption('', 'Country'));
            Set<String> allowedSchoolsForAllCountries = new Set<String>{ 'VIT', 'BU' };
            for (Schema.PicklistEntry option : pickLists) {
                if (allowedSchoolsForAllCountries.contains(schoolName)) {
                    options.add(new SelectOption(option.getValue(), option.getLabel()));
                } else if (selectAllCountry) {
                    options.add(new SelectOption(option.getValue(), option.getLabel()));
                } else if (setOfAllowedCountry.contains(option.getValue())) {
                    options.add(new SelectOption(option.getValue(), option.getLabel()));
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getGlobalStateAndCountryValues: ' + e.getMessage());
        }
        return options; 
    }

    /**
    * @description Retrieves graduation year options from Lead picklist
    * @author Hrithik Gupta | 12-11-2025 
    * @return List<SelectOption> List of graduation year options for dropdown
    **/
    public static List<SelectOption> getGraduationYearExpectedGraduationYear(){
        List<SelectOption> options = new List<SelectOption>();
        try {
            Schema.DescribeFieldResult fieldResult = Lead.Graduation_Year_Expected_Graduation_Year__c.getDescribe();
            List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
            options.add(new SelectOption('', 'Graduation Year/Expected Graduation Year'));
            for (Schema.PicklistEntry option : pickLists) {
                options.add(new SelectOption(option.getValue(), option.getLabel()));
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getGraduationYearExpectedGraduationYear: ' + e.getMessage());
        }
        return options;
    }

    /**
    * @description Retrieves work experience options from Lead picklist
    * @author Hrithik Gupta | 12-11-2025 
    * @return List<SelectOption> List of work experience options for dropdown
    **/
    public static List<SelectOption> getWorkExperience(){
        List<SelectOption> options = new List<SelectOption>();
        try {
            Schema.DescribeFieldResult fieldResult = Lead.Work_Experience__c.getDescribe();
            List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
            options.add(new SelectOption('', 'Work Experience'));
            for (Schema.PicklistEntry option : pickLists) {
                options.add(new SelectOption(option.getLabel(), option.getValue()));
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getWorkExperience: ' + e.getMessage());
        }
        return options;
    }
}