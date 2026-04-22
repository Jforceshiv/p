/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 14-04-2025
 * @last modified by  : @BK
**/
@isTest
private class CompareStringsTest {

    @isTest
    static void testCompareStrings() {
        // Test case: both strings are equal
        CompareStrings.Input input1 = new CompareStrings.Input();
        input1.string1 = 'Hello';
        input1.string2 = 'Hello';

        // Test case: strings differ by case
        CompareStrings.Input input2 = new CompareStrings.Input();
        input2.string1 = 'Hello';
        input2.string2 = 'hello';

        // Test case: both are null
        CompareStrings.Input input3 = new CompareStrings.Input();
        input3.string1 = null;
        input3.string2 = null;

        // Test case: one null, one non-null
        CompareStrings.Input input4 = new CompareStrings.Input();
        input4.string1 = 'Hello';
        input4.string2 = null;

        // Test case: reversed null case
        CompareStrings.Input input5 = new CompareStrings.Input();
        input5.string1 = null;
        input5.string2 = 'Hello';

        List<CompareStrings.Input> inputs = new List<CompareStrings.Input>{input1, input2, input3, input4, input5};
        List<CompareStrings.Output> results = CompareStrings.compareTwo(inputs);

        // Assertions
        System.assertEquals(5, results.size(), 'Should return 5 results');
        System.assertEquals(true, results[0].areEqual, 'Same strings should be equal');
        System.assertEquals(false, results[1].areEqual, 'Case-sensitive mismatch should be false');
        System.assertEquals(true, results[2].areEqual, 'Both null should be equal');
        System.assertEquals(false, results[3].areEqual, 'One null should be false');
        System.assertEquals(false, results[4].areEqual, 'Other null should be false');
    }
}