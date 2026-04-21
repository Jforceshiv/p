/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 03-11-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class LeadTriggerHandler {
    public static boolean isAfterInsertRunOnce = false;
    public static boolean isAfterUpdateRunOnce = false;
    public static boolean isBeforeInsertRunOnce = false;
    public static boolean isBeforeUpdateRunOnce = false; 

    public void beforeInsert(list<Lead> triggerNew, map<id,Lead> triggerOldMap){
        if(isBeforeInsertRunOnce){ 
            return;
        }
        isBeforeInsertRunOnce = true;

        List<Lead> lstLead = new List<Lead>();

        for (Lead objLead : triggerNew) {
            if (objLead.LeadSource == 'Emeritus - Web' && objLead.Service_Provider__c == null) {
                lstLead.add(objLead);   
            }
        }
        Map<String, String> cityStateMap = CityStateService.getMapOfAllCityState();
        for (Lead objLead : lstLead) {
            if (String.isNotBlank(objLead.City) && String.isBlank(objLead.State)) {
                String cityKey = objLead.City.toLowerCase().trim();
                if (cityStateMap.containsKey(cityKey)) {
                    objLead.State = cityStateMap.get(cityKey);
                }
            }
        }
        if(lstLead.size() > 0){
            LeadAssingmentHandler leadAssingmentHandler = new LeadAssingmentHandler();
            leadAssingmentHandler.assignLeadToServiceProvider(lstLead);
        }
        
        generatereferenceNumberOnLead(triggerNew);
    }
    
    public void beforeUpdate(list<Lead> triggerNew, map<id,Lead> triggerOldMap){
        if(isBeforeUpdateRunOnce){ 
            return;
        }
    }

    public void afterInsert(list<Lead> triggerNew, map<id,Lead> triggernewmap, map<id, Lead> triggerOldMap){
        if(isAfterInsertRunOnce){ 
            return;
        }
        generateDocumentForProgram(triggerNew);
    }

    public void afterUpdate(list<Lead> triggerNew, map<id,Lead> triggernewmap, map<id, Lead> triggerOldMap){
        if(isAfterUpdateRunOnce){ 
            return;
        }
    }

    public void generatereferenceNumberOnLead(List<Lead> lstLead) {
        Map<String,Lead> mapOfreferenceNumberAndLead = new Map<String,Lead>();
        DateTime dt = Datetime.now();
        for( Lead objLead : lstLead ){
            if(objLead.Reference_Number__c != null){
                mapOfreferenceNumberAndLead.put(objLead.Reference_Number__c,objLead);
            }else{
                String strPreRegistrationID = dt.format('yy') + dt.format('MM');
                String referenceNumber = strPreRegistrationID + String.valueOf(System.now().millisecond()) + String.valueOf((Integer)Math.floor(10000 + Math.random()*90000));
                String uniqueRegistratioNo = findDuplicatereferenceNumber(referenceNumber,strPreRegistrationID,mapOfreferenceNumberAndLead); 
                objLead.Reference_Number__c = uniqueRegistratioNo;
                mapOfreferenceNumberAndLead.put(objLead.Reference_Number__c,objLead);
            }
            
        }
    }

    public String findDuplicatereferenceNumber(String referenceNumber,String strPreRegistrationID ,Map<String,Lead> mapOfreferenceNumberAndLead){
        if(mapOfreferenceNumberAndLead.containsKey(referenceNumber)){
            referenceNumber = strPreRegistrationID + String.valueOf(System.now().millisecond()) + String.valueOf((Integer)Math.floor(10000 + Math.random()*90000));
            System.debug('Enter in method of Find Duplicate-->');
            return findDuplicatereferenceNumber(referenceNumber,strPreRegistrationID,mapOfreferenceNumberAndLead);
        }else{
            System.debug('Return referenceNumber--->'+referenceNumber);
            return referenceNumber;
        }
    }

    public void generateDocumentForProgram(list<Lead> triggerNew) { //NOPMD
        Id recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Student_Document' AND sObjectType = 'Document__c'].Id;
        Map<Id, List<Program_Eligible_Documents__c>> mapOfprogramVsprogramMapping = new Map<Id, List<Program_Eligible_Documents__c>>();
        Map<Id, Id> mapOfLeadIdVsProgramId = new Map<Id, Id>();
        List<Document__c> lstDocToInsert = new List<Document__c>();
        for (Lead objLead : triggerNew) {
            if (objLead.Program__c != null) {
                mapOfLeadIdVsProgramId.put(objLead.Id,objLead.Program__c);
            }
        }
        if (!mapOfLeadIdVsProgramId.isEmpty()) {
            for (Program_Eligible_Documents__c objDicLink : [SELECT Id, Program__c, Eligible_Documents__c, Eligible_Documents__r.Document_Name__c FROM Program_Eligible_Documents__c WHERE Program__c IN :mapOfLeadIdVsProgramId.values() AND Is_Additional_Document__c = false]) {
                List<Program_Eligible_Documents__c> lstDoclink = mapOfprogramVsprogramMapping.containsKey(objDicLink.Program__c) ? mapOfprogramVsprogramMapping.get(objDicLink.Program__c) : new List<Program_Eligible_Documents__c>();
                lstDoclink.add(objDicLink);
                mapOfprogramVsprogramMapping.put(objDicLink.Program__c, lstDoclink);
            }
        }
        if (!mapOfprogramVsprogramMapping.isEmpty()) {
            for (Id leadId : mapOfLeadIdVsProgramId.keySet()) {
                if (mapOfprogramVsprogramMapping.containsKey(mapOfLeadIdVsProgramId.get(leadId))) {
                    for (Program_Eligible_Documents__c objDicLink : mapOfprogramVsprogramMapping.get(mapOfLeadIdVsProgramId.get(leadId))) {
                        lstDocToInsert.add(new Document__c(Lead__c = leadId, Program_Eligible_Documents__c = objDicLink.Id, Document_Name__c =objDicLink.Eligible_Documents__r.Document_Name__c , RecordTypeId = recordTypeId));
                    }
                }
            }
        }
        if (lstDocToInsert.size() > 0) {
            insert lstDocToInsert; //NOPMD
        }
    }


}