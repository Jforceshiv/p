/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-11-2025
 * @last modified by  : @BK
**/
trigger OpportunitySyncEventTrigger on OpportunitySyncEvent__e (after insert) {
    List<OpportunitySyncEvent__e> events = Trigger.new;

    for (OpportunitySyncEvent__e evt : events) {
        if (evt.Operation__c == 'ClosedWonSync') {
            Set<Id> accountIds = (Set<Id>) JSON.deserialize(evt.AccountIds__c, Set<Id>.class);
            SyncStudentOnCanvasHandler.calloutCanvasWebService(accountIds);
        }
    }
}