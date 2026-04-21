/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-11-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class CreateInvoiceButtonFinanceHandler {
    
    /**
    * @description 
    * @author Hrithik Gupta | 01-30-2025 
    * @return List<OptionsWrapper> 
    **/
    @AuraEnabled
    public static List<OptionsWrapper> getSchoolList(){
        try {
            List<OptionsWrapper> lstOptionsWrapper = new List<OptionsWrapper>();
            List<School__c> lstschool = [SELECT Id, Name FROM School__c WHERE Is_Active__c = true];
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

    /**
    * @description 
    * @author Hrithik Gupta | 01-31-2025 
    * @param month 
    * @param year 
    * @param schoolId 
    * @return List<SPShareData> 
    **/
    @AuraEnabled
    public static List<SPShareData> getSpSharesData(String month,String year,String schoolId){
        try {
            System.debug('month-->'+month);
            System.debug('year-->'+year);
            System.debug('schoolId-->'+schoolId);
            List<SPShareData> lstspShareData = new List<SPShareData>();
            List<SP_Payment_Share__c> lstSPPaymentShare = new List<SP_Payment_Share__c>();
            List<Service_Provider_Invoice__c> lstServiceProviderInvoice = new List<Service_Provider_Invoice__c>();
            Set<String> setOfUniqueKey = new Set<String>();
            if(String.isNotBlank(month) && String.isNotBlank(year) && schoolId != 'ALL'){
                lstSPPaymentShare = [SELECT Id,Service_Provider__r.Name,School__r.Name,Payment_Month__c,Payment_Year__c, Key__c, Credit_Amount__c, Debit_Amount__c, Net_Amount__c FROM SP_Payment_Share__c WHERE Payment_Month__c =: month AND Payment_Year__c =: year AND School__c =: schoolId];
            }else if(String.isNotBlank(month) && String.isNotBlank(year)){
               lstSPPaymentShare = [SELECT Id,Service_Provider__r.Name,School__r.Name,Payment_Month__c,Payment_Year__c, Key__c, Credit_Amount__c, Debit_Amount__c, Net_Amount__c FROM SP_Payment_Share__c WHERE Payment_Month__c =: month AND Payment_Year__c =: year];
            }
            

            if(!lstSPPaymentShare.isEmpty() && String.isNotBlank(month) && String.isNotBlank(year) && schoolId != 'ALL'){
                lstServiceProviderInvoice = [SELECT Service_Provider__c, School__c, Payment_Month__c,Payment_Year__c  FROM Service_Provider_Invoice__c WHERE SP_Payment_Share__r.Payment_Month__c =: month AND SP_Payment_Share__r.Payment_Year__c =: year AND SP_Payment_Share__r.School__c =: schoolId];
            }else if(!lstSPPaymentShare.isEmpty() && String.isNotBlank(month) && String.isNotBlank(year)){
                lstServiceProviderInvoice = [SELECT Service_Provider__c, School__c, Payment_Month__c,Payment_Year__c FROM Service_Provider_Invoice__c WHERE SP_Payment_Share__r.Payment_Month__c =: month AND SP_Payment_Share__r.Payment_Year__c =: year];
            }
            if(!lstServiceProviderInvoice.isEmpty()){
                for(Service_Provider_Invoice__c spi : lstServiceProviderInvoice){
                    string key = spi.Service_Provider__c + '_' + spi.Payment_Month__c + '_' + spi.Payment_Year__c + '_' + spi.School__c;
                    setOfUniqueKey.add(key);
                }
            }
            
            for (SP_Payment_Share__c spPS : lstSPPaymentShare) {
                if( !(setOfUniqueKey.contains(spPS.Key__c))){
                    SPShareData spShareData = new SPShareData();
                    spShareData.key = spPS.Id;
                    spShareData.serviceProvider = spPS.Service_Provider__r.Name;
                    spShareData.school = spPS.School__r.Name;
                    spShareData.month = spPS.Payment_Month__c;
                    spShareData.year = spPS.Payment_Year__c;
                    spShareData.credit = spPS.Credit_Amount__c;
                    spShareData.debit = spPS.Debit_Amount__c;
                    spShareData.netAmount = spPS.Net_Amount__c;
                    lstspShareData.add(spShareData);
                }
            }
            System.debug('lstspShareData-->'+lstspShareData);
            return lstspShareData;            
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-31-2025 
    * @param spShareIDs 
    **/
    @AuraEnabled
    public static string createSpInvoice(List<String> spShareIDs){
        try {
            String year = '';
            Set<Id> setServiceProviderIds = new Set<Id>();
            Map<String, SP_Payment_Share__c> mapOfKeyVsObject = new Map<String, SP_Payment_Share__c>();
            for(SP_Payment_Share__c objSPPayShare : [SELECT Payment_Month__c, Payment_Year__c, Service_Provider__c, Service_Provider__r.Name, key__c, School__c FROM SP_Payment_Share__c WHERE Id IN : spShareIDs]){
                System.debug('Name-->'+objSPPayShare.Service_Provider__r.Name);
                year = objSPPayShare.Payment_Year__c;
                mapOfKeyVsObject.put(objSPPayShare.key__c, objSPPayShare);
                setServiceProviderIds.add(objSPPayShare.Service_Provider__c);
            }

            Map<Id, Id> mapOfSPIdVsUserId = new Map<Id, Id>();
            for (Service_Provider_User__c objSPUser : [SELECT Id, User__c, Service_Provider__c FROM Service_Provider_User__c WHERE Service_Provider__c != null AND Head__c = true AND Service_Provider__c IN :setServiceProviderIds]) {
                mapOfSPIdVsUserId.put(objSPUser.Service_Provider__c, objSPUser.User__c);
            }

            Set<String> setOfInvoiceKey = new Set<String>();
            List<Service_Provider_Invoice__c> lstSPInvoice = [SELECT Id, Payment_Month__c, Payment_Year__c, Service_Provider__c, School__c FROM Service_Provider_Invoice__c WHERE Payment_Year__c >= : year];
            for (Service_Provider_Invoice__c objSPInvoice : lstSPInvoice) {
                string key = objSPInvoice.Service_Provider__c + '_' + objSPInvoice.Payment_Month__c + '_' + objSPInvoice.Payment_Year__c + '_' + objSPInvoice.School__c;
                setOfInvoiceKey.add(key);
            }

            List<Service_Provider_Invoice__c> newLstSPInvoice = new List<Service_Provider_Invoice__c>();
            for (String key : mapOfKeyVsObject.keySet()) {
                if (!setOfInvoiceKey.contains(key)) {
                    SP_Payment_Share__c objSpShare = mapOfKeyVsObject.get(key);
                    if (mapOfSPIdVsUserId.containsKey(objSpShare.Service_Provider__c)) {
                        newLstSPInvoice.add(new Service_Provider_Invoice__c(Payment_Month__c = objSpShare.Payment_Month__c, Payment_Year__c = objSpShare.Payment_Year__c, Service_Provider__c = objSpShare.Service_Provider__c, SP_Payment_Share__c = objSpShare.Id, School__c = objSpShare.School__c, OwnerId = mapOfSPIdVsUserId.get(objSpShare.Service_Provider__c) ));
                    }
                }
            }
            
           System.debug('newLstSPInvoice-->'+newLstSPInvoice);
           insert newLstSPInvoice;
           return 'success';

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

    public class SPShareData{
        @AuraEnabled
        public String key {get; set;}
        @AuraEnabled
        public string serviceProvider{get; set;}
        @AuraEnabled
        public String school {get; set;}
        @AuraEnabled
        public String month{get; set;}
        @AuraEnabled
        public String year {get; set;}
        @AuraEnabled
        public Decimal credit {get; set;}
        @AuraEnabled
        public Decimal debit {get; set;}
        @AuraEnabled
        public Decimal netAmount {get; set;}

    }
}