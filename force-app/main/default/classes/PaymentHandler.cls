/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-31-2025
 * @last modified by  : Hrithik Gupta
**/
public class PaymentHandler {

    public String savePaymentResponse(PaymentDetailWrapper objResponse) {
        String page = null;
        try {
            String udf1 = objResponse.udf1;
            String udf2 = objResponse.udf2;
            if (objResponse.transactionDateTime == null) {
                objResponse.transactionDateTime = DateTime.now();
            }
            // String paymentFor = udf1.split('_')[0];
            if(String.isNotBlank(objResponse.redirectPaymentPage) && objResponse.redirectPaymentPage !='NA') {
                if (objResponse.redirectPaymentPage == 'ApplicationPaymentController') {
                    ApplicationPaymentController objPay = new ApplicationPaymentController();
                    objPay.recordId = udf1.split('_')[0];
                    objPay.oppId = objResponse.opportunityId;
                    objPay.getRecordDetails(objPay.recordId);
                    return objPay.MakePaymentAfterResponse(objResponse);
                } else if(objResponse.redirectPaymentPage == 'LicenseFeePaymentController') {
                    LicenseFeePaymentController objPay = new LicenseFeePaymentController();
                    objPay.recordId = udf1.split('_')[0];
                    objPay.getRecordDetails(objPay.recordId);
                    return objPay.MakePaymentAfterResponse(objResponse);
                } else if(objResponse.redirectPaymentPage == 'AdditionalPaymentController'){
                    AdditionalPaymentController objPay = new AdditionalPaymentController();
                    objPay.recordId = udf1.split('_')[0];
                    objPay.getRecordDetails(objPay.recordId);
                    return objPay.MakePaymentAfterResponse(objResponse);
                } else if(objResponse.redirectPaymentPage == 'PayAdditionalAmountController'){
                    PayAdditionalAmountController objPay = new PayAdditionalAmountController();
                    objPay.recordId = udf1.split('_')[0];
                    objPay.getRecordDetails(objPay.recordId);
                    objPay.getPatmentDetails(objPay.recordId);
                    return objPay.MakePaymentAfterResponse(objResponse);
                }
            }
        } catch (Exception error) {
            System.debug('Error Message ==>'+error.getMessage());
            System.debug('Error Message Line No ==>'+error.getLineNumber());
        }
        // return page;
        return 'failed';
    }

    public void makePaymentStatusToApprove(Set<Id> setOfPayIds) {
        set<Id> setOfFuturePayIds = new set<Id>();
        Map<String, Set<Id>> mapOfKeyVsIds = new Map<String, Set<Id>>();
        List<Payment__c> lstPaymentToUpdate = new List<Payment__c>();

        for(Payment__c objPay : [SELECT Id, Product__r.Family FROM Payment__c WHERE Id IN :setOfPayIds AND Payment_Status__c = 'Payment Captured' ]) {
            if (objPay.Product__r.Family == 'Application Fee') {
                lstPaymentToUpdate.add(new Payment__c(Id=objPay.Id, Payment_Status__c = 'Payment Made'));
            } else {
                setOfFuturePayIds.add(objPay.Id);
            }
        }

        if (lstPaymentToUpdate.size() > 0) {
            update lstPaymentToUpdate;
        }
        if (setOfFuturePayIds.size() > 0) {
            calloutToMakePaymentStatusToApproveInFuture(setOfPayIds);
        }
    }

    public static void makePaymentStatusToApproveInFuture(Set<Id> setOfPayIds) {
        List<Payment__c> lstPaymentToUpdate = new List<Payment__c>();

        for(Payment__c objPay : [SELECT Id FROM Payment__c WHERE Id IN :setOfPayIds AND Payment_Status__c = 'Payment Captured']) {
            lstPaymentToUpdate.add(new Payment__c(Id=objPay.Id, Payment_Status__c = 'Payment Made'));
        }

        if (lstPaymentToUpdate.size() > 0) {
            update lstPaymentToUpdate;
        }
    }

    public static void calloutToMakePaymentStatusToApproveInFuture(Set<Id> setOfPayIds) {
        System.enqueueJob(new callQueueableToMakePaymentStatusToApproveInFuture(setOfPayIds));
    }

    public class callQueueableToMakePaymentStatusToApproveInFuture implements Queueable, Database.AllowsCallouts {
      
        public Set<Id> setOfPayIds = new Set<Id>();
                      
        public callQueueableToMakePaymentStatusToApproveInFuture(Set<Id> setOfPayIds) {
          
            this.setOfPayIds = setOfPayIds;
        }
        
        public void execute(QueueableContext queCont) {
            makePaymentStatusToApproveInFuture(this.setOfPayIds);
        }
    }
}