/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 02-05-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class SchoolUtility {
    
    // Centralized list of fields to avoid repetition
    private static final String SCHOOL_FIELDS =
        'Id, Name, Brand_Color__c, Logo__c, School_Name__c, Capture_Photo_URL_with_Client_Id__c,Favicon_Name__c,Login_Options__c,' +
        ' Folder_Name__c, Case_Record_Type__c, Session_Prefix__c, Document_Base_URL__c,SMS_API_Code_Feed_Id__c';
    
    
    /**
     * Main method to get the active School record based on:
     * 1. Domain URL
     * 2. Provided schoolId
     * 3. URL parameter sId (Non-production/testing only)
     * 4. Domain + first URL path (Non-production only)
     */
    public static School__c getSchoolDetails(String schoolId) {
        
        String env = String.valueOf(Label.Environment);
        
        // -------------------------------
        // STEP 1: Match by domain
        // -------------------------------
        String host = ApexPages.currentPage().getHeaders().get('Host');
        if (String.isNotBlank(host)) {
            School__c school = querySchoolByDomain(host);
            if (school != null) { return school; }
        }
        
        // -------------------------------
        // STEP 2: Domain + first URL path only (non-production)
        // Example: www.example.com/test
        // -------------------------------
        if (!env.equalsIgnoreCase('production')) {
            
            String firstPathSegment = Site.getPathPrefix();
            if (String.isNotBlank(firstPathSegment)) {
                String combined = host + firstPathSegment;
                System.debug('Host + Path: ' + combined);
                
                School__c school = querySchoolByDomain(combined);
                if (school != null) { return school; }
            }
        }
        
        // -------------------------------
        // STEP 3: Match by schoolId passed in parameter
        // -------------------------------
        if (String.isNotBlank(schoolId)) {
            School__c school = querySchoolById(schoolId);
            if (school != null) { return school; }
        }
        
        // -------------------------------
        // STEP 4: Use sId parameter (only in non-production OR during test)
        // -------------------------------
        Boolean allowSid = Test.isRunningTest() || !env.equalsIgnoreCase('production');
        if (allowSid) {
            String sid = ApexPages.currentPage().getParameters().get('sId');
            if (String.isNotBlank(sid)) {
                School__c school = querySchoolById(sid);
                if (school != null) { return school; }
            }
        }
        return null;
    }
    
    // -------------------------------
    // Helper: Query school by ID
    // -------------------------------
    private static School__c querySchoolById(String schoolId) {
        List<School__c> records = Database.query(
            'SELECT ' + SCHOOL_FIELDS +
            ' FROM School__c WHERE Is_Active__c = true AND Id = :schoolId LIMIT 1'
            );
        return records.isEmpty() ? null : records[0];
    }
    
    // -------------------------------
    // Helper: Query school by Domain
    // -------------------------------
    private static School__c querySchoolByDomain(String domain) {
        List<School__c> records = Database.query(
            'SELECT ' + SCHOOL_FIELDS +
            ' FROM School__c WHERE Is_Active__c = true AND Domain_Url__c = :domain LIMIT 1'
            );
        return records.isEmpty() ? null : records[0];
    }
}