/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-08-2025
 * @last modified by  : @BK
**/
@RestResource(urlMapping='/case/reopen-reasons')
global without sharing class CaseReopenReasonPicklistAPI {

    @HttpGet
    global static List<String> getReopenReasons() {
        List<String> picklistValues = new List<String>();

        // Describe the Case object
        Schema.DescribeSObjectResult caseDescribe = Case.SObjectType.getDescribe();

        // Describe the picklist field
        Schema.DescribeFieldResult fieldResult = 
            caseDescribe.fields.getMap().get('Reason_for_Re_Opening_Case__c').getDescribe();

        // Fetch picklist values
        if (fieldResult.getType() == Schema.DisplayType.Picklist) {
            for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                picklistValues.add(entry.getLabel()); // Use getValue() if API values are needed
            }
        }

        return picklistValues;
    }
}