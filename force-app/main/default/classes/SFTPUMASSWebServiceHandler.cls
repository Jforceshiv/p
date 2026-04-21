/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-23-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD')
public without sharing class SFTPUMASSWebServiceHandler {
    public SFTPUMASSWebServiceHandler() {

    }

    public static Boolean createApplication(Account objAccount) {
        SFTPUMASSCreateApplicationWrapper objSFTPUMASSCreateApplicationWrapper = getSFTPCreateApplicationWrapperData(objAccount);
        API_Key__mdt objSFTPcreateApplication = [SELECT Id, Base_Url__c, User_Name__c, Password__c FROM API_Key__mdt WHERE DeveloperName = 'SFTP_Create_Application' LIMIT 1];
        HttpRequest req = new HttpRequest();
        HttpResponse resp = new HttpResponse();
        Http http = new Http();
        req.setEndpoint(objSFTPcreateApplication.Base_Url__c + '/sftp-app/api/v1/umass/application');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        Blob headerValue = Blob.valueOf(objSFTPcreateApplication.User_Name__c + ':' + objSFTPcreateApplication.Password__c);
        String authorizationHeader = 'BASIC ' +EncodingUtil.base64Encode(headerValue);
        system.debug('authorizationHeader --->'+authorizationHeader);
        req.setHeader('Authorization', authorizationHeader);
        req.setBody(JSON.serialize(objSFTPUMASSCreateApplicationWrapper));
        System.debug('Request --->'+req.getBody());

        //Create API Request 
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'SFTP';
        apiRequestWrapper.apiName = 'SFTP_Create_Application';
        apiRequestWrapper.request = req.getBody();
        apiRequestWrapper.recordId = objAccount.Id;
        apiRequestWrapper.program = 'UMass-Global MBA';
        
        try{
            resp = http.send(req);
            Integer statusCode = resp.getStatusCode();
            System.debug('Response --->'+resp);
            System.debug('Authentication_API:statusCode = '+statusCode);
            String result = resp.getBody();
            System.debug('RESULT ===>'+result);
            apiRequestWrapper.response = resp.toString();
           
            
            if(statusCode == 200){
                // apiRequestWrapper.response = resp.getBody();
                ApiRequestWrapper.isSuccess = true;
                System.debug('SFTP_Create_Application 200 apiRequestWrapper-->'+apiRequestWrapper);
                apiRequestWrapperList.add(apiRequestWrapper);
                ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
                return true;
            }
        }catch(Exception e){
            System.debug('Callout Exception Authentication_API :'+e.getMessage());
        }
        System.debug('SFTP_Create_Application apiRequestWrapper-->'+apiRequestWrapper);
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return false;
    }

    public static SFTPUMASSCreateApplicationWrapper getSFTPCreateApplicationWrapperData(Account objAccount) {
        Map<String, Map<String, Map<String, String>>> mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode = getMapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode();
        Boolean isGPASpecial999Case = objAccount.GPA_Conservation__c < 2.75 && objAccount.Admission_Team_Document_Approval_Date__c != null ? true : false;
        
        SFTPUMASSCreateApplicationWrapper objSFTPUMASSCreateApplicationWrapper = new SFTPUMASSCreateApplicationWrapper();
        objSFTPUMASSCreateApplicationWrapper.crm_id = objAccount.Id;
        objSFTPUMASSCreateApplicationWrapper.application_id = objAccount.Reference_Number__c;
        objSFTPUMASSCreateApplicationWrapper.campus = 'EI';
        objSFTPUMASSCreateApplicationWrapper.first_name = objAccount.FirstName;
        objSFTPUMASSCreateApplicationWrapper.last_name = objAccount.LastName;
        objSFTPUMASSCreateApplicationWrapper.email = objAccount.personEmail;
        objSFTPUMASSCreateApplicationWrapper.academic_program = 'MBA.BUS.ZZ';
        objSFTPUMASSCreateApplicationWrapper.entry_term = objAccount.Batch__r.Entry_Term__c; // YYYY02 02? Don't know what is batch number
        objSFTPUMASSCreateApplicationWrapper.official_undergraduate_gpa = isGPASpecial999Case ? '9.99' : String.valueOf(objAccount.GPA_Conservation__c); // Need to write formula
        objSFTPUMASSCreateApplicationWrapper.funnel_stage = objAccount.Funnel_Stage__c; // Need to write formula
        objSFTPUMASSCreateApplicationWrapper.application_last_modified_date = objAccount.LastModifiedDate.format('MM-dd-yyyy');
        objSFTPUMASSCreateApplicationWrapper.application_complete_date = objAccount.CreatedDate.format('MM-dd-yyyy');
        objSFTPUMASSCreateApplicationWrapper.admit_date = objAccount.Admission_Team_Document_Approval_Date__c != null ? objAccount.Admission_Team_Document_Approval_Date__c.format('MM-dd-yyyy') : null;
        objSFTPUMASSCreateApplicationWrapper.deny_date = objSFTPUMASSCreateApplicationWrapper.admit_date == null ? objAccount.Admission_Team_Document_Rejected_Date__c != null ? objAccount.Admission_Team_Document_Rejected_Date__c.format('MM-dd-yyyy') : null : null;
        objSFTPUMASSCreateApplicationWrapper.deposit_paid_date = objAccount.Admission_Payment_Date__c != null ? objAccount.Admission_Payment_Date__c.format('MM-dd-yyyy') : null;
        objSFTPUMASSCreateApplicationWrapper.withdraw_date = null;
        objSFTPUMASSCreateApplicationWrapper.deferral_date = null; 
        objSFTPUMASSCreateApplicationWrapper.defer_from_term = null;
        objSFTPUMASSCreateApplicationWrapper.defer_to_term = null; 
        objSFTPUMASSCreateApplicationWrapper.preferred_first_name = objAccount.Preferred_First_Name__c;
        objSFTPUMASSCreateApplicationWrapper.other_last_name = objAccount.Former_Last_Name__c;
        objSFTPUMASSCreateApplicationWrapper.date_of_birth = objAccount.Date_of_Birth__c != null ? convertDateInToDateTime(objAccount.Date_of_Birth__c).format('MM-dd-yyyy') : null;
        objSFTPUMASSCreateApplicationWrapper.mobile_phone = objAccount.PersonMobilePhone;
        objSFTPUMASSCreateApplicationWrapper.street1 = objAccount.BillingStreet;
        objSFTPUMASSCreateApplicationWrapper.street2 = '';
        objSFTPUMASSCreateApplicationWrapper.street3 = '';
        objSFTPUMASSCreateApplicationWrapper.city = objAccount.BillingCity;
        objSFTPUMASSCreateApplicationWrapper.pin_code = objAccount.BillingPostalCode;
        objSFTPUMASSCreateApplicationWrapper.country = objAccount.BillingCountry;
        objSFTPUMASSCreateApplicationWrapper.citizenship_status = 'I';
        objSFTPUMASSCreateApplicationWrapper.primary_citizenship = getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Nation', objAccount.Country_Of_Graduation__c);
        objSFTPUMASSCreateApplicationWrapper.undergraduate_institution_ceeb_code = objAccount.Degree_granting_Institution__c == 'Others' ? 'OT' :  getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Institute', objAccount.Degree_granting_Institution__c);
        objSFTPUMASSCreateApplicationWrapper.undergraduate_degree_institution = objAccount.Degree_granting_Institution__c == 'Others' ? objAccount.Degree_granting_Institution_Others__c : objAccount.Degree_granting_Institution__c;
        objSFTPUMASSCreateApplicationWrapper.undergrad_degree_program_major = getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Undergraduate Major', objAccount.Program_of_Study_Graduation__c);
        objSFTPUMASSCreateApplicationWrapper.undergrad_degree_earned = 'Z_BACH'; 
        objSFTPUMASSCreateApplicationWrapper.undergraduate_degree_graduation_date = objAccount.Year_Obtained_Graduation__c;
        objSFTPUMASSCreateApplicationWrapper.sex = getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Sex', objAccount.Gender__c); // need mapping
        objSFTPUMASSCreateApplicationWrapper.gender_designation = getGenderDesignation(objSFTPUMASSCreateApplicationWrapper.sex);
        objSFTPUMASSCreateApplicationWrapper.race =  getRace(objAccount.Race__c); // need mapping
        objSFTPUMASSCreateApplicationWrapper.ethnicity = getEthnicity(objAccount.Ethnicity__c); // need mapping
        return objSFTPUMASSCreateApplicationWrapper;
    }

    public static Datetime convertDateInToDateTime(Date dateTo) {
        return DateTime.newInstance(dateTo.year(),dateTo.month(),dateTo.day());
    }

    public static Datetime convertStrOfMMDDYYYYInToDateTime(String dateStr) {
        List<String> lstStr = dateStr.split('/');
        return Datetime.newInstance(Integer.valueOf(lstStr[2]) ,Integer.valueOf(lstStr[0]),Integer.valueOf(lstStr[1]));
    }

    public static Map<String, Map<String, Map<String, String>>> getMapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode() {
        Map<String, Map<String, Map<String, String>>> mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode = new Map<String, Map<String, Map<String, String>>>();
        for (School_Mapping__c objSchMapping : [SELECT Id, Code__c, Form_Value__c, School__c, Type__c  FROM School_Mapping__c]) {
            Map<String, Map<String, String>> MapOfTypeVsMapOfFormValueVsCode = mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode.containsKey(objSchMapping.School__c) ?  mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode.get(objSchMapping.School__c) : new Map<String, Map<String, String>>();
            Map<String, String> MapOfFormValueVsCode = MapOfTypeVsMapOfFormValueVsCode.containsKey(objSchMapping.Type__c) ?  MapOfTypeVsMapOfFormValueVsCode.get(objSchMapping.Type__c) : new Map<String, String>();
            MapOfFormValueVsCode.put(objSchMapping.Form_Value__c, objSchMapping.Code__c);
            MapOfTypeVsMapOfFormValueVsCode.put(objSchMapping.Type__c, MapOfFormValueVsCode);
            mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode.put(objSchMapping.School__c, MapOfTypeVsMapOfFormValueVsCode);
        }
        return mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode;
    } 

    public static string getCodeValueFromSchoolAndType(Map<String, Map<String, Map<String, String>>> mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, String school, string type, string formValue) {
        if (mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode.containsKey(school)) {
            Map<String, Map<String, String>> MapOfTypeVsMapOfFormValueVsCode = mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode.get(school);
            if (MapOfTypeVsMapOfFormValueVsCode.containsKey(type)) {
                Map<String, String> MapOfFormValueVsCode = MapOfTypeVsMapOfFormValueVsCode.get(type);
                if (MapOfFormValueVsCode.containsKey(formValue)) {
                    return MapOfFormValueVsCode.get(formValue);
                }
            }
        }
        return null;
    }

    public static string getGenderDesignation(String gender) {
        switch on gender {
            when 'M' {
                return 'MN';
            }
            when 'F' {
                return 'WM';
            }
            when else {
                return 'XX';
            }
        }
    }

    public static string getEthnicity(String ethnicity) {
        switch on ethnicity {
            when 'Yes' {
                return 'H';
            }
            when else {
                return 'E';
            }
        }
    }

    public static string getRace(String race) {
        switch on race {
            when 'American Indian or Alaska Native' {
                return 'AN';
            }
            when 'Asian' {
                return 'AS';
            }
            when 'Native Hawaiian or Other Pacific Islander' {
                return 'PI';
            }
            when 'White' {
                return 'WH';
            }
            when else {
                return '';
            }
        }
    }



    public class SFTPUMASSCreateApplicationWrapper {
        public string crm_id; //123456
        public string application_id; //A123456709
        public string campus; //Main Campus
        public string first_name; //John
        public string last_name; //Doe
        public string email; //john.doe@example.com.one
        public string academic_program; //Computer Science
        public string entry_term; //Fall 2024
        public string official_undergraduate_gpa; //3.75
        public string funnel_stage; //Application Submitted
        public string application_last_modified_date; //2024-11-15
        public string application_complete_date; //2024-11-10
        public string admit_date; //2024-11-20
        public string deny_date; //2024-11-21
        public string deposit_paid_date; //2024-12-01
        public string withdraw_date; //2025-01-15
        public string deferral_date; //2025-02-01
        public string defer_from_term; //Spring 2025
        public string defer_to_term; //Fall 2025
        public string preferred_first_name; //Johnny
        public string other_last_name; //Smith
        public string date_of_birth; //2000-05-15
        public string mobile_phone; //+1-234-567-8901
        public string street1; //123 Main St
        public string street2; //Apt 4B
        public string street3; //Building 7
        public string city; //New York
        public string pin_code; //10001
        public string country; //USA
        public string citizenship_status; //Permanent Resident
        public string primary_citizenship; //USA
        public string undergraduate_institution_ceeb_code; //1234
        public string undergraduate_degree_institution; //State University
        public string undergrad_degree_program_major; //Computer Science
        public string undergrad_degree_earned; //Bachelor of Science
        public string undergraduate_degree_graduation_date; //2022-05-15
        public string sex; //Male
        public string gender_designation; //Male
        public string race; //Caucasian
        public string ethnicity; //Non-Hispanic
        public SFTPUMASSCreateApplicationWrapper() {
            crm_id = '';
            application_id = '';
            campus = '';
            first_name = '';
            last_name = '';
            email = '';
            academic_program = '';
            entry_term = '';
            official_undergraduate_gpa = '';
            funnel_stage = '';
            application_last_modified_date = '';
            application_complete_date = '';
            admit_date = '';
            deny_date = '';
            deposit_paid_date = '';
            withdraw_date = '';
            deferral_date = '';
            defer_from_term = '';
            defer_to_term = '';
            preferred_first_name = '';
            other_last_name = '';
            date_of_birth = '';
            mobile_phone = '';
            street1 = '';
            street2 = '';
            street3 = '';
            city = '';
            pin_code = '';
            country = '';
            citizenship_status = '';
            primary_citizenship = '';
            undergraduate_institution_ceeb_code = '';
            undergraduate_degree_institution = '';
            undergrad_degree_program_major = '';
            undergrad_degree_earned = '';
            undergraduate_degree_graduation_date = '';
            sex = '';
            gender_designation = '';
            race = '';
            ethnicity = '';
        }
    }
    
    public static void calloutSFTPUMASSWebService(Id AccountId) {
        System.enqueueJob(new callQueueableForSFTPUMASSWebService(AccountId));
    }

    public class callQueueableForSFTPUMASSWebService implements Queueable, Database.AllowsCallouts {
      
        public Id AccountId;
                      
        public callQueueableForSFTPUMASSWebService(Id AccountId) {
          
            this.AccountId = AccountId;
        }
        
        public void execute(QueueableContext queCont) {
            Account objAccount = [SELECT Id, School__r.Name, Reference_Number__c, FirstName, LastName, personEmail, Batch__r.Entry_Term__c, GPA_Conservation__c, Funnel_Stage__c, LastModifiedDate, CreatedDate, Admission_Team_Document_Approval_Date__c, Admission_Payment_Date__c, Preferred_First_Name__c, Former_Last_Name__c, Date_of_Birth__c,Race__c, PersonMobilePhone, BillingStreet, BillingCity, BillingPostalCode, BillingCountry, Country_Of_Graduation__c, Degree_granting_Institution__c, Degree_granting_Institution_Others__c, Program_of_Study_Graduation__c, Year_Obtained_Graduation__c, Gender__c, Ethnicity__c, Application_Rejected_By_Admission_Team__c, Admission_Team_Document_Rejected_Date__c, Undergraduate_Cumulative_Percentage__c  FROM Account WHERE Id =:this.AccountId LIMIT 1];
            if (objAccount.School__r.Name == 'UMASS' && objAccount.Undergraduate_Cumulative_Percentage__c != null && objAccount.Undergraduate_Cumulative_Percentage__c > 10  ) {
                createApplication(objAccount);
            } else if (objAccount.School__r.Name == 'UMASS' && objAccount.Undergraduate_Cumulative_Percentage__c != null && objAccount.Undergraduate_Cumulative_Percentage__c <= 10) {
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                OrgWideEmailAddress owe = [SELECT id,Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'Emeritus Noreply' LIMIT 1];
                string[] toAddress = System.Label.Developer_Email_Id.split(','); 
                mail.setToAddresses(toAddress);
                mail.setSubject('SFTP UMASS Error');
                String mailBody = 'Hi Team,\n\n'+
                'Please find below SFTP UMASS Error:\n'+
                objAccount.Id + ' - ' + objAccount.FirstName +'\n'+
                'Thanks & Regards' +'\n'+
                'Emeritus';
                mail.setPlainTextBody(mailBody);
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            }
        }
    }
}