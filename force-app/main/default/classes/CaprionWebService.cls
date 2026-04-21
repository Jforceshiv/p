public without sharing class CaprionWebService {

    /**
     * @description Fetches Caprion configuration from the Opportunity's related Account Batch
     */
    private static Opportunity getOpportunityConfig(Id opportunityId) {
        if (opportunityId == null) return null;
        List<Opportunity> oppList = [
            SELECT Id, Name, 
                   Account.Batch__r.Caprion_Base_Url__c, 
                   Account.Batch__r.Caprion_Create_Lead_WebUI_Url__c, 
                   Account.Batch__r.Caprion_Dealer_Name__c, 
                   Account.Batch__r.Caprion_Secret_Key__c, 
                   Account.Batch__r.Caprion_SID__c, 
                   Account.School__r.Domain_Url__c  
            FROM Opportunity 
            WHERE Id = :opportunityId 
            LIMIT 1
        ];
        return oppList.isEmpty() ? null : oppList[0];
    }

    /**
     * @description Helper to centralize and reduce redundancy for API Request logging
     */
    private static ApiRequestHelper.ApiRequestWrapper logApiRequest(String apiName, Id recordId, String request, String response, Boolean isSuccess) {
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'Caprion';
        apiRequestWrapper.apiName = apiName;
        apiRequestWrapper.recordId = recordId;
        apiRequestWrapper.request = request;
        apiRequestWrapper.response = response;
        apiRequestWrapper.isSuccess = isSuccess;
        
        ApiRequestHelper.apiRequestsInsertion(new List<ApiRequestHelper.ApiRequestWrapper>{ apiRequestWrapper });
        return apiRequestWrapper;
    }

    /**
     * @description Creates a new lead using Caprion Web UI (redirect method)
     * @param objCaprionCreateLead Wrapper containing lead details
     * @return String URL for redirection
     */
    public String createLeadWebUI(CaprionCreateLeadWrapper objCaprionCreateLead) {
        String redirectUrl = null;
        
        try {
            Opportunity opp = getOpportunityConfig(objCaprionCreateLead.opportunityId);

            if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
                logApiRequest('Create_Lead_WebUI', objCaprionCreateLead.opportunityId, 
                    'Failed on creating Loan Request - Invalid Opportunity ID or missing Caprion SID in Batch record', 
                    'Failed on creating Loan Request - Invalid Opportunity ID or missing Caprion SID in Batch record', false);
                return null;
            }

            // Build query parameters
            Map<String, String> params = new Map<String, String>();
            params.put('sid', opp.Account.Batch__r.Caprion_SID__c);
            params.put('name', objCaprionCreateLead.name);
            params.put('email', objCaprionCreateLead.email);
            params.put('mobile', objCaprionCreateLead.mobile);
            params.put('loanAmount', String.valueOf(objCaprionCreateLead.loanAmount));
            params.put('callback', opp.Account.School__r?.Domain_Url__c);
            params.put('gender', objCaprionCreateLead.gender);
            params.put('Timestamp', String.valueOf(System.currentTimeMillis() / 1000));
            
            // Add optional parameters
            if (String.isNotBlank(objCaprionCreateLead.houseAddress)) params.put('house_address', objCaprionCreateLead.houseAddress);
            if (String.isNotBlank(objCaprionCreateLead.houseSecondAddress)) params.put('house_second_address', objCaprionCreateLead.houseSecondAddress);
            if (String.isNotBlank(objCaprionCreateLead.pincode)) params.put('pincode', objCaprionCreateLead.pincode);
            if (String.isNotBlank(objCaprionCreateLead.city)) params.put('city', objCaprionCreateLead.city);
            if (String.isNotBlank(objCaprionCreateLead.state)) params.put('state', objCaprionCreateLead.state);
            if (String.isNotBlank(objCaprionCreateLead.schemeId)) params.put('schemeId', objCaprionCreateLead.schemeId);
            if (String.isNotBlank(objCaprionCreateLead.urn)) params.put('URN', objCaprionCreateLead.urn);
            if (String.isNotBlank(objCaprionCreateLead.dob)) params.put('dob', objCaprionCreateLead.dob);
            if (String.isNotBlank(objCaprionCreateLead.udf)) params.put('UDF', objCaprionCreateLead.udf);
            
            // Add edit flags
            params.put('edit_name', objCaprionCreateLead.editName ? 'Y' : 'N');
            params.put('edit_email', objCaprionCreateLead.editEmail ? 'Y' : 'N');
            params.put('edit_mobile', objCaprionCreateLead.editMobile ? 'Y' : 'N');
            params.put('edit_gender', objCaprionCreateLead.editGender ? 'Y' : 'N');
            params.put('edit_house_address', objCaprionCreateLead.editHouseAddress ? 'Y' : 'N');
            params.put('edit_pincode', objCaprionCreateLead.editPincode ? 'Y' : 'N');
            params.put('edit_city', objCaprionCreateLead.editCity ? 'Y' : 'N');
            params.put('edit_state', objCaprionCreateLead.editState ? 'Y' : 'N');
            
            // Generate checksum
            String checksumString = buildChecksumStringForWebUI(params);
            String checksum = generateChecksum(checksumString, opp.Account.Batch__r.Caprion_Secret_Key__c);
            params.put('CHECKSUM', checksum);
            
            // Build URL
            String baseUrl = opp.Account.Batch__r.Caprion_Create_Lead_WebUI_Url__c;
            String dealerName = opp.Account.Batch__r.Caprion_Dealer_Name__c;
            redirectUrl = baseUrl + 'dl/uurl/' + dealerName + '?' + buildQueryString(params);
            
            logApiRequest('Create_Lead_WebUI', objCaprionCreateLead.opportunityId, redirectUrl, 'Redirect URL generated', true);
            return redirectUrl;

        } catch (Exception e) {
            System.debug('Error ---> ' + e.getMessage() + ' at Line ' + e.getLineNumber());
            logApiRequest('Create_Lead_WebUI', objCaprionCreateLead.opportunityId, 
                redirectUrl != null ? redirectUrl : 'Error occurred before URL generation', 
                e.getMessage() + ' at line ' + e.getLineNumber() + ' ' + e, false);        
            return null;
        }
    }

    /**
     * @description Creates a new lead using Caprion Seamless API
     * @param objCaprionCreateLead Wrapper containing lead details
     * @return CaprionResponseWrapper Response from API
     */
    public CaprionResponseWrapper createLeadSeamless(CaprionCreateLeadWrapper objCaprionCreateLead) {
        Opportunity opp = getOpportunityConfig(objCaprionCreateLead.opportunityId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
            logApiRequest('Create_Lead_Seamless', objCaprionCreateLead.opportunityId, 'Missing Request', 'Invalid Opportunity ID or missing Caprion config', false);
            return null;
        }

        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('name', objCaprionCreateLead.name);
        mapOfRequestParams.put('email', objCaprionCreateLead.email);
        mapOfRequestParams.put('contact_number', objCaprionCreateLead.mobile);
        mapOfRequestParams.put('loan_amount', objCaprionCreateLead.loanAmount);
        mapOfRequestParams.put('gender', objCaprionCreateLead.gender);
        
        if (String.isNotBlank(objCaprionCreateLead.pan)) mapOfRequestParams.put('pan', objCaprionCreateLead.pan);
        if (String.isNotBlank(objCaprionCreateLead.dob)) mapOfRequestParams.put('dob', objCaprionCreateLead.dob);
        if (String.isNotBlank(objCaprionCreateLead.urn)) mapOfRequestParams.put('urn', objCaprionCreateLead.urn);
        if (String.isNotBlank(objCaprionCreateLead.schemeId)) mapOfRequestParams.put('scheme_id', objCaprionCreateLead.schemeId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        String mapOfRequestParamsJsonString = JSON.serialize(mapOfRequestParams);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/CreateLead');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(mapOfRequestParamsJsonString);
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            String result = objResponse.getBody();
            
            if (objResponse.getStatusCode() == 200 || objResponse.getStatusCode() == 201) {
                logApiRequest('Create_Lead_Seamless', objCaprionCreateLead.opportunityId, objRequest.getBody(), result, true);
                return CaprionResponseWrapper.parse(result);
            }
            logApiRequest('Create_Lead_Seamless', objCaprionCreateLead.opportunityId, objRequest.getBody(), result, false);
        } catch (Exception e) {
            logApiRequest('Create_Lead_Seamless', objCaprionCreateLead.opportunityId, objRequest.getBody(), e.getMessage() + ' at Line ' + e.getLineNumber(), false);
        }
        return null;
    }

    /**
     * @description Cancels a Caprion loan application
     */
    public static Boolean cancelCaprionLoan(String loanId, String recordType, Id recordId) {
        Boolean result = false;
        Opportunity opp = getOpportunityConfig(recordId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
            logApiRequest('Cancel_Caprion_Loan_Application', recordId, 'Missing Context', 'Invalid Opportunity or Configuration', false);
            return false;
        }
        
        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('loan_id', loanId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/CancelLead');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(JSON.serialize(mapOfRequestParams));
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            
            if (objResponse.getStatusCode() == 200) {
                Map<String, Object> mapOfResponseParameter = (Map<String, Object>) JSON.deserializeUntyped(objResponse.getBody());
                result = Boolean.valueOf(mapOfResponseParameter.get('success'));
            }
            logApiRequest('Cancel_Caprion_Loan_Application', recordId, objRequest.getBody(), objResponse.getBody(), result);
        } catch (Exception e) {
            logApiRequest('Cancel_Caprion_Loan_Application', recordId, objRequest.getBody(), e.getMessage(), false);
        }
        return result;
    }

    /**
     * @description Cancels a Caprion loan by admission team
     */
    public static LoanApplicationHelper.Response cancelCaprionLoanByAdmissionTeam(String loanId, String recordType, Id recordId) {
        Boolean result = false;
        LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
        Opportunity opp = getOpportunityConfig(recordId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
            loanApplicationWrapper.isSuccess = false;
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Cancel_Caprion_Loan_Application', recordId, 'N/A', 'Invalid configuration context', false);
            return loanApplicationWrapper;
        }
        
        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('loan_id', loanId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/CancelLead');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(JSON.serialize(mapOfRequestParams));
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            
            if (objResponse.getStatusCode() == 200) {
                Map<String, Object> mapOfResponseParameter = (Map<String, Object>) JSON.deserializeUntyped(objResponse.getBody());
                result = Boolean.valueOf(mapOfResponseParameter.get('success'));
            }
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Cancel_Caprion_Loan_Application', recordId, objRequest.getBody() + ' | ' + objRequest.getEndpoint(), objResponse.getBody(), result);
        } catch (Exception e) {
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Cancel_Caprion_Loan_Application', recordId, objRequest.getBody() + ' | ' + objRequest.getEndpoint(), e.getMessage(), false);
        }
        
        loanApplicationWrapper.isSuccess = result;
        return loanApplicationWrapper;
    }

    /**
     * @description Dealer approval for loan disbursal
     */
    public static Boolean dealerApprovalForDisbursal(String loanId, String recordType, Id recordId) {
        Boolean result = false;
        Opportunity opp = getOpportunityConfig(recordId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) return false;
        
        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('loan_id', loanId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/DealerApprovalForDisbursal');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(JSON.serialize(mapOfRequestParams));
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            
            if (objResponse.getStatusCode() == 200) {
                Map<String, Object> mapOfResponseParameters = (Map<String, Object>) JSON.deserializeUntyped(objResponse.getBody());
                result = Boolean.valueOf(mapOfResponseParameters.get('success'));
            }
            logApiRequest('Dealer_Approval_For_Disbursal', recordId, objRequest.getBody(), objResponse.getBody(), result);
        } catch (Exception e) {
            logApiRequest('Dealer_Approval_For_Disbursal', recordId, objRequest.getBody(), e.getMessage(), false);
        }
        return result;
    }

    /**
     * @description Dealer approval by admission team
     */
    public static LoanApplicationHelper.Response dealerApprovalByAdmissionTeam(String loanId, String recordType, Id recordId) {
        Boolean result = false;
        LoanApplicationHelper.Response loanApplicationWrapper = new LoanApplicationHelper.Response();
        Opportunity opp = getOpportunityConfig(recordId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
            loanApplicationWrapper.isSuccess = false;
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Dealer_Approval_For_Disbursal', recordId, 'N/A', 'Invalid configuration context', false);
            return loanApplicationWrapper;
        }
        
        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('loan_id', loanId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setMethod('POST');
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/DealerApprovalForDisbursal');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setBody(JSON.serialize(mapOfRequestParams));
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            
            if (objResponse.getStatusCode() == 200) {
                Map<String, Object> mapOfResponseParameters = (Map<String, Object>) JSON.deserializeUntyped(objResponse.getBody());
                result = Boolean.valueOf(mapOfResponseParameters.get('success'));
            }
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Dealer_Approval_For_Disbursal', recordId, objRequest.getEndpoint(), objResponse.getBody(), result);
        } catch (Exception e) {
            loanApplicationWrapper.apiRequestWrapper = logApiRequest('Dealer_Approval_For_Disbursal', recordId, objRequest.getEndpoint(), e.getMessage(), false);
        }
        
        loanApplicationWrapper.isSuccess = result;
        return loanApplicationWrapper;
    }

    /**
     * @description Get loan status from Caprion
     * NOTE: Added 'recordId' (Opportunity Id) to signature to fetch Batch credentials 
     */
    public static Map<String, Object> getLoanStatus(String loanId, Id recordId) {
        Map<String, Object> mapOfResponseParameter = new Map<String, Object>();
        Opportunity opp = getOpportunityConfig(recordId);

        if (opp == null || opp.Account?.Batch__r?.Caprion_SID__c == null) {
            logApiRequest('Get_Loan_Status', recordId, 'N/A', 'Missing Caprion Configuration on Batch', false);
            return mapOfResponseParameter;
        }
        
        Map<String, Object> mapOfRequestParams = new Map<String, Object>();
        mapOfRequestParams.put('sid', opp.Account.Batch__r.Caprion_SID__c);
        mapOfRequestParams.put('loan_id', loanId);
        
        String checksum = generateChecksumForAPI(mapOfRequestParams, opp.Account.Batch__r.Caprion_Secret_Key__c);
        mapOfRequestParams.put('checksum', checksum);
        
        Http http = new Http();
        HttpRequest objRequest = new HttpRequest();
        objRequest.setEndpoint(opp.Account.Batch__r.Caprion_Base_Url__c + 'api/apiintegration/v4/CheckStatus');
        objRequest.setHeader('Accept', 'application/json');
        objRequest.setHeader('Content-Type', 'application/json');
        objRequest.setMethod('POST');
        objRequest.setBody(JSON.serialize(mapOfRequestParams));
        
        try {
            HttpResponse objResponse = http.send(objRequest);
            
            if (objResponse.getStatusCode() == 200) {
                mapOfResponseParameter = (Map<String, Object>) JSON.deserializeUntyped(objResponse.getBody());
                logApiRequest('Get_Loan_Status', recordId, objRequest.getBody(), objResponse.getBody(), true);
            } else {
                logApiRequest('Get_Loan_Status', recordId, objRequest.getBody(), objResponse.getBody(), false);
            }
        } catch (Exception e) {
            logApiRequest('Get_Loan_Status', recordId, objRequest.getBody(), e.getMessage(), false);
        }
        return mapOfResponseParameter;
    }

    // ========== HELPER METHODS ==========

    private static String buildChecksumStringForWebUI(Map<String, String> params) {
        List<String> checksumParts = new List<String>{
            params.get('sid'), params.get('name'), params.get('email'), params.get('mobile'),
            params.get('Timestamp'), params.get('callback'), params.get('loanAmount'), params.get('gender')
        };
        return String.join(checksumParts, '|');
    }

    private static String generateChecksum(String message, String secretKey) {
        Blob hmac = Crypto.generateMac('hmacSHA256', Blob.valueOf(message), Blob.valueOf(secretKey));
        return EncodingUtil.convertToHex(hmac);
    }

    private static String generateChecksumForAPI(Map<String, Object> params, String secretKey) {
        Map<String, Object> tempParams = params.clone();
        tempParams.remove('checksum');
        
        List<String> sortedKeys = new List<String>(tempParams.keySet());
        sortedKeys.sort();
        
        List<String> buildStrParts = new List<String>();
        for (String key : sortedKeys) {
            Object value = tempParams.get(key);
            if (value != null) {
                buildStrParts.add(String.valueOf(value));
            }
        }
        
        String buildStr = String.join(buildStrParts, '||') + secretKey;
        Blob hash = Crypto.generateDigest('SHA256', Blob.valueOf(buildStr));
        return EncodingUtil.convertToHex(hash);
    }

    private static String buildQueryString(Map<String, String> params) {
        List<String> queryParts = new List<String>();
        for (String key : params.keySet()) {
            String value = params.get(key);
            if (String.isNotBlank(value)) {
                queryParts.add(EncodingUtil.urlEncode(key, 'UTF-8') + '=' + EncodingUtil.urlEncode(value, 'UTF-8'));
            }
        }
        return String.join(queryParts, '&');
    }

    // ========== WRAPPER CLASSES ==========

    public class CaprionCreateLeadWrapper {
        public String sid; // Note: Currently overridden by Batch.Caprion_SID__c in the logic
        public String name;
        public String email;
        public String mobile;
        public Decimal loanAmount;
        public String callback;
        public String gender;
        public Id opportunityId;
        
        public String pan;
        public String dob;
        public String houseAddress;
        public String houseSecondAddress;
        public String pincode;
        public String city;
        public String state;
        public String schemeId;
        public String urn;
        public String udf;
        
        public Boolean editName = false;
        public Boolean editEmail = false;
        public Boolean editMobile = false;
        public Boolean editGender = false;
        public Boolean editDob = false;
        public Boolean editHouseAddress = false;
        public Boolean editPincode = false;
        public Boolean editCity = false;
        public Boolean editState = false;
    }
}