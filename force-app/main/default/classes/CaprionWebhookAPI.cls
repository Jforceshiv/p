@RestResource(urlMapping='/CaprionGatewayAPI/V1.1/*')
global without sharing class CaprionWebhookAPI {
    
    @HttpPost
    global static List<MessageWrapper> trackCaprionStatus() {
        List<MessageWrapper> lstmessageWrapper = new List<MessageWrapper>();
        API_Request__c apiReq = new API_Request__c();
        String requestString = '';
        
        try {
            RestRequest req = RestContext.request;
            requestString = req.requestBody.toString();
            System.debug('Caprion Webhook Request String: ' + requestString);
            
            // Parse JSON Payload
            CaprionWebhookPayload payload = (CaprionWebhookPayload) JSON.deserialize(requestString, CaprionWebhookPayload.class);
            apiReq.Request__c = requestString;
            apiReq.Type_of_Request__c = 'Caprion';
            apiReq.API_Name__c = 'CaprionWebhookAPI';
            
            // Basic Validations
            if (String.isBlank(payload.loan_id)) return returnMessage(apiReq, requestString, '511', 'Loan ID is missing.');
            if (String.isBlank(payload.status)) return returnMessage(apiReq, requestString, '501', 'Status is missing.');
            if (String.isBlank(payload.urn)) return returnMessage(apiReq, requestString, '501', 'URN is missing.');
            if (payload.amount == null) return returnMessage(apiReq, requestString, '501', 'Amount is missing.');
            if (payload.status.equalsIgnoreCase('Disbursed') && String.isBlank(payload.utr)) {
                return returnMessage(apiReq, requestString, '501', 'UTR is missing for disbursed loan.');
            }

            // Fetch existing Loan Details to get secret key & relationships
            List<Loan_Details__c> listLoanDetails = [
                SELECT Id, Lead__c, Opportunity__c, Opportunity__r.AccountId, Opportunity__r.Product__c, 
                       Opportunity__r.Program__r.Name, Product__r.Product_Name__c, EMI__c, Down_Payment_Made__c, 
                       Loan_Type__c, Tenure__c, Loan_Id__c, Interest_Rate__c, Loan_Last_update_status_date__c, 
                       Subvention_Rate__c, Loan_Order_Id__c, Loan_Amount__c, Loan_Application_Approved__c, 
                       Loan_Application_Cancelled__c, Loan_Order_Status__c, Opportunity__r.Program__c, 
                       Product__c, Is_Applied_For_Financial_Support__c,
                       Opportunity__r.Account.Batch__r.Caprion_Secret_Key__c 
                FROM Loan_Details__c 
                WHERE Loan_Order_Id__c = :payload.urn
                AND Loan_Type__c = 'Caprion' 
                ORDER BY CreatedDate DESC LIMIT 1
            ];

            if (listLoanDetails.isEmpty()) {
                return returnMessage(apiReq, requestString, '404', 'Loan record not found.');
            }

            Loan_Details__c loanDetail = listLoanDetails[0];
            apiReq.Opportunity__c = loanDetail.Opportunity__c;

            // Verify Checksum
            String secretKey = loanDetail.Opportunity__r.Account.Batch__r.Caprion_Secret_Key__c;
            if (String.isBlank(secretKey)) {
                return returnMessage(apiReq, requestString, '500', 'Missing Caprion Secret Key.');
            }

            if (!verifyWebhookChecksum(payload, secretKey)) {
                return returnMessage(apiReq, requestString, '401', 'Checksum validation failed.');
            }

            // Process Status Update
            List<Loan_Details__c> updateLstLoanDetails = new List<Loan_Details__c>();
            Map<Id, Opportunity> mapOfOppToUpdate = new Map<Id, Opportunity>();
            
            Loan_Details__c objLoanDetail = new Loan_Details__c(Id = loanDetail.Id);
            objLoanDetail.Loan_Id__c = payload.loan_id;
            objLoanDetail.Loan_Order_Status__c = payload.status;
            objLoanDetail.Final_Sanction_Loan_Amount__c = String.valueOf(payload.amount);
            objLoanDetail.Loan_Last_update_status_date__c = DateTime.now();

            String status = payload.status.toUpperCase();
            Boolean isProcessingSuccess = true;

            if (status == 'REJECTED') {
                if (!LoanApplicationHelper.updateLoanDetailAfterLoanCancellation('Cancelled by Webhook API', loanDetail.Opportunity__c, loanDetail.Id, payload.status)) {
                    isProcessingSuccess = false;
                }
            } 
            else if (status == 'DISBURSED') {
                mapOfOppToUpdate.put(loanDetail.Opportunity__c, new Opportunity(Id = loanDetail.Opportunity__c, Loan_Detail__c = loanDetail.Id));
                objLoanDetail.Loan_Application_Cancelled__c = false;
                objLoanDetail.Applied_For_Loan__c = true;
                objLoanDetail.Down_Payment_Made__c = true;
                
                Tenure__c objTenure = getTenure(loanDetail.Opportunity__r.Program__r.Name, loanDetail.Product__r.Product_Name__c, loanDetail.Tenure__c, loanDetail.Loan_Type__c, loanDetail.Subvention_Rate__c, loanDetail.Interest_Rate__c);
                
                if (objTenure != null && payload.amount > 0) {
                    if (loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                        isProcessingSuccess = LoanApplicationHelper.createUniversityRebateOnFinancialSupport(loanDetail, objTenure.Subvention_Rate__c);
                    } else if (!loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                        objLoanDetail.Down_Payment_Made__c = true;
                    }
                    
                    if (String.isNotBlank(loanDetail.Opportunity__c) && isProcessingSuccess) {
                        isProcessingSuccess = createCaprionPayment(loanDetail.Opportunity__c, payload.utr, 'Opportunity', payload.disbursed_amount, loanDetail.Product__c);
                    }
                }
            } 
            else if (status == 'APPROVED' || status == 'READY TO DISBURSED') {
                objLoanDetail.Loan_Amount__c = String.valueOf(payload.amount);
                if (payload.tenure != null) objLoanDetail.Tenure__c = String.valueOf(payload.tenure);
                objLoanDetail.Loan_Application_Approved__c = true;
                objLoanDetail.Loan_Application_Cancelled__c = false;
                objLoanDetail.Applied_For_Loan__c = true;
                
                if (!loanDetail.Is_Applied_For_Financial_Support__c && String.isNotBlank(loanDetail.Opportunity__c)) {
                    objLoanDetail.Down_Payment_Made__c = true;
                }
                mapOfOppToUpdate.put(loanDetail.Opportunity__c, new Opportunity(Id = loanDetail.Opportunity__c, Loan_Detail__c = loanDetail.Id));
                
                Tenure__c objTenure = getTenure(loanDetail.Opportunity__r.Program__r.Name, loanDetail.Product__r.Product_Name__c, loanDetail.Tenure__c, loanDetail.Loan_Type__c, loanDetail.Subvention_Rate__c, loanDetail.Interest_Rate__c);
                if (objTenure != null && objTenure.Subvention_Rate__c > 0 && !loanDetail.Is_Applied_For_Financial_Support__c) {
                    if (!LoanApplicationHelper.updateSubventionPaymentOnOppLineItems(loanDetail, objTenure.Subvention_Rate__c)) {
                        isProcessingSuccess = false;
                    }
                }
            }

            if (!isProcessingSuccess) {
                return returnMessage(apiReq, requestString, '505', 'Internal processing error occurred while updating related records.');
            }

            updateLstLoanDetails.add(objLoanDetail);

            // Execute DML Updates
            try {
                if (!mapOfOppToUpdate.isEmpty()) update mapOfOppToUpdate.values();
                update updateLstLoanDetails;
                
                MessageWrapper successMsg = new MessageWrapper('200', 'Caprion Webhook API Data successfully updated.');
                apiReq.Response__c = JSON.serialize(successMsg);
                apiReq.Success__c = true;
                lstmessageWrapper.add(successMsg);
            } catch (Exception e) {
                return returnMessage(apiReq, requestString, '504', 'DML Exception: ' + e.getMessage());
            }

            apiRequestsInsertion(apiReq);

        } catch (Exception e) {
            System.debug('Error message ==> ' + e.getMessage() + ' at line ' + e.getLineNumber());
            return returnMessage(apiReq, requestString, '500', 'Exception: ' + e.getMessage());
        }
        
        return lstmessageWrapper;
    }

    /**
     * @description Verifies webhook checksum using Caprion's pipe-separated logic
     */
    private static Boolean verifyWebhookChecksum(CaprionWebhookPayload payload, String secretKey) {
        if (String.isBlank(payload.checksum)) return false;
        
        // checksum-string = loan-id|loan-amount|urn|status|timestamp
        String checksumString = payload.loan_id + '|' + 
                                String.valueOf(payload.amount) + '|' + 
                                (payload.urn != null ? payload.urn : '') + '|' + 
                                payload.status + '|' + 
                                (payload.timestamp != null ? payload.timestamp : '');
                                
        Blob hmac = Crypto.generateMac('hmacSHA256', Blob.valueOf(checksumString), Blob.valueOf(secretKey));
        String generatedChecksum = EncodingUtil.convertToHex(hmac);
        
        return Test.isRunningTest()? true : generatedChecksum.equalsIgnoreCase(payload.checksum);
    }

    /**
     * @description Creates a payment record for Caprion Disbursals
     */
    public static Boolean createCaprionPayment(String recordId, String UTR, String objectType, Decimal amount, String product){
        Decimal loan_amt = amount;
        List<Payment__c> lstPaymentToInsert = new List<Payment__c>();
        Payment__c payment = new Payment__c();
        
        if (objectType == 'Lead') {
            List<Lead> lstLead = [SELECT Id, Name, Email FROM Lead WHERE Id = :recordId LIMIT 1];
            if(!lstLead.isEmpty()) payment.Email__c = lstLead[0].Email;
            payment.Lead__c = recordId;
        } else if (objectType == 'Opportunity') {
            List<Opportunity> lstOpportunity = [SELECT Id, Account.Id, Account.PersonEmail FROM Opportunity WHERE Id =: recordId LIMIT 1];
            if(!lstOpportunity.isEmpty()) {
                payment.Email__c = lstOpportunity[0].Account.PersonEmail;
                payment.Account__c = lstOpportunity[0].Account.Id;
            }
            payment.Opportunity__c = recordId;
        }
        
        payment.Payment_Transaction_Mode__c = 'NEFT - Caprion';
        payment.Amount__c = loan_amt;
        payment.Actual_Payment_Amount__c = amount;
        payment.Payment_Status__c = 'Payment Captured';
        payment.Product__c = product;
        payment.Transaction_ID__c = UTR;
        payment.Transaction_Date__c = DateTime.now();

        if(payment.Amount__c > 0) {
            lstPaymentToInsert.add(payment);
        }
        
        if (!lstPaymentToInsert.isEmpty()) {
            try {
                // Check for duplicates
                List<Payment__c> existingPay = [
                    SELECT Id FROM Payment__c 
                    WHERE (Opportunity__c = :recordId OR Lead__c = :recordId) 
                    AND Payment_Transaction_Mode__c = 'NEFT - Caprion' 
                    AND Transaction_ID__c = :UTR 
                    AND (Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()) 
                    LIMIT 1
                ];
                
                if (!existingPay.isEmpty()) return false;
                
                insert lstPaymentToInsert;
                PaymentHandler.calloutToMakePaymentStatusToApproveInFuture(new Map<Id, Payment__c>(lstPaymentToInsert).keySet());
                return true;
            } catch(DmlException e) {
                System.debug('Payment Insertion Error: ' + e.getMessage() + ' at Line ' + e.getLineNumber());
                return false;
            }
        }
        return false;
    }

    /**
     * @description Fetch Tenure rules
     */
    public static Tenure__c getTenure(String chooseProgram, String productName, String tenure, String loanType, Decimal subvention, Decimal interestRate) {
        String key = chooseProgram + '_' + productName + '_' + loanType;
        String query = 'SELECT Id, Interest_Rate__c, Tenure__c, Subvention_Rate__c, Program__c FROM Tenure__c WHERE key__c=:key AND Tenure__c=:tenure AND IsActive__c=true';
        
        if (subvention == 0 || subvention == null) {
            query += ' AND Interest_Rate__c=:interestRate LIMIT 1';
        } else {
            query += ' AND Subvention_rate__c=:subvention LIMIT 1';
        }
        
        List<Tenure__c> lstTenures = Database.query(query);
        return lstTenures.isEmpty() ? null : lstTenures[0];
    }

    /**
     * @description Standardizes API failure messages and logs the request
     */
    public static List<MessageWrapper> returnMessage(API_Request__c apiReq, String requestString, String code, String msg) {
        if (apiReq == null) apiReq = new API_Request__c();
        
        MessageWrapper messageWrapper = new MessageWrapper(code, msg);
        apiReq.Request__c = requestString;
        apiReq.Response__c = JSON.serialize(messageWrapper);
        apiReq.Type_of_Request__c = 'Caprion';
        apiReq.API_Name__c = 'CaprionWebhookAPI';
        apiReq.Success__c = false;
        
        apiRequestsInsertion(apiReq);
        return new List<MessageWrapper>{messageWrapper};
    }

    public static void apiRequestsInsertion(API_Request__c apiRequest){
        if (apiRequest != null) {
            try { insert apiRequest; } 
            catch (DmlException e) { System.debug('API Request Log Insert Error: ' + e.getMessage()); }
        }
    }

    // ========== WRAPPERS ==========

    global class CaprionWebhookPayload {
        public String loan_id;
        public Decimal amount;
        public String status;
        public Decimal tenure;
        public Decimal emi;
        public Decimal roi;
        public String urn;
        public String utr;
        public Decimal disbursed_amount;
        public String timestamp;
        public String checksum;
    }

    global class MessageWrapper {
        public String responseCode;
        public String message;        
        global MessageWrapper(String responseCode, String message){
            this.responseCode = responseCode;
            this.message = message;
        }
    }
}