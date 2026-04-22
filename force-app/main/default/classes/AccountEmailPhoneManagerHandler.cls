/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-18-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class AccountEmailPhoneManagerHandler {
    
    /**
    * @description 
    * @author Hrithik Gupta | 10-22-2024 
    * @param recordId 
    * @return AccountWrapper 
    **/
    @AuraEnabled(cacheable=true)
    public static AccountWrapper getAccountEmailPhoneDetails(String recordId){

        Account account = [SELECT Id, PersonEmail, PersonMobilePhone,School_Email_Id__c FROM Account WHERE Id =: recordId LIMIT 1];

        return account != null ? new AccountWrapper(account.PersonEmail, account.PersonMobilePhone,account.School_Email_Id__c) : null;
    }


    /**
    * @description 
    * @author Hrithik Gupta | 10-22-2024 
    * @param accountId 
    * @param email 
    * @param mobilePhone 
    **/
    @AuraEnabled
    public static void updateAccountEmailPhoneDetails(String accountId, String email, String mobilePhone) {
        System.debug('mobilePhone-->'+mobilePhone);
        System.debug('email-->'+email);
        Account account = [SELECT Id, PersonEmail, PersonMobilePhone FROM Account WHERE Id = :accountId LIMIT 1];
        account.PersonEmail = email;
        account.PersonMobilePhone = mobilePhone;
        update account;
    }


    public class AccountWrapper {
        @AuraEnabled public String email { get; set; }
        @AuraEnabled public String mobilePhone { get; set; }
        @AuraEnabled public String schoolEmailId { get; set; }

        public AccountWrapper(String email, String mobilePhone,String schoolEmailId) {
            this.email = email;
            this.mobilePhone = mobilePhone;
            this.schoolEmailId = schoolEmailId;
        }
    }

}