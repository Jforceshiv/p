/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-07-2025
 * @last modified by  : @BK
**/
public without sharing class DuplicateSearchController {

    @AuraEnabled(cacheable=true)
    public static List<SearchResultWrapper> searchRecords(String searchText) {
        String soslQuery = 'FIND \'' + String.escapeSingleQuotes(searchText) + '\' IN ALL FIELDS RETURNING ' +
                            'Lead(Id,Name,Program__r.Name,Regional_Sales__c,Service_Provider__r.RecordType.Name WHERE ' +
                            'IsConverted = false ' +
                            'AND (Email = \'' + String.escapeSingleQuotes(searchText) + '\' ' +
                            'OR MobilePhone = \'' + String.escapeSingleQuotes(searchText) + '\')), ' +

                            'Account(Id,Name,Program__r.Name,Regional_Sales__c,Service_Provider__r.RecordType.Name WHERE ' +
                            'PersonEmail = \'' + String.escapeSingleQuotes(searchText) + '\' ' +
                            'OR PersonMobilePhone = \'' + String.escapeSingleQuotes(searchText) + '\')';

        List<List<SObject>> searchResults = Search.query(soslQuery);
        System.debug('Search results ::::'+searchResults);

        List<SearchResultWrapper> allResults = new List<SearchResultWrapper>();

        // Process the search results
        for (List<SObject> result : searchResults) {
            for (SObject sObj : result) {
                allResults.add(new SearchResultWrapper(sObj.Id, String.valueOf(sObj.getSObjectType()), sObj));
            }
        }

        System.debug('allResults ::: ' + allResults);
        return allResults;
    }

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
}