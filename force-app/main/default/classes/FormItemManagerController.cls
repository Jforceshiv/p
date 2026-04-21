/**
 * @description       : Controller for managing Form Items and Options with PMD best practices.
 * @author            : @BK
 * @group             : 
 * @last modified on  : 28-03-2026
 * @last modified by  : @BK
**/
public with sharing class FormItemManagerController {

    // ─── Data Wrappers ────────────────────────────────────────────────────────

    public class FormItemWrapper {
        @AuraEnabled public String itemId { get; set; }
        @AuraEnabled public String formId { get; set; }
        @AuraEnabled public Integer displayOrder { get; set; }
        @AuraEnabled public Boolean isRequired { get; set; }
        @AuraEnabled public String itemType { get; set; }
        @AuraEnabled public Integer marks { get; set; }
        @AuraEnabled public Integer maxRating { get; set; }
        @AuraEnabled public String questionText { get; set; }
        @AuraEnabled public List<FormItemOptionWrapper> options { get; set; }
    }

    public class FormItemOptionWrapper {
        @AuraEnabled public String optionId { get; set; }
        @AuraEnabled public String formItemId { get; set; }
        @AuraEnabled public Boolean isCorrect { get; set; }
        @AuraEnabled public String optionText { get; set; }
        @AuraEnabled public Integer displayOrder { get; set; }
    }

    public class SaveResult {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public String errorMessage { get; set; }

        public SaveResult(Boolean success, String errorMessage) {
            this.success = success;
            this.errorMessage = errorMessage;
        }
    }

    // ─── Get Form Header ──────────────────────────────────────────────────────

    @AuraEnabled(cacheable=true)
    public static FRM_Form__c getFormHeader(Id formId) {
        // PMD: Use list or limit 1 to avoid QueryException; ensure ID is used in filter
        List<FRM_Form__c> forms = [
            SELECT Id, Name__c, Type__c, Status__c, Is_Scored__c,
                   Passing_Score__c, Allow_Multiple_Submissions__c
            FROM FRM_Form__c
            WHERE Id = :formId
            WITH USER_MODE
            LIMIT 1
        ];
        return forms.isEmpty() ? null : forms[0];
    }

    // ─── Get Form Items + Options ─────────────────────────────────────────────

    @AuraEnabled(cacheable=true)
    public static List<FormItemWrapper> getFormItems(Id formId) {
        // PMD: Added WITH USER_MODE for FLS/CRUD security
        List<FRM_Form_Item__c> items = [
            SELECT Id, Form__c, Display_Order__c, Is_Required__c,
                   Item_Type__c, Marks__c, Max_Rating__c, Question_Text__c,
                   (SELECT Id, Form_Item__c, Is_Correct__c, Option_Text__c, Display_Order__c
                    FROM FRM_Form_Item_Options__r
                    ORDER BY Display_Order__c ASC NULLS LAST)
            FROM FRM_Form_Item__c
            WHERE Form__c = :formId
            WITH USER_MODE
            ORDER BY Display_Order__c ASC NULLS LAST
        ];

        List<FormItemWrapper> result = new List<FormItemWrapper>();
        for (FRM_Form_Item__c item : items) {
            result.add(mapToWrapper(item));
        }
        return result;
    }

    // ─── Save All ─────────────────────────────────────────────────────────────

    @AuraEnabled
    public static SaveResult saveAll(
        Id formId,
        List<FormItemWrapper> items,
        List<String> deletedItemIds,
        List<String> deletedOptionIds
    ) {
        Savepoint sp = Database.setSavepoint();
        try {
            // 1. Delete removed records (Simplified SOQL)
            handleDeletions(deletedItemIds, deletedOptionIds);

            // 2. Map and Upsert Items
            List<FRM_Form_Item__c> itemSObjects = prepareItems(items, formId);
            if (!itemSObjects.isEmpty()) {
                upsert as user itemSObjects; 
            }

            // 3. Map and Upsert Options
            List<FRM_Form_Item_Option__c> optSObjects = prepareOptions(items, itemSObjects);
            if (!optSObjects.isEmpty()) {
                upsert as user optSObjects;
            }

            return new SaveResult(true, null);
        } catch (Exception e) {
            Database.rollback(sp);
            // PMD: Avoid throwing raw exceptions; log or return meaningful message
            return new SaveResult(false, e.getMessage());
        }
    }

    // ─── Private Helper Methods (Clean Code / Refactoring) ────────────────────

    private static FormItemWrapper mapToWrapper(FRM_Form_Item__c item) {
        FormItemWrapper w = new FormItemWrapper();
        w.itemId       = item.Id;
        w.formId       = item.Form__c;
        w.displayOrder = item.Display_Order__c != null ? Integer.valueOf(item.Display_Order__c) : null;
        w.isRequired   = item.Is_Required__c;
        w.itemType     = item.Item_Type__c;
        w.marks        = item.Marks__c != null ? Integer.valueOf(item.Marks__c) : null;
        w.maxRating    = item.Max_Rating__c != null ? Integer.valueOf(item.Max_Rating__c) : null;
        w.questionText = item.Question_Text__c;
        w.options      = new List<FormItemOptionWrapper>();

        for (FRM_Form_Item_Option__c opt : item.FRM_Form_Item_Options__r) {
            FormItemOptionWrapper ow = new FormItemOptionWrapper();
            ow.optionId     = opt.Id;
            ow.formItemId   = opt.Form_Item__c;
            ow.isCorrect    = opt.Is_Correct__c;
            ow.optionText   = opt.Option_Text__c;
            ow.displayOrder = opt.Display_Order__c != null ? Integer.valueOf(opt.Display_Order__c) : null;
            w.options.add(ow);
        }
        return w;
    }

    private static void handleDeletions(List<String> itemIds, List<String> optionIds) {
        if (optionIds != null && !optionIds.isEmpty()) {
            delete as user [SELECT Id FROM FRM_Form_Item_Option__c WHERE Id IN :optionIds];
        }
        if (itemIds != null && !itemIds.isEmpty()) {
            delete as user [SELECT Id FROM FRM_Form_Item__c WHERE Id IN :itemIds];
        }
    }

    private static List<FRM_Form_Item__c> prepareItems(List<FormItemWrapper> wrappers, Id formId) {
        List<FRM_Form_Item__c> sObjs = new List<FRM_Form_Item__c>();
        for (FormItemWrapper w : wrappers) {
            System.debug('===============>w');
            System.debug(w);
            FRM_Form_Item__c sObj = new FRM_Form_Item__c();
            if (String.isNotBlank(w.itemId) && !w.itemId.startsWith('new_')) {
                sObj.Id = w.itemId;
            } else {
                sObj.Form__c = formId;
            }
            sObj.Display_Order__c = w.displayOrder;
            sObj.Is_Required__c   = w.isRequired == true;
            sObj.Item_Type__c     = w.itemType;
            sObj.Marks__c         = w.marks;
            sObj.Max_Rating__c    = w.maxRating;
            sObj.Question_Text__c = w.questionText;
            sObjs.add(sObj);
        }
        return sObjs;
    }

    private static List<FRM_Form_Item_Option__c> prepareOptions(List<FormItemWrapper> wrappers, List<FRM_Form_Item__c> savedItems) {
        List<FRM_Form_Item_Option__c> optSObjects = new List<FRM_Form_Item_Option__c>();
        for (Integer i = 0; i < wrappers.size(); i++) {
            FormItemWrapper w = wrappers[i];
            if (w.options == null) { continue; }
            
            Id realItemId = savedItems[i].Id;
            for (FormItemOptionWrapper ow : w.options) {
                FRM_Form_Item_Option__c opt = new FRM_Form_Item_Option__c();
                if (String.isNotBlank(ow.optionId) && !ow.optionId.startsWith('new_')) {
                    opt.Id = ow.optionId;
                } else {
                    opt.Form_Item__c = realItemId;
                }
                opt.Is_Correct__c    = ow.isCorrect == true;
                opt.Option_Text__c   = ow.optionText;
                opt.Display_Order__c = ow.displayOrder;
                optSObjects.add(opt);
            }
        }
        return optSObjects;
    }
}