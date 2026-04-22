/**
     * @description       :
     * @author            : Hrithik Gupta
     * @group             :
     * @last modified on  : 03-25-2026
     * @last modified by  : SHIV GUPTA
     **/
    
    @SuppressWarnings('PMD.ApexCRUDViolation')
    public without sharing class CheckPhotoMatchingPercentage {
        
        /**
         * @description
         * @author Hrithik Gupta | 07-05-2025
         * @param recordId
         * @return Decimal
         **/
        @AuraEnabled
        public static Decimal photoMatchingPercentage(String recordId){
            
            System.debug('recordId=='+recordId);
            if (recordId==null) {
                return null;
            }
            // return 79.33; // This is a hardcoded value for testing purposes. Replace with actual logic.
            
            String coloredPasswordPhotoUrl = null;
            String photoIdUrl = null;
            Boolean result = false;
            String coloredPassportSizePhotoID = '';
            
            
            List<Document__c> lstDocument = [SELECT Id,Document_Url__c,Document_Name__c FROM Document__c WHERE Account__c=:recordId AND 
                                    Document_Name__c IN ('Colored Passport Size Photo', 'Photo ID Proof') LIMIT 2];
            
            System.debug('lstDocument=='+lstDocument);
            for(Document__c objDocument : lstDocument){
                if(objDocument.Document_Name__c == 'Photo ID Proof'){
                    photoIdUrl = objDocument.Document_Url__c;
                }else{
                    coloredPasswordPhotoUrl = objDocument.Document_Url__c;
                    coloredPassportSizePhotoID = objDocument.Id;
                }
            }
            
            System.debug('Colored Passport Photo URL present: ' + String.valueOf(coloredPasswordPhotoUrl != null));
            System.debug('Photo ID Proof URL present: ' + String.valueOf(photoIdUrl != null));
            
            if(coloredPasswordPhotoUrl != null && photoIdUrl != null){
                // Decimal matchingPercentage = callFaceCompareAPI('https://cdn-growth-degree.emeritus.org/VIT/2528019449887.jpeg', 'https://cdn-growth-degree.emeritus.org/VIT/2528016688463.jpeg', recordId);
                Decimal matchingPercentage = callFaceCompareAPI(coloredPasswordPhotoUrl,photoIdUrl,recordId);
                
                // Decimal matchingPercentage =  79.55;
                System.debug('matchingPercentage==='+matchingPercentage);
                if(matchingPercentage != null){
                    System.debug('Inside Update===>');
                    try{
                        Document__c objDoc = new Document__c();
                        objDoc.Id = coloredPassportSizePhotoID;
                        objDoc.Photo_Matching_Percentages__c = matchingPercentage;
                        update objDoc;
                        return matchingPercentage;
                    }catch(Exception e){
                        System.debug('Exception=='+e);
                        return null;
                    }
                }
            }
            return null;
        }
        
        /**
         * @description
         * @author Hrithik Gupta | 07-07-2025
         * @param coloredPasswordPhotoUrl
         * @param photoIdUrl
         * @param recordId
         * @return Decimal
         **/
        public static Decimal callFaceCompareAPI(String coloredPasswordPhotoUrl,String photoIdUrl,String recordId){
            
            try{
                // Do not log full external URLs to avoid exposing PII
                System.debug('Image URLs provided for comparison. image1 present: ' + String.valueOf(String.isNotBlank(coloredPasswordPhotoUrl)) + ', image2 present: ' + String.valueOf(String.isNotBlank(photoIdUrl)));
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');
                // Explicit timeout to avoid long-running callouts
                req.setTimeout(20000);
                req.setEndpoint('callout:FaceCompareAPI/compare-face');
                req.setHeader('Content-Type', 'application/json');
                req.setBody('{"image1_url": "' + coloredPasswordPhotoUrl + '",' +
            '"image2_url": "' + photoIdUrl + '"}');
            
            List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
            ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
            apiRequestWrapper.typeOfRequest = 'Face Compare API';
            apiRequestWrapper.apiName = 'Face Compare';
            apiRequestWrapper.recordId = recordId;
            apiRequestWrapper.request = req.getBody();
            
            
            Http http = new Http();
            HTTPResponse response = http.send(req);
            if(response.getStatusCode() == 200){
                // Avoid logging full response body which may contain sensitive data
                System.debug('Face Compare API call succeeded. Status: ' + response.getStatus());
                String jsonResponse = response.getBody();
                apiRequestWrapper.response = jsonResponse;
                apiRequestWrapper.isSuccess = true;
                
                Map<String, Object> resMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
                Decimal matchingPercent= (Decimal) resMap.get('match_confidence_percent');
                System.debug('Success apiRequestWrapper--->'+apiRequestWrapper);
                apiRequestWrapperList.add(apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                System.debug( 'Matching Percentage==>'+matchingPercent);
                return matchingPercent;
            }else{
                System.debug('Face Compare API call failed. StatusCode: ' + response.getStatusCode());
                apiRequestWrapper.response = response.getBody();
                System.debug('Success apiRequestWrapper--->'+apiRequestWrapper);
                apiRequestWrapperList.add(apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                return null;
            }
        }catch(Exception e){
            System.debug('Exception during Face Compare API call: ' + e.getMessage());
            SendEmailHandler.sendErrorEmailToSFDCDeveloper('Face Compare API call failed.)', e.getMessage());
            return null;
        }
    }
    
    @InvocableMethod(label='Call Face Compare API' description='Call Face Compare API')
    public static List<Decimal> callFaceCompareAPIbyFLow(List<InputVariables> inputVariables){
        List<Decimal> matchingPercentageList = new List<Decimal>();
        for(InputVariables inputVariable : inputVariables){
            Decimal matchingPercent = callFaceCompareAPI(inputVariable.coloredPasswordPhotoUrl,inputVariable.photoIdUrl,inputVariable.recordId);
            matchingPercentageList.add(matchingPercent);
        }
        return matchingPercentageList;
    }
    
    public class InputVariables {
        @InvocableVariable public String coloredPasswordPhotoUrl;
        @InvocableVariable public String photoIdUrl;
        @InvocableVariable public String recordId;
    }
}