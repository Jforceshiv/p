/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 06-10-2025
 * @last modified by  : @BK
**/
public without sharing class ZendeskCommentBatch 
        implements Database.Batchable<SObject>, Database.AllowsCallouts, 
                   Database.Stateful, Schedulable {

    // Track failed or processed records
    public Set<Id> processedCaseIds = new Set<Id>();
    public Set<Id> failedCaseIds = new Set<Id>();

    private static final String ZENDESK_SUBDOMAIN = 'emeritusprogramsupport';
    private static final String ZENDESK_EMAIL     = 'likesh.bhambhwani@emeritus.org';
    private static final String ZENDESK_API_TOKEN = System.Label.Zendesk_API_Token;

    // Limit thresholds
    private static final Integer MAX_CALLOUTS = 90; // leave buffer under 100
    private Integer calloutCount = 0;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Zendesk_Ticket_Id__c, Migrated_from_Zendesk__c, Zendesk_Last_Comment_Id__c, Status, Internal_Comments__c
            FROM Case
            WHERE Zendesk_Ticket_Id__c != null
              AND (Migrated_from_Zendesk__c = false OR Status != 'Closed') 
            ORDER BY ClosedDate DESC
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        Map<Id, List<CaseComment>> commentsByCase = new Map<Id, List<CaseComment>>();
        Map<Id, Case> casesById = new Map<Id, Case>();

        List<CaseComment> allComments = new List<CaseComment>();
        List<User> users = [SELECT Id FROM User WHERE Name = 'Emeritus Site Guest User' LIMIT 1];
        Map<Id, Boolean> caseSuccessMap = new Map<Id, Boolean>();

        for (Case c : scope) {

            if (processedCaseIds.contains(c.Id) || failedCaseIds.contains(c.Id)) { continue; }

            List<Object> comments = fetchComments(c.Zendesk_Ticket_Id__c);
            if (comments == null) { continue; }

            Boolean startProcessing = (c.Zendesk_Last_Comment_Id__c == null);
            List<CaseComment> perCaseComments = new List<CaseComment>();
            Boolean hasAnyComment = false;

            for (Object commentObj : comments) {
                Map<String, Object> comment = (Map<String, Object>) commentObj;
                String commentBody = (String) comment.get('body');
                Datetime createdDt = parseZendeskDate((String) comment.get('created_at'));

                if (!startProcessing) {
                    if (String.valueOf(comment.get('id')) == String.valueOf(c.Zendesk_Last_Comment_Id__c)) {
                        startProcessing = true;
                    }
                    continue;
                }

                hasAnyComment = true;
                Boolean isPublic = (Boolean) comment.get('public');
                if (!isPublic) {
                    String internalComment = commentBody + '\n' + createdDt.format('dd-MMMM-yy h:mm a') + ' by Zendesk User';
                    // Private comment → just update Case field
                    c.Internal_Comments__c = 
                        (String.isBlank(c.Internal_Comments__c) ? internalComment : c.Internal_Comments__c + '\n' + internalComment);
                        
                } else {
                    // Public comment → create CaseComment
                    if (commentBody != null && commentBody.length() > 4000) {
                        commentBody = commentBody.substring(0, 3985) + '... [truncated]';
                    }

                    CaseComment cc = new CaseComment();
                    cc.ParentId = c.Id;
                    cc.CommentBody = commentBody;
                    cc.IsPublished = true;
                    cc.CreatedDate = createdDt;

                    if (getOwner(comment) == 'INBOUND' && !users.isEmpty()) {
                        cc.CreatedById = users[0].Id;
                    }
                    perCaseComments.add(cc);
                }

                // Always update last processed Zendesk comment ID
                c.Zendesk_Last_Comment_Id__c = String.valueOf(comment.get('id'));
            }

            // Only put into maps if the case had any comments
            if (hasAnyComment) {
                casesById.put(c.Id, c);

                if (!perCaseComments.isEmpty()) {
                    commentsByCase.put(c.Id, perCaseComments);
                    allComments.addAll(perCaseComments);
                } else {
                    // No public comments, still mark as processed
                    caseSuccessMap.put(c.Id, true);
                }
            }
        }

        for (Id cid : commentsByCase.keySet()) {
            caseSuccessMap.put(cid, true); // assume success, mark false if any fail
        }

        updateData(caseSuccessMap, allComments, casesById);
    }

    private String getOwner(Map<String,Object> comment) {
        String direction = 'OUTBOUND'; // default

        if (comment.containsKey('via')) {
            Map<String, Object> via = (Map<String, Object>) comment.get('via');
            if (via.containsKey('source')) {
                Map<String, Object> source = (Map<String, Object>) via.get('source');
                if (source.containsKey('to')) {
                    Map<String, Object> toObj = (Map<String, Object>) source.get('to');
                    String toName = toObj.containsKey('name') ? (String) toObj.get('name') : null;

                    if (toName != null && (toName.containsIgnoreCase('Emeritus') || toName.containsIgnoreCase('VIT-Online') || toName.containsIgnoreCase('Online Degree Program Support'))) {
                        direction = 'INBOUND'; // student to us
                    }
                }
            }
        }
        return direction;
    }

    private Datetime parseZendeskDate(String isoDate) {
        try {
            // Example format: "2023-09-18T12:34:56Z"
            // Remove milliseconds if present
            if (isoDate.contains('.')) {
                isoDate = isoDate.substringBefore('.') + 'Z';
            }

            // Replace 'T' with space and strip 'Z'
            isoDate = isoDate.replace('T', ' ').replace('Z', '');

            // Now it's in "yyyy-MM-dd HH:mm:ss" format
            Datetime createdDt = Datetime.valueOfGmt(isoDate);

            System.debug('Zendesk CreatedAt parsed: ' + createdDt);
            return createdDt;
        } catch (Exception e) {
            System.debug('Error parsing Zendesk date: ' + e.getMessage());
            return Datetime.now(); // fallback
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch finished.');
        System.debug('Total processed cases: ' + processedCaseIds.size());
        System.debug('Failed cases to retry next batch: ' + failedCaseIds.size());
    }

    // Fetch comments from Zendesk
    private List<Object> fetchComments(String ticketId) {
        try {
            String query = EncodingUtil.urlEncode('include_inline_images=false&include=users', 'UTF-8');
            String url = 'https://' + ZENDESK_SUBDOMAIN + 
                        '.zendesk.com/api/v2/tickets/' + ticketId + '/comments.json?' + query;

            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('GET');
            req.setHeader('Authorization', getAuthHeader());
            req.setHeader('Content-Type', 'application/json');

            Http http = new Http();
            HttpResponse res = http.send(req);
            calloutCount++;

            if (res.getStatusCode() == 200) {
                Map<String,Object> result = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
                return (List<Object>) result.get('comments');
            } else {
                System.debug('API error: ' + res.getBody());
                return null;
            }
        } catch (Exception e) {
            System.debug('Error fetching comments: ' + e.getMessage());
            return null;
        }
    }

    // Bulk DML utility
    private void updateData(Map<Id, Boolean> caseSuccessMap, 
                            List<CaseComment> allComments,
                            Map<Id, Case> casesById) {
        // Bulk insert all comments (only public ones go here)
        if (!allComments.isEmpty()) {
            Database.SaveResult[] results = Database.insert(allComments, false);
            for (Integer i = 0; i < results.size(); i++) {
                if (!results[i].isSuccess()) {
                    Id failedCaseId = allComments[i].ParentId;
                    caseSuccessMap.put(failedCaseId, false);
                    System.debug('Failed comment for case ' + failedCaseId + ': ' + results[i].getErrors()[0].getMessage());
                }
            }
        }

        // Collect cases (public-only, private-only, or both)
        List<Case> casesToUpdate = new List<Case>();
        for (Id cid : casesById.keySet()) {
            if (caseSuccessMap.containsKey(cid) && !caseSuccessMap.get(cid)) {
                failedCaseIds.add(cid);
            } else {
                Case c = casesById.get(cid);
                if (c.Status == 'Closed') {
                    c.Migrated_from_Zendesk__c = true;
                }
                casesToUpdate.add(c);
                processedCaseIds.add(cid);
            }
        }

        if (!casesToUpdate.isEmpty()) {
            Database.update(casesToUpdate, false);
        }
    }

    private static String getAuthHeader() {
        String authString = ZENDESK_EMAIL + '/token:' + ZENDESK_API_TOKEN;
        return 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(authString));
    }

    // Schedulable
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new ZendeskCommentBatch(), 5);
    }
}