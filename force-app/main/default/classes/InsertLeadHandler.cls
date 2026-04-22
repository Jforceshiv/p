/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-31-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class InsertLeadHandler {

    static Set<String> setOfNonWorkableStatus = new Set<String>{'Not interested','Dead on Arrival','Registration Cancelled','Admission Cancelled'};

    /**
    * @description 
    * @author Hrithik Gupta | 12-12-2025 
    * @param lead 
    * @return Lead 
    **/
    public static Lead insertLead(Lead lead) {
        Lead objLead = new Lead(); 
        try{
            System.debug('InsertLeadHandler insertLead method started, Lead -->'+ lead);
            // Check if the lead is already present in the system with same email or mobile number
            List<Lead> lstLead = [SELECT Id, Reference_Number__c, Name, Email, MobilePhone, IsConverted, LeadSource, Status, LastModifiedDate, Service_Provider__c, 
                        Service_Provider__r.Name,Service_Provider__r.Reports_To__c, Reborn_History_UTM_Details__c
                        FROM Lead WHERE Program__c =: lead.Program__c AND (Email=:lead.Email OR MobilePhone=:lead.MobilePhone) ORDER BY LastModifiedDate DESC LIMIT 1];
            System.debug('Existing Lead check, lstLead size -->'+ lstLead.size());

            // If there is no lead present in the system with same email or mobile number then insert the lead
            if(lstLead.isEmpty()){
                lead.Reborn_History_UTM_Details__c = generateUTMJSON(lead.Reborn_History_UTM_Details__c, lead);
                insert lead;
                Id leadId = lead.Id;
                lead = getLead(leadId);
                return lead;
            }else{
                objLead = lstLead[0];
                System.debug('Existing Lead check, objLead -->'+ objLead);
                // Lead is already present & it is converted then return the lead
                if(objLead.IsConverted){
                    System.debug('Lead is already converted, returning the existing lead');
                    return objLead;
                }
                // If lead is already present & it is Patner Lead
                else if(objLead.LeadSource.contains('Service Provider') || objLead.LeadSource == 'Web & Partner'){
                    System.debug('Lead is Partner Lead,Inserting new lead as Partner & Web');
                    lead.LeadSource = 'Partner & Web';
                    lead.Lead_Subsource__c = '';
                    if(!setOfNonWorkableStatus.contains(objLead.Status) && String.isNotBlank(objLead.Service_Provider__c)){
                        lead.Service_Provider__c = objLead.Service_Provider__c;
                        lead.Duplicate_Lead_Freeze__c = true;
                    }else if(String.isNotBlank(objLead.Service_Provider__r.Reports_To__c)){
                        Lead.Service_Provider__c = objLead.Service_Provider__r.Reports_To__c;
                    }
                    lead.Reborn_History_UTM_Details__c = generateUTMJSON(lead.Reborn_History_UTM_Details__c, lead);
                    insert lead;
                    Id leadId = lead.Id;
                    lead = getLead(leadId);
                    return lead;
                }else{
                    // System.debug('Lead is Web Lead,Updating existing lead status to Reborn and returning the existing lead');/
                    return markLeadReborn(objLead,lead);
                    
                }
            }
        }catch(Exception e){
            if(string.valueof(e).contains('duplicate value found') ){
                List<Lead> lstLead = [SELECT Id, Reference_Number__c, Name, Email, MobilePhone, IsConverted, LeadSource, Status, LastModifiedDate, Service_Provider__c, 
                        Service_Provider__r.Name,Service_Provider__r.Reports_To__c, Reborn_History_UTM_Details__c
                        FROM Lead WHERE Program__c =: lead.Program__c AND (Email=:lead.Email OR MobilePhone=:lead.MobilePhone) AND LeadSource IN ('Emeritus - Web','Partner & Web') ORDER BY LastModifiedDate DESC LIMIT 1];
                if(!lstLead.isEmpty()){
                    return markLeadReborn(lstLead[0],lead);
                }
            }
            System.debug('Exception in InsertLeadHandler Message: ' + e.getMessage());
            System.debug('Exception in InsertLeadHandler Stack Trace String: ' + e.getStackTraceString());
            String subject = 'Exception in InsertLeadHandler class';
            String body = 'Dear Team'+ '\n'+ 'Error Message: ' + e.getMessage() + '\n'+'Error Stack Trace String: ' + e.getStackTraceString() + '\n'+ 'Email :' + 
                            lead.Email + '\n' + 'Mobile :' + lead.MobilePhone + '\n' + 'Program :' + lead.Program__c;
            SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
        }
        return null;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-12-2025 
    * @param leadId 
    * @return Lead 
    **/
    private static Lead getLead(Id leadId) {
        Lead objLead = new Lead();
        try {
            List<Lead> lstLead = [SELECT Id, Reference_Number__c, Name, Email, MobilePhone, IsConverted, LeadSource, Reborn_History_UTM_Details__c, Country_Dialing_Code__c
                                 FROM Lead WHERE Id =: leadId LIMIT 1];
            if (!lstLead.isEmpty()) {
                objLead = lstLead[0];
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in getLead - Message: ' + e.getMessage() + 
                ', Line: ' + e.getLineNumber() + ', StackTrace: ' + e.getStackTraceString());
        }
        return objLead;

    }

    private static Lead markLeadReborn(Lead objLead, Lead lead) {
        try {
            System.debug('Marking lead as Reborn, lead -->'+ objLead);
            objLead.Status = 'Reborn';
            if(setOfNonWorkableStatus.contains(objLead.Status)){
                // System.debug('Existing lead is in non workable status, removing Service Provider association');
                objLead.Service_Provider__c = objLead.Service_Provider__r.Reports_To__c != null && objLead.Service_Provider__r.Reports_To__c != '' ? 
                    objLead.Service_Provider__r.Reports_To__c : objLead.Service_Provider__c;
            }
            objLead.Reborn_History_UTM_Details__c = generateUTMJSON(objLead.Reborn_History_UTM_Details__c, lead);
            update objLead;
           return objLead;
        }catch(Exception e){
            System.debug('Exception in markLeadReborn - Message: ' + e.getMessage() + 
                ', Line: ' + e.getLineNumber() + ', StackTrace: ' + e.getStackTraceString());
        }
        return null;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-12-2025 
    * @param oldUTM 
    * @param lead 
    * @return String 
    **/
    private static String generateUTMJSON(String oldUTMs, Lead lead) {
        System.debug(LoggingLevel.INFO,'Generating UTM JSON, oldUTMs -->'+ oldUTMs +' lead -->'+ lead);
        Map<String, Object> jsonMap = new Map<String, Object>();
        List<Object> utmList = new List<Object>();
        
        if (!String.isBlank(oldUTMs)) {
            try{
                jsonMap = (Map<String, Object>) JSON.deserializeUntyped(oldUTMs);
            }catch(Exception e){
                System.debug('Exception while deserializing oldUTMs JSON, Exception Message -->'+ e.getMessage());
                jsonMap = new Map<String, Object>{'reborn_history' => new List<Object>()};
            }
        }else{
            jsonMap = new Map<String, Object>{'reborn_history' => new List<Object>()};
        }
        utmList = (List<Object>) jsonMap.get('reborn_history');

        System.debug(LoggingLevel.INFO,'Existing UTM List -->'+ utmList);

        Integer nextGenCount= utmList.size() + 1;
        
        // Create new entry
        Map<String, Object> newUTM = new Map<String, Object>{
            'lead_gen_count'   => nextGenCount,
            'source'          => String.isNotBlank(lead.Utm_Source__c) ? lead.Utm_Source__c : '',
            'medium'          => String.isNotBlank(lead.Utm_Medium__c) ? lead.Utm_Medium__c : '',
            'campaign'        => String.isNotBlank(lead.Utm_Campaign__c) ? lead.Utm_Campaign__c : '',
            'agency'          => String.isNotBlank(lead.UTM_Agency__c) ? lead.UTM_Agency__c : '',
            'created_at'      => System.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'')
        };
        
        utmList.add(newUTM);

        JSONGenerator generateJSON = JSON.createGenerator(true);
        generateJSON.writeStartObject();
        generateJSON.writeFieldName('reborn_history');
        generateJSON.writeStartArray();

        for(Object utm : utmList) {
            Map<String, Object> utmMap = (Map<String, Object>) utm;
            generateJSON.writeStartObject();

            if(utmMap.containsKey('lead_gen_count')) {
                generateJSON.writeNumberField('lead_gen_count', (Integer) utmMap.get('lead_gen_count'));
            }

            for(String key : utmMap.keySet()) {
                if(key == 'lead_gen_count'){
                    continue;
                }
                Object value = utmMap.get(key);
                if(value instanceof String) {
                    generateJSON.writeStringField(key, (String)value);
                } else if(value instanceof Integer) {
                    generateJSON.writeNumberField(key, (Integer)value);
                } else {
                    generateJSON.writeStringField(key, String.valueOf(value));
                }
            }
            generateJSON.writeEndObject();
        }

        generateJSON.writeEndArray();
        generateJSON.writeEndObject();

        return generateJSON.getAsString();
    }

}