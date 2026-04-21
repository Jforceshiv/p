/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 05-12-2025
 * @last modified by  : @BK
**/
public without sharing class CategorySubCategoryMappingService {
    public static Map<String, RecordType_Category_SubCategory_Map__mdt> getConfigMap() {

        Map<String, RecordType_Category_SubCategory_Map__mdt> result = new Map<String, RecordType_Category_SubCategory_Map__mdt>();

        for(RecordType_Category_SubCategory_Map__mdt cfg : [
            SELECT Category__r.MasterLabel, SubCategory__r.Full_Sub_Category_Name__c, Base_Weight__c, RecordType__c 
            FROM RecordType_Category_SubCategory_Map__mdt
        ]) {
            String key = cfg.RecordType__c + '|' + cfg.Category__r.MasterLabel + '|' + cfg.SubCategory__r.Full_Sub_Category_Name__c;
            result.put(key, cfg);
        }
        return result;
    }
}