/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 05-01-2025
 * @last modified by  : Suyog Deshmukh
**/
global without sharing  class GetLoanDetailsService {
    webservice static String getLoanDetails(String programName){ 
        List<Tenure__c> lst = [
            SELECT Id ,Tenure__c, Interest_Rate__c, Program__c, Loan_Type__c,IsActive__c, Product__c, key__c
            FROM Tenure__c 
            WHERE Program__r.Name = :programName And IsActive__c=true ORDER By Tenure__c ASC  
        ];
        
        Map<String,Map<String, Tenure__c>> mapofValues = new Map<String, Map<String, Tenure__c>>();
        String jsonMap = '';
        System.debug('lst ===>' + lst);
        
        if (lst.size() > 0) {
            for (Tenure__c objTenures : lst) { 
                Map<String, Tenure__c> mapSS = 
                    mapofValues.size() > 0 && mapofValues.containsKey(programName) 
                    ? mapofValues.get(programName) 
                    : new Map<String, Tenure__c>();
                
                // Create key for map
                String keys = objTenures.key__c  +'_'+String.valueOf(objTenures.Tenure__c);

                System.debug('keys--->' + keys);
                mapSS.put(keys, objTenures);
                mapofValues.put(programName, mapSS);
            }
            
            System.debug('mapofValues ===>' + mapofValues.size());
            System.debug('JSON ===>');
            jsonMap = JSON.serialize(mapofValues);
            System.debug(jsonMap);
        }
              
        return jsonMap;
    }
}