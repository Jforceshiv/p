/**
 * @description       : REST endpoint for handling VTOP payment webhook notifications
 * @author            : Suyog Deshmukh
 * @group             : Payment Integration
 * @last modified on  : 08-19-2025
 * @last modified by  : Hrithik Gupta
**/
@RestResource(urlMapping='/VTOPWebhook/V1/*')
global without sharing class VTOPWebhook {
    
    @HttpPost
    global static Response trackAvanseLoansStatus() {
        RestRequest req = RestContext.request;
        String requestBody = req.requestBody.toString();
        Response response = new Response();
        List<ApiRequestHelper.ApiRequestWrapper> apiLogs = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiLog = new ApiRequestHelper.ApiRequestWrapper();
        apiLog.request = requestBody;
        apiLog.typeOfRequest = 'VTOP';
        apiLog.apiName = 'VTOP Webhook API';
        RestContext.response.statusCode = 501;

        try {
            // Validate authorization
            if (!isAuthorized(req)) {
                return errorResponse(apiLog, '501', 'Not Authorized', apiLogs, true);
            }

            // Parse and validate request
            VTOPWebhookRequestWrapper payload = VTOPWebhookRequestWrapper.parse(requestBody);
            apiLog.request = JSON.serializePretty(payload);
            
            String validationError = validate(payload);
            if (validationError != null) {
                return errorResponse(apiLog, '501', validationError, apiLogs, true);
            }

            // Process payment
            Account student = getStudentAccount(payload.applicationConfirmationNumber);
            if (student == null) {
                return errorResponse(apiLog, '501', 'Application number not found', apiLogs, true);
            }
            apiLog.recordId = student.Id;

            Id productId = getProductForPayment(payload.feeType, student);
            if (productId == null) {
                return errorResponse(apiLog, '501', 'Fee Type not valid', apiLogs, true);
            }

            // Update or create payment record
            Payment__c payment = handlePaymentRecord(payload, student, productId);
            apiLog.subOppId = payment.Opportunity__c;
            PaymentHandler.calloutToMakePaymentStatusToApproveInFuture(new Set<Id>{payment.Id});

            // Return success response
            RestContext.response.statusCode = 200;
            response = new Response('200', 'Payment record updated');
            apiLog.response = JSON.serializePretty(response);
            apiLog.isSuccess = true;
            apiLogs.add(apiLog);
        } catch (Exception e) {
            handleError(String.valueOf(e), requestBody);
            return errorResponse(apiLog, '500', 'Processing error: ' + e.getMessage(), apiLogs, false);
        } finally {
            if (!apiLogs.isEmpty()) {
                ApiRequestHelper.apiRequestsInsertion(apiLogs);
            }
        }

        return response;
    }

    private static Boolean isAuthorized(RestRequest req) {
        Blob headerValue = Blob.valueOf(Label.Basic_Auth_Username+':' + Label.Basic_Auth_Password);
        String expectedAuth = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        return req.headers.get('AuthorizationToken') == expectedAuth;
    }

    private static Account getStudentAccount(String appNumber) {
        List<Account> accounts = [SELECT Id, Name, Program__c, PersonEmail, VITOL_Application_Number__c,
                                 Program__r.Session_Gap__c, Reference_Number__c, 
                                 (SELECT Id, Name, Product__c, Semester__c, Session_Month__c, Session_Year__c,
                                 AccountId, School__c, Batch__c, Program__c, Service_Provider__c 
                                  FROM Opportunities 
                                  WHERE StageName = 'Closed Won' 
                                  ORDER BY Semester__c DESC LIMIT 1)
                                 FROM Account 
                                 WHERE VITOL_Application_Number__c = :appNumber 
                                 AND Admission_Status__c = 'Confirmed' LIMIT 1];
        return accounts.isEmpty() ? null : accounts[0];
    }

    private static Id getProductForPayment(Integer feeType, Account student) {
        if (student.Opportunities.isEmpty()) return null;
        
        Integer currentSemester = Integer.valueOf(student.Opportunities[0].Semester__c);
        Integer nextSemester = currentSemester + 1;
        Set<String> semesters = new Set<String>();
        
        // For feeType 1 (Semester Fee), we look for next semester
        // For feeType 2 (Annual Fee), we look for next 2 semesters
        for (Integer i = nextSemester; i <= currentSemester + feeType; i++) {
            semesters.add(String.valueOf(i));
        }
        
        List<String> sortedSemesters = new List<String>(semesters);
        sortedSemesters.sort();
        Id programId = student.Program__c;

        String productQuery = 'SELECT Id, Semester__c FROM Product2 WHERE Program__c = :programId ';
        productQuery += ' AND Semester__c INCLUDES (' + formatMultiSelectValues(sortedSemesters) + ')';
        List<Product2> lstProd = Database.query(productQuery);
        if(lstProd.isEmpty()) return null;
        for (Product2 p : lstProd) {
            List<String> productSemesters = p.Semester__c.split(';');
            productSemesters.sort();
            if (String.join(productSemesters, ';') == String.join(sortedSemesters, ';')) {
                return p.Id;
            }
        }
        return null;
    }

    private static String formatMultiSelectValues(List<String> values) {
        String formattedValues = '';
        for (Integer i = 0; i < values.size(); i++) {
            if (i > 0) {
                formattedValues += ',';
            }
            formattedValues += '\'' + String.escapeSingleQuotes(values[i]) + '\'';
        }
        return formattedValues;
    }

    private static Payment__c handlePaymentRecord(VTOPWebhookRequestWrapper payload, Account student, Id productId) {
        // Check for existing payment
        List<Payment__c> existingPayments = [SELECT Id, Payment_Status__c, Opportunity__c, Amount__c, Actual_Payment_Amount__c
                                            FROM Payment__c 
                                            WHERE Transaction_ID__c = :payload.transactionId 
                                            LIMIT 1];
                                            
        if (!existingPayments.isEmpty()) {
            Payment__c payment = existingPayments[0];
            String newStatus = payload.clientStatus == 1 ? 'Payment Captured' : 'Transaction Failed';
            Integer paymentStatus = payment.Payment_Status__c == 'Payment Captured' || payment.Payment_Status__c == 'Payment Made' ? 1 : 0;
            if (paymentStatus != payload.clientStatus) {
                payment.Payment_Status__c = newStatus;
                payment.Amount__c = payload.paymentAmount;
                payment.Actual_Payment_Amount__c = payload.paymentAmount;
                payment.Payment_Gateway_Response__c = JSON.serializePretty(payload);
                update payment;
            }
            return payment;
        }
        
        // Create new opportunity if needed
        Opportunity latestOpp = student.Opportunities[0];
        Date nextSessionDate = OpportunityAndLineItemHelper.getSessionDate(
            Integer.valueOf(latestOpp.Session_Year__c), 
            latestOpp.Session_Month__c, 
            Integer.valueOf(student.Program__r.Session_Gap__c)
        );
        String currentSemester = String.valueOf(Integer.valueOf(latestOpp.Semester__c) + 1);

        String nextSessionYear = String.valueOf(nextSessionDate.year());
        String nextSessionMonth = OpportunityAndLineItemHelper.getMonthNameFromMonthKey(nextSessionDate.month());

        List<Opportunity> lstCurrentOpp = [SELECT Id FROM Opportunity WHERE AccountId = :student.Id AND Semester__c =:currentSemester AND Session_Year__c =:nextSessionYear AND Session_Month__c =:nextSessionMonth AND StageName != 'Closed Lost' LIMIT 1];
        Opportunity newOpp = null;
        if (lstCurrentOpp.size() == 0) {
            newOpp = OpportunityAndLineItemHelper.getGenerateNextOpportunity(
                currentSemester, 
                latestOpp, 
                nextSessionDate, 
                'Pending Payment', 
                true, 
                false
            );
            insert newOpp;
        }

        string strTranTrackid = student.VITOL_Application_Number__c+''+datetime.now().year()+''+datetime.now().month() +''+datetime.now().day()+''+datetime.now().hour() 
                    +''+datetime.now().minute()+''+datetime.now().millisecond() + '' + integer.valueof(Math.floor(1000 + Math.random()*9000));
        strTranTrackid = strTranTrackid.right(30);
        
        
        // Create new payment
        Payment__c payment = new Payment__c(
            Opportunity__c = lstCurrentOpp.size() > 0 ? lstCurrentOpp[0].Id : newOpp.Id,
            Account__c = student.Id,
            Email__c = student.PersonEmail,
            Payment_Status__c = payload.clientStatus == 1 ? 'Payment Captured' : 'Transaction Failed',
            Product__c = productId,
            Amount__c = payload.paymentAmount,
            Actual_Payment_Amount__c = payload.paymentAmount,
            Payment_Gateway_Name__c = 'VTOP GateWay',
            VTOP_Gateway_Name__c = payload.gateWayName,
            Merchant_Track_Id__c = strTranTrackid,
            Transaction_ID__c = payload.transactionId,
            Online_Payment_Id__c = payload.gateWayTranctionId,
            Transaction_Date__c = getTransactionDateTime(payload.transationDateTime),
            payment_Transaction_Mode__c = payload.paymentMode,
            Payment_Gateway_Response__c = JSON.serializePretty(payload),
            Online_Response_Error__c = payload.message + ' | ' + payload.responseMsg,
            Error_Code__c = payload.responseCode
        );
        
        insert payment;
        
        return payment;
    }

        /**
     * Validate that all mandatory fields are present
     * @return Error message if validation fails, null if validation passes
     */
    public static String validate(VTOPWebhookRequestWrapper payload) {
        if (String.isBlank(payload.transactionId)) return 'transactionId is missing';
        if (String.isBlank(payload.gateWayTranctionId)) return 'gateWayTranctionId is missing';
        if (String.isBlank(payload.gateWayName)) return 'gateWayName is missing';
        if (payload.transationDateTime == null) return 'transationDateTime is missing';
        if (payload.clientStatus == null) return 'clientStatus is missing';
        if (String.isBlank(payload.message)) return 'message is missing';
        if (String.isBlank(payload.responseMsg)) return 'responseMsg is missing';
        if (String.isBlank(payload.paymentMode)) return 'paymentMode is missing';
        if (String.isBlank(payload.responseCode)) return 'responseCode is missing';
        if (String.isBlank(payload.applicationConfirmationNumber)) return 'applicationConfirmationNumber is missing';
        if (payload.paymentAmount == null || payload.paymentAmount == 0) return 'paymentAmount is missing or zero';
        if (payload.feeType == null) return 'feeType is missing';
        if (payload.feePercentage == null) return 'feePercentage is missing';
        
        return null;
    }
    
    /**
     * Get the transaction date as DateTime object
     * @return DateTime representation of the transaction
     */
    public static DateTime getTransactionDateTime(Long transationDateTime) {
        return DateTime.newInstance(transationDateTime).addHours(-5).addMinutes(-30);
        // return DateTime.newInstance(transationDateTime);
    }
    

    private static void handleError(String e,String requestBody) {
        String errorDetails = 'Error: ' + e + '\n\n' +
                             'Request: \n' + requestBody;
        SendEmailHandler.sendErrorEmailToSFDCDeveloper('VTOP Webhook Error', errorDetails);
    }

    private static Response errorResponse(ApiRequestHelper.ApiRequestWrapper apiLog, String code, String message, List<ApiRequestHelper.ApiRequestWrapper> apiLogs, Boolean sendErrorMail) {
        Response error = new Response(code, message);
        apiLog.response = JSON.serializePretty(error);
        apiLog.isSuccess = false;
        apiLogs.add(apiLog);
        if (sendErrorMail) {
            handleError(message, apiLog.request + ' || ' + apiLog.response);
        }
        return error;
    }

    global class Response {
        public String responseCode;
        public String message;
        
        global Response() {}
        global Response(String code, String msg) {
            this.responseCode = code;
            this.message = msg;
        }
    }
}