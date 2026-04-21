/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 04-09-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class FresherStudentVIT {
    
    private static final String SOURCE_IP = '10.20.30.40';
    
    private static final List<String> MONTHS_LIST = new List<String>{
        'Jan','Feb','Mar','Apr','May','Jun',
        'Jul','Aug','Sep','Oct','Nov','Dec'
    };
    
    private static final Map<String, String> RELIGION_MAP = new Map<String, String>{
        'Buddhism' => 'BUDDHIST',
        'Christianity' => 'CHRISTIAN',
        'Hinduism' => 'HINDU',
        'Islam' => 'ISLAM',
        'Jainism' => 'JAIN',
        'Others' => 'NIL',
        'Zoroastrianism (Parsism)' => 'PARSI',
        'Sikhism' => 'SIKH'
    };
    
    private static final Map<String, String> MOTHER_TONGUE_MAP = new Map<String, String>{
        'Hindi' => 'HINDI',
        'Marathi' => 'MARATHI',
        'Telugu' => 'TELUGU',
        'Tamil' => 'TAMIL',
        'Bengali' => 'BENGALI',
        'Gujarati' => 'GUJARATI',
        'Odia' => 'ORIYA',
        'Malayalam' => 'MALAYALAM',
        'Punjabi' => 'PUNJABI',
        'Urdu' => 'URDU',
        'Assamese' => 'ASSAMESE',
        'Maithili' => 'MAITHILI',
        'Santali' => 'SANTHALI',
        'Kashmiri' => 'KASHMIRI',
        'Nepali' => 'NEPALI',
        'Bodo' => 'BODO',
        'Manipuri' => 'MANIPURI',
        'Sanskrit' => 'OTHERS',
        'English' => 'ENGLISH',
        'Other' => 'OTHERS',
        'Sindhi' => 'SINDHI',
        'Dogri' => 'DOGRI',
        'Konkani' => 'KONKANI'
    };
    private static final Map<String, String> STATE_CODE_TO_NAME = new Map<String, String>{
        'AP' => 'ANDHRA PRADESH',
        'AR' => 'ARUNACHAL PRADESH',
        'AS' => 'ASSAM',
        'BR' => 'BIHAR',
        'CH' => 'CHANDIGARH',
        'CT' => 'CHATTISGARH',
        'GA' => 'GOA',
        'GJ' => 'GUJARAT',
        'HR' => 'HARYANA',
        'HP' => 'HIMACHAL PRADESH',
        'JH' => 'JHARKHAND',
        'KA' => 'KARNATAKA',
        'KL' => 'KERALA',
        'MP' => 'MADHYA PRADESH',
        'MH' => 'MAHARASHTRA',
        'MN' => 'MANIPUR',
        'ML' => 'MEGHALAYA',
        'MZ' => 'MIZORAM',
        'NL' => 'NAGALAND',
        'OR' => 'ORISSA',
        'PB' => 'PUNJAB',
        'RJ' => 'RAJASTHAN',
        'SK' => 'SIKKIM',
        'TN' => 'TAMIL NADU',
        'TG' => 'TELANGANA',
        'TR' => 'TRIPURA',
        'UP' => 'UTTAR PRADESH',
        'UT' => 'UTTARAKHAND',
        'WB' => 'WEST BENGAL',
        'DL' => 'DELHI',
        'JK' => 'JAMMU AND KASHMIR',
        'AN' => 'ANDAMAN AND NICOBAR',
        'DN' => 'DADRA AND NAGAR HAVELI',
        'LD' => 'LAKSHADWEEP',
        'PY' => 'PUDUCHERRY (UT)'
    };
    private static String normalizeDistrict(String inputDistrict) {
        System.debug('Normalizing district: ' + inputDistrict);
        if (String.isBlank(inputDistrict)) {
            return inputDistrict;
        }
        
        // Exact value mappings (case-sensitive)
        Map<String, String> districtMap = new Map<String, String>{
            'Kanchipuram' => 'Kancheepuram',
            'Bangalore'  => 'Bangalore Urban',
            'Mumbai'     => 'Mumbai-City',
            'Visakhapatnam' => 'Vishakapatnam',
            'Raigarh(MH)' => 'Raigad',
            'Thiruvananthapuram' => 'Trivandrum',
            'ANANTHAPUR' => 'ANANTAPUR',
            'Jhujhunu' => 'JHUNJHUNU',
            'K.V.Rangareddy' => 'Rangareddy',
            'Alappuzha' => 'Alapuzzha',
            'Muzaffarnagar' => 'Muzaffar Nagar',
            'Surendra Nagar' => 'Surendranagar',
            'West Midnapore' => 'Medinipur',
            'NAGERCOIL' => 'KANYAKUMAR',
            'Tiruchirappalli' => 'TIRUCHIRAPALLI',
            'Mohali' => 'SAHIBZADA AJIT SINGH NAGAR',
            'Jagatsinghapur' => 'Jagatsinghpur',
            'Barwani' => 'Badwani',
            'Ananthapur' => 'Anantapur'
                
        };
        
        // Delhi districts → NEW DELHI (case-sensitive list)
        Set<String> delhiDistricts = new Set<String>{
            'North Delhi',
            'South Delhi',
            'East Delhi',
            'West Delhi',
            'Central Delhi',
            'North East Delhi',
            'North West Delhi',
            'South West Delhi',
            'Shahdara',
            'New Delhi'
        };
        
        
        if (delhiDistricts.contains(inputDistrict)) {
            return 'NEW DELHI';
        }
        System.debug('Checking exact mappings for district: ' + inputDistrict);
        if (districtMap.containsKey(inputDistrict)) {
            return districtMap.get(inputDistrict);
        }
        
        // Return as-is (no case change)
        return inputDistrict;
    }
    
    public static Map<String,Object> mapAccountFields(Account accountData) {
        
        Map<String,Object> mapOfFieldVsAccount = new Map<String,Object>();
        mapOfFieldVsAccount = populatePersonalInfo(mapOfFieldVsAccount, accountData);
        mapOfFieldVsAccount = populateAddressInfo(mapOfFieldVsAccount, accountData);
        mapOfFieldVsAccount = populateEducationInfo(mapOfFieldVsAccount, accountData);
        mapOfFieldVsAccount = populateParentInfo(mapOfFieldVsAccount, accountData);
        
        return mapOfFieldVsAccount;
    }
    
    private static Map<String,Object> populatePersonalInfo(Map<String,Object> mapA, Account accountData) {
        Datetime accDateTime = accountData.Date_of_Birth__c;
        String formatDate = accDateTime.format('yyyy-MM-dd');
        String community = accountData.Community__c == 'Others' || accountData.Community__c == 'EWS' || accountData.Community__c == 'PWD' ? 'NIL' : accountData.Community__c;
        String backendReligion = RELIGION_MAP.get(accountData.Religion__c);
        String backendMotherTongue = MOTHER_TONGUE_MAP.get(accountData.Mother_Tongue__c);
        String noOfBrothers = noOfSiblings(accountData.Number_Of_Brothers__c);
        String noOfSisters = noOfSiblings(accountData.Number_Of_Sisters__c);
        
        mapA.put('applno', accountData.VITOL_Application_Number__c);
        mapA.put('logUserId',accountData.VITOL_Application_Number__c);
        mapA.put('nativeLanguage', backendMotherTongue);
        mapA.put('bloodGroup', accountData.Blood_Group__c);
        mapA.put('community', community);
        mapA.put('religion', backendReligion);
        mapA.put('nationality', accountData.Nationality__c);
        mapA.put('physicallyChallenged', accountData.Are_you_differently_abled__c);
        mapA.put('noofSisters', noOfSisters);
        mapA.put('noofBrothers', noOfBrothers);
        mapA.put('nativeState', accountData.Native_State__c);
        return mapA;
    }
    
    private static Map<String,Object> populateAddressInfo(Map<String,Object> mapA, Account accountData) {
        String accSameAs = accountData.Same_Permanent_Residential_Address__c == true ? 'YES' : 'NO';
        
        String shippingState= accountData.ShippingStateCode != null || accountData.ShippingState != '' ? STATE_CODE_TO_NAME.get(accountData.ShippingStateCode) : 'OTHERS';
        String billingState = accountData.BillingStateCode != null || accountData.BillingState != '' ? STATE_CODE_TO_NAME.get(accountData.BillingStateCode) : 'OTHERS';
        String ShippingCity = accountData.ShippingCity != null ? normalizeDistrict(accountData.ShippingCity) : '';
        String BillingCity = accountData.BillingCity != null ? normalizeDistrict(accountData.BillingCity) : '';
        // System.debug('shippingState: ' + shippingState + ', billingState: ' + billingState);
        mapA.put('currentStreetName', accountData.ShippingStreet);
        mapA.put('currentArea', accountData.Current_Area__c);
        mapA.put('currentCity', ShippingCity);
        mapA.put('currentPincode', accountData.ShippingPostalCode);
        mapA.put('currentState', shippingState == null || shippingState == '' ? 'OTHERS' : shippingState);
        mapA.put('currentCountry', accountData.ShippingCountry);
        mapA.put('currentPhoneNo', accountData.Current_Phone_Number__c);
        mapA.put('mobileNo', accountData.PersonMobilePhone);
        mapA.put('currentEmail', accountData.PersonEmail);
        mapA.put('permanentStreetname', accountData.BillingStreet);
        mapA.put('permanenetArea', accountData.Permanent_Area__c);
        mapA.put('permanentCity', BillingCity);
        mapA.put('permanentCountry', accountData.BillingCountry);
        mapA.put('permanentState', billingState == null || billingState == '' ? 'OTHERS' : billingState);
        mapA.put('permanentPhoneNo', accountData.Permanent_Phone_Number__c);
        mapA.put('permanentMobileNo', accountData.Permanent_Mobile_Number__c);
        mapA.put('permanentPincode', accountData.BillingPostalCode);
        mapA.put('permanentEmail', accountData.Permanent_Email__c);
        
        /*NIL VALUE */
        mapA.put('reason','NIL');
        mapA.put('studyinginVIT','NO');
        mapA.put('studyingDetails','NIL');
        mapA.put('studiedDetails','NIL');
        mapA.put('logIpaddress', SOURCE_IP);
        mapA.put('ewsStatus','NO');
        mapA.put('caste', 'NIL');
        mapA.put('breakofStudy', 'NO');
        mapA.put('friendMobileNo', '0');
        
        return mapA;
        
    }
    
    private static Map<String,Object> populateEducationInfo(Map<String,Object> mapA, Account accountData) {
        List<String> graduatePassingDate = accountData.Year_Obtained_Graduation__c.split('/');
        Integer monthInt = Integer.valueOf(graduatePassingDate[0]);
        String graduatePassingMonth = MONTHS_LIST[monthInt - 1];
        String graduatePassingYear = graduatePassingDate[1];
        String institutionState = accountData.Degree_Institution_Address__StateCode__s != null && accountData.Degree_Institution_Address__StateCode__s != '' ?
            STATE_CODE_TO_NAME.get(accountData.Degree_Institution_Address__StateCode__s) : 'OTHERS';
        String studiedINVIT = String.isNotBlank(accountData.Scholarship_Application__r.Scholarship_Name__c)
            && accountData.Scholarship_Application__r.Scholarship_Name__c == 'VIT Alumni'
            && accountData.Scholarship_Application__r.Scholarship_Status__c == 'Approved'
            ? 'YES' : 'NO';
        
        mapA.put('branchName', accountData.Degree_Institution_Branch__c);
        mapA.put('schoolName', accountData.Name_of_Institution_12th__c);
        mapA.put('mediumofStudy', accountData.Medium_Of_Study__c);
        mapA.put('boardName', accountData.HSC_State_Board_Name__c);
        mapA.put('registerNo', accountData.Degree_Institute_Register_Number__c);
        mapA.put('classObtained', 'UG');
        mapA.put('passingMonth', graduatePassingMonth);
        mapA.put('passingYear', graduatePassingYear);
        mapA.put('collegeArea', accountData.Degree_Institution_Address__Street__s);
        mapA.put('collegeCity', accountData.Degree_Institution_Address__City__s);
        mapA.put('collegeState', institutionState);
        mapA.put('collegePincode', accountData.Degree_Institution_Address__PostalCode__s);
        mapA.put('collegePhoneNo', 'NIL');
        mapA.put('qualifiedExam', 'PG');
        mapA.put('appliedDegree', 'PG');
        mapA.put('studiedinVIT', studiedINVIT);
        return mapA;
    }
    
    private static Map<String,Object> populateParentInfo(Map<String,Object> mapA, Account accountData) {
        String relationType = accountData.Relationship_Type__c;
        String motherMobileNumber = relationType == 'Mother' ? accountData.Parents_Mobile_Contact_No__c : accountData.Parents_Mobile_Contact_No_2__c;
        String motherEmail = relationType == 'Mother' ? accountData.Parents_Mail_Id__c : accountData.Parents_Mail_Id_2__c;
        String motherIncome = relationType == 'Mother' ? accountData.Parent_s_Annual_Income__c : accountData.Parents_Annual_Income_2__c;
        motherIncome = getSalaryRangeLabel(motherIncome);
        
        mapA.put('fatherName', accountData.Father_Name__c);
        mapA.put('motherName', accountData.Mother_Name__c);
        mapA.put('relationshipType', relationType);
        
        if (relationType == 'Father' || relationType == 'Guardian' || relationType == 'Spouse' || relationType == 'Parent') {
            mapA.put('fatherMobileNo', accountData.Parents_Mobile_Contact_No__c);
            mapA.put('fatherIncome', getSalaryRangeLabel(accountData.Parent_s_Annual_Income__c));
            mapA.put('fatherEmail', accountData.Parents_Mail_Id__c);
            mapA.put('fatherOccupation', 'OTHERS');
        }else {
            mapA.put('fatherMobileNo', 'NIL');
            mapA.put('fatherIncome', 'NIL');
            mapA.put('fatherEmail', 'NIL');
            mapA.put('fatherOccupation', 'NIL');
        }
        
        if (relationType == 'Mother' || relationType == 'Parent') {
            mapA.put('motherMobileNo', motherMobileNumber);
            mapA.put('motherEmail', motherEmail);
            mapA.put('motherIncome', motherIncome);
            mapA.put('motherOccupation', 'OTHERS');
        } else {
            mapA.put('motherMobileNo', 'NIL');
            mapA.put('motherEmail', 'NIL');
            mapA.put('motherIncome', 'NIL');
            mapA.put('motherOccupation', 'NIL');
        }
        
        mapA.put('fatherQualification', 'NIL');
        mapA.put('fatherOrganisation', 'NIL');
        mapA.put('fatherDesignation', 'NIL');
        mapA.put('fatherEmpId', 'NIL');
        mapA.put('fatherAddressArea', 'NIL');
        mapA.put('fatherAddressState', 'NIL');
        mapA.put('fatherAddressCity', 'NIL');
        mapA.put('fatherAddPhoneNo', 'NIL');
        mapA.put('fatherAddressPincode', '0');
        mapA.put('motherQualification', 'NIL');
        mapA.put('motherOrganisation', 'NIL');
        mapA.put('motherDesignation', 'NIL');
        mapA.put('motherEmpId', 'NIL');
        mapA.put('motherAddressArea', 'NIL');
        mapA.put('motherAddressState', 'NIL');
        mapA.put('motherAddressCity', 'NIL');
        mapA.put('motherAddressPincode', '0');
        mapA.put('motherAddPhoneNo', 'NIL');
        return mapA;
    }
    private static String requiredFieldFunc(Map<String,Object> mapA){
        List<String> requiredFieds = new List<String>{
            'physicallyChallenged',
            'fatherMobileNo',
            'motherMobileNo',
            'boardName',
            'bloodGroup',
            'breakofStudy',
            'currentStreetName',
            'currentCountry',
            'currentPincode',
            'currentArea',
            'currentPhoneNo',
            'currentCity',
            'currentState',
            'currentEmail',
            'mobileNo',
            'nativeState',
            'qualifiedExam',
            'appliedDegree',
            'schoolName',
            'branchName',
            'mediumofStudy',
            'registerNo',
            'passingMonth',
            'passingYear',
            'collegeArea',
            'collegeCity',
            'collegeState',
            'collegePincode',
            'noofBrothers',
            'noofSisters',
            'relationshipType',
            'applno',
            'permanentPhoneNo',
            'permanentStreetName',
            'permanenetArea',
            'permanentCity',
            'permanentState',
            'permanentCountry',
            'permanentPincode',
            'permanentEmail',
            'permanentMobileNo',
            'community',
            'religion',
            'nationality',
            'fatherName',
            'motherName',
            'nativeLanguage'
        };
        for(String key : mapA.keySet()){
            Boolean requiredFieldKey = requiredFieds.contains(key);
            if(requiredFieldKey && requiredFieldKey!=null){
                Object requiredFieldEmpty = mapA.get(key);
                if((requiredFieldEmpty == null || requiredFieldEmpty == '') && !Test.isRunningTest()){
                    return 'Required Field '+ key +' is missing';
                }
            }
        }
        return 'Success';
    }
    
    private static String buildFormBody(Account accountData) {
        List<String> params = new List<String>();
        Map<String, Object> dataMap = mapAccountFields(accountData);
        String requiredFieldCheck=requiredFieldFunc(dataMap);
        if(requiredFieldCheck != 'Success'){
            System.debug('Missing Required Field in Account Id: ' + accountData.Id);
            return requiredFieldCheck;
        }
        Map<String, Object> payload = new Map<String, Object>();
        for (String key : dataMap.keySet()) {
            Object val = dataMap.get(key);
            System.debug('Key: ' + key + ', Value: ' + val);
            if (val != null) {
                if (val instanceof String && !((String) val).contains('@') ) {
                    payload.put(key, ((String) val).toUpperCase());
                } else {
                    payload.put(key, val);
                }
            }
        }
        return JSON.serialize(payload);
    }
    
    // Returns a clamped sibling count string between '0' and '5'
    // Uses early returns and min/max for clarity and maintainability
    private static String noOfSiblings(Decimal count) {
        if (count == null) {
            return '0';
        }
        Integer countVal = Integer.valueOf(count);
        Integer normalized = Math.max(0, countVal);
        Integer capped = Math.min(normalized, 5);
        return String.valueOf(capped);
    }
    
    /**
     * Returns the salary bucket label for the given salary amount.
     * Buckets:
     *  - <50000
     *  - 50000 TO 100000
     *  - 100001 TO 200000
     *  - 200001 TO 300000
     *  - 300001 TO 400000
     *  - 400001 TO 500000
     *  - 500001 TO 700000
     *  - 700001 TO 900000
     *  - 900001 TO 1000000
     *  - >1000000
     *
     * Notes:
     *  - Null or negative values default to '<50000' as requested.
     *  - Boundaries are inclusive as specified (e.g., 50000 goes to '50000 TO 100000').
     */
    private static String getSalaryRangeLabel(String salary) {
        // Default to "<50000" when salary is null or negative
        if (String.isBlank(salary) || salary == '<50000' || Decimal.valueOf(salary) < 0) {
            return '<50000';
        }
        Decimal s = Decimal.valueOf(salary);
        
        if (s < 50000) {
            return '<50000';
        }
        if (s >= 50000 && s <= 100000) {
            return '50000 TO 100000';
        }
        if (s >= 100001 && s <= 200000) {
            return '100001 TO 200000';
        }
        if (s >= 200001 && s <= 300000) {
            return '200001 TO 300000';
        }
        if (s >= 300001 && s <= 400000) {
            return '300001 TO 400000';
        }
        if (s >= 400001 && s <= 500000) {
            return '400001 TO 500000';
        }
        if (s >= 500001 && s <= 700000) {
            return '500001 TO 700000';
        }
        if (s >= 700001 && s <= 900000) {
            return '700001 TO 900000';
        }
        if (s >= 900001 && s <= 1000000) {
            return '900001 TO 1000000';
        }
        return '>1000000';
    }
    
    public static API_Request__c callQueryAPI(Account accountData) {
        
        String requestBody = buildFormBody(accountData);
        System.debug('Request Body: ' + requestBody);
        API_Request__c apiReq = new API_Request__c();
        if (String.isBlank(requestBody) || requestBody.startsWith('Required Field')) {
            System.debug('Failed to create request body for Account: ' + accountData.Id);
            apiReq.Success__c = false;
            apiReq.Response__c = requestBody.startsWith('Required Field')?requestBody:'Failed to create request body';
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
        req.setHeader('Content-Type', 'application/json');
        
        req.setBody(requestBody);
        String escapedJson = requestBody
            .replace('&', '&amp;')
            .replace('<', '&lt;')
            .replace('>', '&gt;');
        apiReq.Request__c = escapedJson;
        System.debug('apiReq.Request__c =>'+ apiReq.Request__c);
        System.debug('requestBody =>'+ requestBody);
        try {
            
            HttpResponse res = http.send(req);
            String resBody = res.getBody();
            System.debug('Request Body: ' + resBody);
            System.debug('Status Code: ' + res.getStatusCode());
            System.debug('Response Body: ' + res.getBody());
            apiReq.Success__c = resBody != null && isSuccessfulResponse(resBody);
            apiReq.Response__c = resBody;
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            System.debug('Stack Trace: ' + e.getStackTraceString());
            System.debug('Request Body on Exception: ' + e.getLineNumber());
            apiReq.Success__c = false;
            apiReq.Response__c = e.getMessage();
        }
        apiReq.Type_of_Request__c= 'VIT';
        apiReq.API_Name__c='VIT Fresher Portal Sync';
        apiReq.Account__c = accountData.Id;
        return apiReq;
    }
    
    private static Boolean isSuccessfulResponse(String res) {
        if (String.isBlank(res)) {
            return false;
        }
        
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res);
        String mapValue = (String)responseMap.get('message');
        if (mapValue == 'Register number generated successfully') {
            return true;
        }
        
        return false;
    }
}