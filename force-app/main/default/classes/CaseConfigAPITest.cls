/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 02-09-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=true)
private class CaseConfigAPITest {

    @isTest static void testGetCaseConfig() {
        // Simulate REST request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestBody = Blob.valueOf('{"recordTypeName":"VIT Case"}');
        RestContext.request = req;
        RestContext.response = res;

        CaseConfigAPI.getCaseConfig();

        System.assertEquals(200, res.statusCode, 'Expected status code 200');
        String response = res.responseBody.toString();
    }


    @isTest static void testGetCaseConfigForUMass() {
        // Simulate REST request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestBody = Blob.valueOf('{"recordTypeName":"UMass Case"}');
        RestContext.request = req;
        RestContext.response = res;

        CaseConfigAPI.getCaseConfig();

        System.assertEquals(200, res.statusCode, 'Expected status code 200');
        String response = res.responseBody.toString();
    }
}