/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-09-2025
 * @last modified by  : @BK
**/
@isTest
private class DocumentUploadHelperTest {

    @isTest
    static void testUploadFile() {

        // Prepare a sample FileUploadWrapper JSON
        FileUploadWrapper wrapper = new FileUploadWrapper();
        wrapper.title = 'test.pdf';
        wrapper.versionData = Blob.valueOf('dummy content');
        wrapper.pathOnClient = 'C:/Users/test.pdf';
        wrapper.recordId = null;
        wrapper.folderName = 'TestFolder';
        String jsonInput = JSON.serialize(wrapper);

        Test.startTest();
        String result = DocumentUploadHelper.uploadFile(jsonInput);
        Test.stopTest();

        System.assertEquals('www.google.com', result, 'Should return www.google.com in non-production');
    }

    @isTest
    static void testUploadFile_Exception() {
        // Pass invalid JSON to cause exception
        String invalidJson = '{invalid}';

        Test.startTest();
        String result = DocumentUploadHelper.uploadFile(invalidJson);
        Test.stopTest();

        System.assertEquals(null, result, 'Should return null on exception');
    }
}