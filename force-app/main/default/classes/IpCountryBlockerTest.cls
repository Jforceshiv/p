/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 27-06-2025
 * @last modified by  : @BK
**/
@isTest
public class IpCountryBlockerTest {
    
    public class IpInfoMock implements HttpCalloutMock {
        String countryCode;
        IpInfoMock(String code) { countryCode = code; }
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"ip":"45.90.185.110","asn":"AS64289","as_name":"Macarne.com","as_domain":"macarne.com","country_code":"'+ countryCode +'","country":"The Netherlands","continent_code":"EU","continent":"Europe"}');
            return res;
        }
    }

    @isTest
    static void testIsBlockedUserAllowedCountry() {
        // Mock headers
        Test.setCurrentPage(Page.apply);
        ApexPages.currentPage().getHeaders().put('X-Salesforce-SIP', '45.90.185.110');
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IpInfoMock('IN'));
        Boolean blocked = IpCountryBlocker.isBlockedUser();
        Test.stopTest();
        System.assertEquals(false, blocked, 'User from IN should not be blocked');
    }

    @isTest
    static void testIsBlockedUserBlockedCountry() {
        // Mock headers
        Test.setCurrentPage(Page.apply);
        ApexPages.currentPage().getHeaders().put('X-Salesforce-SIP', '45.90.185.110');
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IpInfoMock('NL'));
        Boolean blocked = IpCountryBlocker.isBlockedUser();
        Test.stopTest();
        System.assertEquals(true, blocked, 'User from NL should be blocked');
    }

    @isTest
    static void testGetBlockedMessage() {
        // Mock headers
        Test.setCurrentPage(Page.apply);
        ApexPages.currentPage().getHeaders().put('X-Salesforce-SIP', '45.90.185.110');
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IpInfoMock('NL'));
        String msg = IpCountryBlocker.getBlockedMessage();
        Test.stopTest();
        System.assert(msg.contains('NL'), 'Blocked message should contain country code');
    }

    @isTest
    static void testNullIpAndCountry() {
        // No headers set, should return false (not blocked)
        Test.setCurrentPage(Page.apply);
        Boolean blocked = IpCountryBlocker.isBlockedUser();
        System.assertEquals(false, blocked, 'No IP should not be blocked');
        String msg = IpCountryBlocker.getBlockedMessage();
        System.assert(msg.contains('is not allowed'), 'Blocked message should be generic');
    }
}