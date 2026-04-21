/**
 * @description Test class for XmlParser
 * @author Suyog Deshmukh
 * @group 
 * @last modified on 10-15-2025
 * @last modified by Suyog Deshmukh
**/
@isTest
public class XmlParserTest {

    // Sample XML string for testing
    private static final String SAMPLE_XML = 
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<Root>' +
            '<CertificateData>' +
                '<KycRes>' +
                    '<UidData uid="123456789">' +
                        '<Poi name="John Doe" dob="1990-01-15"/>' +
                        '<Pht>Base64EncodedImageDataHere</Pht>' +
                    '</UidData>' +
                '</KycRes>' +
            '</CertificateData>' +
        '</Root>';

    // Test XML with missing Pht element (but has all other required elements)
    private static final String INCOMPLETE_XML = 
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<Root>' +
            '<CertificateData>' +
                '<KycRes>' +
                    '<UidData uid="123456789">' +
                        '<Poi name="John Doe" dob="1990-01-15"/>' +
                    '</UidData>' +
                '</KycRes>' +
            '</CertificateData>' +
        '</Root>';

    // Test XML with empty values
    private static final String EMPTY_VALUES_XML = 
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<Root>' +
            '<CertificateData>' +
                '<KycRes>' +
                    '<UidData uid="">' +
                        '<Poi name="" dob=""/>' +
                        '<Pht></Pht>' +
                    '</UidData>' +
                '</KycRes>' +
            '</CertificateData>' +
        '</Root>';

    // Test XML with missing UidData element (truly incomplete)
    private static final String MISSING_UIDDATA_XML = 
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<Root>' +
            '<CertificateData>' +
                '<KycRes>' +
                    '<SomeOtherElement>data</SomeOtherElement>' +
                '</KycRes>' +
            '</CertificateData>' +
        '</Root>';

    @isTest
    static void testFetchAndParseXml_Success() {
        // Create a mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(SAMPLE_XML, 200));
        
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.fetchAndParseXml('https://test.com/xml');
        Test.stopTest();

        // Verify the extracted data
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('123456789', result.uid, 'UID should match');
        System.assertEquals('John Doe', result.name, 'Name should match');
        System.assertEquals('1990-01-15', result.dob, 'DOB should match');
        System.assertEquals('Base64EncodedImageDataHere', result.pht, 'PHT should match');
    }

    @isTest
    static void testFetchAndParseXml_EmptyUrl() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.fetchAndParseXml('');
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for empty URL');
    }

    @isTest
    static void testFetchAndParseXml_NullUrl() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.fetchAndParseXml(null);
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for null URL');
    }

    @isTest
    static void testFetchAndParseXml_HttpError() {
        // Mock HTTP error response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('Error', 404));
        
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.fetchAndParseXml('https://test.com/xml');
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for HTTP error');
    }

    @isTest
    static void testParseXmlAttributes_Success() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(SAMPLE_XML);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals('123456789', result.uid, 'UID should match');
        System.assertEquals('John Doe', result.name, 'Name should match');
        System.assertEquals('1990-01-15', result.dob, 'DOB should match');
        System.assertEquals('Base64EncodedImageDataHere', result.pht, 'PHT should match');
    }

    @isTest
    static void testParseXmlAttributes_EmptyXml() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes('');
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for empty XML');
    }

    @isTest
    static void testParseXmlAttributes_NullXml() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(null);
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for null XML');
    }

    @isTest
    static void testParseXmlAttributes_IncompleteXml_MissingPht() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(INCOMPLETE_XML);
        Test.stopTest();

        // Should return data but with null pht when Pht element is missing
        System.assertNotEquals(null, result, 'Result should not be null for XML with missing Pht');
        System.assertEquals('123456789', result.uid, 'UID should match');
        System.assertEquals('John Doe', result.name, 'Name should match');
        System.assertEquals('1990-01-15', result.dob, 'DOB should match');
        System.assertEquals(null, result.pht, 'PHT should be null when element is missing');
    }

    @isTest
    static void testParseXmlAttributes_TrulyIncompleteXml() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(MISSING_UIDDATA_XML);
        Test.stopTest();

        // Should return null when UidData element is completely missing
        System.assertEquals(null, result, 'Result should be null for XML missing UidData element');
    }

    @isTest
    static void testParseXmlAttributes_EmptyValues() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(EMPTY_VALUES_XML);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null even with empty values');
        System.assertEquals('', result.uid, 'UID should be empty');
        System.assertEquals('', result.name, 'Name should be empty');
        System.assertEquals('', result.dob, 'DOB should be empty');
        System.assertEquals('', result.pht, 'PHT should be empty');
    }

    @isTest
    static void testParseXmlAttributes_MalformedXml() {
        String malformedXml = 'This is not valid XML';
        
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(malformedXml);
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null for malformed XML');
    }

    @isTest
    static void testFetchImageXml_Success() {
        // Create a mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(SAMPLE_XML, 200));
        
        Test.startTest();
        Blob result = XmlParser.fetchImageXml('https://test.com/xml');
        Test.stopTest();

        System.assertNotEquals(null, result, 'Blob result should not be null');
        System.assertEquals('Base64EncodedImageDataHere', result.toString(), 'Blob content should match PHT data');
    }

    @isTest
    static void testFetchImageXml_NoPhtData() {
        // Mock response with XML that has no Pht element
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(INCOMPLETE_XML, 200));
        
        Test.startTest();
        Blob result = XmlParser.fetchImageXml('https://test.com/xml');
        Test.stopTest();

        // Should return empty blob instead of null to avoid NullPointerException
        System.assertNotEquals(null, result, 'Blob should not be null');
        System.assertEquals('', result.toString(), 'Blob should be empty when no Pht data');
    }

    @isTest
    static void testFetchImageXml_NullExtractedData() {
        // Mock response that will return null from fetchAndParseXml
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(MISSING_UIDDATA_XML, 200));
        
        Test.startTest();
        Blob result = XmlParser.fetchImageXml('https://test.com/xml');
        Test.stopTest();

        // Should return empty blob when extracted data is null
        System.assertNotEquals(null, result, 'Blob should not be null');
        System.assertEquals('', result.toString(), 'Blob should be empty when extracted data is null');
    }

    @isTest
    static void testExtractedDataWrapperClass() {
        // Test the wrapper class directly
        XmlParser.ExtractedData data = new XmlParser.ExtractedData();
        data.uid = 'test-uid';
        data.name = 'test-name';
        data.dob = 'test-dob';
        data.pht = 'test-pht';

        System.assertEquals('test-uid', data.uid, 'UID should be set correctly');
        System.assertEquals('test-name', data.name, 'Name should be set correctly');
        System.assertEquals('test-dob', data.dob, 'DOB should be set correctly');
        System.assertEquals('test-pht', data.pht, 'PHT should be set correctly');
    }

    // Mock HTTP response generator class
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private String responseBody;
        private Integer statusCode;
        
        public MockHttpResponseGenerator(String responseBody, Integer statusCode) {
            this.responseBody = responseBody;
            this.statusCode = statusCode;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/xml');
            res.setBody(responseBody);
            res.setStatusCode(statusCode);
            return res;
        }
    }

    // Additional test for XML with namespaces (if needed in future)
    private static final String XML_WITH_NAMESPACE = 
        '<?xml version="1.0" encoding="UTF-8"?>' +
        '<Root xmlns="http://example.com/ns">' +
            '<CertificateData>' +
                '<KycRes>' +
                    '<UidData uid="987654321">' +
                        '<Poi name="Jane Smith" dob="1985-05-20"/>' +
                        '<Pht>AnotherBase64Image</Pht>' +
                    '</UidData>' +
                '</KycRes>' +
            '</CertificateData>' +
        '</Root>';

    @isTest
    static void testParseXmlAttributes_WithNamespace() {
        Test.startTest();
        XmlParser.ExtractedData result = XmlParser.parseXmlAttributes(XML_WITH_NAMESPACE);
        Test.stopTest();

        // Note: The current implementation doesn't handle namespaces
        // This test documents the current behavior
        System.assertEquals(null, result, 'Result should be null for XML with namespaces (not supported)');
    }
}