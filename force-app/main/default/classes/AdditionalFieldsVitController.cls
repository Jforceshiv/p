public without sharing class AdditionalFieldsVitController {

    public String recordId;
    public Boolean isRecordIdFetched;
    public Account objAccount {get;set;}
    public String postalCode {get;set;}
    public String postalCodeMessage {get;set;}
    public String addressType {get;set;}
    public String errorMessage {get;set;}
    public Boolean isFormFilled {get;set;}
    public String isReviewSubmit {get;set;}

    public AdditionalFieldsVitController() {
        isRecordIdFetched = false;
        isFormFilled = false;
        getEducationalBoardName();
    }

    public Id getRecordId() {
        return this.recordId;
    }

    public void setRecordId(Id recordId) {
        if(String.isBlank(this.recordId) && !isRecordIdFetched) {
            this.recordId = recordId;
            objAccount = getRecordDetails(this.recordId);
            FieldValidationResult fieldValidationResult = checkForEmptyFields(objAccount);
            system.debug('fieldValidationResult ---> '+ JSON.serialize(fieldValidationResult));
            isFormFilled = !fieldValidationResult.hasEmptyFields && objAccount.Additional_Field_Filled_Date_Time__c != null;
            objAccount.Id = null;
        }
    }

    public PageReference saveAdditionalDetails() {
        try {
            objAccount.Id = recordId;
            if (isReviewSubmit == 'true') {
                objAccount.Additional_Field_Filled_Date_Time__c = Datetime.now();
                isReviewSubmit = null;
            }
            update objAccount;
            objAccount.Id = null;
            return null;
        } catch (Exception e) {
            system.debug(e + '---> ' + e.getStackTraceString() + '---> ' + e.getMessage());
            return null;
        }

    }

    public void updateAddressDetails() {
        if(String.isNotBlank(postalCode)) {
            try {
                // Create an instance of GeocodeController
                GeocodeController geocodeController = new GeocodeController();
                
                // Call the processGeocode method
                GeocodeResult result = geocodeController.processGeocode(postalCode, System.Label.GeoCodeServiceType);
                
                // Handle the result
                handleGeocodeResult(result);
            } catch (Exception error) {
                postalCodeMessage = 'Error fetching address details. Please try again.';
                System.debug('Error on ' + error.getMessage());
            }
        }
    }
        
    // Method to process the result
    private void handleGeocodeResult(GeocodeResult result) {
            // Example of processing the result
            System.debug('City: ' + result.city);
            System.debug('State: ' + result.state);
            System.debug('Country: ' + result.country);
            System.debug('Message: ' + result.postalCodeMessage);
            
            Map<String, String> stateCodes = new Map<String, String>{
                'Andhra Pradesh' => 'AP',
                'Arunachal Pradesh' => 'AR',
                'Assam' => 'AS',
                'Bihar' => 'BR',
                'Chhattisgarh' => 'CT',
                'Goa' => 'GA',
                'Gujarat' => 'GJ',
                'Haryana' => 'HR',
                'Himachal Pradesh' => 'HP',
                'Jharkhand' => 'JH',
                'Karnataka' => 'KA',
                'Kerala' => 'KL',
                'Madhya Pradesh' => 'MP',
                'Maharashtra' => 'MH',
                'Manipur' => 'MN',
                'Meghalaya' => 'ML',
                'Mizoram' => 'MZ',
                'Nagaland' => 'NL',
                'Odisha' => 'OR',
                'Punjab' => 'PB',
                'Rajasthan' => 'RJ',
                'Sikkim' => 'SK',
                'Tamil Nadu' => 'TN',
                'Telangana' => 'TG',
                'Tripura' => 'TR',
                'Uttar Pradesh' => 'UP',
                'Uttarakhand' => 'UT',
                'West Bengal' => 'WB',
                'Delhi' => 'DL',
                'Jammu and Kashmir' => 'JK',
                'Jammu & Kashmir' => 'JK',
                'Andaman and Nicobar Islands' => 'AN',
                'Andaman & Nicobar' => 'AN',
                'Dadra and Nagar Haveli' => 'DN',
                'Dadra & Nagar Haveli' => 'DN',
                'Lakshadweep' => 'LD',
                'Puducherry' => 'PY',
                'Pondicherry' => 'PY'
            };
            
            if(addressType == 'current'){
                objAccount.BillingStateCode = stateCodes.get(result?.state);
                System.Debug(objAccount.BillingStateCode);
                objAccount.BillingCountryCode = 'IN';
                objAccount.BillingCity = result.city;
                postalCodeMessage = result.postalCodeMessage;
            }
            else{
                objAccount.ShippingStateCode = stateCodes.get(result?.state);
                System.Debug(objAccount.BillingStateCode);
                objAccount.ShippingCountryCode = 'IN';
                objAccount.ShippingCity = result.city;
                postalCodeMessage = result.postalCodeMessage;
            }
            // objAccount.State = result.state;
    }

    public List<SelectOption> getEducationalBoardName(){
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('','---- None -----'));
        for( String educationBoard : getLstHSCBoardName()) {
            options.add(new SelectOption(educationBoard, educationBoard));
        }
        return options;
    }

    public Account getRecordDetails(Id recordId) {
        return [SELECT Id, Are_you_a_citizen_of_India__c, Native_State__c, Blood_Group__c, Number_Of_Brothers__c, Number_Of_Sisters__c, Relationship_Type__c, Occupation__c, Parent_s_Annual_Income__c, Parents_Mail_Id__c, Parents_Mobile_Contact_No__c, Parents_Occupation_2__c, Parents_Annual_Income_2__c, Parents_Mail_Id_2__c,
                Parents_Mobile_Contact_No_2__c, BillingStreet, BillingCity, BillingStateCode, BillingPostalCode, BillingCountryCode, PersonEmail, PersonMobilePhone, Current_Phone_Number__c, Current_Area__c,
                Same_Permanent_Residential_Address__c, ShippingStreet, ShippingCity, ShippingStateCode, ShippingPostalCode, ShippingCountryCode, Permanent_Area__c, Permanent_Email__c, Permanent_Mobile_Number__c, Permanent_Phone_Number__c, HSC_State_Board_Name__c,
                Degree_Institution_Branch__c, Medium_Of_Study__c, Degree_Institute_Register_Number__c, Class_Obtained__c, Degree_Institution_Address__Street__s, 
                Degree_Institution_Address__PostalCode__s, Degree_Institution_Address__CountryCode__s, Degree_Institution_Address__StateCode__s, Degree_Institution_Address__City__s,
                Year_Obtained_12th__c, Name_of_Institution_12th__c, Location_of_Institution_12th__c, Course_Name_Graduation__c, Total_Duration_in_Years_Graduation__c, Year_Obtained_Graduation__c,
                Graduation_Marks__c, Additional_Field_Filled_Date_Time__c
                FROM Account Where Id =:recordId];
    }

    public FieldValidationResult checkForEmptyFields(Account acc) {
        FieldValidationResult result = new FieldValidationResult();
        
        if (acc == null) {
            result.hasEmptyFields = true;
            result.emptyFieldNames.add('Account not found');
            return result;
        }
        
        // Create a map of field names to check
        Map<String, Object> fieldMap = new Map<String, Object>{
            'Native_State__c' => acc.Native_State__c,
            'Blood_Group__c' => acc.Blood_Group__c,
            'Number_Of_Brothers__c' => acc.Number_Of_Brothers__c,
            'Number_Of_Sisters__c' => acc.Number_Of_Sisters__c,
            'Relationship_Type__c' => acc.Relationship_Type__c,
            'Occupation__c' => acc.Occupation__c,
            'Parent_s_Annual_Income__c' => acc.Parent_s_Annual_Income__c,
            'Parents_Mail_Id__c' => acc.Parents_Mail_Id__c,
            'Parents_Mobile_Contact_No__c' => acc.Parents_Mobile_Contact_No__c,
            'Parents_Occupation_2__c' => acc.Parents_Occupation_2__c,
            'Parents_Annual_Income_2__c' => acc.Parents_Annual_Income_2__c,
            'Parents_Mail_Id_2__c' => acc.Parents_Mail_Id_2__c,
            'Parents_Mobile_Contact_No_2__c' => acc.Parents_Mobile_Contact_No_2__c,
            'BillingStreet' => acc.BillingStreet,
            'BillingCity' => acc.BillingCity,
            'BillingStateCode' => acc.BillingStateCode,
            'BillingPostalCode' => acc.BillingPostalCode,
            'BillingCountryCode' => acc.BillingCountryCode,
            'PersonEmail' => acc.PersonEmail,
            'PersonMobilePhone' => acc.PersonMobilePhone,
            'Current_Phone_Number__c' => acc.Current_Phone_Number__c,
            'Current_Area__c' => acc.Current_Area__c,
            'ShippingStreet' => acc.ShippingStreet,
            'ShippingCity' => acc.ShippingCity,
            'ShippingStateCode' => acc.ShippingStateCode,
            'ShippingPostalCode' => acc.ShippingPostalCode,
            'ShippingCountryCode' => acc.ShippingCountryCode,
            'Permanent_Area__c' => acc.Permanent_Area__c,
            'Permanent_Email__c' => acc.Permanent_Email__c,
            'Permanent_Mobile_Number__c' => acc.Permanent_Mobile_Number__c,
            'Permanent_Phone_Number__c' => acc.Permanent_Phone_Number__c,
            'HSC_State_Board_Name__c' => acc.HSC_State_Board_Name__c,
            'Year_Obtained_12th__c' => acc.Year_Obtained_12th__c,
            'Name_of_Institution_12th__c' => acc.Name_of_Institution_12th__c,
            'Location_of_Institution_12th__c' => acc.Location_of_Institution_12th__c,
            'Course_Name_Graduation__c' => acc.Course_Name_Graduation__c,
            'Total_Duration_in_Years_Graduation__c' => acc.Total_Duration_in_Years_Graduation__c,
            'Year_Obtained_Graduation__c' => acc.Year_Obtained_Graduation__c,
            'Graduation_Marks__c' => acc.Graduation_Marks__c,
            'Degree_Institution_Branch__c' => acc.Degree_Institution_Branch__c,
            'Medium_Of_Study__c' => acc.Medium_Of_Study__c,
            'Degree_Institute_Register_Number__c' => acc.Degree_Institute_Register_Number__c,
            'Class_Obtained__c' => acc.Class_Obtained__c,
            'Degree_Institution_Address__Street__s' => acc.Degree_Institution_Address__Street__s,
            'Degree_Institution_Address__PostalCode__s' => acc.Degree_Institution_Address__PostalCode__s,
            'Degree_Institution_Address__CountryCode__s' => acc.Degree_Institution_Address__CountryCode__s,
            'Degree_Institution_Address__StateCode__s' => acc.Degree_Institution_Address__StateCode__s,
            'Degree_Institution_Address__City__s' => acc.Degree_Institution_Address__City__s
        };

        if (acc.Relationship_Type__c != 'Parent') {
            fieldMap.remove('Parents_Occupation_2__c');
            fieldMap.remove('Parents_Annual_Income_2__c');
            fieldMap.remove('Parents_Mail_Id_2__c');
            fieldMap.remove('Parents_Mobile_Contact_No_2__c');
        }
        if (String.isNotBlank(acc.BillingCountryCode) && acc.BillingCountryCode != 'IN') {
            fieldMap.remove('BillingStateCode');
        }
        if (String.isNotBlank(acc.ShippingCountryCode) && acc.ShippingCountryCode != 'IN') {
            fieldMap.remove('ShippingStateCode');
        }
        if (String.isNotBlank(acc.Degree_Institution_Address__CountryCode__s) && acc.Degree_Institution_Address__CountryCode__s != 'IN') {
            fieldMap.remove('Degree_Institution_Address__StateCode__s');
        }
        
        for (String fieldName : fieldMap.keySet()) {
            Object fieldValue = fieldMap.get(fieldName);
            
            if (fieldValue == null) {
                result.emptyFieldNames.add(fieldName);
            } else if (fieldValue instanceof String) {
                String stringValue = (String)fieldValue;
                if (String.isBlank(stringValue)) {
                    result.emptyFieldNames.add(fieldName);
                }
            }
        }
        
        result.hasEmptyFields = !result.emptyFieldNames.isEmpty();
        return result;
    }

    public List<String> getLstHSCBoardName() {
        return new List<String>{
                'CENTRAL BOARD OF SECONDARY EDUCATION',
                'COUNCIL FOR THE INDIAN SCHOOL CERTIFICATE EXAMINATIONS',
                'A LEVEL OF GENERAL CERTIFICATE OF EDU.,CAMBRIDGE UNIVERSITY(IGSE)',
                'NATIONAL INSTITUTE OF OPEN SCHOOLING',
                'INTERNATIONAL BACCALAUREATE',
                'EDEXCEL,LONDON(UK)',
                'ANDHRA PRADESH BOARD OF INTERMEDIATE EDUCATION',
                'ASSAM HIGHER SECONDARY EDUCATION COUNCIL',
                'BIHAR INTERMEDIATE EDUCATION COUNCIL (BIHAR BOARD)',
                'CHATTISGARH BOARD OF SECONDARY EDUCATION',
                'GOA BOARD OF SECONDARY AND HIGHER SECONDARY EDUCATION',
                'GUJARAT SECONDARY EDUCATION BOARD',
                'HARYANA BOARD OF EDUCATION',
                'H P BOARD OF SCHOOL EDUCATION',
                'JAMMU AND KASHMIR STATE BOARD OF SCHOOL EDUCATION',
                'JHARKHAND ACADEMIC COUNCIL',
                'KARNATAKA BOARD OF PRE UNIVERSITY EDUCATION',
                'KERALA BOARD OF PUBLIC EXAMINATIONS',
                'MADHYA PRADESH BOARD OF SECONDARY EDUCATION',
                'MAHARASTRA STATE BOARD OF SECONDARY AND HR.SEC.EDUCATION',
                'MANIPUR COUNCIL OF HIGHER SECONDARY EDUCATION',
                'MEGHALAYA BOARD OF SECONDARY EDUCATION',
                'MIZORAM BOARD OF SCHOOL EDUCATION',
                'NAGALAND BOARD OF SCHOOL EDUCATION',
                'ODISHA COUNCIL OF HIGHER SECONDARY EDUCATION',
                'PUNJAB SCHOOL EDUCATION BOARD',
                'RAJASTHAN BOARD OF SECONDARY EDUCATION',
                'TAMIL NADU BOARD OF HIGHER SECONDARY EDUCATION',
                'TELANGANA STATE BOARD OF INTERMEDIATE EDUCATION',
                'TRIPURA BOARD OF SECONDARY EDUCATION',
                'U P BOARD OF HIGH SCHOOL AND INTERMEDIATE EDUCATION',
                'UTTARANCHAL SHIKSHA EVAM PARIKSHA PARISHAD',
                'WEST BENGAL COUNCIL OF HIGHER SECONDARY EDUCATION',
                'ALIGARH MUSLIM UNIVERSITY, ALIGARH',
                'BANASTHALI VIDYAPEETH, RAJASTHAN',
                'DAYALBAGH EDUCATIONAL INSTITUTE, AGRA',
                'JAMIA MILIA ISLAMIA, NEW DELHI',
                'RAJIV GANDHI UNIVERSITY OF KNOWLEDGE TECHNOLOGIES, HYDERABAD',
                'VISHWA BHARTI UNIVERSITY, SHANTINIKETAN, BIRBHOOM,WB',
                'OTHERS'
        };
            
    }

    public class FieldValidationResult {
        public Boolean hasEmptyFields { get; set; }
        public List<String> emptyFieldNames { get; set; }
        
        public FieldValidationResult() {
            this.emptyFieldNames = new List<String>();
            this.hasEmptyFields = false;
        }
    }

}