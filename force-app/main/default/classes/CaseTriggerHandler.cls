/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
public without sharing class CaseTriggerHandler {
    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;
    public static boolean isBeforeInsertRunOnce = false;
    public static boolean isBeforeUpdateRunOnce = false; 
    public Set<Id> routedCases = new Set<Id>();

    public void beforeInsert(list<Case> triggerNew, map<id,Case> triggerOldMap){
        if(isBeforeInsertRunOnce){ 
            return;
        }
        isBeforeInsertRunOnce = true;
        routedCases = CaseRouter.routeCases(triggerNew, triggerOldMap);
        TicketPriorityScoringHandler.recalculatePriority(triggerNew);
    }
    
    public void beforeUpdate(list<Case> triggerNew, map<id,Case> triggerOldMap){
        if(isBeforeUpdateRunOnce){ 
            return;
        }
        isBeforeUpdateRunOnce = true;
        routedCases = CaseRouter.routeCases(triggerNew, triggerOldMap);
        TicketPriorityScoringHandler.recalculatePriority(triggerNew);
    }

    public void afterInsert(list<Case> triggerNew, map<id,Case> triggernewmap, map<id, Case> triggerOldMap){
        if(isAfterInsertRunOnce){ 
            return;
        }
        isAfterInsertRunOnce = true;
        CaseRouter.addCaseTeamMembers(triggerNew, triggerOldMap, routedCases);
    }

    public void afterUpdate(list<Case> triggerNew, map<id,Case> triggernewmap, map<id, Case> triggerOldMap){
        if(isAfterUpdateRunOnce){ 
            return;
        }
        isAfterUpdateRunOnce = true;
    }
}