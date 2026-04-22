/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 03-12-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class AccountTriggerHandler {
    
    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;
    public static boolean isBeforeInsertRunOnce = false;
    public static boolean isBeforeUpdateRunOnce = false;
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-23-2024
     * @param triggerNew
     **/
    public void onBeforeInsert(list<Account> triggerNew){
        if(isBeforeInsertRunOnce){
            return;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-23-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onBeforeUpdate(list<Account> triggerNew, map<id,Account> triggerOldMap){
        if(isBeforeUpdateRunOnce){
            return;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-23-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onAfterInsert(list<Account> triggerNew, map<id, Account> triggerOldMap){
        if(isAfterInsertRunOnce){
            return;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-23-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onAfterUpdate(list<Account> triggerNew, map<id, Account> triggerOldMap){
        if(isAfterUpdateRunOnce){
            return;
        }
        onFunnelStageChangeOnUMASS(triggerNew, triggerOldMap);
        onScholarshipStatusChange(triggerNew, triggerOldMap);
        onAccountMandatoryFieldChanges(triggerNew, triggerOldMap);
        onAdmissionCancelChanges(triggerNew, triggerOldMap);
    }
    
    public void onFunnelStageChangeOnUMASS(list<Account> triggerNew, map<id, Account> triggerOldMap) {
        for (Account objAccount : triggerNew) {
            if ((objAccount.Admission_Team_Document_Approval_Date__c != null ||  (objAccount.Application_Rejected_By_Admission_Team__c && objAccount.Admission_Team_Document_Rejected_Date__c != null ))&& objAccount.GPA_Conservation__c != null && String.isNotBlank(objAccount.Funnel_Stage__c) && objAccount.Funnel_Stage__c !=  triggerOldMap.get(objAccount.Id).Funnel_Stage__c ) {
                SFTPUMASSWebServiceHandler.calloutSFTPUMASSWebService(objAccount.Id);
            }
            if (objAccount.UMass_Id__c != null && objAccount.UMass_Generated_Document__c != null && objAccount.UMass_Generated_Document__c != triggerOldMap.get(objAccount.Id).UMass_Generated_Document__c) {
                SFTPShareDocumentToUMassWebService.transferDocument(objAccount.Id);
            }
            if (objAccount.UMass_Id__c != null && objAccount.University_Decision__c == 'Deposit Paid' && objAccount.UMass_Generated_Document__c == null && objAccount.UMass_Id__c != triggerOldMap.get(objAccount.Id).UMass_Id__c) {
                SFTPGeneratePdfUMassWebService.calloutSFTPGeneratePdfUMassWebService(objAccount.Id);
            }
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-23-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onAccountMandatoryFieldChanges(list<Account> triggerNew, map<id, Account> triggerOldMap) {
        Set<Id> setOfAccIds = new Set<Id>();
        for (Account objAccount : triggerNew) {
            if ((objAccount.Is_Email_Verified__c != triggerOldMap.get(objAccount.Id).Is_Email_Verified__c && objAccount.Is_Email_Verified__c == true) ||
                (objAccount.Is_Mobile_Verified__c != triggerOldMap.get(objAccount.Id).Is_Mobile_Verified__c && objAccount.Is_Mobile_Verified__c == true) ||
                (objAccount.Document_Status__c != triggerOldMap.get(objAccount.Id).Document_Status__c && objAccount.Document_Status__c == 'Approved') ||
                (objAccount.Is_DEB_Verified__c != triggerOldMap.get(objAccount.Id).Is_DEB_Verified__c && objAccount.Is_DEB_Verified__c == true) ||
                (objAccount.Bypass_DEB_Check__c != triggerOldMap.get(objAccount.Id).Bypass_DEB_Check__c && objAccount.Bypass_DEB_Check__c == true) ||
                (objAccount.Admission_Payment_Status__c != triggerOldMap.get(objAccount.Id).Admission_Payment_Status__c && ProductHelper.getSetOfPaymentForApprovedStatus().contains(objAccount.Admission_Payment_Status__c)) ||
                ((objAccount.Scholarship_Approved_Status__c != triggerOldMap.get(objAccount.Id).Scholarship_Approved_Status__c) &&
                (String.isBlank(objAccount.Scholarship_Approved_Status__c) || (String.isNotBlank(objAccount.Scholarship_Approved_Status__c) && ProductHelper.getSetOfScholarshipStatusForApprovedStatus().contains(objAccount.Scholarship_Approved_Status__c)) ) )  ||
                (objAccount.Is_Programme_Awareness_Verified__c != triggerOldMap.get(objAccount.Id).Is_Programme_Awareness_Verified__c && objAccount.Is_Programme_Awareness_Verified__c == true) ||
                (objAccount.Payment_Verified__c != triggerOldMap.get(objAccount.Id).Payment_Verified__c && objAccount.Payment_Verified__c == true)) {
                    setOfAccIds.add(objAccount.Id);
            }
        }
        if (!setOfAccIds.isEmpty()) {
            AccountConfirmationHandler.confirmAccountIfAllStepsCompleted(setOfAccIds);
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 09-23-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onScholarshipStatusChange(list<Account> triggerNew, map<id, Account> triggerOldMap) {
        set<Id> setOfAccIds = new Set<Id>();
        Map<Id, Opportunity> mapOfOppIdVsOpp = new Map<Id, Opportunity>();
        for (Account objAccount : triggerNew) {
            if (objAccount.Scholarship_Approved_Status__c != triggerOldMap.get(objAccount.Id).Scholarship_Approved_Status__c && objAccount.Admission_Status__c != 'Confirmed' && String.isBlank(objAccount.Application_Confirmation_Number__c) ) {
                Integer newAccountStatus = getStatusOfScholarship(objAccount.Scholarship_Approved_Status__c);
                Integer oldAccountStatus = getStatusOfScholarship(triggerOldMap.get(objAccount.Id).Scholarship_Approved_Status__c);
                if (newAccountStatus != 0 && oldAccountStatus != 0 && newAccountStatus != oldAccountStatus) {
                    setOfAccIds.add(objAccount.Id);
                }
            }
        }
        
        if (!setOfAccIds.isEmpty()) {
            set<String> setOfStageNames = new Set<String>{'Closed Won', 'Closed Lost'};
            for (Opportunity objOpp : [SELECT Id, Tagged_PriceBook__c, Program__c, Product__c, AccountId, Semester__c FROM Opportunity WHERE StageName NOT IN :setOfStageNames AND AccountId IN :setOfAccIds ]) {
                mapOfOppIdVsOpp.put(objOpp.Id, objOpp);
            }
        }
        if (!setOfAccIds.isEmpty() && !mapOfOppIdVsOpp.isEmpty()) {
            OpportunityAndLineItemHelper.updateLineItemOnChanges(mapOfOppIdVsOpp, setOfAccIds);
        }
    }
    
    /**
     * @description
     * @author @BK | 07-04-2025
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onAdmissionCancelChanges(list<Account> triggerNew, map<id, Account> triggerOldMap) {
        set<Id> setOfAccIds = new Set<Id>();
        Map<Id,SPPaymentShareHandler.RefundDetails> mapOfOppIdVsRefundDetails = new Map<Id,SPPaymentShareHandler.RefundDetails>();
        for (Account objAccount : triggerNew) {
            if (objAccount.Admission_Status__c != triggerOldMap.get(objAccount.Id).Admission_Status__c && objAccount.Admission_Status__c == 'Admission Cancelled' && String.isNotBlank(objAccount.Application_Confirmation_Number__c) ) {
                setOfAccIds.add(objAccount.Id);
            }
        }
        
        if (!setOfAccIds.isEmpty()) {
            for (Opportunity objOpp : [SELECT Id,Service_Provider__c,Program__r.SP_Share_Percentage__c,AccountId,Student_Name__c,School_Name__c,School__c,Program__r.SP_First_Month_Percentage__c,
                                        (SELECT id,Deduction__c,Type_of_Refund__c,Refunded_Amount__c,Refund_Percentage__c FROM Refund_Payments__r WHERE Type_of_Refund__c = 'Admission Cancelled' AND Refund_Status__c = 'Payment Refunded'),
                                        (SELECT id,ListPrice,Product2.Family FROM OpportunityLineItems WHERE Product2.Family='Tuition Fee') 
                                        FROM Opportunity WHERE AccountId IN :setOfAccIds]) {
                if(objOpp.Refund_Payments__r != null && !objOpp.Refund_Payments__r.isEmpty()) {
                    SPPaymentShareHandler.RefundDetails objRefundDetails = new SPPaymentShareHandler.RefundDetails();
                    objRefundDetails.objOpp = objOpp;
                    objRefundDetails.refundedAmount = 0;
                    objRefundDetails.refundedAmount = objOpp.Refund_Payments__r[0].Refunded_Amount__c;
                    objRefundDetails.refundPercentage = objOpp.Refund_Payments__r[0].Refund_Percentage__c;
                    objRefundDetails.tuitionFee = objOpp.OpportunityLineItems[0].ListPrice;
                    mapOfOppIdVsRefundDetails.put(objOpp.Id, objRefundDetails);
                }
            }
        }
        
        if (!mapOfOppIdVsRefundDetails.isEmpty()) {
            SPPaymentShareHandler objSPPaymentShareHandler = new SPPaymentShareHandler();
            objSPPaymentShareHandler.createSPShareDebitEntries(mapOfOppIdVsRefundDetails);
        }
    }
    
    /**
     * @description 0 --> status does not match
     *               1 --> Approved
     *               2 --> Rejected
     * @author Suyog Deshmukh | 09-23-2024
     * @param status
     * @return Integer
     **/
    public Integer getStatusOfScholarship(String status) {
        Integer intStatus = 0;
        if (String.isBlank(status) || ScholarshipApplicationHandler.setOfSchAppRejectedStatus.contains(status)) {
            intStatus = 2;
        } else if (ScholarshipApplicationHandler.setOfSchAppApprovedStatus.contains(status)) {
            intStatus = 1;
        }
        return intStatus;
    }
    
}