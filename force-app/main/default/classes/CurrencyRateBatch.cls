/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-07-2025
 * @last modified by  : @BK
**/
public without sharing class CurrencyRateBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts, Schedulable {
    Decimal yesterdayUSDToINRRate = null;
    List<Currency_Exchange_Rate__c> insertEXCRate = new List<Currency_Exchange_Rate__c>();

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @param sc 
    **/
    public void execute(SchedulableContext sc) {
        CurrencyRateBatch b = new CurrencyRateBatch();
        Database.executebatch(b, 1);
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @param bc 
    * @return List<SObject> 
    **/
    public List<SObject> start(Database.BatchableContext bc) {
        System.debug('CurrencyRateBatch started using dummy list...');
        List<Currency_Exchange_Rate__c> dummyList = new List<Currency_Exchange_Rate__c>{
            new Currency_Exchange_Rate__c(USD_to_INR__c = 96.32, EUR_to_USD__c = 1.10, EUR_to_INR__c = 106.95)
        };
        return dummyList;
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @param bc 
    * @param scope 
    **/
    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        // No logic here – we do the callout in finish() instead
        System.debug('execute() triggered — no-op');
        Date yesterday = Date.today().addDays(-1);
        List<Currency_Exchange_Rate__c> existingRates = [
            SELECT Id, Exchange_Date__c, USD_to_INR__c
            FROM Currency_Exchange_Rate__c
            WHERE Exchange_Date__c = :yesterday
        ];
        if(existingRates.isEmpty()){
            yesterdayUSDToINRRate = fetchUsdToInrRateForDate(yesterday);
        } else {
            // If we have an existing rate for yesterday, use it
            yesterdayUSDToINRRate = existingRates[0].USD_to_INR__c;
            System.debug('Using existing rate for yesterday: ' + yesterdayUSDToINRRate);
        }
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @param bc 
    **/
    public void finish(Database.BatchableContext bc) {
        try {
            List<Payment__c> lstPaymentsToUpdate = new List<Payment__c>();
            lstPaymentsToUpdate.addAll(updateYesterdaysPayments());
            lstPaymentsToUpdate.addAll(updatePriorPayments());
            // Insert new exchange rate records if any
            if(!insertEXCRate.isEmpty()) {
                insert insertEXCRate;
                System.debug('Inserted ' + insertEXCRate.size() + ' new exchange rate records.');
            }

            if(!lstPaymentsToUpdate.isEmpty()) {
                updatePayments(lstPaymentsToUpdate);
            }
        } catch (Exception error) {
            System.debug('Error in finish method: ' + error.getMessage());
            System.debug('error line number: ' + error.getLineNumber());
        }
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    **/
    private List<Payment__c> updateYesterdaysPayments() {
        List<Payment__c> lstPaymentsToUpdate = new List<Payment__c>();
        if(yesterdayUSDToINRRate != null) {
            List<Payment__c> lstPayments = [
                SELECT Id, Exchange_Rate_USD_to_INR__c, Transaction_Date__c
                FROM Payment__c
                WHERE Transaction_Date__c = TODAY AND Exchange_Rate_USD_to_INR__c = NULL
            ];
            if(!lstPayments.isEmpty()) {
                for (Payment__c payment : lstPayments) {
                    payment.Exchange_Rate_USD_to_INR__c = yesterdayUSDToINRRate.setScale(2);
                    lstPaymentsToUpdate.add(payment);
                }
            }
        }
        return lstPaymentsToUpdate;
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    **/
    private List<Payment__c> updatePriorPayments() {
        List<Payment__c> lstPaymentsToUpdate = new List<Payment__c>();
        List<Payment__c> priorPayments = [
            SELECT Id, Exchange_Rate_USD_to_INR__c, Transaction_Date__c
            FROM Payment__c
            WHERE Exchange_Rate_USD_to_INR__c = NULL AND Transaction_Date__c != NULL AND Transaction_Date__c < YESTERDAY 
            ORDER BY Transaction_Date__c DESC
        ];
        if(!priorPayments.isEmpty()) {
            Set<Date> uniqueDates = collectUniqueDates(priorPayments, 2);
            Map<Date, Decimal> dateToRate = buildDateToRateMap(uniqueDates);
            lstPaymentsToUpdate.addAll(updatePaymentsWithRates(priorPayments, dateToRate));
        }
        return lstPaymentsToUpdate;
    }

    // Helper to collect up to maxCount unique dates from payments
    private Set<Date> collectUniqueDates(List<Payment__c> payments, Integer maxCount) {
        Set<Date> uniqueDates = new Set<Date>();
        for(Payment__c p : payments) {
            if(uniqueDates.size() < maxCount) {
                uniqueDates.add(p.Transaction_Date__c.addDays(-1).date());
            }
        }
        return uniqueDates;
    }

    // Helper to build a map of date to USD/INR rate, fetching from API if not present
    private Map<Date, Decimal> buildDateToRateMap(Set<Date> uniqueDates) {
        Map<Date, Decimal> dateToRate = new Map<Date, Decimal>();
        for(Currency_Exchange_Rate__c rate : [
            SELECT Id, Exchange_Date__c, USD_to_INR__c
            FROM Currency_Exchange_Rate__c
            WHERE Exchange_Date__c IN :uniqueDates
        ]) {
            dateToRate.put(rate.Exchange_Date__c, rate.USD_to_INR__c);
        }
        for(Date d : uniqueDates) {
            if(!dateToRate.containsKey(d)) {
                Decimal fetchedRate = fetchUsdToInrRateForDate(d);
                if(fetchedRate != null) {
                    dateToRate.put(d, fetchedRate);
                }
            }
        }
        return dateToRate;
    }

    // Helper to update payment records with the corresponding rate
    private List<Payment__c> updatePaymentsWithRates(List<Payment__c> payments, Map<Date, Decimal> dateToRate) {
        List<Payment__c> updatedPayments = new List<Payment__c>();
        for(Payment__c p : payments) {
            Date transactionDate = p.Transaction_Date__c.addDays(-1).date();
            if(dateToRate.containsKey(transactionDate)) {
                p.Exchange_Rate_USD_to_INR__c = dateToRate.get(transactionDate).setScale(2);
                updatedPayments.add(p);
            }
        }
        return updatedPayments;
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @param lstPayments 
    **/
    private static void updatePayments(List<Payment__c> lstPayments) {
        Database.SaveResult[] saveResults = Database.update(lstPayments, false);
        for(Database.SaveResult sr : saveResults) {
            if (sr.isSuccess()) {
                System.debug('Record with Id ' + sr.getId() + ' was updated successfully.');
            }
            else {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('Error message: ' + err.getMessage());
                }
            }
        }
    }

    /**
    * @description 
    * @author @BK | 25-06-2025 
    * @return Boolean 
    **/
    private Decimal fetchUsdToInrRateForDate(Date rateDate) {
        String formattedDate = String.valueOf(rateDate); // e.g., 2025-04-15
        String apiUrl = 'https://api.exchangeratesapi.io/v1/' + formattedDate + '?base=EUR&symbols=USD,INR&access_key=' + System.Label.Exchange_Rate_API_Key;

        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(apiUrl);
        req.setMethod('GET');

        try {
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                Map<String, Object> rates = (Map<String, Object>) result.get('rates');

                Decimal eurToUsd = (Decimal) rates.get('USD');
                Decimal eurToInr = (Decimal) rates.get('INR');
                Decimal usdToInr = (eurToInr / eurToUsd); // Calculate USD to INR rate

                Currency_Exchange_Rate__c record = new Currency_Exchange_Rate__c(
                    Exchange_Date__c = Date.valueOf((String) result.get('date')),
                    USD_to_INR__c = usdToInr.setScale(6),
                    EUR_to_USD__c = eurToUsd.setScale(6),
                    EUR_to_INR__c = eurToInr.setScale(6),
                    Raw_JSON__c = res.getBody()
                );
                insertEXCRate.add(record);
                return usdToInr.setScale(2); // Indicate success
            } else {
                System.debug('API call failed with status: ' + res.getStatusCode());
            }
        } catch (Exception ex) {
            System.debug('Error fetching exchange rates: ' + ex.getMessage());
        }
        return null; // Return false as we are not inserting any records in execute()
    }
}