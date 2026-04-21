/**
 * @description       : Batch class to update or create Opportunity sessions & Account based on Batch changes
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 12-30-2025
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassOpportunitySessionUpdate implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    public Batch__c nextBatch;
    public Batch__c previousBatch;
    private Map<String,Product2> mapOfSemWithProduct = new Map<String,Product2>();
    private List<String> errorMessages = new List<String>();
    Map<String,Date> mapOfDriveVsDate = new Map<String,Date>();
    Boolean hasDuplicatesOpportunity = false;
    Map<String, Integer> monthMap;
    private List<Opportunity> lstOpportunityToUpdate = new List<Opportunity>();


    /**
    * @description 
    * @author Hrithik Gupta | 10-31-2025 
    * @param sc 
    **/
    public void execute(SchedulableContext sc) {
        BatchClassOpportunitySessionUpdate b = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(b, 20);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-31-2025 
    * @param nextBatchId 
    * @param previousBatchId 
    **/
    public BatchClassOpportunitySessionUpdate(Id nextBatchId, Id previousBatchId){
        if (nextBatchId == null || previousBatchId == null) {
            throw new IllegalArgumentException('Batch IDs cannot be null');
        }
        nextBatch = getBatchById(nextBatchId);
        previousBatch = getBatchById(previousBatchId);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-31-2025 
    * @param bc 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext bc){
        // Create a map of Month with its corresponding integer value
        monthMap = new Map<String, Integer>{'January' => 1, 'February' => 2, 'March' => 3, 'April' => 4, 'May' => 5, 'June' => 6, 'July' => 7, 'August' => 8,
        'September' => 9, 'October' => 10, 'November' => 11, 'December' => 12};

        // Get the session date for next and previous batch 
        Date nextBatchSessionDate = getDateByMonthAndYear(nextBatch.Admission_Session_Month__c,nextBatch.Admission_Session_Year__c);
        Date previousBatchSessionDate = getDateByMonthAndYear(previousBatch.Admission_Session_Month__c,previousBatch.Admission_Session_Year__c);
        System.debug('nextBatchSessionDate: ' + nextBatchSessionDate + ' vs previousBatchSessionDate: ' + previousBatchSessionDate);

        // Check if next batch session date is after previous batch session date
        if(nextBatchSessionDate <= previousBatchSessionDate){
           System.debug(LoggingLevel.ERROR, 'Kindly check the Batch Ids, next batch is after the previous batch.');
           errorMessages.add('Kindly check the Batch Ids, next batch ('+nextBatch.Id +') is after the previous batch ('+previousBatch.Id +')');
           return Database.getQueryLocator([SELECT Id FROM Account WHERE Id = null]);
        }
        // Check if next batch program is same as previous batch program
        if(nextBatch.Program__c != previousBatch.Program__c){
            System.debug(LoggingLevel.ERROR, 'Kindly check the Batch Ids, both batches should be of same program.');
            errorMessages.add('Kindly check the Batch Ids, both batches should be of same program.');
            return Database.getQueryLocator([SELECT Id FROM Account WHERE Id = null]);
        }

        //Load the map of Semester with Product
        List<Product2> lstProduct = [SELECT Id, Semester__c FROM Product2 WHERE Program__c = :nextBatch.Program__c AND IsActive = true AND Semester__c != null AND Semester__c != ''];
        for(Product2 prod : lstProduct){
            mapOfSemWithProduct.put(prod.Semester__c, prod);
        }
        // Load the map of Drive with its corresponding date
        mapOfDriveVsDate = getDriveVsDate();

        // Use inline SOQL to avoid malformed string; include nested query for Opportunities
        return Database.getQueryLocator([
            SELECT Id, Admission_Status__c, Student_Valid_Till__c,Name,Batch__r.Id,
                   Batch__r.Admission_Session_Month__c, Batch__r.Admission_Session_Year__c, Batch__r.Is_Re_registration_Applicable__c,
                   (SELECT Id, Session_Month__c, Session_Year__c, Semester__c, StageName, AccountId, Is_Re_Registered__c, Batch__c, Service_Provider__c, Program__c, School__c FROM Opportunities WHERE StageName != 'Closed Lost')
            FROM Account
            WHERE IsPersonAccount = true
              AND Admission_Status__c IN ('Application in Progress','Confirmed') AND Program__c = :nextBatch.Program__c
        ]);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-31-2025 
    * @param bc 
    * @param scope 
    **/
    public void execute(Database.BatchableContext bc, List<Account> scope) {
        List<Account> lstAccountsToUpdate = new List<Account>();
        List<Opportunity> lstOpportunitiesToUpsert = new List<Opportunity>();
        try {
            System.debug('Processing ' + scope.size() + ' accounts.');
            for (Account acc : scope){
                // Checking Admission Status if Confirmed then process re-registration logic else mark account and opportunities as Registration Cancelled
                if(acc.Admission_Status__c == 'Confirmed'){
                    // Checking if re-registration is applicable for this batch else no further processing
                    if(acc.Batch__r.Is_Re_registration_Applicable__c){
                        // Checking if the student is eligible for re-registration based on Student Valid Till date else mark opportunities as Closed Lost
                        System.debug('Student Valid Till: ' + acc.Student_Valid_Till__c + ' vs Drive End Date: ' + mapOfDriveVsDate.get(nextBatch.Admission_Session_Month__c));
                        if(acc.Student_Valid_Till__c  >= mapOfDriveVsDate.get(nextBatch.Admission_Session_Month__c)){
                            // Getting opportunities to update or create new opportunity for next semester
                            lstOpportunitiesToUpsert.addAll(getOpportunitiesToUpdateOrCreate(acc.Opportunities,acc));
                        }else{ 
                            // Mark previous opportunities as Closed Lost as valid is end for student
                            for(Opportunity opp : acc.Opportunities){
                                // Checking if the opportunity is already closed won else mark it as closed lost
                                if(opp.StageName != 'Closed Won'){
                                    lstOpportunitiesToUpsert.add(new Opportunity(Id = opp.Id, StageName = 'Closed Lost'));
                                }
                            }
                        }
                    }
                }else if(acc.Batch__r.Id != null && acc.Batch__r.Id == previousBatch.Id){
                    // Mark account and opportunities as Registration Cancelled
                    lstAccountsToUpdate.add(new Account(Id = acc.Id,Admission_Status__c = 'Registration Cancelled'));
                    for ( Opportunity opp : acc.Opportunities) {
                        lstOpportunitiesToUpsert.add(new Opportunity(Id = opp.Id, StageName = 'Registration Cancelled'));
                    }
                } 
            }
            // Log the number of accounts and opportunities to update
            System.debug('Accounts to update: ' + lstAccountsToUpdate.size());
            System.debug('Opportunities to upsert: ' + lstOpportunitiesToUpsert.size());
            
            if (!lstAccountsToUpdate.isEmpty()) {
                updateAccount(lstAccountsToUpdate);
            }
            if (!lstOpportunitiesToUpsert.isEmpty()) {
                upsertOpportunities(lstOpportunitiesToUpsert);
            }
            if(!lstOpportunityToUpdate.isEmpty()){
                update lstOpportunityToUpdate;
            }
        } catch (Exception e) {
            errorMessages.add('Error in execute method: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Error in execute method: ' + e.getMessage());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-31-2025 
    * @param bc 
    **/
    public void finish(Database.BatchableContext bc){
        if(!errorMessages.isEmpty()){
            String subject = 'Errors in BatchClassOpportunitySessionUpdate Batch Job';
            String body = String.join(errorMessages, '\n');
            SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
        }
    }

    /**
    * @description Gets Batch__c record by Id
    * @author Hrithik Gupta | 10-31-2025 
    * @param batchId 
    * @return Batch__c 
    **/
    private Batch__c getBatchById(Id batchId){
        return [SELECT Id, Admission_Session_Year__c, Admission_Session_Month__c,Program__c,Name,Program__r.Session_Gap__c,Program__r.Total_Semester__c FROM Batch__c WHERE Id = :batchId LIMIT 1];
    }

    /**
    * @description Gets mapping of drive months to their corresponding end dates
    * @author Hrithik Gupta | 10-31-2025 
    * @return Map<String, Date> 
    **/
    private Map<String,Date> getDriveVsDate() {
        Map<String,Date> mapOfEndDate = getMapOfMonthVsEndaDate();
        Map<String,Date> mapOfDriveVsDate = new Map<String,Date>{
            'January' => mapOfEndDate.get('July'),
            'February' => mapOfEndDate.get('August'),
            'March' => mapOfEndDate.get('September'),
            'April' => mapOfEndDate.get('October'),
            'May' => mapOfEndDate.get('November'),
            'June' => mapOfEndDate.get('December'),
            'July' => mapOfEndDate.get('January'),
            'August' => mapOfEndDate.get('February'),
            'September' => mapOfEndDate.get('March'),
            'October' => mapOfEndDate.get('April'),
            'November' => mapOfEndDate.get('May'),
            'December' => mapOfEndDate.get('June')
        };
        return mapOfDriveVsDate;
    }
    
    /**
    * @description gets mapping of month names to their corresponding end dates for the admission session year
    * @author Hrithik Gupta | 10-31-2025 
    * @return Map<String, Date> 
    **/
    private Map<String,Date> getMapOfMonthVsEndaDate() {
        Integer year = Integer.valueOf(nextBatch.Admission_Session_Year__c);
        Map<String,Date> mapOfEndDate = new Map<String,Date>();
        Integer sessionGap = Integer.valueOf(nextBatch.Program__r.Session_Gap__c);
        for (Integer i = 1; i < 13; i++) {
            Date endDate = System.Date.newInstance(year, i, 1).addMonths(sessionGap).toStartofMonth().addDays(-1);
            DateTime newDate = endDate;
            mapOfEndDate.put(newDate.format('MMMM'),endDate);
        }
        return mapOfEndDate;
    }

    /**
    * @description Gets opportunities that need to be updated or created based on the semester progression
    * @author Hrithik Gupta | 10-31-2025 
    * @param lstOpportunities 
    * @param acc 
    * @return List<Opportunity> 
    * @throws IllegalArgumentException if required data is missing
    **/
    private List<Opportunity> getOpportunitiesToUpdateOrCreate(List<Opportunity> lstOpportunities, Account acc) {
        List<Opportunity> lstOpportunitiesToUpsert = new List<Opportunity>();
        if (lstOpportunities == null || lstOpportunities.isEmpty()){
            return lstOpportunitiesToUpsert;
        }

        Map<String,Opportunity> mapOfExistingOpportunities = getMapOfExistingOpportunities(lstOpportunities);
        if(hasDuplicatesOpportunity){
            System.debug(LoggingLevel.WARN, 'Duplicate opportunity found for AccountId: ' + acc.Id);
            errorMessages.add('Duplicate opportunity found for AccountId: ' + acc.Id);
            hasDuplicatesOpportunity = false; // Reset for next account
            return lstOpportunitiesToUpsert;
        }
        String latestKey = previousBatch.Admission_Session_Month__c + '-' + previousBatch.Admission_Session_Year__c;
        Opportunity latestOpp = mapOfExistingOpportunities.containsKey(latestKey) ? mapOfExistingOpportunities.get(latestKey) : null;

        if (latestOpp == null) {
            System.debug(LoggingLevel.WARN, 'No latest opportunity found for key: ' + latestKey + ' AccountId: ' + acc.Id);
            return lstOpportunitiesToUpsert;
        }

        Integer lastSem;
        try {
            lastSem = Integer.valueOf(latestOpp.Semester__c);
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'Invalid Semester__c on Opportunity Id ' + latestOpp.Id + ' : ' + latestOpp.Semester__c);
            return lstOpportunitiesToUpsert;
        }

        Integer totalSem = 0;
        Integer sessionGap = 0;
        try {
            totalSem = Integer.valueOf(nextBatch.Program__r.Total_Semester__c);
            sessionGap = Integer.valueOf(nextBatch.Program__r.Session_Gap__c);
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'Invalid program config on Batch ' + nextBatch.Id + ' : ' + ex.getMessage());
        }

        // Create new opportunity if the last semester is less than total semesters and latest opportunity is 'Closed Won' and no existing opportunity for next session
        if (lastSem < totalSem && latestOpp.StageName == 'Closed Won' && !mapOfExistingOpportunities.containsKey(nextBatch.Admission_Session_Month__c + '-' + nextBatch.Admission_Session_Year__c)) {
            lstOpportunitiesToUpsert.add(getNewOpportunity(latestOpp, acc.Name));
        } 
        // Update existing opportunity if the last semester is equal to or less than total semesters
        else if (lastSem <= totalSem) {
            if (latestOpp.StageName == 'Pending Payment') {
                lstOpportunitiesToUpsert.add(updateOpportunities(latestOpp.Id, nextBatch.Admission_Session_Month__c, nextBatch.Admission_Session_Year__c));
            } 
            // Update all non-Closed Won opportunities if the latest opportunity is in 'Closed Won - Re-registration Pending' stage
            else if (latestOpp.StageName == 'Closed Won - Re-registration Pending' && latestOpp.Session_Month__c == previousBatch.Admission_Session_Month__c && latestOpp.Session_Year__c == previousBatch.Admission_Session_Year__c) {
                for (Opportunity opp : lstOpportunities) {
                    if (opp.StageName != 'Closed Won') {
                        Date originalDate = getDateByMonthAndYear(opp.Session_Month__c, opp.Session_Year__c);
                        Date newDate = originalDate.addMonths(sessionGap);
                        DateTime dt = DateTime.newInstance(newDate.year(), newDate.month(), newDate.day());
                        String monthName = dt.format('MMMM');
                        String yearStr   = dt.format('yyyy');
                        lstOpportunitiesToUpsert.add(updateOpportunities(opp.Id, monthName, yearStr));
                    }
                }
            }
        }
        return lstOpportunitiesToUpsert;
    }

    /**
    * @description Updates opportunity fields for re-registration with new session month and year
    * @author Hrithik Gupta | 10-31-2025 
    * @param id 
    * @param month 
    * @param year 
    * @return Opportunity 
    **/
    private Opportunity updateOpportunities(Id id,String month, String year){
        Opportunity oppToUpdate = new Opportunity();
        oppToUpdate.Id = id;
        oppToUpdate.Session_Month__c = month;
        oppToUpdate.Session_Year__c = year;
        oppToUpdate.Re_Registration_Status__c = 'Pending';
        return oppToUpdate;
    }

    /**
    * @description Creates a map of existing opportunities keyed by "Session_Month__c-Session_Year__c"
    * @author Hrithik Gupta | 10-31-2025 
    * @param lstOpportunities 
    * @return Map<String, Opportunity> 
    **/
    private Map<String,Opportunity> getMapOfExistingOpportunities(List<Opportunity> lstOpportunities){
        Map<String,Opportunity> mapOfExistingOpportunities = new Map<String,Opportunity>();
        for(Opportunity opp : lstOpportunities){
            String key = opp.Session_Month__c + '-' + opp.Session_Year__c;
            if(mapOfExistingOpportunities.containsKey(key)){
                hasDuplicatesOpportunity = true;
            }
            mapOfExistingOpportunities.put(key, opp);
        }
        return mapOfExistingOpportunities;
    }

    
    /**
    * @description Creates a new Opportunity for the next semester
    * @author Hrithik Gupta | 10-31-2025 
    * @param objOpp 
    * @param accountName 
    * @return Opportunity 
    **/
    private Opportunity getNewOpportunity(Opportunity objOpp, String accountName) {
        Opportunity newOpportunity = new Opportunity();
        String newSemester = String.valueOf(Integer.valueOf(objOpp.Semester__c) + 1);
        newOpportunity.Name = accountName + ' - ' + newSemester;
        newOpportunity.AccountId = objOpp.AccountId;
        newOpportunity.Semester__c = newSemester;
        newOpportunity.Session_Year__c = nextBatch.Admission_Session_Year__c;
        newOpportunity.Session_Month__c = nextBatch.Admission_Session_Month__c;
        // newOpportunity.Product__c = mapOfSemWithProduct.containsKey(newSemester) ? mapOfSemWithProduct.get(newSemester).Id : null;
        newOpportunity.Program__c = objOpp.Program__c;
        newOpportunity.School__c = objOpp.School__c;
        newOpportunity.Batch__c = objOpp.Batch__c;
        newOpportunity.Service_Provider__c = objOpp.Service_Provider__c;
        newOpportunity.Is_Re_Registered__c = true;
        newOpportunity.Is_Future_Semester_Generated__c = false;
        newOpportunity.StageName = 'Pending Payment';
        newOpportunity.Re_Registration_Status__c = 'Pending';
        newOpportunity.CloseDate = Date.today().addMonths(5);
        return newOpportunity;
    }

    private Date getDateByMonthAndYear(String month,String year){
        Date newDate = Date.Today();
        try {
            // Validate and convert year
            Integer yearInNumber = Integer.valueOf(year);
            
            // Validate month exists in map
            if (!monthMap.containsKey(month)) {
                return null;
            }
            Integer monthInNumber = monthMap.get(month);
            newDate = Date.newInstance(yearInNumber, monthInNumber, 1);
        } catch (Exception ex) {
            errorMessages.add('Error parsing year: ' + ex.getMessage());
            System.debug(LoggingLevel.ERROR, 'Error parsing year: ' + ex.getMessage());
        }
        return newDate;
    }

    /**
    * @description Upserts opportunities and logs any errors encountered
    * @author Hrithik Gupta | 10-31-2025 
    * @param lstOpportunitiesToUpsert 
    **/
    private void upsertOpportunities(List<Opportunity> lstOpportunitiesToUpsert) {
        try {
            System.debug('Upserting ' + lstOpportunitiesToUpsert.size() + ' opportunities.');
            Database.UpsertResult[] results = Database.upsert(lstOpportunitiesToUpsert, false);
            for (Integer i = 0; i < results.size(); i++) {
                Database.UpsertResult sr = results[i];
                Integer count = 0;
                if (!sr.isSuccess()) {
                    for (Database.Error err : sr.getErrors()) {
                        count++;
                        errorMessages.add('Opportunity Id : ' + lstOpportunitiesToUpsert[i].Id + ' - Error Message: ' + err.getMessage());
                    }
                    errorMessages.add('Total Errors for Opportunity : ' + count);
                }else{
                    Opportunity objOpp = new Opportunity();
                    objOpp.Id = lstOpportunitiesToUpsert[i].Id;
                    objOpp.Product__c = mapOfSemWithProduct.containsKey(lstOpportunitiesToUpsert[i].Semester__c) ? mapOfSemWithProduct.get(lstOpportunitiesToUpsert[i].Semester__c).Id : null;
                    lstOpportunityToUpdate.add(objOpp);
                }
            }
        } catch (DmlException e) {
            errorMessages.add('Catch execute, Error updating/inserting Opportunity: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Error updating/inserting Opportunity: ' + e.getMessage());
        }
    }

    /**
    * @description Updates accounts and logs any errors encountered
    * @author Hrithik Gupta | 10-31-2025 
    * @param lstAccountToUpdate 
    **/
    private void updateAccount(List<Account> lstAccountToUpdate) {
        try {
            System.debug('Updating ' + lstAccountToUpdate.size() + ' accounts.');
            Database.SaveResult[] results = Database.update(lstAccountToUpdate, false);
            for (Integer i = 0; i < results.size(); i++) {
                Database.SaveResult sr = results[i];
                Integer count = 0;
                if (!sr.isSuccess()) {
                    for (Database.Error err : sr.getErrors()) {
                        count++;
                        errorMessages.add('Account Id : ' + lstAccountToUpdate[i].Id + ' - Error Message: ' + err.getMessage());
                    }
                    errorMessages.add('Total Errors for Account : ' + count);
                }
            }
        } catch (DmlException e) {
            errorMessages.add('Catch execute, Error updating Account: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Error updating Account: ' + e.getMessage());           
        }                    
    }
}