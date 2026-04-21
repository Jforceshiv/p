/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 24-09-2025
 * @last modified by  : @BK
**/
public class ZendeskTicketSyncBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {

    public Set<String> processedCaseIds = new Set<String>();

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Fetch only open Cases not synced in last 24 hours
        return Database.getQueryLocator([
            SELECT Id, Zendesk_Ticket_Id__c, Subject, Description, Status
            FROM Case 
            WHERE Zendesk_Ticket_Id__c != null AND (Subject = null OR Status != 'Closed')
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        List<Case> casesToUpdate = new List<Case>();

        for (Case c : scope) {
            try {
                HttpRequest req = new HttpRequest();
                req.setEndpoint('https://emeritusprogramsupport.zendesk.com/api/v2/tickets/' + c.Zendesk_Ticket_Id__c + '.json');
                req.setMethod('GET');
                req.setHeader('Authorization', getAuthHeader());
                req.setHeader('Content-Type', 'application/json');

                Http http = new Http();
                HttpResponse res = http.send(req);

                if (res.getStatusCode() == 200) {
                    Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                    Map<String, Object> ticket = (Map<String, Object>) result.get('ticket');

                    Boolean updated = false;

                    // Subject/Description update
                    if (String.isBlank(c.Subject) && ticket.containsKey('subject') && ticket.containsKey('description')) {
                        c.Subject = (String)ticket.get('subject');
                        c.Description = (String) ticket.get('description');
                        c.Subject = String.isBlank(c.Subject) ? (c.Description != null ? c.Description.substring(0, Math.min(255, c.Description.length())) : null) : c.Subject;
                        updated = true;
                    }

                    // Status update
                    if (c.Status != 'Closed' && ticket.get('status') != null) {
                        String zendeskStatus = (String) ticket.get('status');
                        if (zendeskStatus.equalsIgnoreCase('closed') || zendeskStatus.equalsIgnoreCase('solved')) {
                            c.Status = 'Closed';
                            updated = true;
                        }
                    }

                    // Add to update list if any update happened
                    if (updated) {
                        casesToUpdate.add(c);
                    }
                } else if (res.getStatusCode() == 429) {
                    // Rate limit exceeded — log and skip for retry next run
                    System.debug('Rate limit hit for Case ' + c.Id + '. Skipping this run.');
                } else {
                    System.debug('Error for Case ' + c.Id + ': ' + res.getStatusCode() + ' ' + res.getBody());
                }

            } catch (Exception e) {
                System.debug('Exception for Case ' + c.Id + ': ' + e.getMessage());
            }
        }

        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('✅ Zendesk Ticket Sync Batch completed.');
    }

    // Basic Auth header with API token
    private String getAuthHeader() {
        String authString = 'likesh.bhambhwani@emeritus.org/token:' + System.Label.Zendesk_API_Token;
        Blob headerValue = Blob.valueOf(authString);
        return 'Basic ' + EncodingUtil.base64Encode(headerValue);
    }

    // Scheduler
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new ZendeskTicketSyncBatch(), 5); // safe scope size
    }
}