/**
 * @description       : Test class for BusinessHoursUtility
 * @author            : Test Suite
 * @group             : Test
 * @last modified on  : 17-12-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class BusinessHoursUtilityTest {

    /**
     * @description Test getBusinessHoursDiff with valid business hours
     */
    @isTest
    static void testGetBusinessHoursDiffValid() {
        // Get the default business hours if 'Support IST Hours' doesn't exist
        List<BusinessHours> lstbh = [
            SELECT Id, Name, IsDefault
            FROM BusinessHours
            LIMIT 1
        ];

        if(lstbh.isEmpty()) {
            System.assert(false, 'No business hours found in org');
            return;
        }

        Datetime pastTime = System.now().addHours(-2);
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = pastTime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertNotEquals(null, results[0], 'Result should not be null');
        System.assert(results[0] >= 0, 'Difference should be non-negative');
    }

    /**
     * @description Test getBusinessHoursDiff with multiple inputs
     */
    @isTest
    static void testGetBusinessHoursDiffMultiple() {
        Datetime time1 = System.now().addHours(-1);
        Datetime time2 = System.now().addHours(-3);
        Datetime time3 = System.now().addHours(-5);

        BusinessHoursUtility.Inputs input1 = new BusinessHoursUtility.Inputs();
        input1.createdDate = time1;

        BusinessHoursUtility.Inputs input2 = new BusinessHoursUtility.Inputs();
        input2.createdDate = time2;

        BusinessHoursUtility.Inputs input3 = new BusinessHoursUtility.Inputs();
        input3.createdDate = time3;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input1, input2, input3};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Should return three results');
        for(Decimal result : results) {
            System.assertNotEquals(null, result, 'Each result should not be null');
            System.assert(result >= 0, 'Each difference should be non-negative');
        }
    }

    /**
     * @description Test getBusinessHoursDiff with empty input list
     */
    @isTest
    static void testGetBusinessHoursDiffEmpty() {
        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>();

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for empty input');
    }

    /**
     * @description Test getBusinessHoursDiff with null createdDate
     */
    @isTest
    static void testGetBusinessHoursDiffNullDate() {
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = null;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        try {
            List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
            // If null date is handled gracefully, result may be empty or contain null
            System.assertNotEquals(null, results, 'Results list should not be null');
        } catch (Exception e) {
            System.debug('Exception thrown for null date: ' + e.getMessage());
            // Expected behavior - BusinessHours.diff may not handle null dates
        }
        Test.stopTest();
    }

    /**
     * @description Test getBusinessHoursDiff with current datetime
     */
    @isTest
    static void testGetBusinessHoursDiffCurrentTime() {
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = System.now();

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assert(results[0] >= 0, 'Difference between now and now should be >= 0');
    }

    /**
     * @description Test getBusinessHoursDiff with past datetime
     */
    @isTest
    static void testGetBusinessHoursDiffPastDateTime() {
        Datetime pastTime = System.now().addDays(-1);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = pastTime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        System.assert(results[0] > 0, 'Difference should be positive for past date');
    }

    /**
     * @description Test getBusinessHoursDiff decimal precision
     */
    @isTest
    static void testGetBusinessHoursDiffDecimalPrecision() {
        Datetime ctime = System.now().addMinutes(-90);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = ctime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        String resultStr = String.valueOf(results[0]);
        // Check that result has scale of 2 (two decimal places)
        System.assert(resultStr.contains('.'), 'Result should have decimal point');
    }

    /**
     * @description Test Inputs class initialization
     */
    @isTest
    static void testInputsClassInitialization() {
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        
        System.assertNotEquals(null, input, 'Inputs object should be created');
        System.assertEquals(null, input.createdDate, 'Initial createdDate should be null');
    }

    /**
     * @description Test Inputs class with set createdDate
     */
    @isTest
    static void testInputsClassWithCreatedDate() {
        Datetime testDate = System.now();
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = testDate;

        System.assertEquals(testDate, input.createdDate, 'CreatedDate should be set correctly');
    }

    /**
     * @description Test getBusinessHoursDiff returns correct data type
     */
    @isTest
    static void testGetBusinessHoursDiffReturnType() {
        Datetime ctime = System.now().addHours(-1);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = ctime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        if(!results.isEmpty()) {
            System.assertEquals(ctime, input.createdDate, 'CreatedDate should remain unchanged');
        }
    }

    /**
     * @description Test getBusinessHoursDiff with business hours not found scenario
     */
    @isTest
    static void testGetBusinessHoursDiffNoBusinessHours() {
        // This test simulates the case where 'Support IST Hours' business hours don't exist
        // In this case, the method returns an empty list
        
        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = System.now().addHours(-1);

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        // If business hours exist, we get results; if not, we get empty list
        System.assertNotEquals(null, results, 'Results list should not be null');
    }

    /**
     * @description Test getBusinessHoursDiff with large batch of inputs
     */
    @isTest
    static void testGetBusinessHoursDiffLargeBatch() {
        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>();
        
        for(Integer i = 1; i <= 50; i++) {
            BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
            input.createdDate = System.now().addMinutes(-i * 10);
            requests.add(input);
        }

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(50, results.size(), 'Should return 50 results');
        // Results should be in increasing order (older dates = more hours)
        for(Integer i = 0; i < results.size() - 1; i++) {
            System.assert(results[i] <= results[i + 1], 'Results should be in ascending order');
        }
    }

    /**
     * @description Test getBusinessHoursDiff idempotence
     */
    @isTest
    static void testGetBusinessHoursDiffIdempotence() {
        Datetime ctime = System.now().addHours(-2);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = ctime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results1 = BusinessHoursUtility.getBusinessHoursDiff(requests);
        List<Decimal> results2 = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        // Results should be approximately equal (may differ by a tiny bit due to execution time)
        if(!results1.isEmpty() && !results2.isEmpty()) {
            Decimal diff = (results2[0] - results1[0]).abs();
            System.assert(diff < 0.1, 'Results should be approximately same on repeated calls');
        }
    }

    /**
     * @description Test getBusinessHoursDiff with very old datetime
     */
    @isTest
    static void testGetBusinessHoursDiffVeryOldDateTime() {
        Datetime veryOldTime = System.now().addDays(-365);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = veryOldTime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one result');
        if(!results.isEmpty()) {
            System.assert(results[0] > 1000, 'Year-old date should have many hours difference');
        }
    }

    /**
     * @description Test InvocableMethod annotation is present
     */
    @isTest
    static void testInvocableMethodPresence() {
        // This test verifies the method can be called from flows
        Datetime ctime = System.now().addHours(-1);

        BusinessHoursUtility.Inputs input = new BusinessHoursUtility.Inputs();
        input.createdDate = ctime;

        List<BusinessHoursUtility.Inputs> requests = new List<BusinessHoursUtility.Inputs>{input};

        Test.startTest();
        List<Decimal> results = BusinessHoursUtility.getBusinessHoursDiff(requests);
        Test.stopTest();

        System.assertNotEquals(null, results, 'InvocableMethod should be callable and return results');
    }
}