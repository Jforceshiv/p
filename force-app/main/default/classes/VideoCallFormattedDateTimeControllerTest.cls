@isTest
public class VideoCallFormattedDateTimeControllerTest {
    @isTest
    public static void testFormattedDateTimeWithNullValue() {
        VideoCallFormattedDateTimeController controller = new VideoCallFormattedDateTimeController();
        controller.valueToFormat = null;
        controller.definedFormat = 'yyyy-MM-dd HH:mm:ss';
        
        Test.startTest();
        String result = controller.getFormattedDatetime();
        Test.stopTest();
        
        System.assertEquals('', result, 'Expected an empty string when valueToFormat is null.');
    }

    @isTest
    public static void testFormattedDateTimeWithDefaultFormat() {
        VideoCallFormattedDateTimeController controller = new VideoCallFormattedDateTimeController();
        controller.valueToFormat = System.now();
        controller.definedFormat = null;
        
        Test.startTest();
        String result = controller.getFormattedDatetime();
        Test.stopTest();
        
        System.assertNotEquals('', result, 'Expected a formatted date-time string.');
    }

    @isTest
    public static void testFormattedDateTimeWithCustomFormat() {
        VideoCallFormattedDateTimeController controller = new VideoCallFormattedDateTimeController();
        controller.valueToFormat = System.now();
        controller.definedFormat = 'yyyy-MM-dd HH:mm:ss';
        
        Test.startTest();
        String result = controller.getFormattedDatetime();
        Test.stopTest();
        
        System.assertNotEquals('', result, 'Expected a formatted date-time string using the defined format.');
    }
}