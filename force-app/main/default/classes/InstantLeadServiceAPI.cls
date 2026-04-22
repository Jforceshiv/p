/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 11-05-2025
 * @last modified by  : SHIV GUPTA
 **/
@RestResource(urlMapping='/leadservice/v1')
global without sharing class InstantLeadServiceAPI {
    
    @HttpPost
    global static Response createRecord() {
        
        Response response = new Response();
        RestRequest req = RestContext.request;
        String jsonString = req.requestbody.toString();
        List<String> leadSourceData = new List<String>{
            'Service Provider - Web',
            'Service Provider - Corporate',
            'Service Provider - Event',
            'Service Provider - Referral',
            'Service Provider - Webinar',
            'Service Provider - Database',
            'Service Provider - Others'
        };
        
        List<String> leadSubSourceData = new List<String>{
            'Web - Affiliate',
            'Web - Organic',
            'Web - Other Biddable',
            'Web - Search'
                
        };
        
        
        // Convert JSON string to RequestData wrapper
        RequestData data;
        try {
            data = (RequestData) JSON.deserialize(jsonString, RequestData.class);
        } catch (Exception ex) {
            response.status = 'error';
            response.message = 'Invalid JSON: ' + ex.getMessage();
            RestContext.response.statusCode = 400;
            return response;
        }
        
        // Validation: Check for blank required fields and specify which field is missing
        String missingField = getMissingField(data);
        if (String.isNotBlank(missingField)) {
            response.status = 'error';
            response.message = 'Validation failed: Field ' + missingField + ' is required and must not be blank.';
            RestContext.response.statusCode = 400;
            return response;
        }
        
        // Split full name into first and last name
        Map<String, String> nameParts = splitFullName(data.fullName);
        
        String validationMessage = validateFields(data);
        if (String.isNotBlank(validationMessage)) {
            response.status = 'error';
            response.message = validationMessage;
            RestContext.response.statusCode = 400;
            return response;
        }
        
        Id batchId = getBatchId(data.program);
        if(batchId == null) {
            response.status = 'error';
            response.message = 'Validation failed: Field Program is not valid.';
            RestContext.response.statusCode = 400;
            return response;
        }
        
        try {
            // 1. Get authentication details from requests
            String apiKey = data.apiKey;
            String spId = data.serviceProviderId;
            
            // 2. Authenticate and get partner user ID
            Service_Provider_User__c serviceProviderUser = authenticatePartner(apiKey, spId);
            
            // 3. Create record as the partner user
            if (serviceProviderUser != null) {
                Instant_Lead__c newInstantLead = new Instant_Lead__c(
                    OwnerId = serviceProviderUser.User__c,
                First_Name__c = nameParts.get('FirstName'),
                Last_Name__c = nameParts.get('LastName'),
                Email__c = data.email,
                Mobile_Number__c = data.phone,
                Education_Level__c = data.educationLevel,
                Work_Experience__c = data.workExperience,
                // Lead_Source__c = 'Service Provider - Referral',
                // Lead_Subsource__c = 'None',
                
                RecordTypeId = Schema.SObjectType.Instant_Lead__c.getRecordTypeInfosByName().get('Service Provider Lead').getRecordTypeId(),
                Batch__c = batchId,
                Specialisation__c = data.specialisation,
                City__c = data.city,
                SP_Lead_Campaign__c=data.SPLeadCampaign
                    
                );
                if (data.leadSourceData != null && leadSourceData.contains(data.leadSourceData)) {
                    
                    newInstantLead.Lead_Source__c = data.leadSourceData;
                    newInstantLead.Lead_Subsource__c = 'None';
                    
                    
                    
                    // Handle Service Provider - Web logic
                    if (data.leadSourceData == 'Service Provider - Web') {
                        if (data.leadSubSourceData != null && leadSubSourceData.contains(data.leadSubSourceData)) {
                            newInstantLead.Lead_Subsource__c = data.leadSubSourceData;
                            
                        }
                        else {
                            newInstantLead.Lead_Subsource__c = 'Web - Organic';
                        }
                        newInstantLead.Lead_Source_Details__c = 'None';
                    }
                    else if(data.leadSourceData != null && leadSourceData.contains(data.leadSourceData) && data.leadSourceData == 'Service Provider - Referral') {
                        // Default fallback when Lead Source is invalid or null
                        newInstantLead.Lead_Source_Details__c = 'Referral';
                    }
                    
                    else{
                        newInstantLead.Lead_Source_Details__c = 'None';
                    }
                    
                }
                else{
                    newInstantLead.Lead_Source__c = 'Service Provider - Referral';
                    newInstantLead.Lead_Subsource__c = 'None';
                    newInstantLead.Lead_Source_Details__c = 'Referral';
                }
                
                
                
                insert newInstantLead;
                Id objId = newInstantLead.Id;
                List<Instant_Lead__c> lstInstantLead=[SELECT Name,Lead__c,Lead__r.Reference_Number__c FROM Instant_Lead__c WHERE Id=:objId LIMIT 1 ];
                if(!lstInstantLead.isEmpty() && lstInstantLead[0].Lead__r.Reference_Number__c != null) {
                    response.referenceNumber = lstInstantLead[0].Lead__r.Reference_Number__c;
                }
                
                
                response.recordId = newInstantLead.Id;
                response.status = 'success';
                RestContext.response.statusCode = 200;
                
            } else {
                response.status = 'error';
                response.message = 'Authentication failed: Invalid API key or Service Provider ID.';
                RestContext.response.statusCode = 401;
            }
        } catch (Exception e) {
            response.status = 'error';
            response.message = 'Processing failed: ' + e.getMessage();
            RestContext.response.statusCode = 500;
        }
        
        return response;
    }
    
    /**
     * @description
     * @author @BK | 19-05-2025
     * @param data
     * @return String
     **/
    private static String getMissingField(RequestData data) {
        Map<String, String> fields = new Map<String, String>{
            'fullName'         => data.fullName,
            'email'            => data.email,
            'phone'            => data.phone,
            'educationLevel'   => data.educationLevel,
            'workExperience'   => data.workExperience,
            'program'          => data.program,
            'serviceProviderId'=> data.serviceProviderId,
            'apiKey'           => data.apiKey
        };
        for (String key : fields.keySet()) {
            if (String.isBlank(fields.get(key))) return key;
        }
        return null;
    }
    
    /**
     * @description
     * @author @BK | 20-05-2025
     * @param data
     * @return String
     **/
    private static String validateFields(RequestData data) {
        // Validate Work Experience picklist
        Schema.DescribeFieldResult workExpFieldDescribe = Instant_Lead__c.Work_Experience__c.getDescribe();
        List<Schema.PicklistEntry> workExpEntries = workExpFieldDescribe.getPicklistValues();
        List<String> workEXPOptions = new List<String>();
        for(Schema.PicklistEntry entry : workExpEntries) {
            workEXPOptions.add(entry.getValue());
        }
        if(!workEXPOptions.contains(data.workExperience)) {
            return 'Validation failed: Field Work Experience is not valid.';
        }
        
        // Validate mobile: must be exactly 10 digits
        if (!Pattern.matches('^\\d{10}$', data.phone)) {
                    return 'Validation failed: Field phone must be exactly 10 digits.';
                }
                
                // Validate email format
                if (!Pattern.matches('^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$', data.email)) {
                            return 'Validation failed: Field email is not a valid email address.';
                        }
                        
                        return null;
                    }
                    
                    /**
                     * @description
                     * @author @BK | 19-05-2025
                     * @param apiKey
                     * @param spId
                     * @return Service_Provider_User__c
                     **/
                    private static Service_Provider_User__c authenticatePartner(String apiKey, String spId) {
                        List<Service_Provider_User__c> serviceProviders = [SELECT Id,Service_Provider__c,User__c FROM Service_Provider_User__c WHERE Head__c=TRUE AND Service_Provider__r.Is_Active__c=TRUE AND Service_Provider__r.Api_Key__c=:apiKey AND Service_Provider__c=:spId AND Service_Provider__r.RecordType.Name='Service Provider' AND User__r.IsActive=TRUE LIMIT 1];
                        if (!serviceProviders.isEmpty()) {
                            return serviceProviders[0];
                        }
                        return null;
                    }
                    
                    /**
                     * @description
                     * @author @BK | 19-05-2025
                     * @param program
                     * @return String
                     **/
                    private static Id getBatchId(String program) {
                        List<Batch__c> batchList = [SELECT Id FROM Batch__c WHERE Is_Visible_On_Landing_Page__c=TRUE AND Is_Active__c=TRUE AND Program__r.Name=:program LIMIT 1];
                        if (!batchList.isEmpty()) {
                            return batchList[0].Id;
                        }
                        return null;
                    }
                    
                    /**
                     * @description
                     * @author @BK | 21-05-2025
                     * @param fullName
                     * @return Map<String, String>
                     **/
                    private static Map<String,String> splitFullName(String fullName) {
                        Map<String,String> nameParts = new Map<String,String>();
                        List<String> lstLeadName = fullName != null ? fullName.trim().split(' ') : new List<String>();
                        if(lstLeadName.size() > 0){
                            if(lstLeadName.size() == 1){
                                nameParts.put('FirstName', lstLeadName[0]);
                                nameParts.put('LastName', '.');
                            } else {
                                nameParts.put('FirstName', lstLeadName[0]);
                                nameParts.put('LastName', fullName.substringAfter(' '));
                            }
                        }
                        return nameParts;
                    }
                    
                    global class RequestData {
                        global String fullName;
                        global String email;
                        global String phone;
                        global String educationLevel;
                        global String workExperience;
                        global String program;
                        global String specialisation;
                        global String serviceProviderId;
                        global String SPLeadCampaign;
                        global String leadSourceData;
                        global String leadSubSourceData;
                        global String apiKey;
                        global String city;
                    }
                    
                    global class Response {
                        global String status;
                        global String message;
                        global String recordId;
                        global String referenceNumber;
                    }
                }