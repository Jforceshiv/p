/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 12-30-2025
 * @last modified by  : SHIV GUPTA
 **/
public with sharing class AccountAPIHandler {
    public static Map<String,Object> mapAccountFields(Account accountData) {
        Map<String,Object> mapOfFieldVsAccount = new Map<String,Object>();
        List<String> MONTHS = new List<String>{
            'Jan','Feb','Mar','Apr','May','Jun',
            'Jul','Aug','Sep','Oct','Nov','Dec'
        };
        Map<String, String> RELIGION_FRONTEND_TO_BACKEND = new Map<String, String>{
            'Buddhism' => 'BUDDHIST',
            'Christianity' => 'CHRISTIAN',
            'Hinduism' => 'HINDU',
            'Islam' => 'ISLAM',
            'Jainism' => 'JAIN',
            'Others' => 'NIL',
            'Zoroastrianism (Parsism)' => 'PARSI',
            'Sikhism' => 'SIKH'
        };
        Map<String, String> MOTHER_TONGUE_FRONTEND_TO_BACKEND =new Map<String, String>{
            'Hindi'     => 'HINDI',
            'Marathi' => 'MARATHI',
            'Telugu'      => 'TELUGU',
            'Tamil'      => 'TAMIL',
            'Bengali'  => 'BENGALI',
            'Gujarati' => 'GUJARATI',
            'Odia'  => 'ORIYA',
            'Malayalam'      => 'MALAYALAM',
            'Punjabi'     => 'PUNJABI',
            'Urdu'     => 'URDU',
            'Assamese'      => 'ASSAMESE',
            'Maithili'  => 'MAITHILI',
            'Santali'  => 'SANTHALI',
            'Kashmiri' => 'KASHMIRI',
            'Nepali' => 'NEPALI',
            'Bodo'  => 'BODO',
            'Manipuri' => 'MANIPURI',
            'Sanskrit'  => 'OTHERS',
            'English' => 'ENGLISH',
            'Other' => 'OTHERS',
            'sindhi'=>'SINDHI',
            'dogri'=>'DOGRI',
            'konkani'=>'KONKANI'
                
        };
        String relationType=accountData.Relationship_Type__c;
        Datetime accDateTime = accountData.Date_of_Birth__c;
        String formatDate= accDateTime.format('yyyy-MM-dd');
        String community=accountData.Community__c=='Others'?'NIL':accountData.Community__c;
        String frontendReligion = accountData.Religion__c; // e.g. "Hinduism"
        
        String backendReligion = RELIGION_FRONTEND_TO_BACKEND.get(frontendReligion);
        String frontendMotherTongue = accountData.Mother_Tongue__c; // e.g. "Hinduism"
        String backendMotherTongue = MOTHER_TONGUE_FRONTEND_TO_BACKEND.get(frontendMotherTongue);
        String Name=accountData.FirstName+' '+accountData.LastName;
        List<String> graduatePassingDate = accountData.Year_Obtained_Graduation__c.split('/');
        String accSameAs=accountData.Same_Permanent_Residential_Address__c == true?'YES':'NO';
        Integer monthInt = Integer.valueOf(graduatePassingDate[0]);
        String graduatePassingMonth = MONTHS[monthInt - 1];
        String graduatePassingYear=graduatePassingDate[1];
        String motherMobileNumber = relationType == 'Mother'?accountData.Parents_Mobile_Contact_No__c:accountData.Parents_Mobile_Contact_No_2__c;
        String motherEmail = relationType == 'Mother'?accountData.Parents_Mail_Id__c:accountData.Parents_Mail_Id_2__c;
        String motherIncome = relationType == 'Mother'?accountData.Parent_s_Annual_Income__c:accountData.Parents_Annual_Income_2__c;
        String motherOccupation = relationType == 'Mother'?accountData.Occupation__c:accountData.Parents_Occupation_2__c;
        
        mapOfFieldVsAccount.put('applno', accountData.Application_Confirmation_Number__c);
        mapOfFieldVsAccount.put('studentName', Name);
        mapOfFieldVsAccount.put('gender', accountData.Gender__c);
        mapOfFieldVsAccount.put('nativeLanguage', backendMotherTongue);
        mapOfFieldVsAccount.put('bloodGroup', accountData.Blood_Group__c);
        mapOfFieldVsAccount.put('community', community);
        mapOfFieldVsAccount.put('registerNumber', accountData.Reference_Number__c);
        mapOfFieldVsAccount.put('religion', backendReligion);
        //mapOfFieldVsAccount.put('communityCaste', accountData.communityCaste);
        mapOfFieldVsAccount.put('nationality', accountData.Nationality__c);
        mapOfFieldVsAccount.put('hosteller', 'No');
        mapOfFieldVsAccount.put('currentStreetName', accountData.BillingStreet);
        mapOfFieldVsAccount.put('currentArea', accountData.Current_Area__c);
        mapOfFieldVsAccount.put('currentCity', accountData.BillingCity);
        mapOfFieldVsAccount.put('currentPincode', accountData.BillingPostalCode);
        mapOfFieldVsAccount.put('currentState', accountData.BillingState);
        mapOfFieldVsAccount.put('currentCountry', accountData.BillingCountry);
        mapOfFieldVsAccount.put('currentPhoneNumber', accountData.Current_Phone_Number__c);
        mapOfFieldVsAccount.put('currentMobileNumber', accountData.PersonMobilePhone);
        mapOfFieldVsAccount.put('currentEmail', accountData.PersonEmail);
        mapOfFieldVsAccount.put('aadharno', accountData.Aadhar_Number__c);
        mapOfFieldVsAccount.put('permanentArea', accountData.Permanent_Area__c);
        mapOfFieldVsAccount.put('permanentCity', accountData.ShippingCity);
        mapOfFieldVsAccount.put('permanentCountry', accountData.ShippingCountry);
        mapOfFieldVsAccount.put('permanentPhoneNumber', accountData.Permanent_Phone_Number__c);
        mapOfFieldVsAccount.put('permanentMobileNumber', accountData.Permanent_Mobile_Number__c);
        mapOfFieldVsAccount.put('permanentPincode', accountData.Permanent_Mobile_Number__c);
        mapOfFieldVsAccount.put('sameas', accSameAs	);/**what */
            mapOfFieldVsAccount.put('physicalChallenged', accountData.Are_you_differently_abled__c);
        
        mapOfFieldVsAccount.put('nativeState', accountData.Native_State__c);
        
        mapOfFieldVsAccount.put('branch', accountData.Degree_Institution_Branch__c);
        mapOfFieldVsAccount.put('schoolName', accountData.Name_of_Institution_12th__c);
        mapOfFieldVsAccount.put('mediumOfStudy', accountData.Medium_Of_Study__c);
        mapOfFieldVsAccount.put('boardName', accountData.HSC_State_Board_Name__c);
        mapOfFieldVsAccount.put('registerNumber', accountData.Degree_Institute_Register_Number__c);/** */
            mapOfFieldVsAccount.put('classObtained', accountData.Class_Obtained__c);/* doubt* */
            mapOfFieldVsAccount.put('passingMonth', graduatePassingMonth);
        mapOfFieldVsAccount.put('passingYear', graduatePassingYear);
        
        mapOfFieldVsAccount.put('collegeCity', accountData.Degree_Institution_Address__City__s);
        mapOfFieldVsAccount.put('collegeState', accountData.Degree_Institution_Address__StateCode__s);
        mapOfFieldVsAccount.put('collegePincode', accountData.Degree_Institution_Address__PostalCode__s);
        
        //mapOfFieldVsAccount.put('breakOfStudy', accountData.Break_Of_Study__c);
        
        
        mapOfFieldVsAccount.put('numberOfSisters', accountData.Number_Of_Sisters__c);
        mapOfFieldVsAccount.put('fatherName', accountData.Father_Name__c);
        mapOfFieldVsAccount.put('motherName', accountData.Mother_Name__c);
        mapOfFieldVsAccount.put('qualifiedExam', 'UG');
        mapOfFieldVsAccount.put('appliedDegree', 'PG');
        mapOfFieldVsAccount.put('relationshipType', accountData.Relationship_Type__c);
        
        
        if(relationType == 'Father' || relationType == 'Guardian' || relationType == 'Parent'){
            mapOfFieldVsAccount.put('fatherMobileNumber', accountData.Parents_Mobile_Contact_No__c);
            mapOfFieldVsAccount.put('fatherIncome', accountData.Parents_Mail_Id__c);
            mapOfFieldVsAccount.put('fatherEmail', accountData.Parent_s_Annual_Income__c);
            mapOfFieldVsAccount.put('fatherOccupation', accountData.Occupation__c);
        }
        else if(relationType == 'Mother' || relationType == 'Parent'){
            mapOfFieldVsAccount.put('motherMobileNumber', motherMobileNumber);
            mapOfFieldVsAccount.put('motherEmail', motherEmail);
            mapOfFieldVsAccount.put('motherIncome', motherIncome);
            mapOfFieldVsAccount.put('motherOccupation', motherOccupation);
        }
        
        mapOfFieldVsAccount.put('permanentStreetName', accountData.ShippingStreet);
        mapOfFieldVsAccount.put('permanentState', accountData.ShippingStateCode);
        mapOfFieldVsAccount.put('permanentEmail', accountData.Permanent_Email__c);
        mapOfFieldVsAccount.put('numberOfBrothers', accountData.Number_Of_Brothers__c);
        mapOfFieldVsAccount.put('dob', formatDate);
        
        return mapOfFieldVsAccount;
    }
    private static String buildFormBody(Account accountData) {
        List<String> params = new List<String>();
        Map<String, Object> dataMap = mapAccountFields(accountData);
        for (String key : dataMap.keySet()) {
            Object val = dataMap.get(key);
            System.debug('Key: ' + key + ', Value: ' + val);
            if (val != null) {
                String valueStr;
                System.debug('val---->'+val);
                // Check datatype
                
                valueStr = ((String) val).toUpperCase();
                
                
                params.add(
                    key + '=' + EncodingUtil.urlEncode(valueStr, 'UTF-8')
                    );
            }
            
        }
        return String.join(params, '&');
    }
    public static API_Request__c callQueryAPI(Account accountData) {
        
        String requestBody = buildFormBody(accountData);
        System.debug('Request Body: ' + requestBody);
        API_Request__c apiReq = new API_Request__c();
        if (String.isBlank(requestBody)) {
            System.debug('Failed to create request body for Account: ' + accountData.Id);
            apiReq.Success__c = false;
            apiReq.Response__c = 'Failed to create request body';
            apiReq.Type_of_Request__c= 'VIT';
            apiReq.API_Name__c='VIT Fresher Portal Sync';
            apiReq.Account__c = accountData.Id;
            return apiReq;
        }
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(
            'callout:VTOPGateway/onlinestudent/admissions/saveStudentProfileDetails'
            );
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        
        //req.setTimeout(30000);
        
        req.setBody(requestBody);
        apiReq.Request__c = requestBody;
        try {
            
            HttpResponse res = http.send(req);
            String resBody = res.getBody();
            System.debug('Request Body: ' + resBody);
            System.debug('Status Code: ' + res.getStatusCode());
            System.debug('Response Body: ' + res.getBody());
            
            apiReq.Response__c = resBody;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            System.debug('Stack Trace: ' + e.getStackTraceString());
            System.debug('Request Body on Exception: ' + e.getLineNumber());
            apiReq.Success__c = false;
            apiReq.Response__c = e.getMessage();
        }
        apiReq.Type_of_Request__c= 'VIT';
        apiReq.API_Name__c='VIT Portal Sync';
        apiReq.Account__c = accountData.Id;
        return apiReq;
    }
    
    
    
}
// PG
//     UG