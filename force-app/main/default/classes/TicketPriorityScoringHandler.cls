/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 17-01-2026
 * @last modified by  : @BK
**/
public without sharing class TicketPriorityScoringHandler {
    
    /**
    * @description 
    * @author @BK | 11-12-2025 
    * @param newList 
    **/
    public static void recalculatePriority(List<Case> newList) {

        try {
            // Get Category/SubCategory → Base Weight from CMDT
            Map<String, RecordType_Category_SubCategory_Map__mdt> configMap = CategorySubCategoryMappingService.getConfigMap();
            Map<String, Decimal> activeCycles = TicketPriorityCycleUtility.getInstance().getActiveCycles();
            String internalRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Internal Ticket').getRecordTypeId();
            for(Case c : newList) {

                // Skip closed cases
                if(c.Status == 'Closed' || c.RecordTypeId == internalRecordTypeId) {
                    continue;
                }

                // -----------------------------------------
                // Adjust Base Weight for Active Cycles
                // -----------------------------------------
                Decimal cycleWeight = 0;
                String cycleKey = c.Case_Record_Type__c + '|' + c.Student_Category__c + '|' + c.Student_Sub_Category__c;
                if(activeCycles.containsKey(cycleKey) && activeCycles.get(cycleKey) != null) {
                    cycleWeight = activeCycles.get(cycleKey);
                }

                // -----------------------------------------
                // 1. Base Weight
                // -----------------------------------------
                Decimal baseWeight = getBaseWeight(c, configMap, cycleWeight);

                // -----------------------------------------
                // 2. Open Duration
                // -----------------------------------------
                Decimal openDays = 0;
                if(c.CreatedDate != null) {
                    openDays = c.CreatedDate.date().daysBetween(Date.today());
                }

                // -----------------------------------------
                // 3. Expected Close Date Proximity Score
                // -----------------------------------------
                Decimal tatScore = calculateOpenDurationScore(c.Expected_Close_Date__c);

                // -----------------------------------------
                // 4. Final Score Calculation
                // -----------------------------------------
                Decimal finalScore = baseWeight + openDays + tatScore;
                c.Priority_Score__c = finalScore;

                // -----------------------------------------
                // 5. Map Score → Priority
                // -----------------------------------------
                if(finalScore >= 100) {
                    c.Priority = 'High';
                } 
                else if(finalScore >= 50) {
                    c.Priority = 'Medium';
                } 
                else {
                    c.Priority = 'Low';
                }
            }
        } catch (Exception e) {
            System.debug('Error in TicketPriorityScoringHandler.recalculatePriority: ' + e.getMessage());   
        }
    }

    /**
    * @description Expected Close Date Proximity Score Calculation
    * @author @BK | 09-12-2025 
    * @param ecd 
    * @return Decimal 
    **/
    private static Decimal calculateOpenDurationScore(Date ecd) {
        Decimal tatScore = 0;
        if(ecd != null) {
            Decimal daysLeft = Date.today().daysBetween(ecd);

            // <= 1 days left
            if(daysLeft >= 1) {
                tatScore = 20;
            }
            // ECD is today
            else if(daysLeft == 0) {
                tatScore = 30;
            }
            // overdue
            else if(daysLeft < 0) {
                tatScore = 50;
            }
        }
        return tatScore;
    }

    /**
    * @description 
    * @author @BK | 11-12-2025 
    * @param c 
    * @param configMap 
    * @param cycleWeight 
    * @return Decimal 
    **/
    private static Decimal getBaseWeight(Case c, Map<String, RecordType_Category_SubCategory_Map__mdt> configMap, Decimal cycleWeight) {
        Decimal baseWeight = String.isNotBlank(System.Label.Ticket_Priority_Default_Base_Weight) 
                        ? Decimal.valueOf(System.Label.Ticket_Priority_Default_Base_Weight) 
                        : 0;
        if(cycleWeight > 0) {
            baseWeight = cycleWeight;
        } else {
            String key = c.Case_Record_Type__c + '|' + c.Student_Category__c + '|' + c.Student_Sub_Category__c;

            if(configMap.containsKey(key) && configMap.get(key).Base_Weight__c != null) {
                baseWeight = configMap.get(key).Base_Weight__c;
            }
        }
        return baseWeight;
    }
}