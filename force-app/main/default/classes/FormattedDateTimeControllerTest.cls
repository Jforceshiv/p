/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 14-07-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class FormattedDateTimeControllerTest {
    @isTest 
    static void testMethod1() {
        Test.startTest();
        FormattedDateTimeController obj = new FormattedDateTimeController();
        obj.valueToFormat = System.now();
        obj.getFormattedDatetime();
        Test.stopTest();
    }

    @isTest 
    static void testMethod2() {
        Test.startTest();
        FormattedDateTimeController obj = new FormattedDateTimeController();
        obj.getFormattedDatetime();
        Test.stopTest();
    }

    @isTest 
    static void testMethod3() {
        Test.startTest();
        FormattedDateTimeController obj = new FormattedDateTimeController();
        obj.valueToFormat = System.now();
        obj.definedFormat = String.valueOf(System.now());
        obj.getFormattedDatetime();
        Test.stopTest();
    }
}