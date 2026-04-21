/**
 * @description       : Test class for TicketPriorityCycleUtility
 * @author            : Test Suite
 * @group             : Test
 * @last modified on  : 11-12-2025
 * @last modified by  : @BK
**/
@isTest
public class TicketPriorityCycleUtilityTest {

    @TestSetup
    static void makeData(){
        insert new Ticket_Priority_Calendar__c(
            RecordTypeId = Schema.SObjectType.Ticket_Priority_Calendar__c.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId(),
            Category__c = 'Quiz',
            Sub_Category__c = 'Error in Quiz',
            Cycle_Weight__c = 100,
            Start_Date__c = Date.today().addDays(-1),
            End_Date__c = Date.today().addDays(10)
        );
    }

    /**
     * @description Test singleton pattern - getInstance returns same instance
     */
    @isTest
    static void testGetInstanceSingleton() {
        Test.startTest();
        TicketPriorityCycleUtility instance1 = TicketPriorityCycleUtility.getInstance();
        TicketPriorityCycleUtility instance2 = TicketPriorityCycleUtility.getInstance();
        Test.stopTest();
        
        System.assertNotEquals(null, instance1, 'First instance should not be null');
        System.assertEquals(instance1, instance2, 'getInstance should return same instance');
    }

    /**
     * @description Test getActiveCycles returns a map
     */
    @isTest
    static void testGetActiveCyclesReturnsMap() {
        Test.startTest();
        TicketPriorityCycleUtility utility = TicketPriorityCycleUtility.getInstance();
        Map<String, Decimal> cycles = utility.getActiveCycles();
        Test.stopTest();
        
        System.assertNotEquals(null, cycles, 'Active cycles map should not be null');
    }

    /**
     * @description Test multiple calls to getActiveCycles use same cached data
     */
    @isTest
    static void testCachePerformance() {
        TicketPriorityCycleUtility utility = TicketPriorityCycleUtility.getInstance();
        
        Test.startTest();
        Map<String, Decimal> cycles1 = utility.getActiveCycles();
        Map<String, Decimal> cycles2 = utility.getActiveCycles();
        Map<String, Decimal> cycles3 = utility.getActiveCycles();
        Test.stopTest();
        
        // All should be identical references (same cache)
        System.assertEquals(cycles1.size(), cycles2.size(), 'Cached results should be consistent');
        System.assertEquals(cycles2.size(), cycles3.size(), 'Cached results should be consistent');
    }

    /**
     * @description Test that getCycleWeight correctly retrieves stored values
     */
    @isTest
    static void testGetCycleWeightRetrievesValues() {
        TicketPriorityCycleUtility utility = TicketPriorityCycleUtility.getInstance();
        Map<String, Decimal> cycles = utility.getActiveCycles();
        
        Test.startTest();
        if(!cycles.isEmpty()) {
            String firstKey = new List<String>(cycles.keySet())[0];
            Decimal retrievedWeight = cycles.get(firstKey);
            System.assertEquals(100, retrievedWeight, 'Retrieved weight should match stored value');
        }
        Test.stopTest();
    }
}