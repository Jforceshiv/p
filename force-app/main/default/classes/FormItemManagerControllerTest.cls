/**
 * @description       : Test class for FormItemManagerController
 * @author            : @BK
 * @group             : 
 * @last modified on  : 28-03-2026
 * @last modified by  : @BK
**/
@isTest
private class FormItemManagerControllerTest {

    @testSetup
    static void setup() {
        // Create a Form Header
        FRM_Form__c form = new FRM_Form__c(
            Name__c = 'Test Security Form',
            Type__c = 'Quiz',
            Status__c = 'Draft'
        );
        insert form;

        // Create a Form Item
        FRM_Form_Item__c item = new FRM_Form_Item__c(
            Form__c = form.Id,
            Question_Text__c = 'Initial Question',
            Item_Type__c = 'Text',
            Display_Order__c = 1
        );
        insert item;

        // Create an Option
        FRM_Form_Item_Option__c opt = new FRM_Form_Item_Option__c(
            Form_Item__c = item.Id,
            Option_Text__c = 'Initial Option',
            Display_Order__c = 1,
            Is_Correct__c = true
        );
        insert opt;
    }

    @isTest
    static void testGetFormHeaderAndItems() {
        FRM_Form__c form = [SELECT Id FROM FRM_Form__c LIMIT 1];

        Test.startTest();
        FRM_Form__c header = FormItemManagerController.getFormHeader(form.Id);
        List<FormItemManagerController.FormItemWrapper> items = FormItemManagerController.getFormItems(form.Id);
        Test.stopTest();

        Assert.areNotEqual(null, header, 'Header should be retrieved');
        Assert.areEqual(1, items.size(), 'Should have one item');
        Assert.areEqual(1, items[0].options.size(), 'Item should have one option');
    }

    @isTest
    static void testSaveAllComplexOperation() {
        FRM_Form__c form = [SELECT Id FROM FRM_Form__c LIMIT 1];
        FRM_Form_Item__c existingItem = [SELECT Id FROM FRM_Form_Item__c LIMIT 1];
        FRM_Form_Item_Option__c existingOpt = [SELECT Id FROM FRM_Form_Item_Option__c LIMIT 1];

        // 1. Prepare Wrappers for Upsert
        FormItemManagerController.FormItemWrapper itemWrap = new FormItemManagerController.FormItemWrapper();
        itemWrap.itemId = existingItem.Id; // Update existing
        itemWrap.questionText = 'Updated Question';
        itemWrap.displayOrder = 1;
        itemWrap.itemType = 'Radio';
        itemWrap.isRequired = true;
        itemWrap.marks = 1;
        
        // Add a new option to existing item
        FormItemManagerController.FormItemOptionWrapper newOpt = new FormItemManagerController.FormItemOptionWrapper();
        newOpt.optionId = 'new_123';
        newOpt.optionText = 'Brand New Option';
        newOpt.displayOrder = 1;
        newOpt.isCorrect = true;
        
        itemWrap.options = new List<FormItemManagerController.FormItemOptionWrapper>{newOpt};

        List<FormItemManagerController.FormItemWrapper> itemsToSave = 
            new List<FormItemManagerController.FormItemWrapper>{itemWrap};

        // 2. Execute Save (Delete the old option, update the item, add new option)
        Test.startTest();
        FormItemManagerController.SaveResult result = FormItemManagerController.saveAll(
            form.Id, 
            itemsToSave, 
            new List<String>(), 
            new List<String>{existingOpt.Id}
        );
        Test.stopTest();

        // 3. Validation
        Assert.isTrue(result.success, 'Save should be successful: ' + result.errorMessage);
        
        FRM_Form_Item__c updatedItem = [SELECT Question_Text__c FROM FRM_Form_Item__c WHERE Id = :existingItem.Id];
        Assert.areEqual('Updated Question', updatedItem.Question_Text__c, 'Question should be updated');

        List<FRM_Form_Item_Option__c> currentOpts = [SELECT Id FROM FRM_Form_Item_Option__c WHERE Form_Item__c = :existingItem.Id];
        Assert.areEqual(1, currentOpts.size(), 'Old option should be deleted, new one should exist');
    }

    @isTest
    static void testSaveAllFailureRollback() {
        FRM_Form__c form = [SELECT Id FROM FRM_Form__c LIMIT 1];
        
        // Create an invalid wrapper (missing required field Item_Type__c if enforced by DB)
        // Or force an error by passing an invalid ID
        FormItemManagerController.FormItemWrapper badWrap = new FormItemManagerController.FormItemWrapper();
        badWrap.itemId = form.Id; // This will fail because you can't upsert a Form ID into a Form Item record

        Test.startTest();
        FormItemManagerController.SaveResult result = FormItemManagerController.saveAll(
            form.Id, 
            new List<FormItemManagerController.FormItemWrapper>{badWrap}, 
            null, 
            null
        );
        Test.stopTest();

        Assert.isFalse(result.success, 'Should have failed due to ID type mismatch');
        Assert.isNotNull(result.errorMessage, 'Error message should be populated');
    }
}