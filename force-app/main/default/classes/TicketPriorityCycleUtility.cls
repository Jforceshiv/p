/**
 * @description       : Singleton utility class to cache and retrieve active ticket priority cycles
 * @author            : Test Suite
 * @group             : Utility
 * @last modified on  : 11-12-2025
 * @last modified by  : @BK
**/
public without sharing class TicketPriorityCycleUtility {
    
    private static TicketPriorityCycleUtility instance;
    private Map<String, Decimal> activeCyclesCache;
    private Boolean isInitialized = false;
    
    /**
     * @description Private constructor to enforce singleton pattern
     */
    private TicketPriorityCycleUtility() {
        this.activeCyclesCache = new Map<String, Decimal>();
    }

    /**
     * @description Returns singleton instance of TicketPriorityCycleUtility
     * @return TicketPriorityCycleUtility Singleton instance
     */
    public static TicketPriorityCycleUtility getInstance() {
        if(instance == null) {
            instance = new TicketPriorityCycleUtility();
        }
        return instance;
    }

    /**
     * @description Retrieves active cycles from cache or populates cache from CMDT
     * Cache key format: RecordType__c|Category__r.MasterLabel|Sub_Category__r.Full_Sub_Category_Name__c
     * @return Map<String, Decimal> Map of cycle keys to cycle weights
     */
    public Map<String, Decimal> getActiveCycles() {
        if(!isInitialized) {
            populateActiveCycles();
        }
        return activeCyclesCache;
    }

    /**
     * @description Private method to populate cache from CMDT query
     */
    private void populateActiveCycles() {
        try {
            List<Ticket_Priority_Calendar__c> activeCycles =
                [SELECT Category__c, 
                         RecordType.Name,  
                         Sub_Category__c, 
                         Cycle_Weight__c,
                         Start_Date__c, 
                         End_Date__c
                 FROM Ticket_Priority_Calendar__c 
                 WHERE Start_Date__c <= TODAY AND End_Date__c >= TODAY];

            for(Ticket_Priority_Calendar__c cycle : activeCycles) {
                String key = buildCycleKey(
                    cycle.RecordType.Name,
                    cycle.Category__c,
                    cycle.Sub_Category__c
                );
                if(String.isNotBlank(key) && cycle.Cycle_Weight__c != null) {
                    activeCyclesCache.put(key, cycle.Cycle_Weight__c);
                }
            }
            isInitialized = true;
        } catch (Exception e) {
            System.debug('Error in TicketPriorityCycleUtility.populateActiveCycles: ' + e.getMessage());
            System.debug('Error Line Number: ' + e.getLineNumber());
            isInitialized = true; // Mark as initialized to avoid repeated failed queries
        }
    }

    /**
     * @description Builds a consistent cache key from cycle components
     * Key format: RecordType|Category|SubCategory (pipe-separated)
     * @param recordType Case record type
     * @param category Category master label
     * @param subCategory Sub-category full name
     * @return String Formatted cache key
     */
    private String buildCycleKey(String recordType, String category, String subCategory) {
        String rt = String.isBlank(recordType) ? '' : recordType.trim();
        String cat = String.isBlank(category) ? '' : category.trim();
        String subCat = String.isBlank(subCategory) ? '' : subCategory.trim();
        
        return rt + '|' + cat + '|' + subCat;
    }
}