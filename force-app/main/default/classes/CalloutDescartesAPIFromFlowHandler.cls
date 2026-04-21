/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-29-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class CalloutDescartesAPIFromFlowHandler {

    @InvocableMethod(label='Callout Descartes API' description='Calls Descartes API on Lead name or address change' category='Lead')
    public static void CalloutDescartesAPI(List<ID> leadIds) {
        // if (!Test.isRunningTest()) {
        //     // callout(leadIds);
        // }
        System.enqueueJob(new CalloutDescartesQueueable(leadIds));
    }

    // @future(callout=true)
    // public static void callout(List<ID> leadIds) {
    //     Lead lead = [SELECT Id, Name, City, State, PostalCode, CountryCode, Country, Street FROM Lead WHERE Id IN :leadIds LIMIT 1];
    //     API_Key__mdt apiKey = [SELECT Base_Url__c, Password__c, Type__c, User_Name__c FROM API_Key__mdt WHERE DeveloperName = 'SDN_Screening' LIMIT 1];

    //     HttpRequest request = createRequest(lead, apiKey);
    //     HttpResponse response = new Http().send(request);

    //     if (response.getStatusCode() == 200) {
    //         Lead updatedLead = processResponse(response, lead);
    //         update updatedLead;
    //     }
    // }

    public class CalloutDescartesQueueable implements Queueable, Database.AllowsCallouts {
        private List<Id> leadIds;
        public CalloutDescartesQueueable(List<Id> leadIds) {
            this.leadIds = leadIds;
        }

        public void execute(QueueableContext qc) {
            if (leadIds == null || leadIds.isEmpty()) return;
            
            Lead lead= [SELECT Id, Name, City, State, PostalCode, CountryCode, Country, Street FROM Lead WHERE Id IN :leadIds LIMIT 1];
            if (lead == null) return;

            API_Key__mdt apiKey;
            try {
                apiKey = [SELECT Base_Url__c, Password__c, Type__c, User_Name__c FROM API_Key__mdt WHERE DeveloperName = 'SDN_Screening' LIMIT 1];
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'API key metadata not found: ' + e.getMessage());
                return;
            }

            HttpRequest request = createRequest(lead, apiKey);
            HttpResponse response = new Http().send(request);

            if (response.getStatusCode() == 200) {
                Lead updatedLead = processResponse(response, lead);
                update updatedLead;
            }
        }
    }

    private static HttpRequest createRequest(Lead lead, API_Key__mdt apiKey) {
        String fullAddress = InfoGeneratorHandler.getFullAddressForLead(lead);
        String jsonBody = JSON.serialize(new Map<String, Object>{
            '__type' => apiKey.Type__c,
            'ssecno' => apiKey.User_Name__c,
            'spassword' => apiKey.Password__c,
            'searches' => new List<Map<String, Object>>{
                new Map<String, Object>{
                    '__type' => 'search:http://eim.visualcompliance.com/RPSService/2016/11',
                    'sname' => lead.Name,
                    'saddress1' => fullAddress,
                    'scity' => lead.City,
                    'sstate' => lead.State,
                    'szip' => lead.PostalCode,
                    'scountry' => lead.CountryCode,
                    'selective1' => ''
                }
            }
        });

        HttpRequest request = new HttpRequest();
        request.setEndpoint(apiKey.Base_Url__c);
        request.setMethod('POST');
        request.setBody(jsonBody);
        request.setTimeout(120000);
        request.setHeader('Content-Type', 'application/json');
        return request;
    }

    private static Lead processResponse(HttpResponse response, Lead lead) {
        String jsonResponse = XMLToJSONConverterHandler.convertXmlToJson(response.getBody());
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
        system.debug('responseMap --> ' + JSON.serialize(responseMap));
        String sdnScreen = null;

        Object smaxalertValue = responseMap.get('smaxalert');
        if (smaxalertValue instanceof String) {
            sdnScreen = String.isBlank((String) smaxalertValue) ? 'Clear' : 'Blocked';
        } else {
            sdnScreen = 'Clear'; // or some other default logic
        }

        String sdnNotes = '';

        if (responseMap.containsKey('searches') && sdnScreen == 'Blocked') {
            Map<String, Object> searches = (Map<String, Object>) responseMap.get('searches');
            if (searches.containsKey('search')) {
                Map<String, Object> search = (Map<String, Object>) searches.get('search');
                if (search.containsKey('results')) {
                    Map<String, Object> results = (Map<String, Object>) search.get('results');
                    if (results.containsKey('result')) {
                        sdnNotes = generateNotesTable(results.get('result'));

                    }
                }
            }
        }
        system.debug('sdnNotes ---> ' + sdnNotes);
        system.debug('sdnNotes ---> ' + JSON.serialize(sdnNotes));

        return new Lead(Id = lead.Id, SDN_Screen_Status__c = sdnScreen, SDN_Response_Details__c = sdnNotes);
    }

    private static String generateNotesTable(Object result) {
        String tableContent = '';
        Integer i = 1;
        if (result instanceof Map<String, Object>) {
            tableContent = createTableRow((Map<String, Object>) result, i);
        } else if (result instanceof List<Object>) {
            for (Object res : (List<Object>) result) {
                tableContent += createTableRow((Map<String, Object>) res, i);
                i++;
                system.debug('tableContent before ---> '+ i + ' ------------> ' + tableContent);
            }
        }
        system.debug('tableContent after ---> ' + tableContent);

        return '<table style="border: 1px solid;">' +
               '<thead><tr><th style="border: 1px solid;">Sr No</th><th style="border: 1px solid;">Notes</th></tr></thead>' +
               '<tbody>' + tableContent + '</tbody></table>';
    }

    private static String createTableRow(Map<String, Object> result, Integer row) {
        String notes = String.isBlank((String) result.get('notes')) ? JSON.serialize(result) : (String) result.get('notes');
        return '<tr><td style="border: 1px solid;">' + row + '</td><td style="border: 1px solid;">' + notes + '</td></tr>';
    }
}