/**
 * @description       : Lead assingmemt handler to assing the lead to service provider
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class LeadAssingmentHandler {

    /**
    * @description Lead assign method called by LeadTriggerHandler class
    * @author HrithikGupta | 07-22-2024 
    * @param triggerNew 
    **/
    public void assignLeadToServiceProvider(List<Lead> triggerNew){
        LeadRoutingHandler objLeadUility = LeadRoutingHandler.getInstance();
        LeadRoutingHandler.UtlityWrapper objWrapper = objLeadUility.getRoutingMap();
        

        for(Lead objLead : triggerNew) {
            if(String.isNotBlank(objLead.Service_Provider__c) && objLead.Service_Provider__c != '' && objLead.Service_Provider__c != null){
                continue;
            }
            if(objWrapper.defaultServiceProvider != null){
                objLead.Service_Provider__c = objWrapper.defaultServiceProvider.Id;
            }
            System.debug('objLead, Program__c--> '+ objLead.Program__c + ' --City--> ' + objLead.City + ' --Source--> '+ objLead.UTM_Source__c + ' --Medium--> '+ objLead.UTM_Medium__c + ' --Campaign--> '+ objLead.UTM_Campaign__c + ' --Agency--> '+ objLead.UTM_Agency__c + ' --State--> ' + objLead.State);
            String programId = objLead.Program__c != null ? String.valueOf(objLead.Program__c) : '';
            
            List<LeadRoutingHandler.LeadRoutingWrapper> lstLeadRoutingWrapper = objWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper.containsKey(objLead.Program__c) ?
                                            objWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper.get(objLead.Program__c) : new List<LeadRoutingHandler.LeadRoutingWrapper>();
            // System.debug('lstLeadRoutingWrapper --> '+ lstLeadRoutingWrapper.size() + '--' + lstLeadRoutingWrapper);
            // lstLeadRoutingWrapper = lstLeadRoutingWrapper.priority.sort();

            if(lstLeadRoutingWrapper.size() > 0){
                lstLeadRoutingWrapper.sort();
            }
            // System.debug('Sorted lstLeadRoutingWrapper --> '+ lstLeadRoutingWrapper);
            for(LeadRoutingHandler.LeadRoutingWrapper objLeadRoutingWrapper : lstLeadRoutingWrapper){
                List<String> lstOfType = objLeadRoutingWrapper.listOfType.size() > 0 ? objLeadRoutingWrapper.listOfType : new List<String>();
                String totalCountKey = '';
                if(lstOfType.size() > 0){
                    String source = lstOfType.contains('UTM Source') && String.isNotBlank(objLead.UTM_Source__c) ? (objLead.UTM_Source__c).trim().toLowerCase() : '';
                    String medium = lstOfType.contains('UTM Medium') && String.isNotBlank(objLead.UTM_Medium__c) ? (objLead.UTM_Medium__c).trim().toLowerCase() : '';
                    String campaign = lstOfType.contains('UTM Campaign') && String.isNotBlank(objLead.UTM_Campaign__c) ? (objLead.UTM_Campaign__c).trim().toLowerCase() : '';
                    String agency = lstOfType.contains('Agency') && String.isNotBlank(objLead.UTM_Agency__c) ? (objLead.UTM_Agency__c).trim().toLowerCase() : '';
                    String city = lstOfType.contains('Cities') && String.isNotBlank(objLead.City) ? (objLead.City).trim().toLowerCase() : '';
                    String state = lstOfType.contains('States') && String.isNotBlank(objLead.State) ? (objLead.State).trim().toLowerCase() : '';
                    totalCountKey = objLeadUility.getBaseKey(programId, source, medium, campaign, agency);
                    if (String.isNotBlank(state)) {
                        totalCountKey += '-' + state;
                    }
                    if (String.isNotBlank(city)) {
                        totalCountKey += '-' + city;
                    }
                }else{
                    totalCountKey = programId;
                }
                System.debug('totalCountKey --> '+ totalCountKey);
                if(objWrapper.mapOfKeysVsLeadRoutings.containsKey(totalCountKey)) {
                    List<LeadRoutingHandler.LeadRoutingRecord> lstLeadRoutingRecord = objWrapper.mapOfKeysVsLeadRoutings.get(totalCountKey);
                    Integer totalLeadsAssignedToday = objWrapper.mapOfKeyVsTotalCount.containsKey(totalCountKey) ? objWrapper.mapOfKeyVsTotalCount.get(totalCountKey) : 0;
                    Integer count = 0;
                    String regionalSalesKey = '';
                    for(LeadRoutingHandler.LeadRoutingRecord leadRoutingRecord : lstLeadRoutingRecord){
                        regionalSalesKey = leadRoutingRecord.objRecord.Regional_Sales__c + '-' + totalCountKey;
                        count = objWrapper.mapOfRegionalSalesWithKeyVsCount.containsKey(regionalSalesKey) ? objWrapper.mapOfRegionalSalesWithKeyVsCount.get(regionalSalesKey) : 0;
                        Decimal todayAssignmentPercentage = 0;
                        if(totalLeadsAssignedToday > 0){
                            todayAssignmentPercentage = (Decimal.valueOf(count) * 100) / Decimal.valueOf(totalLeadsAssignedToday);
                        }
                        Decimal adjusted = leadRoutingRecord.adjustedPercentages == null ? 0 : leadRoutingRecord.adjustedPercentages;
                        if(todayAssignmentPercentage < adjusted){
                            objLead.Service_Provider__c = leadRoutingRecord.objRecord.Regional_Sales__c;
                        }
                    }
                    objWrapper.mapOfRegionalSalesWithKeyVsCount.put(regionalSalesKey, (objWrapper.mapOfRegionalSalesWithKeyVsCount.containsKey(regionalSalesKey) ? objWrapper.mapOfRegionalSalesWithKeyVsCount.get(regionalSalesKey) : 0) + 1);
                    objWrapper.mapOfKeyVsTotalCount.put(totalCountKey, totalLeadsAssignedToday + 1);
                    // break;
                }
            }
        }
    }
}