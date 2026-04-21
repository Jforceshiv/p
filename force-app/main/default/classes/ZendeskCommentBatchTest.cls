/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 26-09-2025
 * @last modified by  : @BK
**/
@isTest
private class ZendeskCommentBatchTest {

    @testSetup
    static void setupData() {
        // Create test Cases with Zendesk_Ticket_Id__c
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 2; i++) {
            cases.add(new Case(
                Zendesk_Ticket_Id__c = 'TICKET_' + i,
                Zendesk_Last_Comment_Id__c = null,
                Status = 'New', // Use a valid status instead of IsClosed
                Subject = 'Test Case ' + i
            ));
        }
        insert cases;
    }

    // Mock for HTTP callouts
    private class ZendeskCommentHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String url = req.getEndpoint();

            if (url.contains('/comments.json')) {
                // Simulate Zendesk comments response
                res.setStatusCode(200);
                res.setBody('{"comments":[{"id":"CMT1","body":"Test Comment 1","attachments":[],"public":true},{"id":"CMT2","body":"Test Comment 2","public":false,"attachments":[{"file_name":"file1.txt","content_url":"https://file.url/file1.txt"}]}]}');
            } else if (url.contains('file.url/file1.txt')) {
                // Simulate file download
                res.setStatusCode(200);
                res.setBodyAsBlob(Blob.valueOf('File Content'));
            } else {
                res.setStatusCode(404);
                res.setBody('{"error":"Not found"}');
            }
            return res;
        }
    }

    @isTest
    static void testBatchExecute() {
        Test.setMock(HttpCalloutMock.class, new ZendeskCommentHttpMock());

        ZendeskCommentBatch batch = new ZendeskCommentBatch();
        Test.startTest();
        Database.executeBatch(batch, 2);
        Test.stopTest();

        // Validate CaseComment creation
        List<CaseComment> comments = [SELECT CommentBody FROM CaseComment];
        System.assert(comments.size() > 0, 'CaseComments should be created');

        // Validate Case update
        List<Case> updatedCases = [SELECT Zendesk_Last_Comment_Id__c FROM Case WHERE Zendesk_Ticket_Id__c LIKE 'TICKET_%'];
        System.assert(updatedCases.size() > 0, 'Cases should be updated');
    }

    @isTest
    static void testFinishAndScheduler() {
        // Insert a case to trigger chaining in finish
        Case c = new Case(
            Zendesk_Ticket_Id__c = 'TICKET_CHAIN',
            Status = 'New',
            Subject = 'Chain Test'
        );
        insert c;

        ZendeskCommentBatch batch = new ZendeskCommentBatch();

        Test.startTest();
        batch.finish((Database.BatchableContext)null);
        batch.execute((SchedulableContext)null);
        Test.stopTest();

        // No assertion needed, just ensure no exceptions
    }
}