/**
 * @description       : Generates additional payments for accounts
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 04-20-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class AdditionalPaymentGenerator {
    
    public class PaymentRequest {
        @InvocableVariable(label='Record Id' required=true)
        public Id recordId;
        
        @InvocableVariable(label='Amount' required=true)
        public String amount;
        
        @InvocableVariable(label='Fee Type' required=true)
        public String feeType;
        
        @InvocableVariable(label='Description' required=false)
        public String description;
    }
    
    @InvocableMethod(label='Generate Additional Payment')
    public static void generatePayment(List<PaymentRequest> requests) {
        if (requests == null || requests.isEmpty()) return;
        
        Set<Id> accountIds = new Set<Id>();
        for (PaymentRequest req : requests) {
            if (req.recordId != null) accountIds.add(req.recordId);
        }
        
        // Get accounts with batch and price book
        Map<Id, Account> accountMap = new Map<Id, Account>([
            SELECT Id, Batch__c, Batch__r.Price_Book__c
            FROM Account
            WHERE Id IN :accountIds
        ]);
        System.debug('Accounts retrieved: ' + accountMap);
        // Get opportunities
        
        Map<Id, Opportunity> oppMapByAccount = new Map<Id, Opportunity>();
        
        for (Opportunity opp : [SELECT Id, AccountId FROM Opportunity WHERE AccountId IN :accountIds]) {
            oppMapByAccount.put(opp.AccountId, opp);
        }
        System.debug('Opportunities retrieved: ' + oppMapByAccount);
        
        // Get price books
        Set<Id> priceBookIds = new Set<Id>();
        for (Account acc : accountMap.values()) {
            if (acc.Batch__r?.Price_Book__c != null) {
                priceBookIds.add(acc.Batch__r.Price_Book__c);
            }
        }
        System.debug('Price book IDs: ' + priceBookIds);
        
        Map<Id, Pricebook2> pbMap = new Map<Id, Pricebook2>([
            SELECT Id, Name
            FROM Pricebook2
            WHERE Id IN :priceBookIds
        ]);
        System.debug('Price books retrieved: ' + pbMap);
        
        
        // Map fee types
        Map<String, String> feeTypeMap = new Map<String, String>{
            'Application Fees' => 'Application Fee',
            'Tuition Fees' => 'Tuition Fee',
            'Retake Fees' => 'Retake Fee'
        };
        System.debug('Fee type map: ' + feeTypeMap);
        // Get price book entries
        Map<String, PricebookEntry> pbeMap = new Map<String, PricebookEntry>();
        for (PricebookEntry pbe : [
            SELECT Id, UnitPrice, Product2Id, Pricebook2Id, Product2.Family, Pricebook2.Name
            FROM PricebookEntry
            WHERE Pricebook2Id IN :priceBookIds
            AND IsActive = true
            AND Product2.IsActive = true
            AND Product2.Family IN :feeTypeMap.values()
        ]) {
            String key = pbe.Pricebook2.Name + '-' + pbe.Product2.Family;
            pbeMap.put(key, pbe);
            System.debug('Price book entries retrieved: ' + pbeMap);
        }
        
        
        List<Payment__c> payments = new List<Payment__c>();
        for (PaymentRequest req : requests) {
            System.debug('Processing request: ' + req);
            try {
                if (req.recordId == null || req.amount == null || req.feeType == null ) continue;
                
                Account acc = accountMap.get(req.recordId);
                System.debug('Account found: ' + acc);
                if (acc?.Batch__r?.Price_Book__c == null) continue;
                
                Opportunity opp = oppMapByAccount.get(req.recordId);
                System.debug('Opportunity found: ' + opp);
                if (opp == null) continue;
                
                Pricebook2 pb = pbMap.get(acc.Batch__r.Price_Book__c);
                System.debug('Price book found: ' + pb);
                if (pb == null) continue;
                /** */
                String mappedFee = feeTypeMap.get(req.feeType);
                System.debug('Mapped fee type: ' + mappedFee);
                if (mappedFee == null) continue;
                
                String key = pb.Name + '-' + mappedFee;
                PricebookEntry pbe = pbeMap.get(key);
                System.debug('Price book entry found: ' + pbe);
                if (pbe == null) continue;
                
                Payment__c payment = new Payment__c();
                payment.Account__c = req.recordId;
                payment.Amount__c = Decimal.valueOf(req.amount);
                payment.Product__c = pbe.Product2Id;
                payment.Additional_Payment_Status__c = 'Payment Due';
                payment.Additional_Payment_Name__c = req.description;
                payment.Is_Additional_Payment__c = true;
                payment.Opportunity__c = opp.Id;
                
                payments.add(payment);
            } catch (Exception e) {
                System.debug('Error for ' + req.recordId + ': ' + e.getMessage());
            }
        }
        
        if (!payments.isEmpty()) {
            insert payments;
        }
    }
}