/**
 * @description       : Batch class to update Lead State field based on City mapping.
 *                      Processes all leads on Sunday and only new leads on other days.
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-29-2025
 * @last modified by  : Hrithik Gupta
**/
public class BatchClassUpdateLeadStateByCity implements Database.Batchable<SObject>,Schedulable, Database.Stateful {

    public Map<String, String> cityStateMap = new Map<String, String>();

    /**
    * @description Generates the query locator for the batch job based on the day of the week.
    * @author Hrithik Gupta | 10-25-2025 
    * @param bc 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext bc) {
       
        cityStateMap = CityStateService.getAllCityStateMap();
        String query = buildQueryBasedOnDay();
        System.debug('Query-->'+ query);
        return Database.getQueryLocator(query);
    }

    /**
    * @description Create SOQL query based on the day of the week.
    * @author Hrithik Gupta | 10-25-2025 
    * @return String 
    **/
    private String buildQueryBasedOnDay() {

        String query;
        
        // Get current date and day of week
        Date today = Date.today();
        Datetime now = Datetime.now();
        String dayOfWeek = now.format('EEEE'); // Full name of the day of the week
        String baseQuery = 'SELECT Id, City, State FROM Lead WHERE IsConverted = false AND City != null AND City != \'\' AND (State = null OR State = \'\') ';
        
        if (dayOfWeek == 'Sunday') {
            // On Sundays, process all leads with missing state
            query = baseQuery + 'AND CreatedDate = LAST_N_DAYS:45'; // Limit to last 45 days to avoid huge data volume
        } else {
            // On other days, process only leads created today
            query = baseQuery + ' AND CreatedDate = LAST_N_DAYS:2';
        }
        return query;
    }
    
    
    /**
    * @description Processes a batch of Lead records to update their State field based on City.
    * @author Hrithik Gupta | 10-25-2025 
    * @param bc 
    * @param scope 
    **/
    public void execute(Database.BatchableContext bc, List<Lead> scope) {

        try {
            List<Lead> leadsToUpdate = new List<Lead>();
            System.debug('Processing ' + scope.size() + ' leads in this batch.');
            System.debug('City-State Map: ' + cityStateMap);
            for (Lead leadRecord : scope) {
                String city = String.isNotBlank(leadRecord.City)? leadRecord.City.toLowerCase().trim() : null;
                if (String.isNotBlank(city) && cityStateMap.containsKey(city)) {
                    leadRecord.State = cityStateMap.get(city);
                    leadsToUpdate.add(leadRecord);
                }
            }
            System.debug('Batch processing completed. Updating ' + leadsToUpdate.size() + ' leads.');

            if (!leadsToUpdate.isEmpty() && !Test.isRunningTest()) {
                Database.update(leadsToUpdate, false);
            }

        } catch (Exception e) {
            // Consider creating custom error logging
            System.debug(LoggingLevel.ERROR, 'Error in execute: ' + e.getMessage() + '\n' + e.getStackTraceString());
        }
    }
    
    /**
    * @description 
    * @author Hrithik Gupta | 10-25-2025 
    * @param bc 
    **/
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch job finished.');
    }

    public void execute(SchedulableContext sc) {
        BatchClassUpdateLeadStateByCity b = new BatchClassUpdateLeadStateByCity();
        Database.executebatch(b, 10);
    }
}