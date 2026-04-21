/**
 * @description       : Class for check eligible document on service provider type change 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 08-10-2024
 * @last modified by  : HrithikGupta
**/
public without sharing class EligibleDocumentForOnboarding {

    /**
    * @description Check the document
    * @author HrithikGupta | 08-06-2024 
    * @param lstRequest 
    * @return List<Response> 
    **/
    @InvocableMethod(label='Check for Eligible Document')
    public static List<Response> checkEligibleDocument(List<Request> lstRequest) {
        List<Response> lstResponse = new List<Response>();
        for(Request request: lstRequest){

            Response response = new Response();

            Map<String,Document__c> mapDoc = new Map<String,Document__c>();
            for(Document__c doc: request.lstDocument){
                mapDoc.put(doc.Document_Name__c,doc);
            }
            List<Service_Provider_Onboarding_Eligible_Doc__c> lstEligibleDoc= [SELECT Id,Eligible_Documents__c,	Service_Provider_Type__c,Eligible_Documents__r.Document_Name__c FROM Service_Provider_Onboarding_Eligible_Doc__c WHERE Service_Provider_Type__c =:request.serviceProviderType ];
            System.debug('lstEligibleDoc Size -->'+lstEligibleDoc.size());
            Map<String,Service_Provider_Onboarding_Eligible_Doc__c> mapEligibleDoc = new Map<String,Service_Provider_Onboarding_Eligible_Doc__c>();
            for(Service_Provider_Onboarding_Eligible_Doc__c eligibleDoc: lstEligibleDoc){
                mapEligibleDoc.put(eligibleDoc.Eligible_Documents__r.Document_Name__c,eligibleDoc);
            }
            System.debug('mapDoc-->'+mapDoc);
            System.debug('mapDoc Size-->'+mapDoc.size());
            System.debug('mapEligibleDoc-->'+mapEligibleDoc);
            System.debug('mapEligibleDoc Size-->'+mapEligibleDoc.size());

            response.documentToDelete = new List<Document__c>();
            response.documentToCreate = new List<Service_Provider_Onboarding_Eligible_Doc__c>();

            for(String docName: mapDoc.keySet()){
                if(!mapEligibleDoc.containsKey(docName) && docName != 'MSME REGISTRATION CERTIFICATE'){
                    response.documentToDelete.add(mapDoc.get(docName));
                }
            }

            for(String eligibleDocName: mapEligibleDoc.keySet()){
                if(!mapDoc.containsKey(eligibleDocName)){
                    System.debug('eligibleDocName ==>'+eligibleDocName);
                    response.documentToCreate.add(mapEligibleDoc.get(eligibleDocName));
                }
            }
            System.debug('documentToDelete-->'+response.documentToDelete);
            System.debug('documentToCreate-->'+response.documentToCreate);
            System.debug('documentToDelete Size -->'+response.documentToDelete.size());
            System.debug('documentToCreate Size -->'+response.documentToCreate.size());
            lstResponse.add(response);
        }

        return lstResponse;

    }

    public class Request {
        @InvocableVariable(required=true)
        public List<Document__c> lstDocument;
        @InvocableVariable(required=true)
        public String serviceProviderType;
    }
    public class Response {
        @InvocableVariable
        public List<Document__c> documentToDelete;
        @InvocableVariable
        public List<Service_Provider_Onboarding_Eligible_Doc__c> documentToCreate; 
    }

}