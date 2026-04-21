/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 12-16-2025
 * @last modified by  : SHIV GUPTA
 * Change
 **/
public without sharing class LeadActivityHelper {
    
    /**
     * @description Maps lead fields to a map object
     * @author @BK | 27-12-2024
     * @param LeadData objLead
     * @return Map<String, Object>
     **/
    public static Map<String,Object> mapLeadFields(LeadData leadData, String assetId) {
        Map<String,Object> mapOfLeadVsDetail = new Map<String,Object>{
            'asset_id' => assetId,
            'activity_name' => 'Lead Updated',
            'timestamp' => System.now().format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\''),
            'identity' => leadData.ReferenceNumber,
            'activity_source' => 'web'
        };
        
        Map<String,Object> mapOfFieldVsLead = new Map<String,Object>();
        mapOfFieldVsLead.put('APPLICATIONCONFIRMATIONNUMBER',leadData.applicationConfirmationNumber);
        mapOfFieldVsLead.put('DOCUMENTSTATUS',leadData.documentStatus);
        mapOfFieldVsLead.put('ADMISSIONPAYMENTSTATUS', leadData.admissionPaymentStatus);
        mapOfFieldVsLead.put('SCHOLARSHIPAPPROVEDSTATUS',leadData.scholarshipApprovedStatus);
        mapOfFieldVsLead.put('ADMISSIONSTATUS',leadData.admissionStatus);
        mapOfFieldVsLead.put('CANCELLATIONSTATUS',leadData.cancellationStatus);
        mapOfFieldVsLead.put('ISDEBVERIFIED', leadData.isDebVerified);
        mapOfFieldVsLead.put('DEBSTATUS', leadData.debStatus);
        mapOfFieldVsLead.put('APPLICATIONCONFIRMATIONPENDING ', leadData.applicationConfirmationPending);
        
        
        
        
        mapOfLeadVsDetail.put('activity_params', mapOfFieldVsLead);
        
        return mapOfLeadVsDetail;
    }
    
    
    /**
     * @description Calls an external API with the provided data
     * @param Map<String, List<Map<String, Object>>> mapOfSchoolVsData
     **/
    public static void callQueryAPI(Map<String, List<Map<String, Object>>> mapOfSchoolVsData) {
        for(String schoolKey : mapOfSchoolVsData.keySet()) {
            try {
                String postData = JSON.serialize(mapOfSchoolVsData.get(schoolKey));
                String token = 'Bearer '+schoolKey;
                System.debug('postData' + postData);
                HttpRequest req = new HttpRequest();
                req.setEndpoint('https://api2.netcoresmartech.com/v1/activity/upload');
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('Authorization', token);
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
            }
            catch(Exception e) {
                System.debug('Exception in callQueryAPI: ' + e.getMessage());
            }
        }
    }
    /* */
    public class LeadData {
        public String applicationConfirmationNumber;
        public String documentStatus;
        public String admissionPaymentStatus;
        public String scholarshipApprovedStatus;
        public String admissionStatus;
        public String cancellationStatus;
        public String isDebVerified;
        public String debStatus;
        public String applicationConfirmationPending;
        public String ReferenceNumber;
    }
}