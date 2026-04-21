/**
 * @description       : Batch class to recreate Lead records from CSV file, delete the old Lead and related records, and archive Lead history
 * @author            : Hrithik Gupta
 * @group             : Lead Management
 * @last modified on  : 03-17-2026
 * @last modified by  : Hrithik Gupta
*/
public class LeadRecreationRequestBatch implements Database.Batchable<List<String>>, Database.Stateful {
    private  Map<Id,Id> mapOfProgramIdVSActiveBatchId = new Map<Id,Id>();
    private Map<Id,Id> mapOfProgramIdVSSchoolId = new Map<Id,Id>();
    private Map<Id,Service_Provider__c> mapOfIdVSServiceProvider = new Map<Id,Service_Provider__c>();
    private String typeOfRequest ;
    private Integer totalRecords = 0;
    private Integer successfulRecords = 0;
    private Integer failedRecords = 0;
    private Boolean hasValidColumns = true;
    private String validationError = '';
    private List<String> recreateRequiredColumns = new List<String>{'Lead Id', 'Reference Number', 'Service Provider Id'};
    private List<String> reassignmentRequiredColumns = new List<String>{'Lead Id', 'Reference Number', 'Program Id' , 'Service Provider Id'};

    private Id recordId;
    private Integer batchSize = 20;
    private Map<String, Integer> columnIndexMap = new Map<String, Integer>();
    private Map<String,String> mapOfReferenceNumberVsErrorMessage = new Map<String,String>();
    private Map<String, String> mapOfSuccessfulReferences = new Map<String, String>();
    private Set<String> setOfNotProcessedReferences = new Set<String>();




    @InvocableMethod(label='Call Lead Recreation Request Batch Class' description='This method is used to call the Lead Recreation Request Batch class')
    public static void callLeadRecreationRequestBatchClass(List<String> recordIds) {
        Id recId = (recordIds != null && !recordIds.isEmpty()) ? (Id)recordIds[0] : null;
        if(recId == null) {
            throw new IllegalArgumentException('recordId is required');
        }
        Database.executeBatch(new LeadRecreationRequestBatch(recId), 1);
    }

    public LeadRecreationRequestBatch(Id recId) {
        this.recordId = recId;
    }

    public Iterable<List<String>> start(Database.BatchableContext BC) {
        mapOfProgramIdVSSchoolId = getMapOfProgramIdVSSchoolId();
        mapOfProgramIdVSActiveBatchId = getMapOfProgramIdVSActiveBatchId();
        mapOfIdVSServiceProvider = getMapOfServiceProviderWithId();
        List<List<String>> batches = new List<List<String>>();
        List<String> allRows = new List<String>();

        List<Lead_Recreation_Request__c> lstLeadRecreationRequest = [SELECT Id,Request_Type__c FROM Lead_Recreation_Request__c WHERE Id=: recordId LIMIT 1];
        typeOfRequest = lstLeadRecreationRequest[0].Request_Type__c != null && lstLeadRecreationRequest[0].Request_Type__c != '' && lstLeadRecreationRequest[0].Request_Type__c == 'Lead Reassignment (Program Change)' ?
                        'reassign' : 'recreate' ;
        
        // Query ContentVersion
        List<ContentVersion> contentVersions = [SELECT Id, VersionData FROM ContentVersion WHERE FirstPublishLocationId = :recordId 
                                                AND IsLatest = true LIMIT 1];
        
        if(!contentVersions.isEmpty()) {
            ContentVersion cv = contentVersions[0];
            String csvContent = cv.VersionData.toString();
            csvContent = csvContent.replace('\r\n', '\n').replace('\r', '\n');
            //List<String> lines = csvContent.split('\n');

             // FIX: Split manually without regex
            List<String> lines = new List<String>();
            Integer startPos = 0;
            Integer endPos = csvContent.indexOf('\n', startPos);
            
            while(endPos != -1) {
                String line = csvContent.substring(startPos, endPos);
                lines.add(line);
                startPos = endPos + 1;
                endPos = csvContent.indexOf('\n', startPos);
            }
            
            // Add the last line
            if(startPos < csvContent.length()) {
                String lastLine = csvContent.substring(startPos);
                lines.add(lastLine);
            }
            
            // Parse header
            if(lines.size() > 0) {
                String headerLine = lines[0].trim();
                List<String> headerColumns = parseCSVLine(headerLine);
                
                // Create column mapping
                Map<String, Integer> headerIndexMap = new Map<String, Integer>();
                for(Integer i = 0; i < headerColumns.size(); i++) {
                    headerIndexMap.put(headerColumns[i].trim().toLowerCase(), i);
                }
                
                // Check required columns
                List<String> requiredColumns = typeOfRequest == 'reassign' ? reassignmentRequiredColumns : recreateRequiredColumns;
                for(String requiredCol : requiredColumns) {
                    if(headerIndexMap.containsKey(requiredCol.toLowerCase())) {
                        columnIndexMap.put(requiredCol, headerIndexMap.get(requiredCol.toLowerCase()));
                    } else {
                        hasValidColumns = false;
                        validationError = 'Missing required column: ' + requiredCol;
                        return batches;
                    }
                }
                
                // Collect data rows
                for(Integer i = 1; i < lines.size(); i++) {
                    String line = lines[i].trim();
                    if(String.isNotBlank(line)) {
                        allRows.add(line);
                    }
                }
                
                totalRecords = allRows.size();
                if(totalRecords >= 10000){
                    hasValidColumns = false;
                    validationError = 'File exceeds the maximum limit of 10,000 records. Please upload a smaller file.';
                }

                List<String> currentBatch = new List<String>();
                for(Integer i = 0; i < allRows.size(); i++) {
                    currentBatch.add(allRows[i]);
                    if((batchSize > 0 && currentBatch.size() >= batchSize) || i == allRows.size() - 1) {
                        batches.add(currentBatch);
                        currentBatch = new List<String>();
                    }
                }
            }
        }
        return batches;
    }
    

    public void execute(Database.BatchableContext BC, List<List<String>> scope) {
       if(!hasValidColumns) return;

       List<Id> leadIdsToDelete = new List<Id>();
       Map<Id,Id> leadIdVsServiceProviderMap = new Map<Id,Id>();
       Map<Id,String> leadIdVsReferenceNumberMap = new Map<Id,String>();
       Map<Id,Id> leadIdVsProgramIdMap = new Map<Id,Id>();


        for(List<String> currentBatch : scope) {  
            System.debug('CurrentBatch-->'+currentBatch.size());        
            for(String csvLine : currentBatch) {
                try {
                    List<String> values = parseCSVLine(csvLine);
                    
                    // Clean values
                    for(Integer i = 0; i < values.size(); i++) {
                        values[i] = values[i].trim().replaceAll('^"|"$', '');
                    }

                    // Defensive checks for column indexes
                    Integer idxLeadId = columnIndexMap.get('Lead Id');
                    Integer idxReference = columnIndexMap.get('Reference Number');
                    Integer idxService = columnIndexMap.get('Service Provider Id');
                    Integer idxProgram = null;
                    if(typeOfRequest == 'reassign'){
                        idxProgram = columnIndexMap.get('Program Id');
                    }
                    if(idxLeadId == null || idxReference == null || idxService == null || (typeOfRequest == 'reassign' && idxProgram == null)) {
                        failedRecords++;
                        mapOfReferenceNumberVsErrorMessage.put(idxReference < values.size() ? values[idxReference] : 'Unknown Reference', 'Required column(s) are missing in the CSV file');
                        continue;
                    }

                    if(values.size() <= idxLeadId || values.size() <= idxReference || values.size() <= idxService || (typeOfRequest == 'reassign' && values.size() <= idxProgram)) {
                        failedRecords++;
                        mapOfReferenceNumberVsErrorMessage.put(idxReference < values.size() ? values[idxReference] : 'Unknown Reference', 'Required field(s) cannot be blank');
                        continue;
                    }

                    // Get required values
                    String leadId = values[idxLeadId];
                    String referenceNumber = values[idxReference];
                    String serviceProvider = values[idxService];
                    String programId = '';
                    if(typeOfRequest == 'reassign'){
                        programId = values[idxProgram];
                    }
                    // System.debug('leadId-->'+leadId + ' -- referenceNumber-->'+referenceNumber +' -- serviceProvider-->'+serviceProvider+' -- programId-->'+programId);
                    if(String.isBlank(leadId) || String.isBlank(referenceNumber) || String.isBlank(serviceProvider) || (typeOfRequest == 'reassign' &&String.isBlank(programId))) {
                        failedRecords++;
                        setOfNotProcessedReferences.add(referenceNumber == null ? 'Unknown' : referenceNumber);
                        mapOfReferenceNumberVsErrorMessage.put(referenceNumber == null ? 'Unknown' : referenceNumber, 'Required field(s) cannot be blank');
                        continue;
                    }
                    // System.debug('Nothing is blank');
                    if(!referenceNumber.isNumeric()){
                        failedRecords++;
                        setOfNotProcessedReferences.add(referenceNumber == null ? 'Unknown' : referenceNumber);
                        mapOfReferenceNumberVsErrorMessage.put(referenceNumber == null ? 'Unknown' : referenceNumber, 'Invalid Reference Number: ' + referenceNumber);
                        continue;
                    }
                    // System.debug('Reference Number is correct');
                    if(!mapOfIdVSServiceProvider.containsKey(serviceProvider)){
                        failedRecords++;
                        setOfNotProcessedReferences.add(referenceNumber == null ? 'Unknown' : referenceNumber);
                        mapOfReferenceNumberVsErrorMessage.put(referenceNumber == null ? 'Unknown' : referenceNumber, 'Invalid or inactive Service Provider Id: ' + serviceProvider);
                        continue;
                    }
                    // system.debug('Service Provider is correct');
                    if(typeOfRequest == 'reassign' && !mapOfProgramIdVSActiveBatchId.containsKey(programId)){
                        failedRecords++;
                        setOfNotProcessedReferences.add(referenceNumber == null ? 'Unknown' : referenceNumber);
                        mapOfReferenceNumberVsErrorMessage.put(referenceNumber == null ? 'Unknown' : referenceNumber, 'Invalid Program Id: '+programId);
                        continue;
                    }
                    // system.debug('Program is correct');
                    try {
                        leadIdsToDelete.add((Id)leadId);
                    } catch(Exception e) {
                        failedRecords++;
                        mapOfReferenceNumberVsErrorMessage.put(referenceNumber, 'Invalid Lead Id: '+leadId+', error '+e.getMessage() );
                        continue;
                    }
                    // system.debug('Lead is added to list');
                    leadIdVsServiceProviderMap.put((Id)leadId, serviceProvider);
                    leadIdVsReferenceNumberMap.put((Id)leadId, referenceNumber);
                    if(typeOfRequest == 'reassign'){
                        leadIdVsProgramIdMap.put((Id)leadId,programId);
                    }
                    

                }catch(Exception e) {
                    failedRecords++;
                    System.debug('Error parsing line: ' + csvLine +' - ' + e.getMessage());
                    mapOfReferenceNumberVsErrorMessage.put('Unknown Reference Number', 'Error parsing line: ' + e.getMessage());
                }
            }
            try{
                if(!leadIdsToDelete.isEmpty()) {
                    // Map of old Lead Id to record to insert 
                    Map<Id,Lead> mapOfOldLeadsToInsert = new Map<Id,Lead>();
                    Map<Id,Lead_Historical_Record__c> mapOfOldIdVsLeadHistoryToInsert = new Map<Id,Lead_Historical_Record__c>();
                    // Query related records for the leads to be deleted
                    Map<String,List<Document__c>> mapOfLeadIdVsListOfDocument = new Map<String,List<Document__c>>();
                    for(Document__c doc : [SELECT Id, Lead__r.Reference_Number__c FROM Document__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsListOfDocument.containsKey(doc.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsListOfDocument.put(doc.Lead__r.Reference_Number__c, new List<Document__c>());
                        }
                        mapOfLeadIdVsListOfDocument.get(doc.Lead__r.Reference_Number__c).add(doc);
                    }
                    Map<String,List<Payment__c>> mapOfLeadIdVsListOfPayment = new Map<String,List<Payment__c>>();
                    for(Payment__c pay : [SELECT Id, Lead__r.Reference_Number__c FROM Payment__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsListOfPayment.containsKey(pay.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsListOfPayment.put(pay.Lead__r.Reference_Number__c, new List<Payment__c>());
                        }
                        mapOfLeadIdVsListOfPayment.get(pay.Lead__r.Reference_Number__c).add(pay);
                    }
                    Map<String,List<Payment_Initiated__c>> mapOfLeadIdVsPaymentInitiates = new Map<String,List<Payment_Initiated__c>>();
                    for(Payment_Initiated__c pi : [SELECT Id, Lead__r.Reference_Number__c FROM Payment_Initiated__c WHERE Lead__c IN :leadIdsToDelete]) {
                         if(!mapOfLeadIdVsPaymentInitiates.containsKey(pi.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsPaymentInitiates.put(pi.Lead__r.Reference_Number__c, new List<Payment_Initiated__c>());
                        }
                        mapOfLeadIdVsPaymentInitiates.get(pi.Lead__r.Reference_Number__c).add(pi);
                    }
                    Map<String,List<Work_Experience__c>> mapOfLeadIdVsWorkExperiences = new Map<String,List<Work_Experience__c>>();
                    for(Work_Experience__c we : [SELECT Id, Lead__r.Reference_Number__c FROM Work_Experience__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsWorkExperiences.containsKey(we.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsWorkExperiences.put(we.Lead__r.Reference_Number__c, new List<Work_Experience__c>());
                        }
                        mapOfLeadIdVsWorkExperiences.get(we.Lead__r.Reference_Number__c).add(we);
                    }
                    Map<String,List<Scholarship_Application__c>> mapOfLeadIdVsScholarshipApplications = new Map<String,List<Scholarship_Application__c>>();
                    for(Scholarship_Application__c sa : [SELECT Id, Lead__r.Reference_Number__c FROM Scholarship_Application__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsScholarshipApplications.containsKey(sa.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsScholarshipApplications.put(sa.Lead__r.Reference_Number__c, new List<Scholarship_Application__c>());
                        }
                        mapOfLeadIdVsScholarshipApplications.get(sa.Lead__r.Reference_Number__c).add(sa);
                    }
                    Map<String,List<DEB_Detail__c>> mapOfLeadIdVsDEBDetails = new Map<String,List<DEB_Detail__c>>();
                    for(DEB_Detail__c deb : [SELECT Id, Lead__r.Reference_Number__c FROM DEB_Detail__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsDEBDetails.containsKey(deb.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsDEBDetails.put(deb.Lead__r.Reference_Number__c, new List<DEB_Detail__c>());
                        }
                        mapOfLeadIdVsDEBDetails.get(deb.Lead__r.Reference_Number__c).add(deb);
                    }
                    Map<String,List<Case>> mapOfLeadIdVsCases = new Map<String,List<Case>>();
                    for(Case c : [SELECT Id, Lead__r.Reference_Number__c FROM Case WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsCases.containsKey(c.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsCases.put(c.Lead__r.Reference_Number__c, new List<Case>());
                        }
                        mapOfLeadIdVsCases.get(c.Lead__r.Reference_Number__c).add(c);
                    }
                    Map<String,List<Loan_Details__c>> mapOfLeadIdVsLoanDetails = new Map<String,List<Loan_Details__c>>();
                    for(Loan_Details__c ld : [SELECT Id, Lead__r.Reference_Number__c FROM Loan_Details__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsLoanDetails.containsKey(ld.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsLoanDetails.put(ld.Lead__r.Reference_Number__c, new List<Loan_Details__c>());
                        }
                        mapOfLeadIdVsLoanDetails.get(ld.Lead__r.Reference_Number__c).add(ld);
                    }
                    Map<String,List<API_Request__c>> mapOfLeadIdVsAPIRequests = new Map<String,List<API_Request__c>>();
                    for(API_Request__c api : [SELECT Id, Lead__r.Reference_Number__c FROM API_Request__c WHERE Lead__c IN :leadIdsToDelete]) {
                        if(!mapOfLeadIdVsAPIRequests.containsKey(api.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsAPIRequests.put(api.Lead__r.Reference_Number__c, new List<API_Request__c>());
                        }
                        mapOfLeadIdVsAPIRequests.get(api.Lead__r.Reference_Number__c).add(api);
                    }
                    Map<String,List<Email_Notification__c>> mapOfLeadIdVsEmailNotifications = new Map<String,List<Email_Notification__c>>();
                    for(Email_Notification__c en : [SELECT Id, Lead__r.Reference_Number__c FROM Email_Notification__c WHERE Lead__c IN :leadIdsToDelete]) {
                       if(!mapOfLeadIdVsEmailNotifications.containsKey(en.Lead__r.Reference_Number__c)) {
                            mapOfLeadIdVsEmailNotifications.put(en.Lead__r.Reference_Number__c, new List<Email_Notification__c>());
                        }
                        mapOfLeadIdVsEmailNotifications.get(en.Lead__r.Reference_Number__c).add(en);
                    }

                    // List of new leads to insert
                    List<Lead> listOfLeadsToInsert = new List<Lead>();
                    // Map to store original lead IDs for restoration on insert failure
                    Map<Integer, Id> mapOfInsertIndexVsOriginalLeadId = new Map<Integer, Id>();
                    // Map to store history records for restoration
                    Map<Integer, Lead_Historical_Record__c> mapOfInsertIndexVsHistoryRecord = new Map<Integer, Lead_Historical_Record__c>();
                    // List of new lead historical records to insert
                    List<Lead_Historical_Record__c> listOfLeadHistoryToInsert = new List<Lead_Historical_Record__c>();
                    // List of related records to delete
                    List<Document__c> listOfDocumentsToDelete = new List<Document__c>();
                    List<Payment__c> listOfPaymentsToDelete = new List<Payment__c>();
                    List<Payment_Initiated__c> listOfPaymentInitiatedToDelete = new List<Payment_Initiated__c>();
                    List<Work_Experience__c> listOfWorkExperienceToDelete = new List<Work_Experience__c>();
                    List<Scholarship_Application__c> listOfScholarshipApplicationToDelete = new List<Scholarship_Application__c>();
                    List<DEB_Detail__c> listOfDEBDetailsToDelete = new List<DEB_Detail__c>();
                    List<Case> listOfCasesToDelete = new List<Case>();
                    List<Loan_Details__c> listOfLoanDetailsToDelete = new List<Loan_Details__c>();
                    List<API_Request__c> listOfAPIRequestToDelete = new List<API_Request__c>();
                    List<Email_Notification__c> listOfEmailNotificationToDelete = new List<Email_Notification__c>();

                    
                    Map<Id,Lead> mapOfIdVsLead = new Map<Id, Lead>([SELECT Id,FirstName,LastName,I_Don_t_have_Surname_Last_Name__c,Email,Country_Dialing_Code__c,Work_Experience__c,Reference_Number__c,City,Graduation_Year_Expected_Graduation_Year__c,MobilePhone,
                                    Program__c,School__c,LeadSource,Lead_Subsource__c,Utm_Campaign__c,Utm_Content__c,Utm_Medium__c,Utm_Placement__c,Utm_Source__c,Utm_Term__c,Utm_Ad_Id__c,Utm_Campaign_Id__c,Utm_Adset_Id__c,
                                    Utm_Exp__c,Utm_Intent__c,Utm_Medium_Insead__c,UTM_Agency__c,GCLID__c,is_Referral_Lead__c,Is_Mobile_Verified__c,Is_Email_Verified__c,Created_Date_Time__c,Status,Description,Program__r.Name,
                                    Service_Provider__r.Name,Number_of_Follow_ups__c,Total_Calls_Attempted__c,Service_Provider_History_Log__c,Reborn_History_UTM_Details__c,Consent_Status__c,Consent_Time__c,School__r.Name,
                                    Lead_Stage_1__c,Lead_Stage_1_Date_Time__c,Lead_Stage_2__c,Lead_Stage_2_Date_Time__c,Lead_Stage_3__c,Lead_Stage_3_Date_Time__c,Lead_Stage_4__c,Lead_Stage_4_Date_Time__c,Lead_Stage_5__c,
                                    Lead_Stage_5_Date_Time__c,Lead_Stage_6__c,Lead_Stage_6_Date_Time__c,Lead_Stage_7__c,Lead_Stage_7_Date_Time__c FROM Lead WHERE Id IN :leadIdsToDelete AND IsConverted = false AND LeadSource = 'Emeritus - Web']);

                    // Check if any reference numbers from CSV don't have corresponding leads in query result
                    for(Id leadId : leadIdVsReferenceNumberMap.keySet()) {
                        if(!mapOfIdVsLead.containsKey(leadId)) {
                            String refNum = leadIdVsReferenceNumberMap.get(leadId);
                            setOfNotProcessedReferences.add(refNum);
                            mapOfReferenceNumberVsErrorMessage.put(refNum, 'Invalid Lead Id or already converted');
                            failedRecords++;
                        }
                    }

                    for(Lead objLead : mapOfIdVsLead.values()) {
                        Lead lead = new Lead();
                        lead.FirstName = objLead.FirstName;
                        lead.LastName = objLead.LastName;
                        lead.I_Don_t_have_Surname_Last_Name__c = objLead.I_Don_t_have_Surname_Last_Name__c;
                        lead.Email = objLead.Email;
                        lead.Country_Dialing_Code__c = objLead.Country_Dialing_Code__c;
                        lead.Work_Experience__c = objLead.Work_Experience__c;
                        lead.Reference_Number__c = objLead.Reference_Number__c;
                        lead.City = objLead.City;
                        lead.Graduation_Year_Expected_Graduation_Year__c = objLead.Graduation_Year_Expected_Graduation_Year__c;
                        lead.MobilePhone = objLead.MobilePhone;
                        String programId = typeOfRequest == 'reassign' ? leadIdVsProgramIdMap.get(objLead.Id) : objLead.Program__c;
                        lead.Program__c = programId;
                        lead.School__c = mapOfProgramIdVSSchoolId.get(programId);
                        lead.LeadSource = objLead.LeadSource;
                        lead.Lead_Subsource__c = objLead.Lead_Subsource__c;
                        lead.Batch__c = mapOfProgramIdVSActiveBatchId.get(programId);
                        lead.Utm_Campaign__c = objLead.Utm_Campaign__c;
                        lead.Utm_Content__c = objLead.Utm_Content__c;
                        lead.Utm_Medium__c = objLead.Utm_Medium__c;
                        lead.Utm_Placement__c = objLead.Utm_Placement__c;
                        lead.Utm_Source__c = objLead.Utm_Source__c;
                        lead.Utm_Term__c = objLead.Utm_Term__c;
                        lead.Utm_Ad_Id__c = objLead.Utm_Ad_Id__c;
                        lead.Utm_Campaign_Id__c = objLead.Utm_Campaign_Id__c;
                        lead.Utm_Adset_Id__c = objLead.Utm_Adset_Id__c;
                        lead.Utm_Exp__c = objLead.Utm_Exp__c;
                        lead.Utm_Intent__c = objLead.Utm_Intent__c;
                        lead.Utm_Medium_Insead__c = objLead.Utm_Medium_Insead__c;
                        lead.UTM_Agency__c = objLead.UTM_Agency__c;
                        lead.GCLID__c = objLead.GCLID__c;
                        lead.is_Referral_Lead__c = objLead.is_Referral_Lead__c;
                        lead.Is_Mobile_Verified__c = objLead.Is_Mobile_Verified__c;
                        lead.Is_Email_Verified__c = objLead.Is_Email_Verified__c;
                        lead.Service_Provider__c = leadIdVsServiceProviderMap.get(objLead.Id);
                        lead.Is_Lead_Recreated__c = true;
                        mapOfOldLeadsToInsert.put(objLead.Id, lead);

                        Lead_Historical_Record__c leadHistory = new Lead_Historical_Record__c();
                        leadHistory.Lead_Original_Created_Date__c = objLead.Created_Date_Time__c;
                        leadHistory.Lead_Status__c = objLead.Status;
                        leadHistory.Lead_Descriptions__c = objLead.Description;
                        leadHistory.Last_Service_Provider__c = objLead.Service_Provider__r.Name;
                        leadHistory.Number_of_Follow_ups__c = objLead.Number_of_Follow_ups__c;
                        leadHistory.Number_of_Attempts__c = objLead.Total_Calls_Attempted__c;
                        leadHistory.Reference_Number__c = objLead.Reference_Number__c;
                        leadHistory.Service_Provider_History__c = objLead.Service_Provider_History_Log__c;
                        leadHistory.Lead_Rebond_History__c = objLead.Reborn_History_UTM_Details__c;
                        leadHistory.Consent_Status__c = objLead.Consent_Status__c;
                        leadHistory.Consent_Time__c = objLead.Consent_Time__c;
                        leadHistory.Last_Program__c = objLead.Program__r.Name;
                        leadHistory.Last_School__c = objLead.School__r.Name;
                        leadHistory.Lead_Status_History__c = getLeadStatusHistory(objLead);
                        leadHistory.Request_Type__c = typeOfRequest == 'reassign' ? 'Lead Reassignment (Program Change)' : 'Lead Recreation (Reset Created Date)';
                        mapOfOldIdVsLeadHistoryToInsert.put(objLead.Id, leadHistory);
                    }
                    if(!mapOfIdVsLead.isEmpty()){
                        Database.DeleteResult[] leadDeleteResults = Database.delete(mapOfIdVsLead.values(), false);
                        for(Integer idx = 0; idx < leadDeleteResults.size(); idx++){
                            Database.DeleteResult result = leadDeleteResults[idx];
                            // Use original map to get lead by index since result.getId() cannot be relied upon
                            List<Id> deletedLeadIds = new List<Id>(mapOfIdVsLead.keySet());
                            Id deletedLeadId = null;
                            if(idx < deletedLeadIds.size()) {
                                deletedLeadId = deletedLeadIds[idx];
                            }
                            
                            if(!result.isSuccess()) {
                                Database.Error[] errors = result.getErrors();
                                String refNum = (deletedLeadId != null) ? leadIdVsReferenceNumberMap.get(deletedLeadId) : 'Unknown Reference';
                                String errorMsg = '';
                                for(Database.Error error : errors) {
                                    errorMsg += error.getMessage() + ' ';
                                }
                                if(String.isBlank(refNum)) {
                                    refNum = 'Unknown Reference (Delete Failed)';
                                }
                                mapOfReferenceNumberVsErrorMessage.put(refNum, errorMsg.trim());
                                failedRecords++;
                            }else{
                                Id oldLeadId = deletedLeadId;
                                Integer insertIndex = listOfLeadsToInsert.size();
                                Lead newLead = mapOfOldLeadsToInsert.get(oldLeadId);
                                Lead_Historical_Record__c historyRecord = mapOfOldIdVsLeadHistoryToInsert.get(oldLeadId);
                                listOfLeadsToInsert.add(newLead);
                                // Store original lead ID for restoration if new insert fails
                                mapOfInsertIndexVsOriginalLeadId.put(insertIndex, oldLeadId);
                                // Store history for restoration
                                mapOfInsertIndexVsHistoryRecord.put(insertIndex, historyRecord);
                                // Only add reference number after successful delete
                                if(String.isNotBlank(leadIdVsReferenceNumberMap.get(oldLeadId))) {
                                    mapOfSuccessfulReferences.put(leadIdVsReferenceNumberMap.get(oldLeadId), 'Pending');
                                }
                                listOfLeadHistoryToInsert.add(historyRecord);
                                // listOfDocumentsToDelete.addAll(mapOfLeadIdVsListOfDocument.containsKey(oldLeadId) ? mapOfLeadIdVsListOfDocument.get(oldLeadId) : new List<Document__c>());
                                // listOfPaymentsToDelete.addAll(mapOfLeadIdVsListOfPayment.containsKey(oldLeadId) ? mapOfLeadIdVsListOfPayment.get(oldLeadId) : new List<Payment__c>());
                                // listOfPaymentInitiatedToDelete.addAll(mapOfLeadIdVsPaymentInitiates.containsKey(oldLeadId) ? mapOfLeadIdVsPaymentInitiates.get(oldLeadId) : new List<Payment_Initiated__c>());
                                // listOfWorkExperienceToDelete.addAll(mapOfLeadIdVsWorkExperiences.containsKey(oldLeadId) ? mapOfLeadIdVsWorkExperiences.get(oldLeadId) : new List<Work_Experience__c>());
                                // listOfScholarshipApplicationToDelete.addAll(mapOfLeadIdVsScholarshipApplications.containsKey(oldLeadId) ? mapOfLeadIdVsScholarshipApplications.get(oldLeadId) : new List<Scholarship_Application__c>());
                                // listOfDEBDetailsToDelete.addAll(mapOfLeadIdVsDEBDetails.containsKey(oldLeadId) ? mapOfLeadIdVsDEBDetails.get(oldLeadId) : new List<DEB_Detail__c>());
                                // listOfCasesToDelete.addAll(mapOfLeadIdVsCases.containsKey(oldLeadId) ? mapOfLeadIdVsCases.get(oldLeadId) : new List<Case>());
                                // listOfLoanDetailsToDelete.addAll(mapOfLeadIdVsLoanDetails.containsKey(oldLeadId) ? mapOfLeadIdVsLoanDetails.get(oldLeadId) : new List<Loan_Details__c>());
                                // listOfAPIRequestToDelete.addAll(mapOfLeadIdVsAPIRequests.containsKey(oldLeadId) ? mapOfLeadIdVsAPIRequests.get(oldLeadId) : new List<API_Request__c>());
                                // listOfEmailNotificationToDelete.addAll(mapOfLeadIdVsEmailNotifications.containsKey(oldLeadId) ? mapOfLeadIdVsEmailNotifications.get(oldLeadId) : new List<Email_Notification__c>());     
                            }
                        }
                    }
                    // try {
                    //     if(listOfDocumentsToDelete.size() > 0) {
                    //         Database.delete(listOfDocumentsToDelete, false);
                    //     }
                    //     if(listOfPaymentsToDelete.size() > 0) {
                    //         Database.delete(listOfPaymentsToDelete, false);
                    //     }
                    //     if(listOfPaymentInitiatedToDelete.size() > 0) {
                    //         Database.delete(listOfPaymentInitiatedToDelete, false);
                    //     }
                    //     if(listOfWorkExperienceToDelete.size() > 0) {
                    //         Database.delete(listOfWorkExperienceToDelete, false);
                    //     }
                    //     if(listOfScholarshipApplicationToDelete.size() > 0) {
                    //         Database.delete(listOfScholarshipApplicationToDelete, false);
                    //     }
                    //     if(listOfDEBDetailsToDelete.size() > 0) {
                    //         Database.delete(listOfDEBDetailsToDelete, false);
                    //     }
                    //     if(listOfCasesToDelete.size() > 0) {
                    //         Database.delete(listOfCasesToDelete, false);
                    //     }
                    //     if(listOfLoanDetailsToDelete.size() > 0) {
                    //         Database.delete(listOfLoanDetailsToDelete, false);
                    //     }
                    //     if(listOfAPIRequestToDelete.size() > 0) {
                    //         Database.delete(listOfAPIRequestToDelete, false);
                    //     }
                    //     if(listOfEmailNotificationToDelete.size() > 0) {
                    //         Database.delete(listOfEmailNotificationToDelete, false);
                    //     }
                    // } catch(Exception e) {
                    //     System.debug('Error deleting related records: ' + e.getMessage());
                    // }
                    if(listOfLeadsToInsert.size() > 0) {
                        Database.SaveResult[] leadInsertResult = Database.insert(listOfLeadsToInsert, false);
                        List<Id> leadIdsToRestore = new List<Id>();
                        List<Lead_Historical_Record__c> historyToRestore = new List<Lead_Historical_Record__c>();
                        List<Lead_Historical_Record__c> successfulHistoryRecords = new List<Lead_Historical_Record__c>();
                        for(Integer idx = 0; idx < leadInsertResult.size(); idx++){
                            Database.SaveResult result = leadInsertResult[idx];
                            Lead insertedLead = listOfLeadsToInsert[idx];
                            String refNum = insertedLead.Reference_Number__c;
                            
                            if(!result.isSuccess()) {
                                Database.Error[] errors = result.getErrors();
                                String errorMsg = '';
                                for(Database.Error error : errors) {
                                    errorMsg += error.getMessage() + ' ';
                                }
                                if(String.isNotBlank(refNum)) {
                                    mapOfReferenceNumberVsErrorMessage.put(refNum, errorMsg.trim());
                                    mapOfSuccessfulReferences.remove(refNum);
                                } else {
                                    mapOfReferenceNumberVsErrorMessage.put('Unknown Reference (Insert Failed)', errorMsg.trim());
                                }
                                // Restore original lead if it exists
                                if(mapOfInsertIndexVsOriginalLeadId.containsKey(idx)) {
                                    leadIdsToRestore.add(mapOfInsertIndexVsOriginalLeadId.get(idx));
                                }
                                // Also restore history
                                if(mapOfInsertIndexVsHistoryRecord.containsKey(idx)) {
                                    historyToRestore.add(mapOfInsertIndexVsHistoryRecord.get(idx));
                                }
                                failedRecords++;
                            }else{
                                if(String.isNotBlank(refNum)) {
                                    mapOfSuccessfulReferences.put(refNum, result.getId() );
                                }
                                // Track history record for successful new lead
                                if(mapOfInsertIndexVsHistoryRecord.containsKey(idx)) {
                                    successfulHistoryRecords.add(mapOfInsertIndexVsHistoryRecord.get(idx));
                                }
                                successfulRecords++;
                                listOfDocumentsToDelete.addAll(mapOfLeadIdVsListOfDocument.containsKey(refNum) ? mapOfLeadIdVsListOfDocument.get(refNum) : new List<Document__c>());
                                listOfPaymentsToDelete.addAll(mapOfLeadIdVsListOfPayment.containsKey(refNum) ? mapOfLeadIdVsListOfPayment.get(refNum) : new List<Payment__c>());
                                listOfPaymentInitiatedToDelete.addAll(mapOfLeadIdVsPaymentInitiates.containsKey(refNum) ? mapOfLeadIdVsPaymentInitiates.get(refNum) : new List<Payment_Initiated__c>());
                                listOfWorkExperienceToDelete.addAll(mapOfLeadIdVsWorkExperiences.containsKey(refNum) ? mapOfLeadIdVsWorkExperiences.get(refNum) : new List<Work_Experience__c>());
                                listOfScholarshipApplicationToDelete.addAll(mapOfLeadIdVsScholarshipApplications.containsKey(refNum) ? mapOfLeadIdVsScholarshipApplications.get(refNum) : new List<Scholarship_Application__c>());
                                listOfDEBDetailsToDelete.addAll(mapOfLeadIdVsDEBDetails.containsKey(refNum) ? mapOfLeadIdVsDEBDetails.get(refNum) : new List<DEB_Detail__c>());
                                listOfCasesToDelete.addAll(mapOfLeadIdVsCases.containsKey(refNum) ? mapOfLeadIdVsCases.get(refNum) : new List<Case>());
                                listOfLoanDetailsToDelete.addAll(mapOfLeadIdVsLoanDetails.containsKey(refNum) ? mapOfLeadIdVsLoanDetails.get(refNum) : new List<Loan_Details__c>());
                                listOfAPIRequestToDelete.addAll(mapOfLeadIdVsAPIRequests.containsKey(refNum) ? mapOfLeadIdVsAPIRequests.get(refNum) : new List<API_Request__c>());
                                listOfEmailNotificationToDelete.addAll(mapOfLeadIdVsEmailNotifications.containsKey(refNum) ? mapOfLeadIdVsEmailNotifications.get(refNum) : new List<Email_Notification__c>()); 
                            }
                        }
                        // Insert history records for successful leads
                        if(!successfulHistoryRecords.isEmpty()) {
                            try {
                                Database.insert(successfulHistoryRecords, false);
                                System.debug('Inserted ' + successfulHistoryRecords.size() + ' history records for successful leads');
                            } catch(Exception historyEx) {
                                System.debug('Error inserting history records: ' + historyEx.getMessage());
                            }
                        }
                        // Restore both lead and history if insert failed
                        if(!leadIdsToRestore.isEmpty()) {
                            try {
                                List<Lead> lstOfLeadToRestore = [SELECT Id, Name, Reference_Number__c, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById FROM Lead WHERE Id IN : leadIdsToRestore ALL ROWS];
                                undelete lstOfLeadToRestore;
                                System.debug('Restored ' + lstOfLeadToRestore.size() + ' leads');
                            } catch(Exception restoreEx) {
                                System.debug('Error restoring leads: ' + restoreEx.getMessage());
                            }
                        }
                        try {
                            if(listOfDocumentsToDelete.size() > 0) {
                                Database.delete(listOfDocumentsToDelete, false);
                            }
                            if(listOfPaymentsToDelete.size() > 0) {
                                Database.delete(listOfPaymentsToDelete, false);
                            }
                            if(listOfPaymentInitiatedToDelete.size() > 0) {
                                Database.delete(listOfPaymentInitiatedToDelete, false);
                            }
                            if(listOfWorkExperienceToDelete.size() > 0) {
                                Database.delete(listOfWorkExperienceToDelete, false);
                            }
                            if(listOfScholarshipApplicationToDelete.size() > 0) {
                                Database.delete(listOfScholarshipApplicationToDelete, false);
                            }
                            if(listOfDEBDetailsToDelete.size() > 0) {
                                Database.delete(listOfDEBDetailsToDelete, false);
                            }
                            if(listOfCasesToDelete.size() > 0) {
                                Database.delete(listOfCasesToDelete, false);
                            }
                            if(listOfLoanDetailsToDelete.size() > 0) {
                                Database.delete(listOfLoanDetailsToDelete, false);
                            }
                            if(listOfAPIRequestToDelete.size() > 0) {
                                Database.delete(listOfAPIRequestToDelete, false);
                            }
                            if(listOfEmailNotificationToDelete.size() > 0) {
                                Database.delete(listOfEmailNotificationToDelete, false);
                            }
                        } catch(Exception e) {
                            System.debug('Error deleting related records: ' + e.getMessage());
                        }
                    }                    
                }
            }catch(Exception e){    
                System.debug('Error in processing batch: ' + e.getMessage());
                validationError =   'Error in processing batch: ' + e.getMessage();
            }
        }
    }

    public void finish(Database.BatchableContext BC) {
        System.debug('Total: ' + totalRecords + ', Success: ' + successfulRecords + ', Failed: ' + failedRecords);
        Lead_Recreation_Request__c objLRR = new Lead_Recreation_Request__c();
        objLRR.Id = recordId;
        if(!hasValidColumns) {
            objLRR.Processing_Status__c = 'Failed';
            objLRR.Error_Details__c = validationError;
        } else if(successfulRecords == totalRecords && totalRecords > 0) {
            objLRR.Processing_Status__c = 'Completed';
        } else if(successfulRecords > 0 && successfulRecords < totalRecords) {
            objLRR.Processing_Status__c = 'Partially Completed';
            //objLRR.Error_Details__c = formatErrorMapToHTML(mapOfReferenceNumberVsErrorMessage);
        } else if(successfulRecords == 0 && totalRecords > 0) {
            objLRR.Processing_Status__c = 'Failed';
            //objLRR.Error_Details__c = formatErrorMapToHTML(mapOfReferenceNumberVsErrorMessage);
        } else {
            objLRR.Processing_Status__c = 'Failed';
            objLRR.Error_Details__c = 'Something went wrong, contact system admin.';
        }
        objLRR.Total_Records__c = totalRecords;
        objLRR.Successfully_Processed__c = successfulRecords;
        objLRR.Failed_Records__c = failedRecords;
        
        // Format reference numbers with status
        //String referenceNumbersFormatted = formatReferenceNumbersWithStatus();
        // objLRR.Reference_Numbers__c = referenceNumbersFormatted;
        try {
            createCSVAttachment(mapOfReferenceNumberVsErrorMessage,'Error Details','Error File',recordId);
            createCSVAttachment(mapOfSuccessfulReferences, 'Record Id', 'Success File',recordId);
            update objLRR;
        } catch(Exception e) {
            System.debug('Error updating Lead_Recreation_Request__c: ' + e.getMessage());
        }
    }

    private Map<Id,Id> getMapOfProgramIdVSActiveBatchId(){
        Map<Id,Id> mapOfProgramIdVSActiveBatchId = new Map<Id,Id>();
        List<Batch__c> listOfBatch = [SELECT Id, Program__r.Id FROM Batch__c WHERE Is_Active__c = true AND Is_Visible_On_Landing_Page__c = true];
        for(Batch__c batch : listOfBatch){
            mapOfProgramIdVSActiveBatchId.put(batch.Program__r.Id, batch.Id);
        }
        return mapOfProgramIdVSActiveBatchId;
    }

    private Map<Id,Id> getMapOfProgramIdVSSchoolId(){
        Map<Id,Id> mapOfProgramIdVSSchoolId = new Map<Id,Id>();
        List<Program__c> listOfProgram = [SELECT Id, School__c FROM Program__c];
        for(Program__c program : listOfProgram){
            mapOfProgramIdVSSchoolId.put(program.Id, program.School__c);
        }
        return mapOfProgramIdVSSchoolId;
    }

    private Map<Id,Service_Provider__c> getMapOfServiceProviderWithId(){
        return new Map<Id, Service_Provider__c>([SELECT Id FROM Service_Provider__c WHERE Is_Active__c = true]);
    }
    

    private List<String> parseCSVLine(String line) {
        List<String> result = new List<String>();
        Boolean insideQuote = false;
        String currentValue = '';
        
        for(Integer i = 0; i < line.length(); i++) {
            String currentChar = line.substring(i, i+1);
            
            if(currentChar == '"') {
                // Handle escaped quotes by doubling
                if(i + 1 < line.length() && line.substring(i+1, i+2) == '"') {
                    currentValue += '"';
                    i++; // skip the escaped quote
                } else {
                    insideQuote = !insideQuote;
                }
            } else if(currentChar == ',' && !insideQuote) {
                result.add(currentValue);
                currentValue = '';
            } else {
                currentValue += currentChar;
            }
        }
        // add last value
        result.add(currentValue);
        return result;
    }

    private String getLeadStatusHistory(Lead lead) {
        String history = '';
        if(lead.Lead_Stage_1__c != null) {
            history += 'Stage 1: ' + lead.Lead_Stage_1__c + ' at ' + lead.Lead_Stage_1_Date_Time__c + '; '; 
        }
        if (lead.Lead_Stage_2__c != null) {
            history += 'Stage 2: ' + lead.Lead_Stage_2__c + ' at ' + lead.Lead_Stage_2_Date_Time__c + '; '; 
        }
        if (lead.Lead_Stage_3__c != null) {
            history += 'Stage 3: ' + lead.Lead_Stage_3__c + ' at ' + lead.Lead_Stage_3_Date_Time__c + '; ';  
        }
        if (lead.Lead_Stage_4__c != null) {
            history += 'Stage 4: ' + lead.Lead_Stage_4__c + ' at ' + lead.Lead_Stage_4_Date_Time__c + '; ';  
        }
        if (lead.Lead_Stage_5__c != null) {
            history += 'Stage 5: ' + lead.Lead_Stage_5__c + ' at ' + lead.Lead_Stage_5_Date_Time__c + '; '; 
        }
        if(lead.Lead_Stage_6__c != null) {
            history += 'Stage 6: ' + lead.Lead_Stage_6__c + ' at ' + lead.Lead_Stage_6_Date_Time__c + '; '; 
        }
        if(lead.Lead_Stage_7__c != null) {
            history += 'Stage 7: ' + lead.Lead_Stage_7__c + ' at ' + lead.Lead_Stage_7_Date_Time__c + '; '; 
        }               
        return history;
    }

    /**
    * Simple method to create CSV with fixed first column 'Reference Number'
    * @param dataMap - Map with REF numbers as keys and status values
    * @param secondColumnName - Name for the second column (e.g., 'Status', 'Result', etc.)
    * @param fileName - Name of the CSV file
    * @return Id of created ContentVersion
    */
    public static Id createCSVAttachment(Map<String, String> dataMap, String columnName, String fileName,Id parentRecordId) {
        
        if(dataMap == null || dataMap.isEmpty()) {
            return null;
        }
        
        List<String> csvLines = new List<String>();
    
        // Add headers
        csvLines.add('Reference Number,' + columnName);
        
        // Add data rows
        for(String refNumber : dataMap.keySet()) {
            String status = dataMap.get(refNumber) != null ? dataMap.get(refNumber) : '';
            csvLines.add(escapeCSV(refNumber) + ',' + escapeCSV(status));
        }
        
        // Join all lines
        String csv = String.join(csvLines, '\n');
        
        // Create and attach file
        ContentVersion cv = new ContentVersion();
        cv.Title = fileName;
        cv.PathOnClient = fileName + '.csv';
        cv.VersionData = Blob.valueOf(csv);
        cv.IsMajorVersion = true;
        cv.FirstPublishLocationId = parentRecordId;
        
        insert cv;
        return cv.Id;
    }

    /**
     * Helper method to escape CSV values
     */
    private static String escapeCSV(String value) {
        if(value == null) return '';
        
        // Check if value needs escaping (contains comma, quote, or newline)
        if(value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r')) {
            // Replace double quotes with double double quotes
            value = value.replace('"', '""');
            return '"' + value + '"';
        }
        return value;
    }

    
}