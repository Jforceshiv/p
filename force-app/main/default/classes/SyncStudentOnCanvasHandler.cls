/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 24-02-2026
 * @last modified by  : @BK
**/
public without sharing class SyncStudentOnCanvasHandler {

    public static void syncStudentOnCanvas(Set<Id> accountIds) {

        System.debug('Canvas Sync Started');

        // Fetch all eligible opportunities
        List<Opportunity> oppList = [
            SELECT Id,
                   AccountId,
                   Is_Re_Registered__c,
                   Student_Synced__c,
                   Account.LMS_Password__c,
                   Account.Application_Confirmation_Number__c,
                   Account.Admission_Status__c,
                   School__r.Canvas_Url__c,
                   School__r.Sync_with_Canvas_LMS__c
            FROM Opportunity
            WHERE AccountId IN :accountIds
              AND StageName = 'Closed Won'
              AND Account.Admission_Status__c = 'Confirmed'
              AND Student_Synced__c = false
              AND Account.Application_Confirmation_Number__c != null
              AND School__r.Sync_with_Canvas_LMS__c = true
              AND School__r.Canvas_Url__c != null
        ];

        if (oppList.isEmpty()) {
            return;
        }

        // Group requests by Canvas URL
        Map<String, List<RequestWrapper>> canvasUrlVsRequests = new Map<String, List<RequestWrapper>>();

        for (Opportunity opp : oppList) {
            String canvasUrl = opp.School__r.Canvas_Url__c;

            if (!canvasUrlVsRequests.containsKey(canvasUrl)) {
                canvasUrlVsRequests.put(canvasUrl, new List<RequestWrapper>());
            }

            String password = opp.Is_Re_Registered__c ? null : opp.Account.LMS_Password__c;
            canvasUrlVsRequests.get(canvasUrl).add(
                new RequestWrapper(opp.Id, password)
            );
        }

        // Make one callout per Canvas URL
        for (String canvasUrl : canvasUrlVsRequests.keySet()) {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(canvasUrl + '/enrollment/admin/syncStudentFromSalesforce');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');
            req.setTimeout(120000);

            List<RequestWrapper> reqList = canvasUrlVsRequests.get(canvasUrl);
            req.setBody(JSON.serialize(reqList));

            callCanvasAPI(req, reqList);
        }
    }

    /* ================= CALLOUT HANDLER ================= */

    private static void callCanvasAPI(HttpRequest req, List<RequestWrapper> reqList) {
        Http http = new Http();
        HttpResponse resp;

        try {
            resp = http.send(req);
            System.debug('Canvas Response: ' + resp.getBody());

            if (resp.getStatusCode() == 200) {
                handleApiResponseSuccess(resp, req);
            } else {
                handleApiResponseFailure(resp, reqList, req);
            }

        } catch (Exception e) {
            handleException(e);
        }
    }

    /* ================= SUCCESS HANDLING ================= */

    private static void handleApiResponseSuccess(HttpResponse resp, HttpRequest req) {

        Map<String, Object> responseMap =
            (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());

        List<API_Request__c> apiLogs = new List<API_Request__c>();

        if (responseMap.containsKey('studentErrorList')) {
            for (Object err : (List<Object>) responseMap.get('studentErrorList')) {
                apiLogs.add(createApiRequest(
                    (Map<String, Object>) err, req.getBody(), false
                ));
            }
        }

        if (responseMap.containsKey('studentSuccessList')) {
            for (Object success : (List<Object>) responseMap.get('studentSuccessList')) {
                apiLogs.add(createApiRequest(
                    (Map<String, Object>) success, req.getBody(), true
                ));
            }
        }

        if (!apiLogs.isEmpty()) {
            insert apiLogs;
            updateAccounts(apiLogs);
        }
    }

    /* ================= FAILURE HANDLING ================= */

    private static void handleApiResponseFailure(
        HttpResponse resp,
        List<RequestWrapper> reqList,
        HttpRequest req
    ) {
        List<API_Request__c> logs = new List<API_Request__c>();

        for (RequestWrapper rw : reqList) {
            logs.add(new API_Request__c(
                Opportunity__c = rw.opportunityId,
                Request__c = req.getBody(),
                Response__c = resp.getBody(),
                API_Name__c = 'Canvas Sync',
                Success__c = false,
                Type_of_Request__c = 'Canvas'
            ));
        }

        if (!logs.isEmpty()) {
            insert logs;
        }
    }

    /* ================= UPDATE ACCOUNT ================= */

    private static void updateAccounts(List<API_Request__c> apiLogs) {

        Set<Id> oppIds = new Set<Id>();
        for (API_Request__c log : apiLogs) {
            if (log.Success__c && log.Opportunity__c != null) {
                oppIds.add(log.Opportunity__c);
            }
        }

        if (oppIds.isEmpty()) {
            return;
        }

        List<Opportunity> opps = [
            SELECT Id, AccountId
            FROM Opportunity
            WHERE Id IN :oppIds
              AND Is_Re_Registered__c = false
        ];

        List<Account> accs = new List<Account>();
        for (Opportunity o : opps) {
            accs.add(new Account(
                Id = o.AccountId,
                Send_Welcome_mail_to_Student__c = true
            ));
        }

        if (!accs.isEmpty()) {
            update accs;
        }
    }

    /* ================= HELPERS ================= */

    private static API_Request__c createApiRequest(
        Map<String, Object> data,
        String requestBody,
        Boolean success
    ) {
        return new API_Request__c(
            Opportunity__c = (String) data.get('opportunityId'),
            Account__c = (String) data.get('accountId'),
            Request__c = requestBody,
            Response__c = JSON.serialize(data),
            API_Name__c = 'Canvas Sync',
            Success__c = success,
            Type_of_Request__c = 'Canvas'
        );
    }

    private static void handleException(Exception e) {
        System.debug('Exception: ' + e.getMessage());
        System.debug('Line: ' + e.getLineNumber());
    }

    /* ================= WRAPPER ================= */

    private class RequestWrapper {
        public String opportunityId;
        public String password;

        public RequestWrapper(String opportunityId, String password) {
            this.opportunityId = opportunityId;
            this.password = password;
        }
    }

    /* ================= QUEUEABLE ================= */

    public static void calloutCanvasWebService(Set<Id> accountIds) {
        System.enqueueJob(new CallQueueableForSyncStudentOnCanvas(accountIds));
    }

    public class CallQueueableForSyncStudentOnCanvas
        implements Queueable, Database.AllowsCallouts {

        Set<Id> accountIds;

        public CallQueueableForSyncStudentOnCanvas(Set<Id> accountIds) {
            this.accountIds = accountIds;
        }

        public void execute(QueueableContext qc) {
            syncStudentOnCanvas(accountIds);
        }
    }
}