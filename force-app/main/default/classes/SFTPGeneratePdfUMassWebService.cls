public class SFTPGeneratePdfUMassWebService {
    
    public static String generatePDF(SFTPGeneratePdfUMassWrapper requestData) {
        API_Key__mdt objSFTPcreateApplication = [SELECT Id, Base_Url__c, User_Name__c, Password__c FROM API_Key__mdt WHERE DeveloperName = 'SFTP_Create_Application' LIMIT 1];
        String endpoint = objSFTPcreateApplication.Base_Url__c+'/sftp-app/api/v1/generate-pdf';
        
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.typeOfRequest = 'SFTP';
        apiRequestWrapper.apiName = 'SFTP_GeneratePdfUMass';
        
        apiRequestWrapper.recordId = requestData.accountId;
        apiRequestWrapper.program = 'UMass-Global MBA';
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        Blob headerValue = Blob.valueOf(objSFTPcreateApplication.User_Name__c + ':' + objSFTPcreateApplication.Password__c);
        String authorizationHeader = 'BASIC ' +EncodingUtil.base64Encode(headerValue);
        system.debug('authorizationHeader --->'+authorizationHeader);
        request.setHeader('Authorization', authorizationHeader);
        
        // Serialize the Apex object into a JSON string
        String jsonBody = JSON.serialize(requestData);
        request.setBody(jsonBody);
        apiRequestWrapper.request = request.getBody();
        
        try {
            HttpResponse response = http.send(request);
            apiRequestWrapper.response = response.toString();
            
            if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                apiRequestWrapper.isSuccess = true;
                apiRequestWrapper.response = apiRequestWrapper.response + ' | Success: ' + response.getBody();
                // Parse the response to get the publicUrl
                SFTPGeneratePdfUMassWrapper.ResponseWrapper resp = (SFTPGeneratePdfUMassWrapper.ResponseWrapper) 
                JSON.deserialize(response.getBody(), SFTPGeneratePdfUMassWrapper.ResponseWrapper.class);
                update new Account(Id = requestData.accountId, UMass_Generated_Document__c = resp.publicUrl);
            } else {
                System.debug('Error Status: ' + response.getStatus());
                System.debug('Error Body: ' + response.getBody());
                apiRequestWrapper.response = apiRequestWrapper.response + ' | Error: ' + response.getStatusCode() + ' ' + response.getStatus();
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            apiRequestWrapper.response = apiRequestWrapper.response + ' | Exception: ' + e.getMessage();
        }
        apiRequestWrapperList.add(apiRequestWrapper);
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        return null;
    }

    public static void createApplication(Account objAccount) {
        Map<String, Map<String, Map<String, String>>> mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode = SFTPUMASSWebServiceHandler.getMapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode();
        WorkExperieceWrapper WorkExperieceWrapper = getWorkExperirence(objAccount.Id);
        SFTPGeneratePdfUMassWrapper.ApplicantReportDTO ApplicantReportDTO = new SFTPGeneratePdfUMassWrapper.ApplicantReportDTO();
        ApplicantReportDTO.usCollege = checkAndReturnNotNullValue(ObjAccount.Degree_granting_Institution__c, ObjAccount.Degree_granting_Institution_Others__c);
        ApplicantReportDTO.schoolState = ObjAccount.State_of_Graduation__c;
        ApplicantReportDTO.schoolDegree = ObjAccount.Course_Name_Graduation__c;
        ApplicantReportDTO.schoolCountry = SFTPUMASSWebServiceHandler.getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Nation', objAccount.Country_Of_Graduation__c);
        ApplicantReportDTO.programOfStudy = ObjAccount.Program_of_Study_Graduation__c;
        ApplicantReportDTO.graduationMarksheet = '';
        ApplicantReportDTO.degreeCompletionDate = objAccount.Year_Obtained_Graduation__c != null ? convertStrOfMMDDYYYYInToDateTime(objAccount.Year_Obtained_Graduation__c).format('yyyy-MM-dd') : null;
        ApplicantReportDTO.graduationAggregatePercentage = ObjAccount.Graduation_Marks__c != null ? String.valueOf((ObjAccount.Graduation_Marks__c).setScale(2)) : null;
        ApplicantReportDTO.ethnicity = new List<String>();
        ApplicantReportDTO.lastName = ObjAccount.lastName; //ObjAccount.lastName;
        ApplicantReportDTO.firstName = ObjAccount.FirstName; //ObjAccount.FirstName;
        ApplicantReportDTO.formerName = ObjAccount.Former_Last_Name__c; //bjAccount.Middle;
        ApplicantReportDTO.nameCommon = ObjAccount.Preferred_First_Name__c; // ObjAccount.Preferred_First_Name__c;
        ApplicantReportDTO.genderIpad = ObjAccount.Gender__c;
        ApplicantReportDTO.phoneNumber = ObjAccount.PersonMobilePhone;
        ApplicantReportDTO.dateOfBirth = objAccount.Date_of_Birth__c != null ? convertDateInToDateTime(objAccount.Date_of_Birth__c).format('yyyy-MM-dd') : null;
        ApplicantReportDTO.cumulativeGpa = String.valueOf((calculateGPA(ObjAccount.Graduation_Marks__c)).setScale(2));
        ApplicantReportDTO.genderIdentity = ObjAccount.Gender_Identity__c;
        ApplicantReportDTO.isMobilePhone = ObjAccount.Is_this_a_Mobile_Phone__c == 'Yes';
        ApplicantReportDTO.companyName = WorkExperieceWrapper.companyName;
        ApplicantReportDTO.companyFunction = WorkExperieceWrapper.companyFunction;
        ApplicantReportDTO.companyIndustry = WorkExperieceWrapper.companyIndustry;
        ApplicantReportDTO.residentialCity = ObjAccount.BillingCity;
        ApplicantReportDTO.residentialState = ObjAccount.BillingState;
        ApplicantReportDTO.hispanicOrLatino = ObjAccount.Ethnicity__c == 'Yes';
        ApplicantReportDTO.phoneCountryCode = ObjAccount.Country_Dialing_Code__c;
        ApplicantReportDTO.primaryCitizenship = SFTPUMASSWebServiceHandler.getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Nation', objAccount.BillingCountry);
        ApplicantReportDTO.residentialAddress = ObjAccount.BillingStreet;
        ApplicantReportDTO.countryOfResidence = SFTPUMASSWebServiceHandler.getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Nation', objAccount.BillingCountry);
        ApplicantReportDTO.residentialZipCode = ObjAccount.BillingPostalCode;
        ApplicantReportDTO.totalWorkExperience = WorkExperieceWrapper.totalWorkExperience;
        ApplicantReportDTO.myInformationIsTrue = 1;
        ApplicantReportDTO.degreeLevelLatamEnglish = '';
        ApplicantReportDTO.doYouHaveWorkExperience = WorkExperieceWrapper.totalWorkExperienceInMonth > 0;
        ApplicantReportDTO.areYouACitizenOfThisCountry = ObjAccount.Are_you_a_citizen_of_India__c == 'Yes';
        ApplicantReportDTO.doYouSpeakASecondLanguageEnglish = ObjAccount.English_Language_Proficiency__c == 'Yes';
        ApplicantReportDTO.identificationDocumentIssuingCountry = SFTPUMASSWebServiceHandler.getCodeValueFromSchoolAndType(mapOfSchoolVsMapOfTypeVsMapOfFormValueVsCode, 'UMASS', 'Nation', objAccount.Document_Issuing_Country__c);
        ApplicantReportDTO.identificationDocumentOfficialIdentification = '';

        List<Document__c> lstOfDoc = [SELECT Id, Program_Eligible_Documents__r.Document_Name__c, Document_Url__c FROM Document__c WHERE Account__c = :objAccount.Id AND Document_Url__c != null AND Status__c = 'Document Approved'];
        Map<String, String> mapOfDocNameVsUrl = new Map<String, String>();
        for(Document__c doc : lstOfDoc) {
            mapOfDocNameVsUrl.put(doc.Program_Eligible_Documents__r.Document_Name__c, doc.Document_Url__c);
        }


        SFTPGeneratePdfUMassWrapper SFTPGeneratePdfUMassWrapper = new SFTPGeneratePdfUMassWrapper();
        SFTPGeneratePdfUMassWrapper.accountId = objAccount.Id;
        SFTPGeneratePdfUMassWrapper.name = objAccount.FirstName + ' ' + objAccount.lastName;
        SFTPGeneratePdfUMassWrapper.academic_level_ug = 'Undergraduate';
        SFTPGeneratePdfUMassWrapper.university_center_ug = checkAndReturnNotNullValue(ObjAccount.Degree_granting_Institution__c, ObjAccount.Degree_granting_Institution_Others__c);
        SFTPGeneratePdfUMassWrapper.year_attended = '2021-2025';
        SFTPGeneratePdfUMassWrapper.date_of_graduation =  ObjAccount.Year_Obtained_Graduation__c != null ? convertStrOfMMDDYYYYInToDateTime(ObjAccount.Year_Obtained_Graduation__c).format('yyyy-MM-dd') : null;
        SFTPGeneratePdfUMassWrapper.general_average = ObjAccount.Graduation_Marks__c != null ? String.valueOf((ObjAccount.Graduation_Marks__c).setScale(2)) : '';
        SFTPGeneratePdfUMassWrapper.grading_scale = '10-point scale';
        SFTPGeneratePdfUMassWrapper.gpa = ObjAccount.Graduation_Marks__c != null ? String.valueOf((calculateGPA(ObjAccount.Graduation_Marks__c)).setScale(2)) : '';
        SFTPGeneratePdfUMassWrapper.school_admission_requirement = ObjAccount.Course_Name_Graduation__c;
        SFTPGeneratePdfUMassWrapper.cumulative_gpa =  ObjAccount.GPA_Conservation__c != null ? String.valueOf((ObjAccount.GPA_Conservation__c).setScale(3)) : '';
        SFTPGeneratePdfUMassWrapper.applicant_report_dto = ApplicantReportDTO;
        SFTPGeneratePdfUMassWrapper.translated_transcript_link = '';
        SFTPGeneratePdfUMassWrapper.original_transcript_link = mapOfDocNameVsUrl.containsKey('UG Marks Statement') ? mapOfDocNameVsUrl.get('UG Marks Statement') : '';
        SFTPGeneratePdfUMassWrapper.degree_certificate_link = mapOfDocNameVsUrl.containsKey('UG Degree Certificate') ? mapOfDocNameVsUrl.get('UG Degree Certificate') : '';
        SFTPGeneratePdfUMassWrapper.studentUmassIdNo = objAccount.UMass_Id__c;

        generatePDF(SFTPGeneratePdfUMassWrapper);
    }

    public static Datetime convertDateInToDateTime(Date dateTo) {
        return DateTime.newInstance(dateTo.year(),dateTo.month(),dateTo.day());
    }

    public static Datetime convertStrOfMMDDYYYYInToDateTime(String dateStr) {
        List<String> lstStr = dateStr.split('/');
        return Datetime.newInstance(Integer.valueOf(lstStr[2]) ,Integer.valueOf(lstStr[1]),Integer.valueOf(lstStr[0]));
    }

    public static string checkAndReturnNotNullValue(string fieldValue, String otherValue) {
        String value = fieldValue == 'Others' ? otherValue : fieldValue;
        return String.isBlank(value) ? 'Others' : value;
    }

    public static WorkExperieceWrapper getWorkExperirence(Id accountId) {
        WorkExperieceWrapper WorkExperieceWrapper = new WorkExperieceWrapper();
        for (Work_Experience__c objWK : [SELECT Id, Company_Name__c, Currently_Working__c, Job_Function__c, Job_Title__c, Work_Experience_In_Month__c FROM Work_Experience__c WHERE Account__c = :accountId]) {
            WorkExperieceWrapper.companyFunction = String.isBlank(WorkExperieceWrapper.companyFunction) ? objWK.Job_Function__c : objWK.Currently_Working__c ? objWK.Job_Function__c : WorkExperieceWrapper.companyFunction;
            WorkExperieceWrapper.companyIndustry = String.isBlank(WorkExperieceWrapper.companyIndustry) ? objWK.Job_Title__c : objWK.Currently_Working__c ? objWK.Job_Title__c : WorkExperieceWrapper.companyIndustry;
            WorkExperieceWrapper.companyName = String.isBlank(WorkExperieceWrapper.companyName) ? objWK.Job_Title__c : objWK.Currently_Working__c ? objWK.Job_Title__c : WorkExperieceWrapper.companyName;
            WorkExperieceWrapper.isCurrentlyWorking = WorkExperieceWrapper.isCurrentlyWorking ? WorkExperieceWrapper.isCurrentlyWorking : objWK.Currently_Working__c;
            WorkExperieceWrapper.totalWorkExperienceInMonth = Integer.valueOf(WorkExperieceWrapper.totalWorkExperienceInMonth + objWK.Work_Experience_In_Month__c);
        }
        WorkExperieceWrapper.totalWorkExperience = WorkExperieceWrapper.totalWorkExperienceInMonth / 12;
        return WorkExperieceWrapper;
    }

    public static void calloutSFTPGeneratePdfUMassWebService(Id AccountId) {
        System.enqueueJob(new callQueueableForSFTPGeneratePdfUMassWebService(AccountId));
    }

    public class callQueueableForSFTPGeneratePdfUMassWebService implements Queueable, Database.AllowsCallouts {
      
        public Id AccountId;
                      
        public callQueueableForSFTPGeneratePdfUMassWebService(Id AccountId) {
          
            this.AccountId = AccountId;
        }
        
        public void execute(QueueableContext queCont) {
            Account objAccount = [SELECT 
                                    Id, Name, School__r.Name, Reference_Number__c, FirstName, LastName, personEmail, 
                                    Batch__r.Entry_Term__c, GPA_Conservation__c, Funnel_Stage__c, LastModifiedDate, 
                                    CreatedDate, Admission_Team_Document_Approval_Date__c, Admission_Payment_Date__c, 
                                    Preferred_First_Name__c, Former_Last_Name__c, Date_of_Birth__c, Race__c, 
                                    PersonMobilePhone, BillingStreet, BillingCity, BillingState, BillingPostalCode, 
                                    BillingCountry, Country_Of_Graduation__c, Degree_granting_Institution__c, 
                                    Degree_granting_Institution_Others__c, Program_of_Study_Graduation__c, 
                                    Year_Obtained_Graduation__c, Gender__c, Gender_Identity__c, Ethnicity__c, 
                                    Application_Rejected_By_Admission_Team__c, Admission_Team_Document_Rejected_Date__c, 
                                    Undergraduate_Cumulative_Percentage__c, UMass_Id__c, University_Decision__c,
                                    State_of_Graduation__c, Course_Name_Graduation__c, Graduation_Marks__c,
                                    Is_this_a_Mobile_Phone__c, Country_Dialing_Code__c, Are_you_a_citizen_of_India__c,
                                    English_Language_Proficiency__c, Document_Issuing_Country__c
                                FROM Account WHERE Id =:this.AccountId LIMIT 1];
            if (objAccount.School__r.Name == 'UMASS' && objAccount.University_Decision__c == 'Deposit Paid' && objAccount.UMass_Id__c != null) {
                createApplication(objAccount);
            }
        }
    }

    public static Map<Integer, Decimal> GPA_MAP() {
        return new Map<Integer, Decimal>{
            100 => 4.000, 99 => 4.000, 98 => 4.000, 97 => 4.000, 96 => 4.000, 95 => 4.000,
            94 => 4.000, 93 => 4.000, 92 => 4.000, 91 => 4.000, 90 => 4.000, 89 => 4.000,
            88 => 4.000, 87 => 4.000, 86 => 4.000, 85 => 4.000, 84 => 4.000, 83 => 4.000,
            82 => 4.000, 81 => 4.000, 80 => 4.000, 79 => 4.000, 78 => 4.000, 77 => 4.000,
            76 => 4.000, 75 => 4.000, 74 => 4.000, 73 => 4.000, 72 => 4.000, 71 => 4.000,
            70 => 4.000, 69 => 3.875, 68 => 3.875, 67 => 3.875, 66 => 3.875, 65 => 3.875,
            64 => 3.750, 63 => 3.750, 62 => 3.750, 61 => 3.750, 60 => 3.750, 59 => 3.575,
            58 => 3.525, 57 => 3.475, 56 => 3.425, 55 => 3.375, 54 => 3.200, 53 => 3.150,
            52 => 3.100, 51 => 3.050, 50 => 3.000, 49 => 2.850, 48 => 2.825, 47 => 2.800,
            46 => 2.775, 45 => 2.750, 44 => 2.600, 43 => 2.575, 42 => 2.550, 41 => 2.400,
            40 => 2.375, 39 => 2.350, 38 => 2.325, 37 => 2.175, 36 => 2.150, 35 => 2.125,
            34 => 1.850, 33 => 1.575, 32 => 1.050, 31 => 1.025, 30 => 1.000
        };
    }

    public static Decimal calculateGPA(Decimal undergradPercentage) {
        if (undergradPercentage == null) return 0.000;

        Decimal percentage = undergradPercentage < 1 ? undergradPercentage * 100 : undergradPercentage;
        
         Map<Integer, Decimal> GPA_MAP = GPA_MAP();
        
        // Match the FLOOR logic from your formula
        Integer key = (percentage).intValue();
        
        if (GPA_MAP.containsKey(key)) {
            return GPA_MAP.get(key);
        }
        
        // Default for anything below 30 or outside the map
        return 0.000;
    }

    public class WorkExperieceWrapper {
        public String companyName;
        public String companyFunction;
        public String companyIndustry;
        public Integer totalWorkExperienceInMonth;
        public Integer totalWorkExperience;
        public Boolean isCurrentlyWorking;

        public WorkExperieceWrapper() {
            this.companyName = '';
            this.companyFunction = '';
            this.companyIndustry = '';
            this.totalWorkExperienceInMonth = 0;
            this.totalWorkExperience = 0;
            this.isCurrentlyWorking = false;
        }
    }


}