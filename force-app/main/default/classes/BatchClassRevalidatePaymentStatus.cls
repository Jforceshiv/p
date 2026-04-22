/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 04-20-2026
 * @last modified by  : SHIV GUPTA
 **/
global class BatchClassRevalidatePaymentStatus
implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful,Schedulable {
    
    
    List<Payment__c> failedPayments = new List<Payment__c>();
    
    String body = '';
    String subject = 'Payment Revalidation Report';
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Merchant_Track_Id__c, Transaction_ID__c,Account__r.Reference_Number__c,
                   Transaction_Date__c, Payment_Status__c,
                   Payment_Revalidation_7_Days__c, Payment_Revalidation_15_Days__c,Payment_Gateway_Response__c,
                   Opportunity__r.Name
            FROM Payment__c 
            WHERE Payment_Status__c = 'Payment Made'
            AND Payment_Mode__c = 'Online'
            AND Transaction_ID__c != NULL
            AND Transaction_Date__c != NULL
            AND Payment_Gateway_Name__c = 'VTOP GateWay'
            AND (Payment_Revalidation_7_Days__c = false
            OR Payment_Revalidation_15_Days__c = false
            )
            AND (Transaction_Date__c = N_DAYS_AGO:7 
                 OR Transaction_Date__c = N_DAYS_AGO:15)
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<Payment__c> scope) {
        System.debug('scope--->'+scope);
        List<Payment__c> paymentsToUpdate = new List<Payment__c>();
        
        for (Payment__c p : scope) {
            
            try {
                List<VTOPPaymentResponseWrapper> lstPaymentres =
                    VTOPWebService.getPaymentStatus(p.Merchant_Track_Id__c);
                
                if (lstPaymentres != null && !lstPaymentres.isEmpty()) {
                    
                    String status = getStatus(lstPaymentres[0].statusCode);
                    System.debug('status--->'+status);
                    String newResponse = JSON.serialize(lstPaymentres[0]);
                    
                    if (p.Payment_Gateway_Response__c != null) {
                        p.Payment_Gateway_Response__c += '\n' + newResponse;
                    } else {
                        p.Payment_Gateway_Response__c = newResponse;
                    }
                    if (status == 'Success') {
                        
                        if (p.Transaction_Date__c.date() == Date.today().addDays(-7)) {
                            p.Payment_Revalidation_7_Days__c = true;
                        }
                        
                        if (p.Transaction_Date__c.date() == Date.today().addDays(-15)) {
                            p.Payment_Revalidation_15_Days__c = true;
                        }
                        
                        
                    } else {
                        System.debug('---->else'+p);
                        
                        failedPayments.add(p);
                    }
                    
                }
                paymentsToUpdate.add(p);
                
                
            } catch (Exception e) {
                System.debug('Error for Payment Id: ' + p.Id + ' --> ' + e.getMessage());
            }
        }
        /*update payments */
        if (!paymentsToUpdate.isEmpty()) {
            update paymentsToUpdate;
        }
    }
    
    public void finish(Database.BatchableContext bc) {
        
        
        body = '<html><body>';
        body += '<br/><h3>Failed Payment Revalidation Report</h3>';
        body += '<p><b>Date:</b> ' + Date.today().format() + '</p><br/>';
        
        body += '<table border="1" style="border-collapse: collapse; width: 100%; text-align: center;">';
        body += '<tr style="background-color:#f2f2f2;">' +
            '<th>Reference No</th>' +
            '<th>Student</th>' +
            '<th>Merchant Id</th>' +
            '<th>Transaction Id</th>' +
            '<th>Status</th>' +
            '</tr>';
        System.debug('failedPayments--->'+failedPayments);
        if (failedPayments.isEmpty()) {
            body += '<tr><td colspan="4">No Failed Records Found</td></tr>';
        } else {
            
            for (Payment__c p : failedPayments) {
                
                body += '<tr>' +
                    '<td>' + p.Account__r.Reference_Number__c + '</td>' +
                    '<td>' + (p.Opportunity__r != null ? p.Opportunity__r.Name : '') + '</td>' +
                    '<td>' + p.Merchant_Track_Id__c + '</td>' +
                    '<td>' + p.Transaction_ID__c + '</td>' +
                    '<td style="color:red;">Failed</td>' +
                    '</tr>';
            }
        }
        
        body += '</table>';
        body += '<br/><p>Regards,<br/>SFDC Developer</p>';
        body += '</body></html>';
        
        
        SendEmailHandler.sendErrorEmailToSFDCDeveloper(subject, body);
        
        System.debug('Batch Completed');
    }
    
    public static String getStatus(String statusCode) {
        Map<String,String> mapOfStatusVsMsg = new Map<String,String>{
            '1' => 'Failed',
            '2' => 'Success',
            '3' => 'Cancelled by user',
            '4' => 'Payment failed',
            '5' => 'Payment failed',
            '6' => 'Payment already successful'
        };
        
        return mapOfStatusVsMsg.containsKey(statusCode)
            ? mapOfStatusVsMsg.get(statusCode)
            : '';
    }
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchClassRevalidatePaymentStatus(), 50);
    }
}