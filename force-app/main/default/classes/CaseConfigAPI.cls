/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-09-2025
 * @last modified by  : @BK
**/
@RestResource(urlMapping='/getCaseConfig/*')
global without sharing class CaseConfigAPI {

    @HttpPost
    global static void getCaseConfig() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        String requestBody = req.requestBody.toString();
        Map<String, Object> input = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
        String recordTypeParam = (String) input.get('recordTypeName');

        if (String.isBlank(recordTypeParam)) {
            setErrorResponse(res, 400, 'Missing RecordType parameter');
            return;
        }

        List<RecordType_Category_Config__mdt> categoryConfigs = fetchCategoryConfigs(recordTypeParam);
        Set<String> categoryIds = extractCategoryIds(categoryConfigs);
        Map<String, List<String>> categoryToSubCats = fetchCategoryToSubCats(recordTypeParam, categoryIds);
        Map<String, List<Category_Escalation_Config__mdt>> categoryToEscalations = fetchCategoryToEscalations(recordTypeParam, categoryIds);

        Map<String, Object> categoriesMap = buildCategoriesMap(categoryConfigs, categoryToSubCats, categoryToEscalations);

        Map<String, Object> responseMap = new Map<String, Object>();
        responseMap.put('categories', categoriesMap);

        res.statusCode = 200;
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serializePretty(responseMap));
    }

    private static void setErrorResponse(RestResponse res, Integer statusCode, String message) {
        res.statusCode = statusCode;
        res.responseBody = Blob.valueOf(message);
    }

    private static List<RecordType_Category_Config__mdt> fetchCategoryConfigs(String recordTypeParam) {
        return [
            SELECT Id, Category__c, TAT_Unit__c, TAT_Value__c, Category__r.MasterLabel,
                   Reopen_Window_Days__c, Max_Escalation_Level__c,
                   Is_Weekend_Skip__c, Is_One_Day_Weekend__c
            FROM RecordType_Category_Config__mdt
            WHERE RecordType__c = :recordTypeParam
        ];
    }

    private static Set<String> extractCategoryIds(List<RecordType_Category_Config__mdt> categoryConfigs) {
        Set<String> categoryIds = new Set<String>();
        for (RecordType_Category_Config__mdt catConfig : categoryConfigs) {
            if (catConfig.Category__c != null) {
                categoryIds.add(catConfig.Category__c);
            }
        }
        return categoryIds;
    }

    private static Map<String, List<String>> fetchCategoryToSubCats(String recordTypeParam, Set<String> categoryIds) {
        Map<String, List<String>> categoryToSubCats = new Map<String, List<String>>();
        if (!categoryIds.isEmpty()) {
            List<RecordType_Category_SubCategory_Map__mdt> subCatMaps = [
                SELECT Category__c, SubCategory__r.Full_Sub_Category_Name__c
                FROM RecordType_Category_SubCategory_Map__mdt
                WHERE RecordType__c = :recordTypeParam
                AND Category__c IN :categoryIds
            ];
            for (RecordType_Category_SubCategory_Map__mdt subMap : subCatMaps) {
                if (!categoryToSubCats.containsKey(subMap.Category__c)) {
                    categoryToSubCats.put(subMap.Category__c, new List<String>());
                }
                categoryToSubCats.get(subMap.Category__c).add(subMap.SubCategory__r.Full_Sub_Category_Name__c);
            }
        }
        return categoryToSubCats;
    }

    private static Map<String, List<Category_Escalation_Config__mdt>> fetchCategoryToEscalations(String recordTypeParam, Set<String> categoryIds) {
        Map<String, List<Category_Escalation_Config__mdt>> categoryToEscalations = new Map<String, List<Category_Escalation_Config__mdt>>();
        if (!categoryIds.isEmpty()) {
            List<Category_Escalation_Config__mdt> escConfigs = [
                SELECT Category__c, Escalation_Level__c, Expected_Close_Unit__c, Expected_Close_Value__c
                FROM Category_Escalation_Config__mdt
                WHERE RecordType__c = :recordTypeParam
                AND Category__c IN :categoryIds
                ORDER BY Escalation_Level__c
            ];
            for (Category_Escalation_Config__mdt escConfig : escConfigs) {
                if (!categoryToEscalations.containsKey(escConfig.Category__c)) {
                    categoryToEscalations.put(escConfig.Category__c, new List<Category_Escalation_Config__mdt>());
                }
                categoryToEscalations.get(escConfig.Category__c).add(escConfig);
            }
        }
        return categoryToEscalations;
    }

    private static Map<String, Object> buildCategoriesMap(
        List<RecordType_Category_Config__mdt> categoryConfigs,
        Map<String, List<String>> categoryToSubCats,
        Map<String, List<Category_Escalation_Config__mdt>> categoryToEscalations
    ) {
        Map<String, Object> categoriesMap = new Map<String, Object>();
        for (RecordType_Category_Config__mdt catConfig : categoryConfigs) {
            Map<String, Object> categoryDetail = new Map<String, Object>();
            categoryDetail.put('unit', catConfig.TAT_Unit__c);
            categoryDetail.put('TAT', convertToInteger(catConfig.TAT_Value__c));
            categoryDetail.put('reopenWindowInDays', convertToInteger(catConfig.Reopen_Window_Days__c));
            categoryDetail.put('maxEscalationLevel', convertToInteger(catConfig.Max_Escalation_Level__c));
            categoryDetail.put('isWeekendSkip', catConfig.Is_Weekend_Skip__c);
            categoryDetail.put('isOneDayWeekend', catConfig.Is_One_Day_Weekend__c);

            // Subcategories
            List<String> subCatNames = categoryToSubCats.containsKey(catConfig.Category__c)
                ? categoryToSubCats.get(catConfig.Category__c)
                : new List<String>();
            categoryDetail.put('subCategory', subCatNames);

            // Escalation Levels
            Map<String, Object> escalationLevelsMap = new Map<String, Object>();
            if (categoryToEscalations.containsKey(catConfig.Category__c)) {
                for (Category_Escalation_Config__mdt escConfig : categoryToEscalations.get(catConfig.Category__c)) {
                    Map<String, Object> expectedCloseMap = new Map<String, Object>();
                    expectedCloseMap.put('unit', escConfig.Expected_Close_Unit__c);
                    expectedCloseMap.put('TAT', convertToInteger(escConfig.Expected_Close_Value__c));

                    Map<String, Object> escalationDetail = new Map<String, Object>();
                    escalationDetail.put('expectedCloseDateTAT', expectedCloseMap);

                    escalationLevelsMap.put(String.valueOf(convertToInteger(escConfig.Escalation_Level__c)), escalationDetail);
                }
            }
            categoryDetail.put('escalationLevels', escalationLevelsMap);

            // Add category to main map
            categoriesMap.put(catConfig.Category__r.MasterLabel, categoryDetail);
        }
        return categoriesMap;
    }

    private static Integer convertToInteger(Decimal value) {
        try {
            return Integer.valueOf(value);
        } catch (Exception e) {
            return null;
        }
    }
}