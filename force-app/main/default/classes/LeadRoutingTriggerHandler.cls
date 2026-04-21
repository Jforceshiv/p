/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-02-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class LeadRoutingTriggerHandler {
    
    public void beforeInsertOrUpdate(list<Lead_Routing__c> triggerNew, Map<Id,Lead_Routing__c> triggerOldMap) {
        for(Lead_Routing__c objLeadRouting : triggerNew) {
            validateFieldMapping(objLeadRouting);
            validationPriority(objLeadRouting);
            validatePercentage(objLeadRouting);
        }
    }

    private void validatePercentage(Lead_Routing__c objLeadRouting){
        if(objLeadRouting.Percentage__c == null){
            return;
        }
        
        DateTime currentDateTime = System.now();
    
        List<Lead_Routing__c> lstLeadRoutings = [ SELECT Id, Program__c, Lead_Routing_Type__c, UTM_Source__c, UTM_Medium__c, UTM_Campaign__c, Agency__c, Cities__c, Percentage__c, States__c 
                                                    FROM Lead_Routing__c WHERE Program__c = :objLeadRouting.Program__c AND Lead_Routing_Type__c = :objLeadRouting.Lead_Routing_Type__c 
                                                    AND Start_Date_Time__c <= :currentDateTime AND End_Date_Time__c >= :currentDateTime ];
                                                    
        Decimal totalPercentage = 0;
    
        for(Lead_Routing__c leadRouting : lstLeadRoutings){
            if(leadRouting.Id == objLeadRouting.Id || leadRouting.Percentage__c == null){
                continue;
            }

            if(isSameRoutingBucket(objLeadRouting, leadRouting)){
                totalPercentage += leadRouting.Percentage__c;
            }
        }
    
        if(totalPercentage + objLeadRouting.Percentage__c > 100){
            objLeadRouting.addError('Total percentage for the same routing criteria cannot exceed 100%. Please adjust the percentage value.');
        }
    }

    private Boolean isSameRoutingBucket(Lead_Routing__c currentRec, Lead_Routing__c existingRec){
        Set<String> routingTypes = new Set<String>();
        if(String.isNotBlank(currentRec.Lead_Routing_Type__c)){
            routingTypes.addAll(currentRec.Lead_Routing_Type__c.split(';'));
        }

        if(routingTypes.contains('UTM Source') && currentRec.UTM_Source__c != existingRec.UTM_Source__c){
            return false;
        }

        if(routingTypes.contains('UTM Medium') && currentRec.UTM_Medium__c != existingRec.UTM_Medium__c){
            return false;
        }

        if(routingTypes.contains('UTM Campaign') && currentRec.UTM_Campaign__c != existingRec.UTM_Campaign__c){
            return false;
        }

        if(routingTypes.contains('Agency') && currentRec.Agency__c != existingRec.Agency__c){
            return false;
        }

        if(routingTypes.contains('Cities') && !hasCityOrStateOverlap(currentRec.Cities__c, existingRec.Cities__c)){
            return false;
        }

        if(routingTypes.contains('States') && !hasCityOrStateOverlap(currentRec.States__c, existingRec.States__c)){
            return false;
        }

        return true;
    }

    private Boolean hasCityOrStateOverlap(String currentCities, String existingCities){
        if(String.isBlank(currentCities) || String.isBlank(existingCities)){
            return false;
        }

        Set<String> set1 = new Set<String>(currentCities.split(';'));
        Set<String> set2 = new Set<String>(existingCities.split(';'));

        set1.retainAll(set2); // intersection
        return !set1.isEmpty();
    }
    
    private void validationPriority(Lead_Routing__c objLeadRouting){
        DateTime currentDateTime = System.now();

        List<Lead_Routing__c> lstLeadRoutings = [ SELECT Id, Lead_Routing_Type__c FROM Lead_Routing__c WHERE Program__c = :objLeadRouting.Program__c 
                                                    AND Lead_Routing_Priority__c =: objLeadRouting.Lead_Routing_Priority__c AND Id != :objLeadRouting.Id AND Lead_Routing_Type__c != :objLeadRouting.Lead_Routing_Type__c
                                                    AND Start_Date_Time__c <= :currentDateTime AND End_Date_Time__c >= :currentDateTime ];

        if(lstLeadRoutings.isEmpty()){
            return;
        }else{
            objLeadRouting.addError(
                    'A Lead Routing Rule already exists for this Program and Priority with overlapping Routing Type. Please select a different Priority.'
                );
        }
    }


    private void validateFieldMapping(Lead_Routing__c objLeadRouting) {
        Map<String,String> mapOfValueAndField = getMapOfValueAndField();
        List<String> lstOfType = String.isNotBlank(objLeadRouting.Lead_Routing_Type__c) ? objLeadRouting.Lead_Routing_Type__c.split(';') : new List<String>();

        for(String value : mapOfValueAndField.keySet()){
            String fieldName = mapOfValueAndField.get(value);
            Boolean isSelected = lstOfType.contains(value);
            Boolean isFieldFilled = String.isNotBlank((String)objLeadRouting.get(fieldName));
                
            if (isSelected && !isFieldFilled) {
                objLeadRouting.addError(fieldName.replace('__c', '').replace('_', ' ') + ' field is required when "' + value + '" is selected in Type.');
            } else if (!isSelected && isFieldFilled) {
                objLeadRouting.addError(fieldName.replace('__c', '').replace('_', ' ')+ ' field must be empty when "' + value + '" is not selected in Type.');
            }
        }
        if(lstOfType.isEmpty() && objLeadRouting.Lead_Routing_Priority__c != '3'){
            objLeadRouting.addError('Priority must be "Low" if no Type is selected.');
        }
    }

    private Map<String,String> getMapOfValueAndField(){
        return new Map<String,String>{
            'UTM Source'=>'UTM_Source__c',
            'UTM Medium'=>'UTM_Medium__c',
            'UTM Campaign'=>'UTM_Campaign__c',
            'Agency'=>'Agency__c',
            'Cities'=>'Cities__c',
            'States'=>'States__c'
        };
    }
}