/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 03-30-2026
 * @last modified by  : SHIV GUPTA
 **/

public class BatchClassForPaymentCheck implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable, Database.Stateful {
    public Integer totalRecordsPending = 0;
    
    /**
     * @description Schedule the batch job
     * @author Suyog Deshmukh | 02-17-2025
     * @param sc
     **/
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchClassForPaymentCheck(), 50);
    }
    
    /**
     * @description Query to fetch initiated payments that need verification
     * @author Suyog Deshmukh | 02-17-2025
     * @param BC
     * @return Database.QueryLocator
     **/
    public Database.QueryLocator start(Database.BatchableContext BC) {
        List<String> gatewayNames = System.Label.PaymentGatewayList.split(',');
        Datetime fifteenDaysAgo = Datetime.now().addDays(-15);
        Datetime fifteenMinutesAgo = Datetime.now().addMinutes(-15);
        Set<String> failedStatuses = new Set<String>{'Payment Initiated', 'Transaction Failed'};
        
        Datetime nowIST = System.now();
        Integer currentHourIST = nowIST.hour();
        Integer currentMinuteIST = nowIST.minute();
        
        String query = 'SELECT Merchant_Track_Id__c, CreatedDate, Payment_Gateway_Name__c, Order_Id__c, ' +
            'Lead__c, Lead__r.Batch__c, Account__c, Account__r.Batch__c, ' +
            'Additional_param1__c, Additional_param2__c, ' +
            'Lead__r.Batch__r.Paytm_KEY__c, Lead__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Razorpay_Secret_Key__c, Account__r.Batch__r.Paytm_KEY__c ' +
            'FROM Payment_Initiated__c ' +
            'WHERE Payment_Gateway_Name__c IN :gatewayNames ' +
            'AND Payment_Status__c IN :failedStatuses ' +
            'AND CreatedDate >= :fifteenDaysAgo AND CreatedDate <= :fifteenMinutesAgo ';
        
        // Apply special condition ONLY when it's exactly 10:00 PM IST
        if (currentHourIST == 22 && currentMinuteIST >= 0 && currentMinuteIST < 5) {
            // Allow a 5-min window in case the batch starts slightly late
            query += 'AND (Is_Verified__c = true OR CreatedDate != TODAY) ';
        } else {
            query += 'AND (Is_Verified__c = false OR CreatedDate = TODAY) ';
        }
        
        query += 'ORDER BY CreatedDate';
        
        if (Test.isRunningTest()) {
            query = 'SELECT Merchant_Track_Id__c, CreatedDate, Payment_Gateway_Name__c, Order_Id__c, ' +
                'Lead__c, Lead__r.Batch__c, Account__c, Account__r.Batch__c, ' +
                'Additional_param1__c, Additional_param2__c FROM Payment_Initiated__c';
        }
        
        return Database.getQueryLocator(query);
    }
    
    /**
     * @description Process each batch of records
     * @author Suyog Deshmukh | 02-17-2025
     * @param BC
     * @param scope
     **/
    public void execute(Database.BatchableContext BC, List<Payment_Initiated__c> scope) {
        Map<String, Payment_Initiated__c> paymentMap = new Map<String, Payment_Initiated__c>();
        for (Payment_Initiated__c payment : scope) {
            if (paymentMap.size() < 70) {
                paymentMap.put(payment.Merchant_Track_Id__c, payment);
            } else {
                totalRecordsPending++;
            }
        }
        
        PaymentCheckHandler handler = new PaymentCheckHandler();
        handler.processPayments(paymentMap);
    }
    
    /**
     * @description Finish method to handle pending records
     * @author Suyog Deshmukh | 02-17-2025
     * @param BC
     **/
    public void finish(Database.BatchableContext BC) {
        if (totalRecordsPending > 0) {
            Database.executeBatch(new BatchClassForPaymentCheck());
        }
        System.debug('Batch processing completed.');
    }
}