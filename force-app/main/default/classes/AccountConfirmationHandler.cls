/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-21-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class AccountConfirmationHandler {
    
    /**
     * @description This method confirm account and mark opporrtunity as closed won, if email verified and mobile verified and document verified and payment for 1st opp is completed
     * @author Suyog Deshmukh | 07-26-2024
     * @param setOfAccIds
     * confirmAccountIfAllStepsCompleted
     **/
    
    public static void confirmAccountIfAllStepsCompleted(Set<Id> setOfAccIds) {
        try {
            if (setOfAccIds == null || setOfAccIds.isEmpty()) {
                return;
            }
            
            Map<String, String> mapOfAcademicTracks = getAcademicTracks();
            List<Account> lstAccountUpdate = new List<Account>();
            List<Opportunity> lstOpportunityUpdate = new List<Opportunity>();
            Map<Id, Opportunity> mapOfAccIdVsOpp = new Map<Id, Opportunity>();
            Set<Id> setOfBatchIds = new Set<Id>();
            
            List<Opportunity> lstOpportunities = [
                SELECT Id, AccountId, Account.Admission_Status__c, Account.Admission_Payment_Status__c,Account.FirstName,Account.LastName,
                       Account.Application_Confirmation_Number__c, Account.Document_Status__c, 
                       Account.Batch__r.Admission_Session_Year__c, Account.Batch__r.Admission_Session_Month__c, 
                       Account.Batch__r.Application_Confirmation_No_Prefix__c, Account.Batch__r.Multiple_Track__c,
                       Account.Batch__r.DEB_Verification__c, Account.Batch__r.Programme_Awareness_Verification__c,
                       School__r.Sync_with_Canvas_LMS__c, Account.Program__r.Program_Validity_Years__c,Account.Program__r.Id_Card_Validity_Period__c, 
                       Account.Batch__r.Start_Date__c, Account.Batch__r.Name, Account.Academic_Track_Consent_Date_Time__c,
                       Account.Bypass_DEB_Check__c, Account.Is_DEB_Verified__c, Account.Are_you_a_citizen_of_India__c,
                       Account.Is_Programme_Awareness_Verified__c, Account.Scholarship_Approved_Status__c, Account.Batch__c, Account.School__r.Name
                FROM Opportunity 
                WHERE AccountId IN :setOfAccIds 
                    AND Account.Is_Email_Verified__c = true 
                    AND Account.Document_Status__c = 'Approved' 
                    AND Account.Admission_Status__c != 'Confirmed' 
                    AND Account.Application_Confirmation_Number__c = null 
                    AND StageName != 'Closed Won' 
                    AND Is_Re_Registered__c = false 
                    AND Semester__c = '1' 
                    AND Account.Admission_Payment_Status__c IN :ProductHelper.getSetOfPaymentForApprovedStatus() 
                    AND (Account.Scholarship_Approved_Status__c = null 
                        OR Account.Scholarship_Approved_Status__c IN :ProductHelper.getSetOfScholarshipStatusForApprovedStatus()) 
                    AND (Account.Batch__r.Student_Confirmation_Requirements__c EXCLUDES ('DEB Verification') 
                        OR (Account.Batch__r.Student_Confirmation_Requirements__c INCLUDES ('DEB Verification') 
                            AND (Account.Bypass_DEB_Check__c = true 
                                OR Account.Is_DEB_Verified__c = true 
                                OR Account.Are_you_a_citizen_of_India__c = 'No'))) 
                    AND (Account.Batch__r.Student_Confirmation_Requirements__c EXCLUDES ('Program Awareness Verification') 
                        OR (Account.Batch__r.Student_Confirmation_Requirements__c INCLUDES ('Program Awareness Verification') 
                            AND Account.Is_Programme_Awareness_Verified__c = true))
                    AND (Account.Batch__r.Student_Confirmation_Requirements__c EXCLUDES ('Mobile Verification') 
                        OR (Account.Batch__r.Student_Confirmation_Requirements__c INCLUDES ('Mobile Verification') 
                            AND Account.Is_Mobile_Verified__c = true))
                    AND (Account.Batch__r.Student_Confirmation_Requirements__c EXCLUDES ('Payment Verification') 
                        OR (Account.Batch__r.Student_Confirmation_Requirements__c INCLUDES ('Payment Verification') 
                            AND Account.Payment_Verified__c = true))
            ];
            
            for (Opportunity objOpp : lstOpportunities) {
                String opportunityStage = objOpp.Account.Admission_Payment_Status__c == 'Installment Due'
                    ? 'Closed Won With Installment Due'
                    : 'Closed Won';
                
                lstOpportunityUpdate.add(new Opportunity(Id = objOpp.Id, StageName = opportunityStage, CloseDate = System.today()));
                
                Account objAccount = new Account(
                    Id = objOpp.AccountId,
                FirstName = objOpp.Account.FirstName,
                LastName = objOpp.Account.LastName,
                Admission_Status__c = 'Confirmed',
                Admission_Confirmation_Date__c = System.today(),
                Student_Valid_Till__c = calculateStudentValidTillDate(objOpp.Account),
                Id_Card_Validity_Date__c = calculateStudentIdCardDate(objOpp.Account)
                    );
                
                if (objOpp.Account.Batch__r.Multiple_Track__c && objOpp.Account.Academic_Track_Consent_Date_Time__c == null) {
                    String academicTrack = getAcademicTrackForAccount(objOpp.Account.Batch__r.Name, mapOfAcademicTracks);
                    if (String.isNotBlank(academicTrack)) {
                        objAccount.Academic_Track__c = academicTrack;
                        objAccount.Academic_Track_Consent_Date_Time__c = System.now();
                    }
                }
                
                lstAccountUpdate.add(objAccount);
                mapOfAccIdVsOpp.put(objOpp.AccountId, objOpp);
                setOfBatchIds.add(objOpp.Account.Batch__c);
            }
            
            if (!lstOpportunityUpdate.isEmpty() && !lstAccountUpdate.isEmpty()) {
                update lstOpportunityUpdate;
                update lstAccountUpdate;
                generateApplicationIdOnAccountConfirm(lstAccountUpdate, mapOfAccIdVsOpp, setOfBatchIds);
            }
        } catch (Exception error) {
            System.debug('Error in confirmAccountIfAllStepsCompleted: ' + error.getMessage());
        }
    }
    
    private static Date calculateStudentValidTillDate(Account objAccount) {
        if (objAccount.Batch__c != null && objAccount.Batch__r.Start_Date__c != null
        && objAccount.Program__r != null && objAccount.Program__r.Program_Validity_Years__c != null) {
            return objAccount.Batch__r.Start_Date__c.addYears((Integer)objAccount.Program__r.Program_Validity_Years__c);
        }
        return null;
    }
    // calculate Id card validity date
    private static Date calculateStudentIdCardDate(Account objAccount){
        if (objAccount.Batch__c != null && objAccount.Batch__r.Start_Date__c != null && objAccount.Program__r != null && objAccount.Program__r.Id_Card_Validity_Period__c != null) {
            return objAccount.Batch__r.Start_Date__c.addYears((Integer)objAccount.Program__r.Id_Card_Validity_Period__c);
        }
        return null;
    }
    
    
    public static void generateApplicationIdOnAccountConfirm(List<Account> lstAccounts, Map<Id, Opportunity> mapOfAccIdVsOpp, set<Id> setOfBatchIds) {
        Map<String,Account> mapOfApplicationIdVsAccount = new Map<String,Account>();
        Map<Id, Application_Confirmation_Sequence__c> mapOfBatchIdVsSequenceObj = getMapOfBatchIdVsSequenceObj(setOfBatchIds);
        List<Account> lstAccToUpdate = new List<Account>();
        Set<Id> accountId = new Set<Id>();
        for (Account objAccount : lstAccounts) {
            Opportunity objOpp = mapOfAccIdVsOpp.get(objAccount.Id);
            String strPreApplicationID = objOpp.Account.Batch__r.Application_Confirmation_No_Prefix__c;
            String applicationId = strPreApplicationID;
            String schoolEmailId = '';
            Integer getNextUniqueApplicationIdInSequence = 0;
            if(objOpp.Account.School__r.Name == 'BU') {
                applicationId = generateRandomUniqueApplicationNumber(strPreApplicationID);
                schoolEmailId = generateSchoolEmailIdForBU(applicationId);
            } else {
                Integer lastApplicationNumberUsed = Integer.valueOf(mapOfBatchIdVsSequenceObj.containsKey(objOpp.Account.Batch__c) ? mapOfBatchIdVsSequenceObj.get(objOpp.Account.Batch__c).Application_Confirmation_Last_Number__c : 0) ;
                getNextUniqueApplicationIdInSequence = getApplicationNumberInSequence(lastApplicationNumberUsed + 1, objOpp.Account.Batch__c);
                applicationId = strPreApplicationID + convertTo4DigitString(getNextUniqueApplicationIdInSequence);
            }
            String password = generatePassword();
            Account objAcc = new Account(Id = objAccount.Id);
            objAcc.Application_Confirmation_Number__c = applicationId;
            objAcc.LMS_Password__c = password;
            objAcc.School_Email_Id__c = schoolEmailId;
            mapOfApplicationIdVsAccount.put(objAcc.Application_Confirmation_Number__c,objAcc);
            Application_Confirmation_Sequence__c objSeq = mapOfBatchIdVsSequenceObj.containsKey(objOpp.Account.Batch__c) ? mapOfBatchIdVsSequenceObj.get(objOpp.Account.Batch__c) : new Application_Confirmation_Sequence__c(Batch__c = objOpp.Account.Batch__c);
            objSeq.Application_Confirmation_Last_Number__c = getNextUniqueApplicationIdInSequence;
            mapOfBatchIdVsSequenceObj.put(objOpp.Account.Batch__c, objSeq);
            lstAccToUpdate.add(objAcc);
            
            // to push if sync with canvas lms is true in School record
            if(objOpp.School__r.Sync_with_Canvas_LMS__c) {
                accountId.add(objAccount.Id);
            }
        }
        
        if (!lstAccToUpdate.isEmpty()) {
            update lstAccToUpdate;
            upsert mapOfBatchIdVsSequenceObj.values();
            if(!accountId.isEmpty()) {
                // SyncStudentOnCanvasHandler.calloutCanvasWebService(accountId);
            }
        }
        
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 10-10-2024
     * @param lastApplicationNumber
     * @param batchId
     * @return Integer
     **/
    public static Integer getApplicationNumberInSequence(Integer lastApplicationNumber, Id batchId) {
        String key = '%' + lastApplicationNumber;
        List<Account> lstAcc = [SELECT Id FROM Account WHERE Application_Confirmation_Number__c LIKE :key AND Batch__c= :batchId LIMIT 1];
        if (lstAcc.size() > 0) {
            return getApplicationNumberInSequence(lastApplicationNumber+1, batchId);
        }
        return lastApplicationNumber;
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 10-10-2024
     * @param setOfBatchIds
     * @return Map<Id, Application_Confirmation_Sequence__c>
     **/
    public static Map<Id, Application_Confirmation_Sequence__c> getMapOfBatchIdVsSequenceObj(Set<Id> setOfBatchIds) {
        Map<Id, Application_Confirmation_Sequence__c> mapOfBatchIdVsSequenceObj = new Map<Id, Application_Confirmation_Sequence__c>();
        for (Application_Confirmation_Sequence__c objSequence : [SELECT Id, Batch__c, Application_Confirmation_Last_Number__c FROM Application_Confirmation_Sequence__c WHERE Batch__c IN :setOfBatchIds]) {
            mapOfBatchIdVsSequenceObj.put(objSequence.Batch__c, objSequence);
        }
        return mapOfBatchIdVsSequenceObj;
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 10-10-2024
     * @param num
     * @return String
     **/
    public static String convertTo4DigitString(Integer num) {
        String numStr = String.valueOf(num);
        while (numStr.length() < 4) {
            numStr = '0' + numStr;
        }
        
        return numStr;
    }
    
    public static String generateRandomUniqueApplicationNumber(String strPreApplicationID) {
        
        Integer maxCOUNT = 100;
        
        // 1. Generate random candidates
        Set<String> randomApplicationIds = new Set<String>();
        while (randomApplicationIds.size() < maxCOUNT) {
            Integer randomNum = Math.mod(Math.abs(Crypto.getRandomInteger()), 100000);
            String fiveDigitRandom = String.valueOf(randomNum).leftPad(5, '0');
            randomApplicationIds.add(strPreApplicationID + fiveDigitRandom);
        }
        
        // 2. Query existing application numbers (single SOQL)
        List<Account> existingAccounts = [
            SELECT Application_Confirmation_Number__c
            FROM Account
            WHERE Application_Confirmation_Number__c != NULL
            AND Application_Confirmation_Number__c IN :randomApplicationIds
        ];
        
        // 3. Extract used suffixes
        Set<String> usedSuffixes = new Set<String>();
        for (Account acc : existingAccounts) {
            usedSuffixes.add(acc.Application_Confirmation_Number__c);
        }
        
        // 4. Pick the first unique candidate
        for (String candidate : randomApplicationIds) {
            if (!usedSuffixes.contains(candidate)) {
                return candidate;
            }
        }
        
        return null; // In the unlikely event all candidates are taken
    }
    
    // public static String generateSchoolEmailIdForBU(String firstName, String lastName){
        //     String cleanFirstName = firstName?.trim()?.removeStart('.')?.removeEnd('.')?.replace(' ', '.');
        //     String cleanLastName = lastName?.trim()?.removeStart('.')?.removeEnd('.')?.replace(' ', '.');
        
        //     String baseEmail = (cleanFirstName + ' ' + cleanLastName).trim().replace(' ', '.').toLowerCase();
        //     while(baseEmail.contains('..')){
            //         baseEmail = baseEmail.replace('..', '.');
        //     }
        //     baseEmail = baseEmail.removeStart('.').removeEnd('.');
        
        //     if(String.isBlank(baseEmail)) {
            //         return null;
        //     }
        
        //     // Generate and check emails 1-10
        //     List<String> lstEmail = new List<String>();
        //     for (Integer i = 1; i <= 10; i++) {
            //         String suffix = (i == 1) ? '' : String.valueOf(i);
            //         String email = baseEmail + suffix + '@bennettonline.com';
            //         lstEmail.add(email);
        //     }
        
        //     List<Account> existingAccounts = [
        //         SELECT School_Email_Id__c
        //         FROM Account
        //         WHERE School_Email_Id__c != NULL
        //         AND School_Email_Id__c IN :lstEmail
        //     ];
        
        //     Set<String> existingEmails = new Set<String>();
        //     for(Account acc : existingAccounts) {
            //         existingEmails.add(acc.School_Email_Id__c);
        //     }
        
        //     for(String email : lstEmail){
            //         if(!existingEmails.contains(email)){
                //             return email;
            //         }
        //     }
        //     return null;
    // }
    public static String generateSchoolEmailIdForBU(String confirmNumber){
        if(String.isNotBlank(confirmNumber)){
            String baseEmail = confirmNumber.toUpperCase() + '@bennettonline.com';
            return baseEmail;
        }
        return null;
        
    }
    
    public static String generatePassword(){
        
        String chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!@#$%^&*()'; // Allowed characters
        String password = '';
        
        for (Integer i = 0; i < 10 ; i++) {
            Integer randomIndex = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            password += chars.substring(randomIndex, randomIndex + 1);
        }
        
        return password;
    }
    
    private static Map<String, String> getAcademicTracks() {
        Map<String, String> mapOfAcademicTracks = new Map<String, String>();
        for (Academic_Track_Rule__mdt objRule : [
            SELECT Batch_Name__c, Track_Name__c, Start_Date__c, End_Date__c
            FROM Academic_Track_Rule__mdt 
            WHERE Active__c = true
        ]) {
            if((objRule.Start_Date__c == null || objRule.Start_Date__c <= Date.today()) && (objRule.End_Date__c == null || objRule.End_Date__c >= Date.today())) {
                mapOfAcademicTracks.put( objRule.Batch_Name__c, objRule.Track_Name__c);
            }
        }
        return mapOfAcademicTracks;
    }
    
    private static String getAcademicTrackForAccount(String batchName, Map<String, String> mapOfAcademicTracks) {
        if (mapOfAcademicTracks.containsKey(batchName)) {
            return mapOfAcademicTracks.get(batchName);
        }
        return null;
    }
    
}