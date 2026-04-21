/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-21-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class OpportunityTriggerHandler {
    
    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;
    public static boolean isBeforeInsertRunOnce = false;
    public static boolean isBeforeUpdateRunOnce = false;
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param triggerNew
     **/
    public void onBeforeInsert(list<Opportunity> triggerNew){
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
    public void onBeforeUpdate(list<Opportunity> triggerNew, map<id,Opportunity> triggerOldMap){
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
    public void onAfterInsert(list<Opportunity> triggerNew, map<id, Opportunity> triggerOldMap){
        if(isAfterInsertRunOnce){
            return;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onAfterUpdate(list<Opportunity> triggerNew, map<id, Opportunity> triggerOldMap, map<id, Opportunity> triggerNewMap){
        if(isAfterUpdateRunOnce){
            return;
        }
        updateLineItemOnProductChange(triggerNew, triggerOldMap);
        onChangeStageToClosedWon(triggerNew, triggerOldMap);
        createSPSharesEntryOnClosedWon(triggerNewMap, triggerOldMap);
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param triggerNew
     * @param triggerOldMap
     * @param //NoPMD
     **/
    public void updateLineItemOnProductChange(list<Opportunity> triggerNew, map<id, Opportunity> triggerOldMap) {//NoPMD
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry = new Map<Id, Map<Id, List<PricebookEntry>>>();
        List<OpportunityLineItem> lstOppLineItemToDelete = new List<OpportunityLineItem>();
        Map<Id, Opportunity> mapOfOppIdVsOpp = new Map<Id, Opportunity>();
        Map<Id, Decimal> mapOfAccIdVsDiscountPercent = new Map<Id, Decimal>();
        List<OpportunityLineItem> lstOppLineItemToInsert = new List<OpportunityLineItem>();
        set<Id> setOfAccIds = new Set<Id>();
        for (Opportunity objOpp : triggerNew) {
            if (objOpp.Product__c != null && objOpp.Product__c != triggerOldMap.get(objOpp.Id).Product__c && objOpp.StageName != 'Closed Won - Re-registration Pending' ) {
                mapOfOppIdVsOpp.put(objOpp.Id, objOpp);
                setOfAccIds.add(objOpp.AccountId);
            }
        }
        if (!mapOfOppIdVsOpp.isEmpty()) {
            OpportunityAndLineItemHelper.updateLineItemOnChanges(mapOfOppIdVsOpp, setOfAccIds);
        }
        
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-29-2024
     * @param triggerNew
     * @param triggerOldMap
     **/
    public void onChangeStageToClosedWon(list<Opportunity> triggerNew, map<id, Opportunity> triggerOldMap) {
        Map<Id, Id> mapOfOppIdVsProductId = new Map<Id, Id>();
        Map<Id, Opportunity> mapOfOppIdVsOpp = new Map<Id, Opportunity>();
        Set<Id> setOfProgramId = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        for (Opportunity objOpp : triggerNew) {
            if (objOpp.StageName == 'Closed Won' && objOpp.StageName != triggerOldMap.get(objOpp.Id).StageName && !objOpp.Is_Future_Semester_Generated__c && objOpp.Product__c != null) {
                mapOfOppIdVsProductId.put(objOpp.Id, objOpp.Product__c);
                mapOfOppIdVsOpp.put(objOpp.Id, objOpp);
                //Added
                if((objOpp.Account.School_Email_Id__c!=null && objOpp.Semester__c == '1' && objOpp.Account.VIT_Registration_Number__c!=null) || (objOpp.Semester__c != '1')){
                    accountIds.add(objOpp.AccountId);
                }
                setOfProgramId.add(objOpp.Program__c);
            }
        }
        if (!mapOfOppIdVsOpp.isEmpty() && !mapOfOppIdVsProductId.isEmpty()) {
            OpportunityAndLineItemHelper.generateFutureSemester(mapOfOppIdVsProductId, mapOfOppIdVsOpp, setOfProgramId);
            //added
            if(!accountIds.isEmpty()) {
                OpportunitySyncEvent__e evt = new OpportunitySyncEvent__e(
                    Operation__c = 'ClosedWonSync',
                AccountIds__c = JSON.serialize(accountIds),
                PublishedDateTime__c = System.now(),
                TriggeredBy__c = UserInfo.getName()
                    );
                EventBus.publish(evt);
            }
            
            
        }
    }
    
    public void createSPSharesEntryOnClosedWon(map<id, Opportunity> triggerNewMap, map<id, Opportunity> triggerOldMap) {
        for(String oppsId : triggerNewMap.keySet()) {
            Opportunity objOpps = triggerNewMap.get(oppsId);
            if( objOpps.StageName =='Closed Won' && objOpps.Program__c != null && objOpps.Service_Provider__c != null && objOpps.School_Name__c != null && (objOpps.Is_SP_Share_Processed__c ==false) && triggerOldMap.get(ObjOpps.id).StageName != objOpps.StageName)
                // if( objOpps.StageName =='Closed Won' && objOpps.Program__c != null && objOpps.Service_Provider__c != null && objOpps.School__c != null && (objOpps.Is_SP_Share_Processed__c ==false || objOpps.Is_School_Share_Processed__c ==false) && triggerOldMap.get(ObjOpps.id).StageName != objOpps.StageName)
            {
                SPPaymentShareHandler spPaymentShareHandler = new SPPaymentShareHandler();
                spPaymentShareHandler.createSharesAfterOpportunityClosedWon(new Map<Id, Opportunity> {objOpps.Id => objOpps},new Map<Id, Opportunity> {objOpps.Id =>  triggerOldMap.get(ObjOpps.id)});
            }
        }
    }
    
    
    
}