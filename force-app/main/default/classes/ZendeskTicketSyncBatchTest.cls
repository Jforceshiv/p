/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 22-09-2025
 * @last modified by  : @BK
**/
@isTest
private class ZendeskTicketSyncBatchTest {

    @testSetup
    static void setupData() {
        // Create Cases with Zendesk_Ticket_Id__c and null Subject
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 3; i++) {
            cases.add(new Case(
                Zendesk_Ticket_Id__c = '12345' + i,
                Subject = null,
                Description = null
            ));
        }
        insert cases;
    }

    // Mock for HTTP callout
    private class ZendeskHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String url = req.getEndpoint();
            if (url.contains('tickets/123450.json')) {
                // Success response
                res.setStatusCode(200);
                res.setBody('{"ticket":{"subject":"Test Subject 0","description":"Test Desc 0"}}');
            } else if (url.contains('tickets/123451.json')) {
                // Rate limit
                res.setStatusCode(429);
                res.setBody('{"error":"Rate limit exceeded"}');
            } else {
                // Error response
                res.setStatusCode(404);
                res.setBody('{"error":"Not found"}');
            }
            return res;
        }
    }

    @isTest
    static void testBatchExecute() {
        Test.setMock(HttpCalloutMock.class, new ZendeskHttpMock());

        // Run the batch
        ZendeskTicketSyncBatch batch = new ZendeskTicketSyncBatch();
        Test.startTest();
        Database.executeBatch(batch, 3);
        Test.stopTest();

        // Validate that subject and description were updated for the first case
        Case updatedCase = [SELECT Subject, Description FROM Case WHERE Zendesk_Ticket_Id__c = '123450' LIMIT 1];
        System.assertEquals('Test Subject 0', updatedCase.Subject, 'Subject should be updated');
        System.assertEquals('Test Desc 0', updatedCase.Description, 'Description should be updated');

        // Validate that subject is still null for the rate-limited case
        Case rateLimitedCase = [SELECT Subject FROM Case WHERE Zendesk_Ticket_Id__c = '123451' LIMIT 1];
        System.assertEquals(null, rateLimitedCase.Subject, 'Subject should be null for rate-limited case');

        // Validate that subject is still null for the error case
        Case errorCase = [SELECT Subject FROM Case WHERE Zendesk_Ticket_Id__c = '123452' LIMIT 1];
        System.assertEquals(null, errorCase.Subject, 'Subject should be null for error case');
    }

    @isTest
    static void testScheduler() {
        Test.startTest();
        ZendeskTicketSyncBatch batch = new ZendeskTicketSyncBatch();
        batch.execute((SchedulableContext)null);
        Test.stopTest();
        // No assertion needed, just ensure no exceptions
    }
}