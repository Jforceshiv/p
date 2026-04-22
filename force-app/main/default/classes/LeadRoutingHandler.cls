/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class LeadRoutingHandler {

    private static LeadRoutingHandler handler { get; private set; }
    public UtlityWrapper objWrapper {get; private set;}

    public LeadRoutingHandler() {
        this.objWrapper = getRoutingMap();
    }

    /**
    * @description  Method for returning Single Instance
    * @author Hrithik Gupta | 08-23-2024 
    * @return LeadRoutingUtility 
    **/
    public static LeadRoutingHandler getInstance() {
        if(handler == null) {
            handler = new LeadRoutingHandler();
        }
        return handler;
    }

    /**
    * @description Method to get all the value to respective map
    * @author Hrithik Gupta | 08-23-2024 
    * @return UtlityWrapper 
    **/
    public UtlityWrapper getRoutingMap(){
        UtlityWrapper objUtlityWrapper = new UtlityWrapper();

        objUtlityWrapper.defaultServiceProvider = getDefaultServiceProvider();
        LeadRoutingMapsWrapper objLeadRoutingMapsWrapper = getLeadRoutingMaps();
        objUtlityWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper = objLeadRoutingMapsWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper;
        objUtlityWrapper.mapOfKeysVsLeadRoutings = objLeadRoutingMapsWrapper.mapOfKeysVsLeadRoutings;
        objUtlityWrapper.mapOfProgramIdVsSetOfServiceProviderId = objLeadRoutingMapsWrapper.mapOfProgramIdVsSetOfServiceProviderId;

        // objUtlityWrapper.mapOfKeysVsLeadRoutings = getMapOfKeysVsLeadRoutings();

        LeadCountmapsWrapper objLeadCountmapsWrapper = getLeadsCount(objLeadRoutingMapsWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper,
                                                                objLeadRoutingMapsWrapper.mapOfProgramIdVsSetOfServiceProviderId);
        objUtlityWrapper.mapOfRegionalSalesWithKeyVsCount = objLeadCountmapsWrapper.mapOfRegionalSalesWithKeyVsCount;
        objUtlityWrapper.mapOfKeyVsTotalCount = objLeadCountmapsWrapper.mapOfKeyVsTotalCount;
        return objUtlityWrapper;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-17-2025 
    * @return Service_Provider__c 
    **/
    private Service_Provider__c getDefaultServiceProvider(){
        List<Service_Provider__c> lstServiceProvider= [Select Id From Service_Provider__c WHERE HO_Service_Provider__c = true Limit 1];
        return lstServiceProvider.size() > 0 ? lstServiceProvider[0] : null;
    }


    /**
    * @description 
    * @author Hrithik Gupta | 12-19-2025 
    * @param mapOfProgramIdVsListOfLeadRoutingWrapper 
    * @return LeadCountMapsWrapper 
    **/
    public LeadCountMapsWrapper getLeadsCount(Map<Id,List<LeadRoutingWrapper>> mapOfProgramIdVsListOfLeadRoutingWrapper,Map<Id,Set<Id>> mapOfProgramIdVsSetOfServiceProviderId){
        List<Lead> lstLead = [SELECT Id,Program__c,Utm_Source__c,Utm_Medium__c,Utm_Campaign__c,UTM_Agency__c,City,Service_Provider__r.RecordType.Name,Service_Provider__r.Id,Service_Provider__r.Reports_To__r.Id,State FROM Lead 
                    WHERE CreatedDate = TODAY AND Service_Provider__c != null AND Program__c != null AND (LeadSource LIKE '%Emeritus%' OR LeadSource LIKE '%Partner & Web%')];
        LeadCountMapsWrapper objLeadCountMapsWrapper = new LeadCountMapsWrapper();
        // System.debug('lstLead --> '+ lstLead.size() + '--' + lstLead);
        Map<String,Integer> mapOfRegionalSalesWithKeyVsCount = new Map<String,Integer>();
        Map<String,Integer> mapOfKeyVsTotalCount= new Map<String,Integer>();
        
        for(Lead objLead : lstLead) { 
            String mapOfRegionalSalesWithKeyVsCountKey = '';
            String mapOfKeyVsTotalCountKey = '';
            List<LeadRoutingWrapper> lstLeadRoutingWrapper = mapOfProgramIdVsListOfLeadRoutingWrapper.containsKey(objLead.Program__c) ? 
                                        mapOfProgramIdVsListOfLeadRoutingWrapper.get(objLead.Program__c) : new List<LeadRoutingWrapper>();
            Set<Id> setOfServiceProviderIdForProgram = mapOfProgramIdVsSetOfServiceProviderId.containsKey(objLead.Program__c) ? 
                                        mapOfProgramIdVsSetOfServiceProviderId.get(objLead.Program__c) : new Set<Id>();
            // System.debug('lstLeadRoutingWrapper --> '+ lstLeadRoutingWrapper.size() + '--' + lstLeadRoutingWrapper);
            if(lstLeadRoutingWrapper.size() > 0){
                for(LeadRoutingWrapper objLeadRoutingWrapper : lstLeadRoutingWrapper){
                    List<String> lstOfType = objLeadRoutingWrapper.listOfType.size() > 0 ? objLeadRoutingWrapper.listOfType : new List<String>();

                    String programId = objLead.Program__c != null ? String.valueOf(objLead.Program__c) : '';
                    String source = lstOfType.contains('UTM Source') && String.isNotBlank(objLead.UTM_Source__c) ? (objLead.UTM_Source__c).trim().toLowerCase() : '';
                    String medium = lstOfType.contains('UTM Medium') && String.isNotBlank(objLead.UTM_Medium__c) ? (objLead.UTM_Medium__c).trim().toLowerCase() : '';
                    String campaign = lstOfType.contains('UTM Campaign') && String.isNotBlank(objLead.UTM_Campaign__c) ? (objLead.UTM_Campaign__c).trim().toLowerCase() : '';
                    String agency =  lstOfType.contains('Agency') &&String.isNotBlank(objLead.UTM_Agency__c) ? (objLead.UTM_Agency__c).trim().toLowerCase() : '';

                    String baseKey = getBaseKey(programId, source, medium, campaign, agency);

                    if(lstOfType.contains('Cities') && String.isNotBlank(objLead.City) && lstOfType.contains('States') && String.isNotBlank(objLead.State)){
                        mapOfKeyVsTotalCountKey = baseKey + '-'+ (objLead.State).toLowerCase() + '-' + (objLead.City).toLowerCase();
                    }else if(lstOfType.contains('States') && String.isNotBlank(objLead.State)){
                        mapOfKeyVsTotalCountKey = baseKey + '-'+ (objLead.State).toLowerCase();
                    }else if(lstOfType.contains('Cities') && String.isNotBlank(objLead.City)){
                        mapOfKeyVsTotalCountKey = baseKey + '-'+ (objLead.City).toLowerCase();
                    }else{
                        mapOfKeyVsTotalCountKey = baseKey;
                    }
                    mapOfRegionalSalesWithKeyVsCount = getCountOfRegionalSalesWithKey(mapOfKeyVsTotalCountKey,mapOfRegionalSalesWithKeyVsCount,setOfServiceProviderIdForProgram,objLead);
                    mapOfKeyVsTotalCount = getCountOfKeyVsTotalCount(mapOfKeyVsTotalCountKey,mapOfKeyVsTotalCount);
                }
            }else{
                mapOfKeyVsTotalCountKey = String.valueOf(objLead.Program__c); 
                mapOfRegionalSalesWithKeyVsCount = getCountOfRegionalSalesWithKey(mapOfKeyVsTotalCountKey,mapOfRegionalSalesWithKeyVsCount,setOfServiceProviderIdForProgram,objLead);
                mapOfKeyVsTotalCount = getCountOfKeyVsTotalCount(mapOfKeyVsTotalCountKey,mapOfKeyVsTotalCount);
            }
        }
        System.debug('mapOfRegionalSalesWithKeyVsCount:Size&Data--> ' + mapOfRegionalSalesWithKeyVsCount.size() + ' -- ' +mapOfRegionalSalesWithKeyVsCount);
        System.debug('mapOfKeyVsTotalCount:Size&Data-->' + mapOfKeyVsTotalCount.size() + ' -- ' +mapOfKeyVsTotalCount);
        objLeadCountMapsWrapper.mapOfRegionalSalesWithKeyVsCount = mapOfRegionalSalesWithKeyVsCount;
        objLeadCountMapsWrapper.mapOfKeyVsTotalCount = mapOfKeyVsTotalCount;
        return objLeadCountMapsWrapper;
    }

    private Map<String,Integer> getCountOfRegionalSalesWithKey(String mapOfKeyVsTotalCountKey,Map<String,Integer> mapOfRegionalSalesWithKeyVsCount,Set<Id> setOfServiceProviderIdForProgram, Lead objLead){
        String mapOfRegionalSalesWithKeyVsCountKey = '';
        if(setOfServiceProviderIdForProgram.contains(objLead.Service_Provider__r.Id)){
            mapOfRegionalSalesWithKeyVsCountKey = objLead.Service_Provider__r.Id + '-'+ mapOfKeyVsTotalCountKey;
        }else if(objLead.Service_Provider__r.RecordType.Name == 'Service Provider'){
            mapOfRegionalSalesWithKeyVsCountKey = objLead.Service_Provider__r.Reports_To__r.Id + '-'+ mapOfKeyVsTotalCountKey;
        }else{
            mapOfRegionalSalesWithKeyVsCountKey = objLead.Service_Provider__r.Id + '-'+ mapOfKeyVsTotalCountKey;
        }
        Integer countOfRegionalSalesWithKey = mapOfRegionalSalesWithKeyVsCount.containsKey(mapOfRegionalSalesWithKeyVsCountKey) ? 
                mapOfRegionalSalesWithKeyVsCount.get(mapOfRegionalSalesWithKeyVsCountKey) + 1 : 1;
            mapOfRegionalSalesWithKeyVsCount.put(mapOfRegionalSalesWithKeyVsCountKey,countOfRegionalSalesWithKey);
        return mapOfRegionalSalesWithKeyVsCount;
    }

    private Map<String,Integer> getCountOfKeyVsTotalCount(String mapOfKeyVsTotalCountKey,Map<String,Integer> mapOfKeyVsTotalCount){
        Integer countOfKeyVsTotalCount = mapOfKeyVsTotalCount.containsKey(mapOfKeyVsTotalCountKey) ?
                mapOfKeyVsTotalCount.get(mapOfKeyVsTotalCountKey) + 1 : 1;
            mapOfKeyVsTotalCount.put(mapOfKeyVsTotalCountKey,countOfKeyVsTotalCount);
        return mapOfKeyVsTotalCount;
    }
    
    /**
    * @description 
    * @author Hrithik Gupta | 12-18-2025 
    * @return LeadRoutingMapsWrapper 
    **/
    private LeadRoutingMapsWrapper getLeadRoutingMaps(){
        LeadRoutingMapsWrapper objWrapper = new LeadRoutingMapsWrapper();
        Map<String,List<LeadRoutingRecord>> mapOfKeysVsLeadRoutings = new Map<String,List<LeadRoutingRecord>>();
        Map<Id,List<LeadRoutingWrapper>> mapOfProgramIdVsListOfLeadRoutingWrapper = new Map<Id,List<LeadRoutingWrapper>>();
        Map<Id,Set<Id>> mapOfProgramIdVsSetOfServiceProviderId = new Map<Id,Set<Id>>();
        DateTime currentDateTime = System.now();
        List<Lead_Routing__c> lstLeadRouting = [Select Id,Program__c,UTM_Source__c,UTM_Medium__c,UTM_Campaign__c,Agency__c,Cities__c,Percentage__c,Lead_Routing_Priority__c,Lead_Routing_Type__c,Regional_Sales__c,States__c 
                                                From Lead_Routing__c WHERE Start_Date_Time__c <=:currentDateTime AND End_Date_Time__c >=: currentDateTime AND Program__c != null];

        for(Lead_Routing__c objLeadRouting : lstLeadRouting){
            
            List<String> lstOfType = String.isNotBlank(objLeadRouting.Lead_Routing_Type__c) ? objLeadRouting.Lead_Routing_Type__c.split(';') : new List<String>();
            if(!mapOfProgramIdVsListOfLeadRoutingWrapper.containsKey(objLeadRouting.Program__c)){
                mapOfProgramIdVsListOfLeadRoutingWrapper.put(objLeadRouting.Program__c, new List<LeadRoutingWrapper>());
            }
            LeadRoutingWrapper objLeadRoutingWrapper = new LeadRoutingWrapper();
            objLeadRoutingWrapper.priority = String.isNotBlank(objLeadRouting.Lead_Routing_Priority__c) ? Integer.valueOf(objLeadRouting.Lead_Routing_Priority__c) : 0 ;
            objLeadRoutingWrapper.listOfType = lstOfType;
            mapOfProgramIdVsListOfLeadRoutingWrapper.get(objLeadRouting.Program__c).add(objLeadRoutingWrapper);

            String programId = objLeadRouting.Program__c != null ? String.valueOf(objLeadRouting.Program__c) : '';
            String source = lstOfType.contains('UTM Source') && String.isNotBlank(objLeadRouting.UTM_Source__c) ? (objLeadRouting.UTM_Source__c).trim().toLowerCase() : '';
            String medium = lstOfType.contains('UTM Medium') && String.isNotBlank(objLeadRouting.UTM_Medium__c) ? (objLeadRouting.UTM_Medium__c).trim().toLowerCase() : '';
            String campaign = lstOfType.contains('UTM Campaign') && String.isNotBlank(objLeadRouting.UTM_Campaign__c) ? (objLeadRouting.UTM_Campaign__c).trim().toLowerCase() : '';
            String agency = lstOfType.contains('Agency') && String.isNotBlank(objLeadRouting.Agency__c) ? (objLeadRouting.Agency__c).trim().toLowerCase() : '';

            String baseKey = getBaseKey(programId, source, medium, campaign, agency);

            if(lstOfType.contains('States') && String.isNotBlank(objLeadRouting.States__c)){
                for(String state: objLeadRouting.States__c.split(';')){
                    if(lstOfType.contains('Cities') && String.isNotBlank(objLeadRouting.Cities__c)){
                        for(String city: objLeadRouting.Cities__c.split(';')){
                            String finalKey = baseKey + '-' + state.trim().toLowerCase() + '-' + city.trim().toLowerCase();
                            List<LeadRoutingRecord> lstLeadRoutingRecord = mapOfKeysVsLeadRoutings.containsKey(finalKey) ? mapOfKeysVsLeadRoutings.get(finalKey) : new List<LeadRoutingRecord>();
                            LeadRoutingRecord leadRoutingRecord = new LeadRoutingRecord();
                            leadRoutingRecord.objRecord = objLeadRouting;
                            lstLeadRoutingRecord.add(leadRoutingRecord);
                            lstLeadRoutingRecord = adjustPercentages(lstLeadRoutingRecord);
                            mapOfKeysVsLeadRoutings.put(finalKey, lstLeadRoutingRecord);
                        }
                    }else{
                        String finalKey = baseKey + '-' + state.trim().toLowerCase();
                        List<LeadRoutingRecord> lstLeadRoutingRecord = mapOfKeysVsLeadRoutings.containsKey(finalKey) ? mapOfKeysVsLeadRoutings.get(finalKey) : new List<LeadRoutingRecord>();
                        LeadRoutingRecord leadRoutingRecord = new LeadRoutingRecord();
                        leadRoutingRecord.objRecord = objLeadRouting;
                        lstLeadRoutingRecord.add(leadRoutingRecord);
                        lstLeadRoutingRecord = adjustPercentages(lstLeadRoutingRecord);
                        mapOfKeysVsLeadRoutings.put(finalKey, lstLeadRoutingRecord);
                    }
                }
            }else{
                if(lstOfType.contains('Cities') && String.isNotBlank(objLeadRouting.Cities__c)){
                    for(String city: objLeadRouting.Cities__c.split(';')){
                        String finalKey = baseKey + '-' + city.trim().toLowerCase();
                        List<LeadRoutingRecord> lstLeadRoutingRecord = mapOfKeysVsLeadRoutings.containsKey(finalKey) ? mapOfKeysVsLeadRoutings.get(finalKey) : new List<LeadRoutingRecord>();
                        LeadRoutingRecord leadRoutingRecord = new LeadRoutingRecord();
                        leadRoutingRecord.objRecord = objLeadRouting;
                        lstLeadRoutingRecord.add(leadRoutingRecord);
                        lstLeadRoutingRecord = adjustPercentages(lstLeadRoutingRecord);
                        mapOfKeysVsLeadRoutings.put(finalKey, lstLeadRoutingRecord);
                    }
                }else{
                    String finalKey = baseKey;
                    List<LeadRoutingRecord> lstLeadRoutingRecord = mapOfKeysVsLeadRoutings.containsKey(finalKey) ? mapOfKeysVsLeadRoutings.get(finalKey) : new List<LeadRoutingRecord>();
                    LeadRoutingRecord leadRoutingRecord = new LeadRoutingRecord();
                    leadRoutingRecord.objRecord = objLeadRouting;
                    lstLeadRoutingRecord.add(leadRoutingRecord);
                    lstLeadRoutingRecord = adjustPercentages(lstLeadRoutingRecord);
                    mapOfKeysVsLeadRoutings.put(finalKey, lstLeadRoutingRecord);
                }
            }
            Set<Id> setOfServiceProviderId = new Set<Id>();
            if(mapOfProgramIdVsSetOfServiceProviderId.containsKey(objLeadRouting.Program__c)){
                setOfServiceProviderId = mapOfProgramIdVsSetOfServiceProviderId.get(objLeadRouting.Program__c);
                setOfServiceProviderId.add(objLeadRouting.Regional_Sales__c);
            }else{
                setOfServiceProviderId.add(objLeadRouting.Regional_Sales__c);
            }
            mapOfProgramIdVsSetOfServiceProviderId.put(objLeadRouting.Program__c,setOfServiceProviderId);
        }
        // System.debug('mapOfKeysVsLeadRoutings:Size & Data-->'+mapOfKeysVsLeadRoutings.size() + ' -- ' + mapOfKeysVsLeadRoutings);
        // System.debug('mapOfProgramIdVsListOfLeadRoutingWrapper:Size & Data--> '+mapOfProgramIdVsListOfLeadRoutingWrapper.size() + ' -- ' + mapOfProgramIdVsListOfLeadRoutingWrapper);
        objWrapper.mapOfKeysVsLeadRoutings = mapOfKeysVsLeadRoutings;
        objWrapper.mapOfProgramIdVsListOfLeadRoutingWrapper = mapOfProgramIdVsListOfLeadRoutingWrapper;
        objWrapper.mapOfProgramIdVsSetOfServiceProviderId = mapOfProgramIdVsSetOfServiceProviderId;
        return objWrapper;         
    }

    /**
    * @description 
    * @author Hrithik Gupta | 08-23-2024 
    * @param leadRoutingRecords w
    * @return List<LeadRoutingRecord> 
    **/
    public List<LeadRoutingRecord> adjustPercentages(List<LeadRoutingRecord> leadRoutingRecords) {
        Decimal totalSum = 0.0;
        for (LeadRoutingRecord leadRoutingRecord : leadRoutingRecords) {
            totalSum += leadRoutingRecord.objRecord.Percentage__c;
        }
         Decimal adjustmentFactor = 0.0;
        if(totalSum != 0){
           adjustmentFactor = 100.0 / totalSum;
        }

        for (LeadRoutingRecord leadRoutingRecord : leadRoutingRecords) {
            leadRoutingRecord.adjustedPercentages = (adjustmentFactor * leadRoutingRecord.objRecord.Percentage__c).setScale(2);
        }

        return leadRoutingRecords;
    }

    public String getBaseKey(String programId,String source,String medium,String campaign,String agency){
        List<String> lstKeyParts = new List<String>();
        if(String.isNotBlank(programId)){lstKeyParts.add(programId);}
        if(String.isNotBlank(source)){lstKeyParts.add(source);}
        if(String.isNotBlank(medium)){lstKeyParts.add(medium);}
        if(String.isNotBlank(campaign)){lstKeyParts.add(campaign);}
        if(String.isNotBlank(agency)){lstKeyParts.add(agency);}

        return String.join(lstKeyParts, '-');
    }

    public class UtlityWrapper{
        
        public Service_Provider__c defaultServiceProvider {get; private set; }
        
        // Map<Program-UTMSource-UTMMedium-UTMCampaign-Agency-City,List<Lead_Routing>>
        public Map<String,List<LeadRoutingRecord>> mapOfKeysVsLeadRoutings {get; private set; } 
        public Map<Id,List<LeadRoutingWrapper>> mapOfProgramIdVsListOfLeadRoutingWrapper {get; private set; }

        //Map<RegionalSales-key,count of today assigned lead>
        public Map<String,Integer> mapOfRegionalSalesWithKeyVsCount{ get; set; }
        //Map<key,count of today assigned lead>
        public Map<String,Integer> mapOfKeyVsTotalCount{ get; set; }

        public Map<Id,Set<Id>> mapOfProgramIdVsSetOfServiceProviderId {private get; private set; }

    }

    public class LeadRoutingMapsWrapper {
        // Map<Program-UTMSource-UTMMedium-UTMCampaign-Agency-City,List<Lead_Routing>>
        public Map<String,List<LeadRoutingRecord>> mapOfKeysVsLeadRoutings {get; private set; }

        //Map<ProgramId,List<Type>> 
        public Map<Id,List<LeadRoutingWrapper>> mapOfProgramIdVsListOfLeadRoutingWrapper {get; private set; }

        public Map<Id,Set<Id>> mapOfProgramIdVsSetOfServiceProviderId {private get; private set; }
    }

    public class LeadCountMapsWrapper {
        //Map<RegionalSales-key,count of today assigned lead>
        public Map<String,Integer> mapOfRegionalSalesWithKeyVsCount{ get; private set; }
        //Map<key,count of today assigned lead>
        public Map<String,Integer> mapOfKeyVsTotalCount{ get; private set; }
    }

    public class LeadRoutingRecord {
        public Decimal adjustedPercentages {get; private set; }
        public Lead_Routing__c objRecord {get; private set; }
    }

    public class LeadRoutingWrapper implements Comparable{
        public Integer priority {get; private set; }
        public List<String> listOfType {get; private set; }

        public Integer compareTo(Object other) {
            Integer myPriority = (priority == null) ? 0 : priority;
            Integer otherPriority = (((LeadRoutingWrapper)other).priority == null) ? 0 : ((LeadRoutingWrapper)other).priority;
            return otherPriority - myPriority;
        }
    }

}