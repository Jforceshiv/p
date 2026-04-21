/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-08-2025
 * @last modified by  : @BK
**/
@isTest
private class CaseReopenReasonPicklistAPITest {
    
    @isTest
    static void testGetReopenReasons() {
        // Start a mock REST request
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        req.requestUri = '/services/apexrest/case/reopen-reasons';
        
        RestResponse res = new RestResponse();
        
        // Set the request and response for test context
        RestContext.request = req;
        RestContext.response = res;
        
        // Call the method
        List<String> reasons = CaseReopenReasonPicklistAPI.getReopenReasons();
        
        // Assert that something is returned (assuming at least one value is present)
        System.assertNotEquals(null, reasons, 'The returned list should not be null');
        System.assert(reasons.size() > 0, 'There should be at least one picklist value returned');
    }
}