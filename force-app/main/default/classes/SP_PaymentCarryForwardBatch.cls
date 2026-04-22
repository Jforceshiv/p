public class SP_PaymentCarryForwardBatch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    private String currentMonth;
    private String currentYear;
    private String nextMonth;
    private String nextYear;
    
    private final String CREDIT_TYPE = 'Admission Commission - Credit';
    private final String DEBIT_TYPE = 'Adjustment - Debit';

    /**
     * Schedulable execute method
     * This allows the class to be scheduled via Cron or Salesforce UI
     */
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new SP_PaymentCarryForwardBatch(), 50);
    }

    /**
     * Constructor 1: No parameters (Auto-calculates current and next month)
     */
    public SP_PaymentCarryForwardBatch() {
        Date today = Date.today();
        Date nextDate = today.addMonths(1);
        
        // Formats: 'December', '2025'
        this.currentMonth = DateTime.newInstance(today.year(), today.month(), today.day()).format('MMMM');
        this.currentYear  = String.valueOf(today.year());
        
        this.nextMonth    = DateTime.newInstance(nextDate.year(), nextDate.month(), nextDate.day()).format('MMMM');
        this.nextYear     = String.valueOf(nextDate.year());
    }

    /**
     * Constructor 2: 4 parameters (Manual override)
     */
    public SP_PaymentCarryForwardBatch(String curMonth, String curYear, String nxtMonth, String nxtYear) {
        this.currentMonth = curMonth;
        this.currentYear  = curYear;
        this.nextMonth    = nxtMonth;
        this.nextYear     = nxtYear;
    }

    /**
     * Batch Start: Queries Transactions linked to Shares with Negative Net Amounts
     */
    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, University__c, Opportunity__c, Transaction_Type__c, Account__c, 
                   Commission_Percentage__c, School__c, Actual_Amount__c, Product_Amount__c, 
                   SP_Payment_Share__r.Service_Provider__c, Amount__c, Due_Date__c, Narration__c,
                   SP_Payment_Share__c
            FROM SP_Payment_Transaction__c 
            WHERE SP_Payment_Share__r.Payment_Month__c = :this.currentMonth 
            AND SP_Payment_Share__r.Payment_Year__c = :this.currentYear 
            AND SP_Payment_Share__r.Net_Amount__c < 0
        ]);
    }

    /**
     * Batch Execute: Processes each transaction to offset current month and carry forward
     */
    public void execute(Database.BatchableContext BC, List<SP_Payment_Transaction__c> scope) {
        List<SP_Payment_Transaction__c> transactionsToInsert = new List<SP_Payment_Transaction__c>();
        SPPaymentShareHandler handler = new SPPaymentShareHandler();

        for (SP_Payment_Transaction__c objTx : scope) {
            // 1. Get/Create Share for next month
            Id nextShareId = handler.getSPPaymentShareId(
                objTx.SP_Payment_Share__r.Service_Provider__c, 
                this.nextMonth, 
                this.nextYear, 
                objTx.University__c
            );

            // 2. Adjustment Entry (Current Month) - Flips type to bring balance to zero
            String oppositeType = (objTx.Transaction_Type__c == CREDIT_TYPE) ? DEBIT_TYPE : CREDIT_TYPE;
            transactionsToInsert.add(createTransaction(
                oppositeType, 
                objTx.Amount__c, 
                objTx.SP_Payment_Share__c, 
                objTx.Due_Date__c, 
                objTx, 
                'Adjustment for negative balance: ' + objTx.Narration__c
            ));

            // 3. Carry Forward Entry (Next Month)
            transactionsToInsert.add(createTransaction(
                objTx.Transaction_Type__c, 
                objTx.Amount__c, 
                nextShareId, 
                objTx.Due_Date__c.addMonths(1), 
                objTx, 
                'Carry forward from ' + this.currentMonth + ' ' + this.currentYear + ': ' + objTx.Narration__c
            ));
        }

        if (!transactionsToInsert.isEmpty()) {
            insert transactionsToInsert;
        }
    }

    public void finish(Database.BatchableContext BC) {
        System.debug('Carry Forward Batch completed for: ' + currentMonth);
    }

    /**
     * Private Helper to map fields
     */
    private SP_Payment_Transaction__c createTransaction(String type, Decimal amt, Id shareId, Date due, SP_Payment_Transaction__c orig, String narr) {
        return new SP_Payment_Transaction__c(
            Account__c = orig.Account__c, 
            Amount__c = amt, 
            Date__c = Date.today(), 
            Narration__c = narr, 
            Opportunity__c = orig.Opportunity__c, 
            SP_Payment_Share__c = shareId, 
            Transaction_Type__c = type, 
            Due_Date__c = due, 
            Commission_Percentage__c = orig.Commission_Percentage__c, 
            School__c = orig.School__c, 
            Actual_Amount__c = orig.Actual_Amount__c, 
            Product_Amount__c = orig.Product_Amount__c, 
            University__c = orig.University__c
        );
    }
}