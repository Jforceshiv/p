/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-02-2026
 * @last modified by  : @BK
**/
public with sharing class QuickSearchController {

    // Constants
    private static final String INTERNAL_NETWORK_VIT = 'VIT University';
    private static final String INTERNAL_NETWORK_BU = 'Bennett University';
    private static final String INTERNAL_NETWORK_SERVICE_PROVIDER = 'Service Provider Community Portal';
    private static final Integer SEARCH_LIMIT = 50;

    /**
     * Entry point
     */
    @AuraEnabled
    public static List<RecordAccessWrapper> searchRecords(String searchText) {

        if (String.isBlank(searchText)) {
            return new List<RecordAccessWrapper>();
        }

        try {
            Boolean isCommunityUser = isUserInCommunity();
            
            if (isCommunityUser) {
                // Community users → SOQL (reliable with sharing)
                return searchUsingSOQL(searchText);
            } else {
                // Internal users → SOSL
                return searchUsingSOSL(searchText);
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in searchRecords: ' + e.getMessage());
            return new List<RecordAccessWrapper>();
        }
    }

    /**
     * Determines if current user is in a community
     */
    private static Boolean isUserInCommunity() {
        Id currentNetworkId = Network.getNetworkId();
        if (currentNetworkId == null) {
            return false;
        }

        try {
            List<Network> n = [
                SELECT Name
                FROM Network
                WHERE Id = :currentNetworkId
                LIMIT 1
            ];
            return n.isEmpty() || (n[0].Name != INTERNAL_NETWORK_VIT && n[0].Name != INTERNAL_NETWORK_SERVICE_PROVIDER);
        } catch (QueryException e) {
            System.debug(LoggingLevel.WARN, 'Network query failed: ' + e.getMessage());
            return true; // Treat as community user if network lookup fails
        }
    }

    /**
     * SOSL path (Internal Users)
     */
    private static List<RecordAccessWrapper> searchUsingSOSL(String searchText) {

        String escapedText = String.escapeSingleQuotes(searchText);
        String wildcardText = '%' + escapedText + '%';

        // Build SOSL query with better maintainability
        String soslQuery = buildSOSLQuery(escapedText, wildcardText);

        try {
            List<List<SObject>> searchResults = Search.query(soslQuery);
            return buildResponse(searchResults);
        } catch (SearchException e) {
            System.debug(LoggingLevel.ERROR, 'SOSL query failed: ' + e.getMessage());
            return new List<RecordAccessWrapper>();
        }
    }

    /**
     * Builds the SOSL query string
     */
    private static String buildSOSLQuery(String escapedText, String wildcardText) {
        return 'FIND \'' + escapedText + '\' IN ALL FIELDS RETURNING ' +
            'Lead(Id,Name,Email,Reference_Number__c,MobilePhone,Program__r.Name WHERE ' +
            'Name LIKE \'' + wildcardText + '\' ' +
            'OR Email LIKE \'' + wildcardText + '\' ' +
            'OR Reference_Number__c LIKE \'' + wildcardText + '\' ' +
            'OR MobilePhone LIKE \'' + wildcardText + '\'), ' +
            'Account(Id,Name,PersonEmail,Reference_Number__c,PersonMobilePhone,Program__r.Name WHERE ' +
            'Name LIKE \'' + wildcardText + '\' ' +
            'OR PersonEmail LIKE \'' + wildcardText + '\' ' +
            'OR Reference_Number__c LIKE \'' + wildcardText + '\' ' +
            'OR Application_Confirmation_Number__c LIKE \'' + wildcardText + '\' ' +
            'OR VITOL_Application_Number__c LIKE \'' + wildcardText + '\' ' +
            'OR VIT_Registration_Number__c LIKE \'' + wildcardText + '\' ' +
            'OR PersonMobilePhone LIKE \'' + wildcardText + '\'), ' +
            'Instant_Lead__c(Id,First_Name__c,Last_Name__c,Email__c,Mobile_Number__c,Batch__r.Program__r.Name WHERE ' +
            'First_Name__c LIKE \'' + wildcardText + '\' ' +
            'OR Last_Name__c LIKE \'' + wildcardText + '\' ' +
            'OR Email__c LIKE \'' + wildcardText + '\' ' +
            'OR Mobile_Number__c LIKE \'' + wildcardText + '\')';
    }

    /**
     * SOQL path (Community Users)
     */
    public static List<RecordAccessWrapper> searchUsingSOQL(String searchText) {

        String likeText = '%' + String.escapeSingleQuotes(searchText) + '%';

        List<SearchResultWrapper> allResults = new List<SearchResultWrapper>();
        List<Id> recordIds = new List<Id>();

        try {
            // Lead
            for (Lead l : [
                SELECT Id, Name, Email, Reference_Number__c, MobilePhone, Program__r.Name
                FROM Lead
                WHERE Name LIKE :likeText
                   OR Email LIKE :likeText
                   OR Reference_Number__c LIKE :likeText
                   OR MobilePhone LIKE :likeText
                LIMIT :SEARCH_LIMIT
            ]) {
                allResults.add(new SearchResultWrapper(l.Id, 'Lead', l));
                recordIds.add(l.Id);
            }

            // Person Account
            for (Account a : [
                SELECT Id, Name, PersonEmail, Reference_Number__c,
                       PersonMobilePhone, Program__r.Name
                FROM Account
                WHERE IsPersonAccount = true AND (
                      Name LIKE :likeText
                   OR PersonEmail LIKE :likeText
                   OR Reference_Number__c LIKE :likeText
                   OR Application_Confirmation_Number__c LIKE :likeText
                   OR VITOL_Application_Number__c LIKE :likeText
                   OR VIT_Registration_Number__c LIKE :likeText
                   OR PersonMobilePhone LIKE :likeText
                )
                LIMIT :SEARCH_LIMIT
            ]) {
                allResults.add(new SearchResultWrapper(a.Id, 'Account', a));
                recordIds.add(a.Id);
            }

            // Instant Lead
            for (Instant_Lead__c il : [
                SELECT Id, First_Name__c, Last_Name__c,
                       Email__c, Mobile_Number__c,
                       Batch__r.Program__r.Name
                FROM Instant_Lead__c
                WHERE First_Name__c LIKE :likeText
                   OR Last_Name__c LIKE :likeText
                   OR Email__c LIKE :likeText
                   OR Mobile_Number__c LIKE :likeText
                LIMIT :SEARCH_LIMIT
            ]) {
                allResults.add(new SearchResultWrapper(il.Id, 'Instant_Lead__c', il));
                recordIds.add(il.Id);
            }
        } catch (QueryException e) {
            System.debug(LoggingLevel.ERROR, 'SOQL query failed: ' + e.getMessage());
            return new List<RecordAccessWrapper>();
        }

        return checkForRecordAccess(recordIds, allResults);
    }

    /**
     * Common result processing for SOSL queries
     */
    private static List<RecordAccessWrapper> buildResponse(List<List<SObject>> searchResults) {

        List<SearchResultWrapper> allResults = new List<SearchResultWrapper>();
        List<Id> recordIds = new List<Id>();

        for (List<SObject> resultSet : searchResults) {
            for (SObject sObj : resultSet) {
                allResults.add(
                    new SearchResultWrapper(
                        sObj.Id,
                        String.valueOf(sObj.getSObjectType()),
                        sObj
                    )
                );
                recordIds.add(sObj.Id);
            }
        }

        return checkForRecordAccess(recordIds, allResults);
    }

    /**
     * Access check - verifies user has read access to records
     */
    public static List<RecordAccessWrapper> checkForRecordAccess(
        List<Id> recordIds,
        List<SearchResultWrapper> allResults
    ) {

        List<RecordAccessWrapper> accessibleRecords = new List<RecordAccessWrapper>();

        if (recordIds.isEmpty()) {
            return accessibleRecords;
        }

        try {
            Map<Id, UserRecordAccess> accessMap = new Map<Id, UserRecordAccess>(
                [
                    SELECT RecordId
                    FROM UserRecordAccess
                    WHERE UserId = :UserInfo.getUserId()
                    AND HasReadAccess = true
                    AND RecordId IN :recordIds
                ]
            );

            for (SearchResultWrapper wrapper : allResults) {
                if (accessMap.containsKey(wrapper.recordId)) {
                    accessibleRecords.add(
                        new RecordAccessWrapper(wrapper.objectType, wrapper.record)
                    );
                }
            }
        } catch (QueryException e) {
            System.debug(LoggingLevel.ERROR, 'Access check query failed: ' + e.getMessage());
        }

        return accessibleRecords;
    }

    @AuraEnabled(cacheable=true)
    public static String getRelativeUrlBase() {
        Id currentNetworkId = Network.getNetworkId();
        if (currentNetworkId == null && !Test.isRunningTest()) {
            return '';
        }

        try {
            List<Network> networks = [
                SELECT UrlPathPrefix
                FROM Network
                WHERE Id = :currentNetworkId
                AND Name != :INTERNAL_NETWORK_VIT
                AND Name != :INTERNAL_NETWORK_BU
                LIMIT 1
            ];

            return networks.isEmpty() ? '' : '/' + networks[0].UrlPathPrefix;
        } catch (QueryException e) {
            System.debug(LoggingLevel.ERROR, 'Network UrlPathPrefix query failed: ' + e.getMessage());
            return '';
        }
    }

    /* Wrappers */

    public class SearchResultWrapper {
        @AuraEnabled public Id recordId;
        @AuraEnabled public String objectType;
        @AuraEnabled public SObject record;

        public SearchResultWrapper(Id recordId, String objectType, SObject record) {
            this.recordId = recordId;
            this.objectType = objectType;
            this.record = record;
        }
    }

    public class RecordAccessWrapper {
        @AuraEnabled public String objectType;
        @AuraEnabled public SObject record;

        public RecordAccessWrapper(String objectType, SObject record) {
            this.objectType = objectType;
            this.record = record;
        }
    }
}