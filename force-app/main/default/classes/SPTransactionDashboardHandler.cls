/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-07-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class SPTransactionDashboardHandler {


    /**
    * @description 
    * @author Hrithik Gupta | 12-05-2024 
    * @param userId 
    * @param password 
    * @return Boolean 
    **/
    @AuraEnabled
    public static Boolean validatePassword(String userId,String password){
        try{
            System.debug('userId-->'+userId);
            Boolean isValid = false;
            Service_Provider_User__c objSPU = [SELECT Id,Service_Provider__r.Password__c FROM Service_Provider_User__c WHERE User__c=:userId LIMIT 1];
            if(objSPU.Service_Provider__r.Password__c == password){
                isValid = true;
            }
            return isValid;

        }catch(Exception e){
            System.debug('Error-->'+e.getMessage());
            System.debug(' line Number--> '+e.getLineNumber());   
            return false;
        }
    }
    
    /**
    * @description 
    * @author Hrithik Gupta | 11-28-2024 
    * @param userId 
    * @param profileName 
    * @return List<OptionsWrapper> 
    **/
    @AuraEnabled
    public static List<OptionsWrapper> getServiceProviderDeatils(String userId,String profileName){
        
        try {
            System.debug('userId-->'+userId);
            System.debug('profileName-->'+profileName);
            List<OptionsWrapper> lstOptionsWrapper = new List<OptionsWrapper>();
            if(String.isNotBlank(userId) && String.isNotBlank(profileName) && ( ( profileName.equalsIgnoreCase('Regional Office') || profileName.equalsIgnoreCase('Service Provider Community User')))){
                List<Service_Provider_User__c> lstSPU =[SELECT Id, User__c,Service_Provider__c FROM Service_Provider_User__c WHERE User__c=:userId LIMIT 1];
                System.debug('lstSPU-->'+lstSPU);
                if(lstSPU.size()>0 && profileName.equalsIgnoreCase('Service Provider Community User')){
                    Service_Provider__c objSP =[SELECT Id, Name FROM Service_Provider__c WHERE Id=:lstSPU[0].Service_Provider__c AND Is_Active__c = true LIMIT 1];
                    if(objSP!=null){
                        OptionsWrapper optionsWrapper = new OptionsWrapper();
                        optionsWrapper.label = objSP.Name;
                        optionsWrapper.value = objSP.Id;
                        lstOptionsWrapper.add(optionsWrapper);
                    }
                }else if(lstSPU.size()>0 && profileName.equalsIgnoreCase('Regional Office')){
                    List<Service_Provider__c> lstSPUwithName =[SELECT Id, Name FROM Service_Provider__c WHERE Reports_To__c=:lstSPU[0].Service_Provider__c AND Is_Active__c = true];
                    for (Service_Provider__c serviceProvider : lstSPUwithName) {
                        OptionsWrapper optionsWrapper = new OptionsWrapper();
                        optionsWrapper.label = serviceProvider.Name;
                        optionsWrapper.value = serviceProvider.Id;
                        System.debug('optionsWrapper-->'+optionsWrapper);
                        lstOptionsWrapper.add(optionsWrapper);
                    }  
                }   
            }else{
                OptionsWrapper optionWrapper = new OptionsWrapper();
                optionWrapper.label = 'ALL';
                optionWrapper.value = 'ALL';
                lstOptionsWrapper.add(optionWrapper);
                List<Service_Provider__c> lstSPUwithName = [SELECT Id, Name FROM Service_Provider__c WHERE  Reports_To__c != null AND Is_Active__c = true];
                for (Service_Provider__c serviceProvider : lstSPUwithName) {
                    OptionsWrapper optionsWrapper = new OptionsWrapper();
                    optionsWrapper.label = serviceProvider.Name;
                    optionsWrapper.value = serviceProvider.Id;
                    lstOptionsWrapper.add(optionsWrapper);
                }
               
            }
            System.debug('lstOptionsWrapper.size()-->'+lstOptionsWrapper.size());
            System.debug('lstOptionsWrapper-->'+lstOptionsWrapper);
            return lstOptionsWrapper;
            
        } catch (Exception e) {
            System.debug('Error-->'+e.getMessage());
            System.debug(' line Number--> '+e.getLineNumber());   
            return null;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-29-2024 
    * @return List<OptionsWrapper> 
    **/
    @AuraEnabled
    public static List<OptionsWrapper> getSchoolList(){
        try {
            List<OptionsWrapper> lstOptionsWrapper = new List<OptionsWrapper>();
            List<School__c> lstschool = [SELECT Id, Name FROM School__c WHERE Is_Active__c = true AND Is_Test_Audit_Record__c = false];
            OptionsWrapper optionWrapper = new OptionsWrapper();
            optionWrapper.label = 'ALL';
            optionWrapper.value = 'ALL';
            lstOptionsWrapper.add(optionWrapper);
            for (School__c school : lstschool) {
                OptionsWrapper optionsWrapper = new OptionsWrapper();
                optionsWrapper.label = school.Name;
                optionsWrapper.value = school.Id;
                lstOptionsWrapper.add(optionsWrapper);
            }
            System.debug('lstOptionsWrapper.size()-->'+lstOptionsWrapper.size());
            System.debug('lstOptionsWrapper-->'+lstOptionsWrapper);
            return lstOptionsWrapper;
        } catch (Exception e) {
            System.debug('Error-->'+e.getMessage());
            System.debug(' line Number--> '+e.getLineNumber());   
            return null;
        }
    }

    @AuraEnabled
    public static List<OptionsWrapper> getProgramList(String schoolId){
        try {
            List<OptionsWrapper> lstOptionsWrapper = new List<OptionsWrapper>();
            List<Program__c> lstProgram = [SELECT Id, Name FROM Program__c WHERE School__c=:schoolId AND Is_Active__c = true AND Is_Test_Audit_Record__c = false];
            OptionsWrapper optionWrapper = new OptionsWrapper();
            optionWrapper.label = 'ALL';
            optionWrapper.value = 'ALL';
            lstOptionsWrapper.add(optionWrapper);
            for (Program__c program : lstProgram) {
                OptionsWrapper optionsWrapper = new OptionsWrapper();
                optionsWrapper.label = program.Name;
                optionsWrapper.value = program.Id;
                lstOptionsWrapper.add(optionsWrapper);
            }
            System.debug('lstOptionsWrapper.size()-->'+lstOptionsWrapper.size());
            System.debug('lstOptionsWrapper-->'+lstOptionsWrapper);
            return lstOptionsWrapper;
        } catch (Exception e) {
            System.debug('Error-->'+e.getMessage());
            System.debug(' line Number--> '+e.getLineNumber());   
            return null;
        }
    } 

    @AuraEnabled
    public static List<SP_Payment_Transaction__c> getPaymentDetails(String strWrapper){
        System.debug('strWrapper-->'+strWrapper);
    
        PaymentWrapper objWrapper = (PaymentWrapper) JSON.deserialize(strWrapper, PaymentWrapper.class);
        System.debug('serviceProviderId-->'+objWrapper.serviceProviderId);
        System.debug('programId-->'+objWrapper.programId);
        System.debug('schoolId-->'+objWrapper.schoolId);
        System.debug('fromMonthYear-->'+objWrapper.fromMonthYear);
        System.debug('toMonthYear-->'+objWrapper.toMonthYear);


        List<SP_Payment_Transaction__c> lstSPPaymentTransaction = new List<SP_Payment_Transaction__c>();
        Date fromDate = Date.valueOf(objWrapper.fromMonthYear + '-01');
        Date toDate = Date.valueOf(objWrapper.toMonthYear + '-01').addMonths(1);

        System.debug('fromDate-->'+fromDate);
        System.debug('toDate-->'+toDate);

        try {
            if(objWrapper.schoolId == 'ALL' && objWrapper.serviceProviderId != 'ALL'){
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Service_Provider__r.Name,Product_Amount__c,Actual_Amount__c,SP_Payment_Share__r.Payment_Year__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: objWrapper.serviceProviderId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(objWrapper.programId == 'ALL' && objWrapper.serviceProviderId != 'ALL'){
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Service_Provider__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Product_Amount__c,Actual_Amount__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: objWrapper.serviceProviderId AND Opportunity__r.School__c =: objWrapper.schoolId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(objWrapper.serviceProviderId == 'ALL' && objWrapper.schoolId == 'ALL'){
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Service_Provider__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Product_Amount__c,Actual_Amount__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(objWrapper.serviceProviderId == 'ALL' && objWrapper.schoolId != 'ALL' && objWrapper.programId == 'ALL'){
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Product_Amount__c,Actual_Amount__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE Opportunity__r.School__c =: objWrapper.schoolId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else if(objWrapper.serviceProviderId == 'ALL' && objWrapper.schoolId != 'ALL' && objWrapper.programId != 'ALL'){
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Product_Amount__c,Actual_Amount__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE Opportunity__r.School__c =: objWrapper.schoolId AND Opportunity__r.Program__c =: objWrapper.programId AND SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }else{
                lstSpPaymentTransaction = [SELECT Id,Date__c,Narration__c,Transaction_Type__c,Account__r.Application_Confirmation_Number__c,Amount__c,SP_Payment_Share__r.Service_Provider__r.Name,Account__r.Program__r.Name,Account__r.School__r.Name,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c,Product_Amount__c,Actual_Amount__c,Commission_Percentage__c,SP_Payment_Share__r.Service_Provider__r.Company_Name__c,SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,Account__r.Reference_Number__c,Account__r.Admission_Confirmation_Date__c FROM SP_Payment_Transaction__c 
                                      WHERE SP_Payment_Share__r.Service_Provider__c =: objWrapper.serviceProviderId AND Opportunity__r.School__c =: objWrapper.schoolId AND Opportunity__r.Program__c =: objWrapper.programId AND 	SP_Payment_Share__r.Date__c >=: fromDate AND SP_Payment_Share__r.Date__c <: toDate ORDER BY Date__c ASC];
            }
            System.debug('lstSPPaymentTransaction-->'+lstSPPaymentTransaction);
            System.debug('lstSPPaymentTransaction.size-->'+lstSPPaymentTransaction.size());
            return lstSpPaymentTransaction;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class OptionsWrapper{
        @AuraEnabled
        public string label {get;set;}
        @AuraEnabled
        public string value {get;set;}
    }

    public class PaymentWrapper{
        @AuraEnabled
        public String serviceProviderId;
        @AuraEnabled
        public String programId;
        @AuraEnabled
        public String schoolId;
        @AuraEnabled
        public String fromMonthYear;
        @AuraEnabled
        public String toMonthYear;
    }
}