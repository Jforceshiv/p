/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 12-30-2024
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class PaymentTriggerHandler {

    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;
    public static boolean isBeforeInsertRunOnce = false;
    public static boolean isBeforeUpdateRunOnce = false; 

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    **/
    public void onBeforeInsert(list<Payment__c> triggerNew){
        if(isBeforeInsertRunOnce){
            return;
        }
    }
    
    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void onBeforeUpdate(list<Payment__c> triggerNew, map<id,Payment__c> triggerOldMap){
        if(isBeforeUpdateRunOnce){
            return;
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void onAfterInsert(list<Payment__c> triggerNew, map<id, Payment__c> triggerOldMap){
        if(isAfterInsertRunOnce){
            return;
        }
        // changePaymentStatusOnOpportunityForPaymentApproved(triggerNew, triggerOldMap, 'INSERT');
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void onAfterUpdate(list<Payment__c> triggerNew, map<id, Payment__c> triggerOldMap){
        if(isAfterUpdateRunOnce){
            return;
        }
        convertLeadOnApplicationFeePaymentAproved(triggerNew, triggerOldMap);
        changePaymentStatusOnOpportunityForPaymentApproved(triggerNew, triggerOldMap, 'UPDATE');
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    * @param activity 
    **/
    public void changePaymentStatusOnOpportunityForPaymentApproved(list<Payment__c> triggerNew, map<id, Payment__c> triggerOldMap, String activity) {
        List<Payment__c> lstPaymentOfPayApproved = new List<Payment__c>();
        Set<Id> setOfOppIds = new Set<Id>();
        for (Payment__c objPay : triggerNew) {
            if (objPay.Opportunity__c != null && objPay.Product__c != null && objPay.Payment_Status__c != null && ((activity == 'INSERT' &&  ProductHelper.getSetOfPaymentForApprovedStatus().contains(objPay.Payment_Status__c)) || (activity == 'UPDATE' && ProductHelper.getSetOfPaymentForApprovedStatus().contains(objPay.Payment_Status__c) && objPay.Payment_Status__c != triggerOldMap.get(objPay.Id).Payment_Status__c))) {
                lstPaymentOfPayApproved.add(objPay);
            }
            if (objPay.Opportunity__c != null && (activity == 'INSERT' || (activity == 'UPDATE' && objPay.Payment_Verified__c != triggerOldMap.get(objPay.Id).Payment_Verified__c))) {
                setOfOppIds.add(objPay.Opportunity__c);
            }
        }
        if (!lstPaymentOfPayApproved.isEmpty()) {
            changeStatusOnPaymentApproved(lstPaymentOfPayApproved);
        }
        if (!setOfOppIds.isEmpty()) {
            OpportunityAndLineItemHelper.verifyOpportunityAsPerPaymentVerification(setOfOppIds);
        }
        
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param lstPayment 
    **/
    public void changeStatusOnPaymentApproved(List<Payment__c> lstPayment) {
        List<Opportunity> lstOppToUpdate = new List<Opportunity>();
        Set<Id> setOfOppIdsWithoutTuitionFamilies = new Set<Id>();
        Map<Id, Id> mapOfOppIdVsProductId = new Map<Id, Id>();
        for (Payment__c objPay : lstPayment) {
            if (objPay.Payment_Type__c == 'Tuition Fee' && objPay.Product__c != null && objPay.Product__c != objPay.Product_Id_On_Opportunity__c) {
                mapOfOppIdVsProductId.put(objPay.Opportunity__c, objPay.Product__c);
            } else {
                setOfOppIdsWithoutTuitionFamilies.add(objPay.Opportunity__c);
            }
        }
        if (!mapOfOppIdVsProductId.isEmpty()) {
            for (Id oppId : mapOfOppIdVsProductId.keySet()) {
                lstOppToUpdate.add(new Opportunity(Id= oppId, Product__c = mapOfOppIdVsProductId.get(oppId)));
            }
        }
        if (setOfOppIdsWithoutTuitionFamilies.size() > 0) {
            OpportunityAndLineItemHelper.changeOpportunityPaymentStatusOnProductChange(setOfOppIdsWithoutTuitionFamilies);
        }
        if (!lstOppToUpdate.isEmpty()) {
            update lstOppToUpdate;
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param triggerNew 
    * @param triggerOldMap 
    **/
    public void convertLeadOnApplicationFeePaymentAproved(List<Payment__c> triggerNew, map<id, Payment__c> triggerOldMap){
        Set<Id> setOfLeadIdsToConvert = new Set<Id>();
        for (Payment__c objPayment : triggerNew) {
            if (objPayment.Lead__c != null && objPayment.Opportunity__c == null && objPayment.Product__c != null && objPayment.Payment_Status__c == 'Payment Made' && objPayment.Payment_Status__c != triggerOldMap.get(objPayment.Id).Payment_Status__c) {
                if (objPayment.Payment_Type__c == 'Application Fee') {
                    setOfLeadIdsToConvert.add(objPayment.Lead__c);
                } else {
                    objPayment.addError('Kindly Approve Application fee first.');
                }
            }
        }
        if (!setOfLeadIdsToConvert.isEmpty()) {
            LeadConversionHandler leadConversionHandler = new LeadConversionHandler();
            leadConversionHandler.convertLead(setOfLeadIdsToConvert);
        }
    }

}