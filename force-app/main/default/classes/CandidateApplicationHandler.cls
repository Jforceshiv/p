/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-15-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class CandidateApplicationHandler {
    public static CandidateApplicationWrapper getMappedCanditateApplicationForLead(Lead objLead){
        Set<String> setOfLeadStatus = new Set<String>{'Application Fee Paid', 'Application Form Filled'};
        CandidateApplicationWrapper objCandidateApplication = new CandidateApplicationWrapper();
        
        objCandidateApplication.name = getFullName(objLead.Salutation, objLead.FirstName, objLead.MiddleName, objLead.LastName, objLead.I_Don_t_have_Surname_Last_Name__c);
        objCandidateApplication.saluation = objLead.Salutation;
        objCandidateApplication.firstName = objLead.FirstName;
        objCandidateApplication.lastName = objLead.LastName;
        objCandidateApplication.dontSurname=objLead.I_Don_t_have_Surname_Last_Name__c;
        objCandidateApplication.email = objLead.Email;
        objCandidateApplication.mobile = objLead.MobilePhone;
        objCandidateApplication.dateofBirth = convertDateToString(objLead.Date_of_Birth__c);
        objCandidateApplication.gender = objLead.Gender__c;
        objCandidateApplication.community = objLead.Community__c;
        objCandidateApplication.communityOthers = objLead.Community_Others__c;
        objCandidateApplication.governmentIssuedDocumentNumber = objLead.Government_Issued_Document_Number__c;
        objCandidateApplication.religion = objLead.Religion__c;
        objCandidateApplication.religionOthers = objLead.Religion_Others__c;
        objCandidateApplication.linkedinProfile = objLead.Linkedin_Profile__c;
        objCandidateApplication.fatherName = objLead.Father_Name__c;
        objCandidateApplication.motherName = objLead.Mother_Name__c;
        objCandidateApplication.occupation = objLead.Occupation__c;
        objCandidateApplication.parentsMailId = objLead.Parents_Mail_Id__c;
        objCandidateApplication.parentsAnnualIncome = objLead.Parents_Annual_Income__c;
        objCandidateApplication.parentsMobileNo = objLead.Parents_Mobile_Contact_No__c;
        objCandidateApplication.country = objLead.Country;
        objCandidateApplication.street = objLead.Street;
        objCandidateApplication.state = objLead.State;
        objCandidateApplication.city = objLead.City;
        objCandidateApplication.zipcode = objLead.Residential_Address__PostalCode__s;
        objCandidateApplication.country = objLead.Residential_Address__CountryCode__s;
        objCandidateApplication.street = objLead.Residential_Address__Street__s;
        objCandidateApplication.state = objLead.Residential_Address__StateCode__s;
        objCandidateApplication.city = objLead.Residential_Address__City__s;
        objCandidateApplication.sameAddressCheckBox = objLead.Same_Permanent_Residential_Address__c;
        objCandidateApplication.areYouACitizenOfIndia = objLead.Are_you_a_citizen_of_India__c;
        objCandidateApplication.documentsDeclarationAccepted = convertBooleanToString(objLead.Document_Disclaimer_Accepted__c);
        objCandidateApplication.documentsDeclarationAcceptedDateAndTime = convertDateTimeToString(objLead.Document_Disclaimer_Accepted_Date_Time__c);
        objCandidateApplication.otherReason = objLead.Other_Reason__c;
        objCandidateApplication.reasonNoWorkExperience = objLead.Reason_For_No_Experience__c;
        objCandidateApplication.nationality = objLead.Nationality__c;
        objCandidateApplication.locality = objLead.Locality__c;
        objCandidateApplication.aadharNumber = objLead.Aadhar_Number__c;
        objCandidateApplication.motherTongue = objLead.Mother_Tongue__c;
        objCandidateApplication.countryOfNationality = objLead.Country_of_Nationality__c;
        objCandidateApplication.otherMotherTongue = objLead.Other_Mother_Tongue__c;
        objCandidateApplication.areYouDifferentlyAbled = objLead.Are_you_differently_abled__c;
        objCandidateApplication.natureOfDisability = objLead.Nature_of_Disability__c;
        objCandidateApplication.Specialization = objLead.Specialization__c;
        objCandidateApplication.studentVerifiedName = objLead.Student_Verified_Name__c;
        // objCandidateApplication.haveYouAppliedUwaBefore = convertBooleanToString(objLead.Applicant_applied_to_UWA_before__c);
        objCandidateApplication.sscEducationBoard = objLead.SSC_Education_Board__c;
        objCandidateApplication.yearObtained10th = objLead.Year_Obtained_10th__c  ;
        objCandidateApplication.nameofInstitution10th = objLead.Name_of_Institution_10th__c  ;
        objCandidateApplication.sscStateBoard = objLead.SSC_State_Board_Name__c;
        objCandidateApplication.locationofInstitution10th = objLead.Location_of_Institution_10th__c;
        objCandidateApplication.hscEducationBoard = objLead.HSC_Education_Board__c;
        objCandidateApplication.hscStateBoard = objLead.HSC_State_Board_Name__c;
        objCandidateApplication.yearObtained12th = objLead.Year_Obtained_12th__c  ;
        objCandidateApplication.nameofInstitution12th = objLead.Name_of_Institution_12th__c  ;
        objCandidateApplication.locationofInstitution12th = objLead.Location_of_Institution_12th__c;
        objCandidateApplication.hscPercentage = convertDecimalToString(objLead.HSC_Percentage__c);
        // objCandidateApplication.haveYouCompletedGraduation = convertBooleanToString(objLead.Have_You_Completed_Graduation__c);
        objCandidateApplication.courseNameGraduation = objLead.Course_Name_Graduation__c;
        objCandidateApplication.totalDurationGraduation = objLead.Total_Duration_in_Years_Graduation__c;
        objCandidateApplication.degreegrantingInstitutionGraduation = objLead.Degree_granting_Institution__c;
        objCandidateApplication.degreeGrantingInstitutionGraduationOthers = objLead.Degree_granting_Institution_Others__c;
        objCandidateApplication.yearObtainedGraduation = objLead.Year_Obtained_Graduation__c;
        objCandidateApplication.marksGraduation = convertDecimalToString(objLead.Graduation_Marks__c);
        objCandidateApplication.haveYouCompletedPostGraduation = convertBooleanToString(objLead.Have_you_Completed_Post_Graduation__c);
        objCandidateApplication.courseNamePostGraduation = objLead.Course_Name_Post_Graduation__c;
        objCandidateApplication.totalDurationPostGraduation = objLead.Total_Duration_in_Years_Post_Graduation__c;
        objCandidateApplication.degreegrantingInstitutionPostGraduat = objLead.Degree_granting_Institution_Post_Graduat__c;
        objCandidateApplication.yearObtainedPostGraduation = objLead.Year_Obtained_Post_Graduation__c;
        
        objCandidateApplication.termsOfAggrement = convertBooleanToString(objLead.Admission_Agreement_Accepted__c);
        objCandidateApplication.termsOfAggrementDateAndTime = convertDateTimeToString(objLead.Admission_Agreement_Accepted_Date_Time__c);
        objCandidateApplication.industry = objLead.Industry;
        objCandidateApplication.industryOther = objLead.Industry_Other__c;
        objCandidateApplication.middleName = objLead.MiddleName;
        objCandidateApplication.preferredFirstName = objLead.Preferred_First_Name__c;
        objCandidateApplication.formerLastName = objLead.Former_Last_Name__c;
        objCandidateApplication.isThisMobilePhone = objLead.Is_this_a_Mobile_Phone__c;
        objCandidateApplication.genderIdentity = objLead.Gender_Identity__c;
        objCandidateApplication.ethnicity = objLead.Ethnicity__c;
        objCandidateApplication.race = objLead.Race__c;
        objCandidateApplication.schoolCountryGraduation = objLead.Country_Of_Graduation__c;
        objCandidateApplication.schoolStateGraduation = objLead.State_Of_Graduation__c;
        objCandidateApplication.programOfStudyGraduation = objLead.Program_of_Study_Graduation__c;
        objCandidateApplication.englishLanguageProficiency = objLead.English_Language_Proficiency__c;
        objCandidateApplication.documentIssuingCountry = objLead.Document_Issuing_Country__c;
        objCandidateApplication.fullNameOnTermsOfAggrement = objLead.Full_Name_On_Terms_And_Condition__c;
        
        objCandidateApplication.programName = objLead.Program__r.Program_Name__c;
        objCandidateApplication.programCode = objLead.Program__r.Propelld_API_Code__c;
        objCandidateApplication.schoolName = objLead.School__r.School_Name__c;
        objCandidateApplication.instituteCode = objLead.School__r.Propelld_API_Code__c == null ? System.label.Default_Propelld_Institude_Id : objLead.School__r.Propelld_API_Code__c;
        objCandidateApplication.schoolCode = objLead.School__r.Name;
        objCandidateApplication.referenceNumber = objLead.Reference_Number__c;
        objCandidateApplication.accountStatus = setOfLeadStatus.contains(objLead.Status) ? objLead.Status:'Application In Progress';
        objCandidateApplication.scholarshipStatus = '-';
        objCandidateApplication.documentStatus = 'Document Created';
        objCandidateApplication.applicationId = '-';
        objCandidateApplication.isEmailVerified = convertBooleanToString(objLead.Is_Email_Verified__c);
        objCandidateApplication.isMobileVerified = convertBooleanToString(objLead.Is_Mobile_Verified__c);
        objCandidateApplication.serviceProviderName = objLead.Service_Provider__r.Company_Name__c;
        objCandidateApplication.batchStartDate = convertDateToString(objLead.Batch__r.Application_Start_Date__c);
        objCandidateApplication.areYouFromMathematicalBackground = objLead.Are_you_from_Mathematical_Background__c;
        objCandidateApplication.debId = objLead.DEB_Id__c;
        objCandidateApplication.abcId = objLead.ABC_ID__c;
        objCandidateApplication.fullNameAsPerUGCertificate = objLead.Full_Name_as_per_UG_Certificate__c;
        objCandidateApplication.batchOption = objLead.Batch_Option__c;
        objCandidateApplication.academicTrack = objLead.Academic_Track__c;
        objCandidateApplication.isApplicationFormFilled = objLead.Additional_Field_Filled_Date_Time__c != null ? 'Yes' : 'No';
        objCandidateApplication.isProgramAwarenessVerification = false;
        objCandidateApplication.isPaymentApproved = false;
        
        objCandidateApplication.recordId = objLead.Id;
        objCandidateApplication.objectType = 'Lead';
        objCandidateApplication.schoolId = objLead.School__c;
        objCandidateApplication.programId = objLead.Program__c;
        objCandidateApplication.programShortName = objLead.Program__r.Name;
        objCandidateApplication.leadId = objLead.Id;
        objCandidateApplication.accountId = null;
        objCandidateApplication.batchId = objLead.Batch__c;
        return objCandidateApplication;
    }
    
    
    public static CandidateApplicationWrapper getMappedCanditateApplicationForAccount(Account objAccount){
        CandidateApplicationWrapper objCandidateApplication = new CandidateApplicationWrapper();
        
        objCandidateApplication.name = getFullName(objAccount.Salutation, objAccount.FirstName, objAccount.MiddleName, objAccount.LastName, objAccount.I_Don_t_have_Surname_Last_Name__c);
        
        objCandidateApplication.saluation = objAccount.Salutation;
        objCandidateApplication.firstName = objAccount.FirstName;
        objCandidateApplication.lastName = objAccount.LastName;
        objCandidateApplication.dontSurname=objAccount.I_Don_t_have_Surname_Last_Name__c;
        
        objCandidateApplication.email = objAccount.PersonEmail;
        objCandidateApplication.mobile = objAccount.PersonMobilePhone;
        objCandidateApplication.dateofBirth = convertDateToString(objAccount.Date_of_Birth__c);
        objCandidateApplication.gender = objAccount.Gender__c;
        
        objCandidateApplication.industry = objAccount.Industry;
        objCandidateApplication.industryOther = objAccount.Industry_Other__c;
        objCandidateApplication.otherReason = objAccount.Other_Reason__c;
        objCandidateApplication.reasonNoWorkExperience = objAccount.Reason_For_No_Experience__c;
        objCandidateApplication.community = objAccount.Community__c;
        objCandidateApplication.communityOthers = objAccount.Community_Others__c;
        objCandidateApplication.governmentIssuedDocumentNumber = objAccount.Government_Issued_Document_Number__c;
        objCandidateApplication.religion = objAccount.Religion__c;
        objCandidateApplication.religionOthers = objAccount.Religion_Others__c;
        objCandidateApplication.linkedinProfile = objAccount.Linkedin_Profile__c;
        objCandidateApplication.fatherName = objAccount.Father_Name__c;
        objCandidateApplication.motherName = objAccount.Mother_Name__c;
        objCandidateApplication.occupation = objAccount.Occupation__c;
        objCandidateApplication.parentsMailId = objAccount.Parents_Mail_Id__c;
        objCandidateApplication.parentsAnnualIncome = objAccount.Parent_s_Annual_Income__c;
        objCandidateApplication.parentsMobileNo = objAccount.Parents_Mobile_Contact_No__c;
        objCandidateApplication.country = objAccount.BillingCountry;
        objCandidateApplication.street = objAccount.BillingStreet;
        objCandidateApplication.state = objAccount.BillingState;
        objCandidateApplication.city = objAccount.BillingCity;
        objCandidateApplication.studentVerifiedName = objAccount.Student_Verified_Name__c;
        objCandidateApplication.zipcode = objAccount.BillingPostalCode;
        objCandidateApplication.res_zipcode = objAccount.ShippingPostalCode;
        
        objCandidateApplication.res_country = objAccount.ShippingCountry;
        objCandidateApplication.res_street = objAccount.ShippingStreet;
        objCandidateApplication.res_state = objAccount.ShippingState;
        objCandidateApplication.res_city = objAccount.ShippingCity;
        objCandidateApplication.sameAddressCheckBox = objAccount.Same_Permanent_Residential_Address__c;
        objCandidateApplication.areYouACitizenOfIndia = objAccount.Are_you_a_citizen_of_India__c;
        objCandidateApplication.nationality = objAccount.Nationality__c;
        objCandidateApplication.countryOfNationality = objAccount.Country_of_Nationality__c;
        objCandidateApplication.aadharNumber = objAccount.Aadhar_Number__c;
        objCandidateApplication.motherTongue = objAccount.Mother_Tongue__c;
        objCandidateApplication.otherMotherTongue = objAccount.Other_Mother_Tongue__c;
        objCandidateApplication.locality = objAccount.Locality__c;
        objCandidateApplication.areYouDifferentlyAbled = objAccount.Are_you_differently_abled__c;
        objCandidateApplication.natureOfDisability = objAccount.Nature_of_Disability__c;
        objCandidateApplication.Specialization = objAccount.Specialization__c;
        // objCandidateApplication.haveYouAppliedUwaBefore = convertBooleanToString(objAccount.Applicant_applied_to_UWA_before__c);
        objCandidateApplication.sscEducationBoard = objAccount.SSC_Education_Board__c;
        objCandidateApplication.sscStateBoard = objAccount.SSC_State_Board_Name__c;
        objCandidateApplication.yearObtained10th = objAccount.Year_Obtained_10th__c  ;
        objCandidateApplication.nameofInstitution10th = objAccount.Name_of_Institution_10th__c  ;
        objCandidateApplication.locationofInstitution10th = objAccount.Location_of_Institution_10th__c;
        objCandidateApplication.hscEducationBoard = objAccount.HSC_Education_Board__c;
        objCandidateApplication.hscStateBoard = objAccount.HSC_State_Board_Name__c;
        objCandidateApplication.yearObtained12th = objAccount.Year_Obtained_12th__c  ;
        objCandidateApplication.nameofInstitution12th = objAccount.Name_of_Institution_12th__c  ;
        objCandidateApplication.locationofInstitution12th = objAccount.Location_of_Institution_12th__c;
        objCandidateApplication.hscPercentage = convertDecimalToString(objAccount.HSC_Percentage__c);
        // objCandidateApplication.haveYouCompletedGraduation = convertBooleanToString(objAccount.Have_You_Completed_Graduation__c);
        objCandidateApplication.courseNameGraduation = objAccount.Course_Name_Graduation__c;
        objCandidateApplication.totalDurationGraduation = objAccount.Total_Duration_in_Years_Graduation__c;
        objCandidateApplication.degreegrantingInstitutionGraduation = objAccount.Degree_granting_Institution__c;
        objCandidateApplication.degreeGrantingInstitutionGraduationOthers = objAccount.Degree_granting_Institution_Others__c;
        objCandidateApplication.yearObtainedGraduation = objAccount.Year_Obtained_Graduation__c;
        objCandidateApplication.marksGraduation = convertDecimalToString(objAccount.Graduation_Marks__c);
        objCandidateApplication.haveYouCompletedPostGraduation = convertBooleanToString(objAccount.Have_you_Completed_Post_Graduation__c);
        objCandidateApplication.courseNamePostGraduation = objAccount.Course_Name_Post_Graduation__c;
        objCandidateApplication.totalDurationPostGraduation = objAccount.Total_Duration_in_Years_Post_Graduation__c;
        objCandidateApplication.degreegrantingInstitutionPostGraduat = objAccount.Degree_granting_Institution_Post_Graduat__c;
        objCandidateApplication.yearObtainedPostGraduation = objAccount.Year_Obtained_Post_Graduation__c;
        objCandidateApplication.areYouFromMathematicalBackground = objAccount.Are_you_from_Mathematical_Background__c;
        objCandidateApplication.debId = objAccount.DEB_Id__c;
        objCandidateApplication.abcId = objAccount.ABC_ID__c;
        objCandidateApplication.fullNameAsPerUGCertificate = objAccount.Full_Name_as_per_UG_Certificate__c;
        objCandidateApplication.batchOption = objAccount.BatchOption__r.Name;
        objCandidateApplication.documentsDeclarationAccepted = getDocumentDisclaimer(objAccount.Document_Disclaimer_Accepted__c);
        objCandidateApplication.documentsDeclarationAcceptedDateAndTime = convertDateTimeToString(objAccount.Document_Disclaimer_Accepted_Date_Time__c);
        
        objCandidateApplication.termsOfAggrement = convertBooleanToString(objAccount.Admission_Agreement_Accepted__c);
        objCandidateApplication.termsOfAggrementDateAndTime = convertDateTimeToString(objAccount.Admission_Agreement_Accepted_Date_Time__c);
        
        objCandidateApplication.middleName = objAccount.MiddleName;
        objCandidateApplication.preferredFirstName = objAccount.Preferred_First_Name__c;
        objCandidateApplication.formerLastName = objAccount.Former_Last_Name__c;
        objCandidateApplication.phoneNumberCountryCode = objAccount.Country_Dialing_Code__c;
        objCandidateApplication.isThisMobilePhone = objAccount.Is_this_a_Mobile_Phone__c;
        objCandidateApplication.genderIdentity = objAccount.Gender_Identity__c;
        objCandidateApplication.ethnicity = objAccount.Ethnicity__c;
        objCandidateApplication.race = objAccount.Race__c;
        objCandidateApplication.schoolCountryGraduation = objAccount.Country_Of_Graduation__c;
        objCandidateApplication.schoolStateGraduation = objAccount.State_Of_Graduation__c;
        objCandidateApplication.programOfStudyGraduation = objAccount.Program_of_Study_Graduation__c;
        objCandidateApplication.englishLanguageProficiency = objAccount.English_Language_Proficiency__c;
        objCandidateApplication.documentIssuingCountry = objAccount.Document_Issuing_Country__c;
        objCandidateApplication.fullNameOnTermsOfAggrement = objAccount.Full_Name_On_Terms_And_Condition__c;
        
        objCandidateApplication.permanentArea = objAccount.Permanent_Area__c;
        objCandidateApplication.permanentPhoneNumber = objAccount.Permanent_Phone_Number__c;
        objCandidateApplication.permanentEmail = objAccount.Permanent_Email__c;
        objCandidateApplication.permanentMobileNumber = objAccount.Permanent_Mobile_Number__c;
        objCandidateApplication.res_MobileNumber = objAccount.Resident_Mobile_Number__c;
        objCandidateApplication.bloodGroup = objAccount.Blood_Group__c;
        objCandidateApplication.noOfBrothers = convertDecimalToString(objAccount.Number_Of_Brothers__c);
        objCandidateApplication.noOfSisters = convertDecimalToString(objAccount.Number_Of_Sisters__c);
        objCandidateApplication.relationshipType = objAccount.Relationship_Type__c;
        objCandidateApplication.nativeState = objAccount.Native_State__c;
        
        
        objCandidateApplication.currentArea = objAccount.Current_Area__c;
        objCandidateApplication.currentPhoneNumber = objAccount.Current_Phone_Number__c;
        
        objCandidateApplication.mediumOfStudy = objAccount.Medium_Of_Study__c;
        objCandidateApplication.degreeInstitutedRegisteredNumber = objAccount.Degree_Institute_Register_Number__c;
        objCandidateApplication.classObtained = objAccount.Class_Obtained__c;
        objCandidateApplication.degreeInstitutedBranch = objAccount.Degree_Institution_Branch__c;
        
        objCandidateApplication.parentsAnnualIncome2 = objAccount.Parents_Annual_Income_2__c;
        objCandidateApplication.parentsMailId2 = objAccount.Parents_Annual_Income_2__c;
        objCandidateApplication.parentsMobileNo2 = objAccount.Parents_Annual_Income_2__c;
        
        objCandidateApplication.di_country = objAccount.Degree_Institution_Address__CountryCode__s;
        objCandidateApplication.di_street = objAccount.Degree_Institution_Address__Street__s;
        objCandidateApplication.di_city = objAccount.Degree_Institution_Address__City__s;
        objCandidateApplication.di_state = objAccount.Degree_Institution_Address__StateCode__s;
        objCandidateApplication.di_zipcode = objAccount.Degree_Institution_Address__PostalCode__s;
        
        
        objCandidateApplication.programName = objAccount.Program__r.Program_Name__c;
        objCandidateApplication.programCode = objAccount.Program__r.Propelld_API_Code__c;
        objCandidateApplication.schoolCode = objAccount.School__r.Name;
        objCandidateApplication.schoolName = objAccount.School__r.School_Name__c;
        objCandidateApplication.instituteCode = objAccount.School__r.Propelld_API_Code__c == null ? System.label.Default_Propelld_Institude_Id : objAccount.School__r.Propelld_API_Code__c;
        
        objCandidateApplication.referenceNumber = objAccount.Reference_Number__c;
        objCandidateApplication.accountStatus = objAccount.Admission_Status__c != null ? objAccount.Admission_Status__c : 'Application In Progress';
        objCandidateApplication.documentStatus = objAccount.Document_Status__c != null ? objAccount.Document_Status__c == 'On Hold' ? 'In Progress' : objAccount.Document_Status__c : 'Not Submitted';
        objCandidateApplication.scholarshipStatus = objAccount.Scholarship_Approved_Status__c != null ? objAccount.Scholarship_Approved_Status__c : '-' ;
        objCandidateApplication.applicationId = String.isBlank(objAccount.Application_Confirmation_Number__c) ? 'Application In Progress' : objAccount.Application_Confirmation_Number__c;
        objCandidateApplication.isEmailVerified = convertBooleanToString(objAccount.Is_Email_Verified__c);
        objCandidateApplication.isMobileVerified = convertBooleanToString(objAccount.Is_Mobile_Verified__c);
        objCandidateApplication.isDebVerified = convertBooleanToString(objAccount.Is_DEB_Verified__c);
        objCandidateApplication.serviceProviderName = objAccount.Service_Provider__r.Company_Name__c;
        objCandidateApplication.batchStartDate = convertDateToString(objAccount.Batch__r.Application_Start_Date__c);
        objCandidateApplication.isProvisionalAdmissionTaken = objAccount.Provisional_Admission__c;
        objCandidateApplication.isApplicationFormFilled = objAccount.Additional_Field_Filled_Date_Time__c != null ? 'Yes' : 'No';
        
        objCandidateApplication.recordId = objAccount.Id;
        objCandidateApplication.schoolId = objAccount.School__c;
        objCandidateApplication.objectType = 'Account';
        objCandidateApplication.programId = objAccount.Program__c;
        objCandidateApplication.programShortName = objAccount.Program__r.Name;
        objCandidateApplication.leadId = null;
        objCandidateApplication.accountId = objAccount.Id;
        objCandidateApplication.batchId = objAccount.Batch__c;
        objCandidateApplication.academicTrack = objAccount.Academic_Track__c;
        objCandidateApplication.academicTrackChangeReason = objAccount.Reason_for_Academic_Track_Change_Request__c;
        objCandidateApplication.academicTrackConsentDateTime = convertDateTimeToString(objAccount.Academic_Track_Consent_Date_Time__c);
        objCandidateApplication.isProgramAwarenessVerification = objAccount.Is_Programme_Awareness_Verified__c;
        objCandidateApplication.isPaymentApproved = objAccount.Payment_Verified__c;
        objCandidateApplication.umassId = objAccount.UMass_ID__c;
        objCandidateApplication.umassName = objAccount.UMass_User_Name__c;
        return objCandidateApplication;
    }
    
    
    public static string convertDateToString(date dateToConvert){
        string dateToString = '';
        if(dateToConvert != null){
            dateToString = DateTime.newInstance(dateToConvert.year(),dateToConvert.month(),dateToConvert.day()).format('MMMM dd, yyyy');
        }
        return dateToString;
    }
    
    public static string convertDateTimeToString(Datetime dateTimeToConvert){
        if (dateTimeToConvert == null) return null;
        // Datetime istDateTime = dateTimeToConvert.addHours(5).addMinutes(30);
        Datetime istDateTime = dateTimeToConvert;
        return istDateTime.format('MMMM dd, yyyy hh:mm a');
    }
    
    public static string convertDecimalToString(Decimal decimalToConvert) {
        string decimalToString = '';
        if (decimalToConvert != null) {
            decimalToString = String.valueOf(decimalToConvert);
        }
        return decimalToString;
    }
    
    public static string convertBooleanToString(Boolean booleanToConvert) {
        return booleanToConvert ? 'Yes' : 'No';
    }
    
    private static String getDocumentDisclaimer(Boolean documentDisclaimer){
        return documentDisclaimer ? 'Yes' : '';
    }
    
    public static string getFullName(String saluation, string firstName, string middleName, string lastName,Boolean dontSurname) {
        string middleNameStr = '';
        if (String.isNotBlank(middleName)) {
            middleNameStr = middleName + ' ';
        }
        if(lastName=='.' && dontSurname){
            lastName='';
        }
        return  getEmptyString(saluation) + ' ' + getEmptyString(firstName) + ' ' + getEmptyString(middleNameStr) + '' + getEmptyString(lastName);
    }
    
    public static string getEmptyString(String strValue) {
        return String.isNotBlank(strValue) ? strValue : '';
    }
    
    public static string getAccountQueryForCandidateApplication() {
        return 'SELECT Id, Reference_Number__c, Salutation, FirstName, LastName, MiddleName, Date_of_Birth__c, Community__c, Scholarship_Approved_Status__c, Government_Issued_Document_Number__c, Community_Others__c, Religion__c, '+
            'Linkedin_Profile__c, Father_Name__c, Gender__c, Mother_Name__c,Occupation__c, Parent_s_Annual_Income__c, Parents_Mobile_Contact_No__c, Parents_Mail_Id__c, BillingCountry, BillingStreet, BillingCity,ShippingStreet,ShippingCity,ShippingState,ShippingPostalCode,ShippingCountry,'+
            'BillingState, BillingPostalCode, HSC_Education_Board__c, Year_Obtained_12th__c, Name_of_Institution_12th__c, Course_Name_Graduation__c,  Document_Disclaimer_Accepted__c,Same_Permanent_Residential_Address__c, '+
            'Degree_granting_Institution__c, Year_Obtained_Graduation__c, Graduation_Marks__c, Location_of_Institution_12th__c,Total_Duration_in_Years_Graduation__c,Have_you_Completed_Post_Graduation__c,Document_Disclaimer_Accepted_Date_Time__c, '+
            'Course_Name_Post_Graduation__c,Degree_granting_Institution_Post_Graduat__c,Year_Obtained_Post_Graduation__c,Total_Duration_in_Years_Post_Graduation__c,Admission_Agreement_Accepted__c, '+
            'Program__c, PersonEmail, PersonMobilePhone, Is_Mobile_Verified__c, Student_Verified_Name__c, Is_Email_Verified__c, I_Don_t_have_Surname_Last_Name__c,Document_Status__c, Admission_Status__c, Industry, Application_Confirmation_Number__c, Religion_Others__c, Nationality__c,School__r.Propelld_API_Code__c,Program__r.Propelld_API_Code__c,'+
            'Locality__c, Program__r.Program_Name__c, School__r.School_Name__c, School__c, Aadhar_Number__c, Mother_Tongue__c, Reason_For_No_Experience__c, Other_Reason__c,Other_Mother_Tongue__c, Industry_Other__c, Specialization__c,Country_of_Nationality__c, Are_you_differently_abled__c, Nature_of_Disability__c,Admission_Agreement_Accepted_Date_Time__c, ABC_ID__c, Degree_granting_Institution_Others__c,School__r.Name, BatchOption__r.Name, Service_Provider__r.Company_Name__c, Are_you_from_Mathematical_Background__c, Program__r.Name, DEB_Id__c, Full_Name_as_per_UG_Certificate__c, Batch__r.Application_Start_Date__c, Is_DEB_Verified__c, '+
            // 'Have_you_Completed_Graduation__c,Applicant_applied_to_UWA_before__c,'+
        'SSC_Education_Board__c,Year_Obtained_10th__c,Name_of_Institution_10th__c,Location_of_Institution_10th__c,SSC_State_Board_Name__c,HSC_State_Board_Name__c,PersonContactId,'+
            'Preferred_First_Name__c, Former_Last_Name__c, Country_Dialing_Code__c, Is_this_a_Mobile_Phone__c, Are_you_a_citizen_of_India__c,Gender_Identity__c, Ethnicity__c, Document_Issuing_Country__c, English_Language_Proficiency__c, Full_Name_On_Terms_And_Condition__c,'+
            'Race__c, Country_Of_Graduation__c, State_Of_Graduation__c, Program_of_Study_Graduation__c,Batch__r.Video_Call_Verification__c, Program__r.Avanse_Program_Code__c, Academic_Track__c, Reason_for_Academic_Track_Change_Request__c, Academic_Track_Consent_Date_Time__c, '+
            'Number_Of_Brothers__c, Number_Of_Sisters__c, Resident_Mobile_Number__c, Permanent_Phone_Number__c, Resident_Phone_Number__c, Native_State__c, Relationship_Type__c, '+
            'Degree_Institution_Address__City__s, Degree_Institution_Address__StateCode__s, Degree_Institution_Address__PostalCode__s, Degree_Institution_Address__CountryCode__s,Degree_Institution_Address__Street__s, '+
            'Medium_Of_Study__c, Degree_Institute_Register_Number__c, Class_Obtained__c, Parents_Mobile_Contact_No_2__c, Parents_Mail_Id_2__c, Parents_Annual_Income_2__c,HSC_Percentage__c,'+
            'Degree_Institution_Branch__c, Additional_Field_Filled_Date_Time__c,Batch__r.Terms_Disclaimer__c,IsPersonAccount,Is_Programme_Awareness_Verified__c,Payment_Verified__c,'+
            'Permanent_Area__c, Residential_Area__c, Blood_Group__c, Current_Area__c, Current_Phone_Number__c, Permanent_Email__c, Permanent_Mobile_Number__c, Provisional_Admission__c, UMass_ID__c,UMass_User_Name__c'+
            ' FROM Account';
    }
    
    public static string getLeadQueryForCandidateApplication() {
        return 'SELECT Id, School__c, Email, LastName, MiddleName, Batch__r.Application_Start_Date__c, Date_of_Birth__c, Salutation, FirstName, Country, State, Address,'+
            'Countrycode, StateCode, Gender__c, Community__c, Community_Others__c, Government_Issued_Document_Number__c, Religion__c, Linkedin_Profile__c, Father_Name__c, Mother_Name__c, Occupation__c,'+
            'Parents_Mobile_Contact_No__c, Parents_Annual_Income__c, Parents_Mail_Id__c, Street, City, PostalCode, Nationality__c, Locality__c, MobilePhone,Document_Disclaimer_Accepted__c,Document_Disclaimer_Accepted_Date_Time__c,'+
            'HSC_Education_Board__c, Year_Obtained_12th__c, Name_of_Institution_12th__c, Student_Verified_Name__c, Location_of_Institution_12th__c, Course_Name_Graduation__c, Total_Duration_in_Years_Graduation__c, Degree_granting_Institution__c,'+
            'Year_Obtained_Graduation__c, Graduation_Marks__c, Course_Name_Post_Graduation__c, Total_Duration_in_Years_Post_Graduation__c, I_Don_t_have_Surname_Last_Name__c,Same_Permanent_Residential_Address__c, Residential_Address__City__s, Residential_Address__StateCode__s,Residential_Address__PostalCode__s, Residential_Address__CountryCode__s,Residential_Address__Street__s,Degree_granting_Institution_Post_Graduat__c,School__r.Propelld_API_Code__c,Program__r.Propelld_API_Code__c,'+
            'Year_Obtained_Post_Graduation__c, Batch__r.Terms_Disclaimer__c, Have_you_Completed_Post_Graduation__c, Aadhar_Number__c, Specialization__c, Are_you_differently_abled__c, Nature_of_Disability__c,Mother_Tongue__c, Other_Mother_Tongue__c, Country_of_Nationality__c,'+
            'Admission_Agreement_Accepted__c, Program__c, Is_Email_Verified__c, Admission_Agreement_Accepted_Date_Time__c, ABC_ID__c, Industry,Degree_granting_Institution_Others__c, Is_Mobile_Verified__c, Program__r.Program_Name__c, Are_you_from_Mathematical_Background__c, Program__r.Name, DEB_Id__c, Full_Name_as_per_UG_Certificate__c, Reference_Number__c, Batch_Option__c, Status, Religion_Others__c,School__r.Name, School__r.School_Name__c, Service_Provider__r.Company_Name__c, '+
            'Preferred_First_Name__c, Former_Last_Name__c, Country_Dialing_Code__c, Is_this_a_Mobile_Phone__c, Gender_Identity__c, Reason_For_No_Experience__c, Other_Reason__c, Industry_Other__c,Are_you_a_citizen_of_India__c,Ethnicity__c, Document_Issuing_Country__c, English_Language_Proficiency__c, Full_Name_On_Terms_And_Condition__c,'+
            // 'Have_you_Completed_Graduation__c,Applicant_applied_to_UWA_before__c,'+
        'SSC_Education_Board__c,Year_Obtained_10th__c,Name_of_Institution_10th__c,Location_of_Institution_10th__c,SSC_State_Board_Name__c,HSC_State_Board_Name__c,'+
            'Race__c, Country_Of_Graduation__c, State_Of_Graduation__c, Program_of_Study_Graduation__c,Batch__r.Video_Call_Verification__c,Program__r.Avanse_Program_Code__c, Academic_Track__c, Academic_Track_Consent_Date_Time__c,'+
            'Permanent_Area__c, Residential_Area__c, Blood_Group__c, Additional_Field_Filled_Date_Time__c, HSC_Percentage__c,'+
            'Number_Of_Brothers__c, Number_Of_Sisters__c, Resident_Mobile_Number__c, Permanent_Phone_Number__c, Resident_Phone_Number__c, Native_State__c, Relationship_Type__c, '+
            'Degree_Institution_Address__City__s, Degree_Institution_Address__StateCode__s, Degree_Institution_Address__PostalCode__s, Degree_Institution_Address__CountryCode__s,Degree_Institution_Address__Street__s, '+
            'Medium_Of_Study__c, Degree_Institute_Register_Number__c, Class_Obtained__c, Parents_Mobile_Contact_No_2__c, Parents_Mail_Id_2__c, Parents_Annual_Income_2__c,'+
            'Degree_Institution_Branch__c'+
            ' FROM Lead';
    }
}