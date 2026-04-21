/**
 * @description       : 
 * @author            : @Ravi
 * @group             : 
 * @last modified on  : 08-04-2025
 * @last modified by  : Hrithik Gupta
**/
@RestResource(urlMapping='/PropelldGatewayAPI/V1.1/*')
global without sharing class PropelldWebhookAPI {
    
    /**
    * @description 
    * @author @Ravi | 18--01--2025 
    * @return List<MessageWrapper> 
    **/
    @HttpPost
    global static List<MessageWrapper> TrackPropelldStatus(){
        List<MessageWrapper> lstmessageWrapper = new List<MessageWrapper>();
        API_Request__c apiReq = new API_Request__c();
        String requestString = '';
        try {
            RestRequest req = RestContext.request;
            Blob body = req.requestBody;
            String propelldPayLoad = RestContext.request.requestBody.toString();
            requestString = body.toString();
            System.debug('requestString '+requestString);
            PropelledResponseWrapper reqWrapper = PropelledResponseWrapper.parse(requestString);
            apiReq.Request__c = requestString;
            System.debug(reqWrapper);
            Decimal approvedLoanAmount = 0;
            String loan_id ='';
            String amount ='';
            String status ='';
            String utr = '';
            Decimal disbursed_amount = 0;
            String tenure ='';
        
            String checksum ='';
            MessageWrapper messageWrapper = null;
            // if(String.isNotBlank(req.headers.get('X-Propelld-Signature'))){
            //     checksum = req.headers.get('X-Propelld-Signature');
            // } else {
            //     return returnMessage(requestString,'501','checksum is missing.');
            // }

            // if(!verifyCheckSum(body,checksum)) {
            //     return returnMessage(requestString,'501','checksum is not matched..');
            // }

            if(String.isNotBlank(reqWrapper.Payload.Application.QuoteId)) {
                loan_id = reqWrapper.Payload.Application.QuoteId;
            } else {
                return returnMessage(apiReq,requestString,'511','Loan id is missing.');
            }

            if(String.isNotBlank(reqWrapper.Payload.Application.Status)){
                status = reqWrapper.Payload.Application.Status;
            } else {
                return returnMessage(apiReq,requestString,'501','status is missing.');
            }

            if(reqWrapper.Entities.contains('Loan')) {
                if(reqWrapper.Payload.Loan != null && reqWrapper.Payload.Loan.LoanAmount > 0){
                    amount = String.valueOf(reqWrapper.Payload.Loan.AppliedLoanAmount);
                    tenure = String.valueOf(reqWrapper.Payload.Loan.TotalTenor);
                    approvedLoanAmount = reqWrapper.Payload.Loan.AppliedLoanAmount;
                }else{
                    return returnMessage(apiReq,requestString,'501','Amount is missing.');
                }
            }

            if(reqWrapper.Entities.contains('Disbursement') && reqWrapper.Payload.Disbursement.size() == 0) {
                return returnMessage(apiReq,requestString,'501','UTR is missing.');
            }

            System.debug('loan_id-->'+loan_id+' amount-->'+amount+' status-->'+status+' checksum-->'+checksum);
            
            List<Loan_Details__c> listLoanDetails =[SELECT Id,Lead__c,Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Product__c, Opportunity__r.Program__r.Name ,Product__r.Product_Name__c,EMI__c,Down_Payment_Made__c,Loan_Type__c,Tenure__c ,Loan_Id__c ,Interest_Rate__c,Loan_Last_update_status_date__c,Subvention_Rate__c,Loan_Order_Id__c,Loan_Amount__c,Loan_Application_Approved__c,Loan_Application_Cancelled__c,Loan_Order_Status__c,Opportunity__r.Program__c ,Product__c, Is_Applied_For_Financial_Support__c FROM Loan_Details__c WHERE  Loan_Id__c=:loan_id AND Loan_Type__c='Propelld' ORDER BY  CreatedDate DESC LIMIT 1 ];
            System.debug('listLoanDetails'+listLoanDetails);
           
            List<Loan_Details__c> updateLstLoanDetails = new List<Loan_Details__c>();
            Map<Id, Opportunity> mapOfOppToUpdate = new Map<Id, Opportunity>();
            if(listLoanDetails.size() > 0) {
                for(Loan_Details__c loanDetail: listLoanDetails) {
                    Loan_Details__c objLoanDetail = new Loan_Details__c();
                    objLoanDetail.Id = loanDetail.Id;
                    apiReq.Opportunity__c = loanDetail.Opportunity__c;
                    if(String.isNotBlank(amount)){
                        objLoanDetail.Final_Sanction_Loan_Amount__c = amount;                  
                    }
                    if(String.isNotBlank(status)) {
                        objLoanDetail.Loan_Order_Status__c = status;
                        if(status.equalsIgnoreCase('REJECTED') || status.equalsIgnoreCase('DROPPED')){
                            if(!LoanApplicationHelper.updateLoanDetailAfterLoanCancellation('Cancelled by Webhook API', loanDetail.Opportunity__c, loanDetail.Id,status)) {
                                return returnMessage(apiReq,requestString,'504','Internal Error Occured.');
                            }
                        } else if(status.equalsIgnoreCase('DISBURSED') && reqWrapper.Entities.contains('Disbursement')) {
                            //  System.debug('subventionProg--'+subventionPrograms +'opp.Account.nm_ChooseaProgram__c --'+opp.Account.nm_ChooseaProgram__c );
                            List<PropelledResponseWrapper.Disbursement> lstDisbursment = reqWrapper.Payload.Disbursement;
                            mapOfOppToUpdate.put(loanDetail.Opportunity__c, new Opportunity(Id = loanDetail.Opportunity__c, Loan_Detail__c = loanDetail.Id));
                            objLoanDetail.Loan_Application_Cancelled__c = false;
                            objLoanDetail.Applied_For_Loan__c = true;
                            objLoanDetail.Down_Payment_Made__c = true;
                            if(lstDisbursment.size() > 0){
                                Tenure__c objTenure = getTenure(loanDetail.Opportunity__r.Program__r.Name,loanDetail.Product__r.Product_Name__c,loanDetail.Tenure__c ,loanDetail.Loan_Type__c,loanDetail.Subvention_Rate__c,loanDetail.Interest_Rate__c);
                                for (PropelledResponseWrapper.Disbursement objDisbursment : lstDisbursment) {
                                    disbursed_amount = objDisbursment.DisbursementAmount;
                                    utr = objDisbursment.DisbursementReference;
                                    System.debug('loanDetail.Opportunity__c'+loanDetail.Opportunity__r.Id);
                                    Boolean isSuccess = false;
                                    if(objTenure!=null) {
                                        if(decimal.valueOf(amount) > 0){
                                            if (loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                                                isSuccess = LoanApplicationHelper.createUniversityRebateOnFinancialSupport(loanDetail, objTenure.Subvention_Rate__c);
                                            }else if (!loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                                                objLoanDetail.Down_Payment_Made__c = true;
                                            }
                                            if(String.isNotBlank(loanDetail.Opportunity__c)){
                                                isSuccess = createPropelldPayment(loanDetail.Opportunity__c,utr,'Opportunity',disbursed_amount,loanDetail.Product__c);
                                            }
                                        }
                                    } 
                                    if (!isSuccess) {
                                        return returnMessage(apiReq,requestString,'505','Error, please try again.');
                                    }
                                }
                            } else {
                                return returnMessage(apiReq,requestString,'501','UTR or disbursed_amount is missing.');
                            } 
                        } else if(status.equalsIgnoreCase('APPROVED')) {
                            System.debug(' In APPROVED-->'+amount);
                            objLoanDetail.Final_Sanction_Loan_Amount__c = amount;                         
                            objLoanDetail.Loan_Amount__c = amount;
                            objLoanDetail.Tenure__c = tenure;
                            objLoanDetail.Loan_Application_Approved__c=true;
                            objLoanDetail.Loan_Application_Cancelled__c = false;
                            objLoanDetail.Applied_For_Loan__c = true;
                            if (!loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                                objLoanDetail.Down_Payment_Made__c = true;
                            }
                            mapOfOppToUpdate.put(loanDetail.Opportunity__c, new Opportunity(Id = loanDetail.Opportunity__c, Loan_Detail__c = loanDetail.Id));
                            Tenure__c objTenure = getTenure(loanDetail.Opportunity__r.Program__r.Name,loanDetail.Product__r.Product_Name__c,loanDetail.Tenure__c ,loanDetail.Loan_Type__c,loanDetail.Subvention_Rate__c,loanDetail.Interest_Rate__c);
                            System.debug('In getTenure-->'+objTenure);
                            if(objTenure!=null && objTenure.Subvention_Rate__c > 0 && !loanDetail.Is_Applied_For_Financial_Support__c) {
                                // updateSubventiionPaymentOnOppLineItems(loanDetail.Opportunity__c,loanDetail.Opportunity__r.Product__c,amount,objTenure);
                                if (!LoanApplicationHelper.updateSubventionPaymentOnOppLineItems(loanDetail, objTenure.Subvention_Rate__c)) {
                                    return returnMessage(apiReq,requestString,'505','Error, please try again.');
                                }
                            }
                           
                        }else if(status.equalsIgnoreCase('DISBURSAL_REQUESTED')){
                            System.debug(' In APPROVED-->'+amount);
                            objLoanDetail.Final_Sanction_Loan_Amount__c = amount;                         
                            objLoanDetail.Loan_Amount__c = amount;
                            objLoanDetail.Tenure__c = tenure;
                            objLoanDetail.Loan_Application_Approved__c=true;
                            objLoanDetail.Loan_Application_Cancelled__c = false;
                            objLoanDetail.Applied_For_Loan__c = true;
                            if (!loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                                objLoanDetail.Down_Payment_Made__c = true;
                            }
                            mapOfOppToUpdate.put(loanDetail.Opportunity__c, new Opportunity(Id = loanDetail.Opportunity__c, Loan_Detail__c = loanDetail.Id));
                            Tenure__c objTenure = getTenure(loanDetail.Opportunity__r.Program__r.Name,loanDetail.Product__r.Product_Name__c,loanDetail.Tenure__c ,loanDetail.Loan_Type__c,loanDetail.Subvention_Rate__c,loanDetail.Interest_Rate__c);
                            System.debug('In getTenure-->'+objTenure);
                            if(objTenure!=null && objTenure.Subvention_Rate__c > 0 && !loanDetail.Is_Applied_For_Financial_Support__c) {
                                // updateSubventionPaymentOnOppLineItems(loanDetail.Opportunity__c,loanDetail.Opportunity__r.Product__c,amount,objTenure);
                                if (!LoanApplicationHelper.updateSubventionPaymentOnOppLineItems(loanDetail, objTenure.Subvention_Rate__c)) {
                                    return returnMessage(apiReq,requestString,'505','Error, please try again.');
                                }
                            }
                        }
                    } 
                    objLoanDetail.Loan_Last_update_status_date__c = DateTime.now();                             
                    updateLstLoanDetails.add(objLoanDetail);
 
                } 
                if(updateLstLoanDetails.size() > 0 ) { 
                    System.debug('updateLstLoanDetails-->'+updateLstLoanDetails);
                    try{
                        if (!mapOfOppToUpdate.isEmpty()) {
                            update mapOfOppToUpdate.values();
                        }
                        update updateLstLoanDetails;
                        messageWrapper = new MessageWrapper('200','Webhook API Data updated.');
                        apiReq.Response__c = messageWrapper.toString();
                        apiReq.Type_of_Request__c= 'Propelld';
                        apiReq.API_Name__c='PropelldWebhookAPI';
                        apiReq.Success__c = true;
                    }catch(Exception e){
                        messageWrapper = new MessageWrapper('504',e.getMessage());
                        apiReq.Response__c = messageWrapper.toString();
                        apiReq.Type_of_Request__c= 'Propelld';
                        apiReq.API_Name__c='PropelldWebhookAPI';
                        apiReq.Success__c = false;
                    }
                } else {
                    return returnMessage(apiReq,requestString,'505','Error, please try again.');            
                } 
            } else {
                  return returnMessage(apiReq,requestString,'500','URN not matched, please try with different one.');
            }
           lstmessageWrapper.add(messageWrapper);
            apiRequestsInsertion(apiReq);
        } catch (Exception error) {
            System.debug('Error message==>'+error);
            System.debug('Error Line Number==>'+error.getLineNumber());
        }
        return lstmessageWrapper;
    }

    /**
    * @description 
    * @author @Ravi | 18--01--2025 
    * @param recordId 
    * @param UTR 
    * @param objectType 
    * @param amount 
    * @param product 
    **/
    public static Boolean createPropelldPayment(String recordId, String UTR,String objectType,Decimal amount , String product){
        System.debug('createPropelldPayment enter');
        System.debug('amount====>'+amount);
        Decimal loan_amt = amount;
        List<Payment__c> lstPaymentToInsert = new List<Payment__c>();
        Payment__c payment = new Payment__c();
         if(objectType=='Lead'){
            List<Lead> lstLead = [SELECT Id, Name, Email, MobilePhone, Program__c, Program__r.Program_Name__c  FROM Lead WHERE Id = :recordId LIMIT 1];
            payment.Email__c=lstLead[0].Email;
        } 
         if(objectType=='Opportunity'){
            List<Opportunity> lstOpportunity = [SELECT id ,Account.Id,Account.PersonEmail,Program__c FROM Opportunity WHERE Id =: recordId LIMIT 1 ];
            payment.Email__c=lstOpportunity[0].Account.PersonEmail;
            payment.Account__c=lstOpportunity[0].Account.Id;
        }
            payment.Payment_Transaction_Mode__c = 'NEFT - Propelld';
            payment.Amount__c = loan_amt;
            payment.Actual_Payment_Amount__c = amount;
            payment.Payment_Status__c = 'Payment Captured';
            payment.Product__c=product;
            payment.Transaction_ID__c = UTR;
            payment.Merchant_Track_Id__c = UTR;
            payment.Transaction_Date__c =DateTime.now();

        if(objectType == 'Lead') {
            payment.Lead__c = recordId;
        } else if(objectType == 'Opportunity') {
            payment.Opportunity__c = recordId;
        }
        if(payment.Amount__c > 0 ){
            lstPaymentToInsert.add(payment);
        }
        if(lstPaymentToInsert.size() > 0) {
            System.debug('paymnet record details-->'+lstPaymentToInsert);
            try{
                List<Payment__c> pay = [SELECT Id,Payment_Transaction_Mode__c,Payment_Status__c,Payment_Type__c FROM Payment__c  WHERE 
                (Opportunity__c=:recordId OR Lead__c=:recordId) AND Payment_Transaction_Mode__c ='NEFT - Propelld' AND 
                Transaction_ID__c=:UTR AND (Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()) LIMIT 1];
                if(pay.size() > 0){
                    return false;
                }
                insert lstPaymentToInsert;
                PaymentHandler.calloutToMakePaymentStatusToApproveInFuture(new Map<Id, Payment__c>(lstPaymentToInsert).keySet());
                return true;
            }catch(DmlException e){
                System.debug(e.getMessage());
                System.debug('Error message==>'+e);
                System.debug('Error Line Number==>'+e.getLineNumber());
                // return returnMessage(apiReq,requestString,'504','Internal Error Occured.');
                return false;
            }
        }
        return false;
    }


    /**
    * @description 
    * @author @Ravi | 22--01--2025 
    * @param OpportunityId 
    * @param productId 
    * @param amount 
    * @param objTenure 
    **/
    public static Boolean updateSubventionPaymentOnOppLineItems(String OpportunityId,String productId,String amount,Tenure__c objTenure){
        System.debug('productId===>'+productId);
        System.debug('OpportunityId===>'+OpportunityId);
        List<OpportunityLineItem> oppLineItemsList =new List<OpportunityLineItem>();
        List<OpportunityLineItem> lineItems= [SELECT Id, UnitPrice,ListPrice, OpportunityId FROM OpportunityLineItem WHERE Product2Id=:productId AND OpportunityId=:OpportunityId LIMIT 1];
         
        Decimal subvention_amt = 0.0;
        Decimal loan_amt = Decimal.valueOf(amount);
        Decimal final_SalesPrice =0.0;
        if(objTenure!=null) {
            subvention_amt = ((loan_amt * objTenure.Subvention_Rate__c) /100).setScale(0);
        }
        try {
            if(lineItems.size()>0){
                for(OpportunityLineItem lineItem : lineItems){
                    final_SalesPrice = lineItem.ListPrice - subvention_amt;
                    lineItem.UnitPrice = final_SalesPrice;
                    oppLineItemsList.add(lineItem);
                }
            }
            update oppLineItemsList;
            return true;
        } catch (Exception error ) {  
            System.debug(error.getMessage());
            System.debug('Error message==>'+error);
            System.debug('Error Line Number==>'+error.getLineNumber());
            // return returnMessage(apiReq,requestString,'504','Internal Error Occured.');
            return false;
        }

    }
 
    // /**
    // * @description 
    // * @author @Ravi | 22--01--2025 
    // * @param recordId 
    // * @param objectType 
    // * @param Loan_amount 
    // * @param disbursed_amount 
    // * @param objTenure 
    // * @param product 
    // **/
    // public static void createPropelldAndSubventionPayment(String recordId,String objectType,String Loan_amount, Decimal disbursed_amount, Tenure__c objTenure, String product){
        
    //     System.debug('createPropelldAndSubventionPayment enter');
    //     Boolean paymentCreated = false;
    //     String result = '';
    //     List<Payment__c> pay = [SELECT Id,Payment_Transaction_Mode__c,Payment_Status__c,Payment_Type__c FROM Payment__c WHERE 
    //         (Opportunity__c=:recordId OR Lead__c=:recordId) AND Payment_Type__c='Propelld Subvention' 
    //         AND Payment_Status__c='Waived Off' LIMIT 1];    

    //     if(pay.size()>0){
    //         paymentCreated = true;
    //     }
    //     Payment__c payment = new Payment__c();
    //     Decimal subvention_amt = 0.0;
    //     Decimal loan_amt = Decimal.valueOf(Loan_amount);
    //     if(objTenure!=null) {
    //         subvention_amt = ((loan_amt * objTenure.Subvention_Rate__c) /100);
    //     }
    //     payment.Amount__c=subvention_amt;
    //     payment.Actual_Payment_Amount__c=subvention_amt;
    //     payment.Payment_Status__c ='Waived Off';
    //     payment.Product__c=product;
    //     payment.Transaction_Date__c=Datetime.now();
    //     // payment.nm_PaymentType__c = 'Propelld Subvention';
    //     if(objectType == 'Lead') {
    //         payment.Lead__c = recordId;
    //     } else if(objectType == 'Opportunity') {
    //         payment.Opportunity__c = recordId;
    //     }

    //     if(payment != null && paymentCreated == false && payment.Amount__c > 0){
    //         System.debug('paymnet record details-->'+payment+'paymentCreated '+paymentCreated);
    //         try{
    //             insert payment;
    //             result = 'true';
    //         }catch(DmlException e){
    //             System.debug(e.getMessage());
    //             result = 'false';
    //             return returnMessage(apiReq,requestString,'504','Internal Error Occured.');
    //         }
    //     }else{
    //         System.debug('payment already created --'+paymentCreated);
    //     }
        
    // }

    /**
    * @description 
    * @author @Ravi | 18--01--2025 
    * @param chooseProgram 
    * @param Tenure 
    * @param loanType 
    * @return Tenure__c 
    **/
    public static Tenure__c getTenure(String chooseProgram, String productName, String tenure, String loanType, Decimal subvention, Decimal interestRate) {
        System.debug('chooseProgram==>' + chooseProgram + ' Tenure==>' + tenure + ' loanType==>' + loanType);
        String key = chooseProgram+'_'+productName+'_'+loanType;
        String query = 'SELECT Id, Interest_Rate__c, Tenure__c,Subvention_Rate__c,Program__c FROM Tenure__c WHERE key__c=:key AND Tenure__c=:tenure AND IsActive__c=true';
        
        if (subvention == 0) {
            query += ' AND Interest_Rate__c=:interestRate LIMIT 1';
        } else {
            query += ' AND Subvention_rate__c=:subvention LIMIT 1';
        }
        List<Tenure__c> lstTenures = Database.query(query);
        return lstTenures.isEmpty() ? null : lstTenures[0];
        }

    /**
    * @description 
    * @author @Ravi | 18--01--2025 
    * @param apiReq 
    * @param requestString 
    * @param code 
    * @param msg 
    * @return List<MessageWrapper> 
    **/
    public static List<MessageWrapper> returnMessage(API_Request__c apiReq,String requestString, String code, String msg) {
        if(apiReq==null) {
            apiReq = new API_Request__c();
        }
        MessageWrapper messageWrapper = new MessageWrapper(code,msg);
        List<MessageWrapper> lstmessageWrapper = new List<MessageWrapper>{messageWrapper};
        apiReq.Request__c = requestString;
        apiReq.Response__c = messageWrapper.toString();
        apiReq.Type_of_Request__c= 'Propelld';
        apiReq.API_Name__c='PropelldWebhookAPI';
        apiReq.Success__c = false;
         apiRequestsInsertion(apiReq);
        return lstmessageWrapper;
    }

    /**
    * @description 
    * @author @Ravi | 18--01--2025 
    * @param apiRequest 
    **/
    public static void apiRequestsInsertion(API_Request__c apiRequest){
        if(apiRequest != null){
            try {
                insert apiRequest;
            } catch (DmlException e) {
                System.debug(e.getMessage());
            }
        }
    }

    global class MessageWrapper{
        public String responseCode;
        public String message;        
        global MessageWrapper(String responseCode,String message){
            this.responseCode = responseCode;
            this.message = message;
        }
    }
  

}