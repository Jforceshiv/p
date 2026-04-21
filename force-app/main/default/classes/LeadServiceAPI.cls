/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 02-26-2026
 * @last modified by  : SHIV GUPTA
 **/
@RestResource(urlMapping='/leadcreate/v1')
global without sharing class LeadServiceAPI {
    
    @HttpPost
    global static Response createRecord() {
        
        Response response = new Response();
        RestRequest req = RestContext.request;
        String jsonString = req.requestbody.toString();
        
        // Convert JSON string to RequestData wrapper
        RequestData data;
        try {
            data = (RequestData) JSON.deserialize(jsonString, RequestData.class);
            System.debug('Data--->' + data);
        }
        catch (Exception ex) {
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
        
        Batch__c batchId = getBatchId(data.program);
        if (batchId == null) {
            response.status = 'error';
            response.message = 'Validation failed: Field Program is not valid.';
            RestContext.response.statusCode = 400;
            return response;
        }
        
        try {
            Lead objLead = new Lead(
                FirstName            = nameParts.get('FirstName'),
            LastName             = nameParts.get('LastName'),
            Email                = data.email,
            MobilePhone          = data.phone,
            Education_Level__c   = data.educationLevel,
            Work_Experience__c   = data.workExperience,
            LeadSource           = 'Emeritus - Web',
            Batch__c             = batchId.Id,
            Specialization__c    = data.specialisation,
            City                 = data.city,
            Utm_Campaign__c      = data.utmCampaign,
            Utm_Campaign_Id__c   = data.utmCampaignId,
            Utm_Adset_Id__c      = data.utmAdsetId,
            Utm_Ad_Id__c         = data.utmAdId,
            Utm_Exp__c           = data.utmExp,
            Gclid__c             = data.gclid,
            School__c            = batchId.School__c,
            Program__c           = batchId.Program__c,
            Utm_Medium_Insead__c = data.utmMediumInsead,
            Utm_Medium__c        = data.utmMedium,
            Utm_Intent__c        = data.utmIntent,
            Utm_Term__c          = data.utmTerm,
            Utm_Placement__c     = data.utmPlacement,
            Utm_Content__c       = data.utmContent,
            Utm_Source__c        = data.utmSource,
            Country              = data.country
                );
            objLead.State = CityStateService.getStateByCity(objLead.City);
            System.debug('objLead--->'+objLead);
            objLead = InsertLeadHandler.insertLead(objLead);
            // insert objLead;
            // Id objId = objLead.Id;
            // List<Lead> lstLead = [SELECT Id, Name, Reference_Number__c FROM Lead WHERE Id = :objId LIMIT 1];
            if (objLead != null && objLead.Reference_Number__c != null) {
                response.referenceNumber = objLead.Reference_Number__c;
            }
            
            response.recordId = objLead.Id;
            response.status = 'success';
            RestContext.response.statusCode = 200;
            
        } catch (Exception e) {
            // if(string.valueof(e).contains('duplicate value found') && string.valueof(e).contains('Check_Duplicate_For_Email__c') || string.valueof(e).contains('duplicate value found') && string.valueof(e).contains('Check_Duplicate_For_Mobile__c')){
                // List<Lead> lstLeadDuplicate = [SELECT Id,Reference_Number__c,Name,I_Don_t_have_Surname_Last_Name__c,Email,MobilePhone  FROM Lead WHERE (Email=:data.Email OR MobilePhone=:data.Phone)  AND LeadSource = 'Emeritus - Web' LIMIT 1];
                // if (!lstLeadDuplicate.isEmpty() && lstLeadDuplicate[0].Reference_Number__c != null) {
                    //     response.referenceNumber = lstLeadDuplicate[0].Reference_Number__c;
                // }
                // response.recordId = lstLeadDuplicate[0].Id;
                // response.status = 'success';
                // RestContext.response.statusCode = 200;
            // }
            // /* If duplicate found for both Email and Mobile */
            // else{
                //  response.status = 'error';
                //  response.message = 'Processing failed: ' + e.getMessage();
                //  RestContext.response.statusCode = 500;
            // }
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
            'country'         => data.country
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
        Schema.DescribeFieldResult workExpFieldDescribe = Lead.Work_Experience__c.getDescribe();
        List<Schema.PicklistEntry> workExpEntries = workExpFieldDescribe.getPicklistValues();
        List<String> workEXPOptions = new List<String>();
        for (Schema.PicklistEntry entry : workExpEntries) {
            workEXPOptions.add(entry.getValue());
        }
        
        if (!workEXPOptions.contains(data.workExperience)) {
            return 'Validation failed: Field Work Experience is not valid.';
        }
        if(!Pattern.matches('^[a-zA-Z\\s\\.]+', data.fullName)) {
            return 'Please enter a valid Full Name using alphabets only.';
        }
        
        if (!Pattern.matches('^\\d{10}$', data.phone) && data.country == 'India') {
                return 'Validation failed: Field phone must be exactly 10 digits.';
            }
            if(!Pattern.matches('^\\d+$', data.phone)){
                return 'Validation failed: Field phone must be using Number only.';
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
                 * @param program
                 * @return String
                 **/
                private static Batch__c getBatchId(String program) {
                    List<Batch__c> batchList = [
            SELECT Id, School__c, Program__c 
            FROM Batch__c 
            WHERE Is_Visible_On_Landing_Page__c = TRUE 
                AND Is_Active__c = TRUE 
                AND Program__r.Name = :program 
            LIMIT 1
        ];
                    if (!batchList.isEmpty()) {
                        return batchList[0];
                    }
                    return null;
                }
                
                /**
                 * @description
                 * @author @BK | 21-05-2025
                 * @param fullName
                 * @return Map<String, String>
                 **/
                private static Map<String, String> splitFullName(String fullName) {
                    Map<String, String> nameParts = new Map<String, String>();
                    List<String> lstLeadName = fullName != null ? fullName.trim().split(' ') : new List<String>();
                    if (lstLeadName.size() > 0) {
                        if (lstLeadName.size() == 1) {
                            nameParts.put('FirstName', lstLeadName[0]);
                            nameParts.put('LastName', '.');
                        } else {
                            nameParts.put('FirstName', fullName.substringBefore(lstLeadName[lstLeadName.size() - 1]));
                            nameParts.put('LastName', lstLeadName[lstLeadName.size() - 1]);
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
                    global String apiKey;
                    global String city;
                    global String utmCampaign;
                    global String utmSource;
                    global String utmMedium;
                    global String utmContent;
                    global String utmPlacement;
                    global String utmTerm;
                    global String utmCampaignId;
                    global String utmAdsetId;
                    global String utmAdId;
                    global String utmExp;
                    global String gclid;
                    global String utmMediumInsead;
                    global String utmIntent;
                    global String country;
                    
                }
                
                global class Response {
                    global String status;
                    global String message;
                    global String recordId;
                    global String referenceNumber;
                }
            }