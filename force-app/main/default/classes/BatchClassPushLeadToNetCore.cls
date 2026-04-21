/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 25-10-2025
 * @last modified by  : @BK
**/
public class BatchClassPushLeadToNetCore implements Database.Batchable<sObject>, Schedulable, Database.AllowsCallouts, Database.Stateful {
    
    public Map<String,String> mapOfFieldVsAPI = new Map<String,String>();
    public Map<String,String> mapOfFieldVsFieldFormat = new Map<String,String>();

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param sc 
    **/
    public void execute(SchedulableContext sc) {
        BatchClassPushLeadToNetCore b = new BatchClassPushLeadToNetCore();
        Database.executebatch(b, 750);
    }

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param BC 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime dt = System.Now().addHours(-1);
        String query = 'SELECT FirstName,LastName,Name,CreatedDate,Lead_Sub_Status__c,Regional_Sales__c,Utm_Campaign__c,Utm_Source__c,Program__c,Service_Provider__c,School__r.Netcore_Auth_Key__c,'+
            ' Id,Status,Email,MobilePhone,Program__r.Name,Service_Provider__r.Name,Country,City,Reference_Number__c,Owner.Name,Owner.Email,School__c,School__r.Name FROM Lead' +
            ' WHERE School__r.Netcore_Auth_Key__c!=null AND (NOT LeadSource LIKE \'Service Provider -%\') AND IsConverted=FALSE AND LastModifiedDate>=:dt ORDER BY LastModifiedDate ASC';
        System.debug('Query = ' + query);
        return Database.getQueryLocator(query);
    }

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param BC 
    * @param scope 
    **/
    public void execute(Database.BatchableContext BC, List<Lead> scope) { 
        initalizeMap();
        Map<String,List<Map<String,Object>>> mapOfSchoolVsData = new Map<String,List<Map<String,Object>>>();
        // List<Map<String,Object>> lstData = new List<Map<String,Object>>();
        Integer counter = 0;
        while(counter < 750 && counter < scope.size()) {
            Map<String,Object> mapOfFieldVsLead = mapLeadFields(scope[counter]);
            // lstData.add(mapOfFieldVsLead);
            String netCoreAPIKey = (String)scope[counter].School__r.Netcore_Auth_Key__c;
            if(!mapOfSchoolVsData.containsKey(netCoreAPIKey)) {
                mapOfSchoolVsData.put(netCoreAPIKey, new List<Map<String,Object>>());
            }
            mapOfSchoolVsData.get(netCoreAPIKey).add(mapOfFieldVsLead);
            counter++;
        }

        if(!mapOfSchoolVsData.isEmpty()) {
            callQueryAPI(mapOfSchoolVsData);
        }
    }

    /**
    * @description 
    * @author @BK | 11-16-2022 
    * @param objLead 
    **/
    public Map<String,Object> mapLeadFields(Lead objLead) {
        Map<String,Object> mapOfFieldVsLead = new Map<String,Object>();
        for (String mapKey : mapOfFieldVsAPI.keySet()) {
            Object value = getSpecialFieldValue(mapKey, objLead);
            if (value != null) {
                mapOfFieldVsLead.put(mapKey, value);
            } else {
                String apiKey = mapOfFieldVsAPI.get(mapKey);
                Object apiValue = objLead.get(apiKey);
                if(apiValue != null) {
                    mapOfFieldVsLead.put(mapKey, validateFieldType(mapKey, apiValue));
                    system.debug('objLead.get(apiKey)==>' + apiValue);
                }
            }
        }
        return mapOfFieldVsLead;
    }

    /**
    * @description 
    * @author @BK | 04-08-2025 
    * @param mapKey 
    * @param objLead 
    * @return Object 
    **/
    private Object getSpecialFieldValue(String mapKey, Lead objLead) {
        if (mapKey == 'SERVICE_PROVIDER') {
            return objLead.Service_Provider__c != null ? objLead.Service_Provider__r.Name : null;
        } else if (mapKey == 'OWNER_NAME') {
            return objLead.OwnerId != null ? objLead.Owner.Name : null;
        } else if (mapKey == 'OWNER_EMAIL') {
            return objLead.OwnerId != null && objLead.Owner.Email!=null ? objLead.Owner.Email : null;
        } else if (mapKey == 'PROGRAM_NAME') {
            return objLead.Program__c != null ? objLead.Program__r.Name : null;
        } else if (mapKey == 'SCHOOL') {
            return objLead.School__c != null ? objLead.School__r.Name : null;
        }
        return null;
    }

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param mapKey 
    * @param val 
    * @return Object 
    **/
    public Object validateFieldType(String mapKey, Object val) {
        if(mapOfFieldVsFieldFormat.containsKey(mapKey)) {
            String typeOfVal = mapOfFieldVsFieldFormat.get(mapKey);
            if(typeOfVal=='text' && val!=null) {
                val = (Object)String.valueOf(val);
            } else if(typeOfVal=='int' && val!=null) {
                val = (Object)Integer.valueOf(val);
            } else if(typeOfVal=='date' && val!=null) {
                DateTime dt = (DateTime)val;
                val = (Object)dt.date();
            }
        } 
        return val;
    }

    /**
    * @description 
    * @author @BK | 17-11-2022 
    * @return String 
    **/
    public String createAPIRequest(List<Map<String,Object>> lstData) {
        System.debug('lstData ==>'+lstData.size());
        Map<String,Object> mapOfRequest = new Map<String,Object>();
        mapOfRequest.put('listid',Integer.valueOf(Label.NetCore_Smartech_listId));
        mapOfRequest.put('notifyemail','balakrishnan.ramalingam@emeritus.edu');
        mapOfRequest.put('callbackurl','https://registration.vitonline.in/apply');
        mapOfRequest.put('primarykey','REFERENCENUMBER');
        mapOfRequest.put('data', lstData);
        return JSON.serialize(mapOfRequest);
    }

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param lstData 
    **/
    public void callQueryAPI(Map<String,List<Map<String,Object>>> mapOfSchoolVsData) {
        for(String schoolKey : mapOfSchoolVsData.keySet()) {
            try {
                String postData = createAPIRequest(mapOfSchoolVsData.get(schoolKey));
                HttpRequest req = new HttpRequest();
                req.setEndpoint(Label.NetCore_Smartech_Url);
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('api-key', schoolKey);
                req.setBody(postData);
                System.debug('request body-->'+req.getBody());
                Http http = new Http();
                HTTPResponse res = http.send(req);
                Integer statusCode = res.getStatusCode();
                System.debug('callQueryAPI:statusCode =' + statusCode);
                String result = res.getBody();
                System.debug('result ==>'+result);
                Map<String,Object> mapOfResponse = (Map<String, Object>)JSON.deserializeUntyped(result);
                System.debug(mapOfResponse);
            } catch (Exception e) {
                System.debug('callQueryAPI:Exception =' + e.getMessage());
            }
        }
    }

    /**
    * @description 
    * @author @BK | 11-16-2022 
    **/
    public void initalizeMap() {
        if(mapOfFieldVsAPI.size() == 0) {
            mapOfFieldVsAPI = new Map<String,String>{
                'EMAIL'=>'Email',
                'MOBILE'=>'MobilePhone',
                'LEADID'=>'Id',
                'COUNTRY'=>'Country',
                'CITY'=>'City',
                'LAST_NAME'=>'LastName',
                'FIRST_NAME'=>'FirstName',
                'FULLNAME'=>'Name',
                'PROGRAM_NAME'=>'Program__r.Name',
                'LEAD_CREATED_DATE'=>'CreatedDate', // needs date format (to check format)
                'LEAD_STATUS'=>'Status',
                'LEAD_SUB_STATUS'=>'Lead_Sub_Status__c',
                'SERVICE_PROVIDER'=>'Service_Provider__r.Name',
                'OWNER_EMAIL'=>'Owner.Email',
                'REFERENCENUMBER'=>'Reference_Number__c',
                'REGIONAL_OFFICE'=>'Regional_Sales__c',
                'UTMCAMPAIGN'=>'Utm_Campaign__c',
                'UTMSOURCE'=>'Utm_Source__c',
                'SCHOOL'=>'School__r.Name'
            };

            mapOfFieldVsFieldFormat = new Map<String,String> {
                'IS_MOBILE_VERIFIED'=>'text',
                'IS_EMAIL_VERIFIED'=>'text',
                'LEAD_CREATED_DATE'=>'date',
                'POSTAL_CODE'=>'int',
                'YEAR'=>'int'
            };
        }
    }

    /**
    * @description 
    * @author @BK | 11-18-2022 
    * @param BC 
    **/
    public void finish(Database.BatchableContext BC) { 
        System.debug('Finished');
    }
}