public class SFTPGeneratePdfUMassWrapper {
    public String name;
    public String academic_level_ug;
    public String university_center_ug;
    public String academic_level_pg;
    public String university_center_pg;
    public String year_attended;
    public String date_of_graduation;
    public String general_average;
    public String grading_scale;
    public String gpa;
    public String school_admission_requirement;
    public String cumulative_gpa;
    public ApplicantReportDTO applicant_report_dto;
    public String translated_transcript_link;
    public String original_transcript_link;
    public String degree_certificate_link;
    public String studentUmassIdNo;
    public String accountId;

    public class ApplicantReportDTO {
        public String usCollege;
        public String schoolState;
        public String schoolDegree;
        public String schoolCountry;
        public String programOfStudy;
        public String graduationMarksheet;
        public String degreeCompletionDate;
        public String graduationAggregatePercentage;
        public List<String> ethnicity;
        public String lastName;
        public String firstName;
        public String formerName;
        public String nameCommon;
        public String companyName;
        public String genderIpad;
        public String phoneNumber;
        public String dateOfBirth;
        public String cumulativeGpa;
        public String genderIdentity;
        public Boolean isMobilePhone;
        public String companyFunction;
        public String companyIndustry;
        public String residentialCity;
        public String residentialState;
        public Boolean hispanicOrLatino;
        public String phoneCountryCode;
        public String primaryCitizenship;
        public String residentialAddress;
        public String countryOfResidence;
        public String residentialZipCode;
        public Integer totalWorkExperience;
        public Integer myInformationIsTrue;
        public String degreeLevelLatamEnglish;
        public Boolean doYouHaveWorkExperience;
        public Boolean areYouACitizenOfThisCountry;
        public Boolean doYouSpeakASecondLanguageEnglish;
        public String identificationDocumentIssuingCountry;
        public String identificationDocumentOfficialIdentification;
    }

    public class ResponseWrapper {
        public String publicUrl;
    }
}