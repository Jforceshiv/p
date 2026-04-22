/**
 * @description       : Batch class to sync Opportunity/Account payment and student details with the VIT portal.
 *                       - Can be scheduled (implements Schedulable) and runs as a batch job (Database.Batchable).
 *                       - For each Opportunity it prepares a request using related Payment__c and Account fields,
 *                         calls an external VIT API, logs API request results to API_Request__c and updates Account records
 *                         with the VIT application number when successful.
 * @notes             : Uses Database.AllowsCallouts for HTTP callouts and Database.Stateful to accumulate results across batches.
 * @author            : @BK
 * @last modified on  : 02-06-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class StudentDetailsBatchVIT implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable {

    // Accumulates simple messages or record identifiers for records that failed processing in this run.
    public List<String> lstFailedRecords;
    // Collected API request log records to be inserted in finish(). Each record tracks request body, response and success flag.
    public List<API_Request__c> lstAPIRequest = new List<API_Request__c>();
    // Account records to update with the VIT application number (set after successful API response).
    public List<Account> lstAccountToUpdate = new List<Account>();

    /**
    * @description Start of the batch processing. Collects accounts that already have a failed API request
    *              (so we skip reprocessing them) and returns a QueryLocator of Opportunities to process.
    * @author @BK | 02-07-2025
    * @param bc Batchable context (not used directly)
    * @return Database.QueryLocator A locator for Opportunities to process
    **/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Find accounts that had previous failed VIT portal syncs (so we don't reprocess same account in this run)
        List<API_Request__c> lstAPIRequests = [SELECT Id,Account__c FROM API_Request__c WHERE Type_Of_Request__c='VIT' AND API_Name__c = 'VIT Portal Sync' AND Success__c = FALSE AND Account__r.VITOL_Application_Number__c = null];
        List<Id> lstAccountIds = new List<Id>();
        for (API_Request__c apiReq : lstAPIRequests) {
            lstAccountIds.add(apiReq.Account__c);
        }

        // Only consider payments that are in a final/approved state
        List<String> paymentStatus = new List<String>{'Payment Made','Payment Approved'};

        // Return a query locator selecting key fields and the related Payments child records filtered by paymentStatus.
        return Database.getQueryLocator('SELECT Id,Name,AccountId,Account.Application_Confirmation_Number__c,Account.PersonEmail,Product__r.Semester__c,Product__r.isFullFee__c,Scholarship_Discount__c,Account.Batch__r.Admission_Session_Year__c,Account.BillingCountry,'+
                'Account.PersonMobilePhone,Account.Gender__c,Account.Name,Account.Date_of_Birth__c,Program__r.Program_Name_for_VTOP__c,Account.Nationality__c,Account.Reference_Number__c,Account.Are_you_a_citizen_of_India__c,Account.Full_Name_as_per_UG_Certificate__c,'+
                '(SELECT id,Amount__c,Online_Payment_Id__c,Payment_Transaction_Mode__c,Transaction_ID__c,Payment_Type__c FROM Payments__r WHERE Payment_Status__c IN :paymentStatus AND Refund_Payment__c=null ORDER BY Transaction_Date__c ASC) '+
                'FROM Opportunity WHERE Is_Re_Registered__c=false AND Account.VITOL_Application_Number__c=null AND School_Name__c=\'VIT\' AND Account.Admission_Status__c=\'Confirmed\' AND Account.Application_Confirmation_Number__c!=null AND '+
                '(Account.Are_you_a_citizen_of_India__c = \'No\' OR Account.Is_DEB_Verified__c = TRUE) AND Account.Additional_Field_Filled_Date_Time__c != null AND AccountId NOT IN :lstAccountIds ' + System.Label.VTOP_Sync_Query);
    }

    /**
    * @description Batch execute method. Processes a batch of Opportunities:
    *              - Builds and sends a request to the VIT API for each Opportunity
    *              - Accumulates API request results for insertion, and accounts to update on success
    * @param bc Batchable context
    * @param lstOpportunities List of Opportunities passed to this chunk of execution
    **/
    public void execute(Database.BatchableContext bc, List<Opportunity> lstOpportunities) {
        for (Opportunity objOpp : lstOpportunities) {
            // Build request and call external VIT API (callExternalAPI handles request creation and HTTP callout)
            API_Request__c apiReq = callExternalAPI(objOpp);

            // If API call succeeded, extract VIT application number and prepare Account update.
            if(apiReq.Success__c) { 
                lstAccountToUpdate.add(new Account(Id = objOpp.AccountId, VITOL_Application_Number__c = getViolApplicationNumber(apiReq.Response__c)));
            }

            // Keep the API request log (success or failure) to insert later in finish()
            lstAPIRequest.add(apiReq);
        }
    }

    /**
    * @description Finish method invoked after all batch chunks complete.
    *              - Inserts API_Request__c log records collected during execution
    *              - Updates Account records with extracted VIT application numbers (if any)
    *              - Chains a follow-up batch to sync students on the fresher portal when applicable
    * @param bc Batchable context
    **/
    public void finish(Database.BatchableContext bc) {
        if (!lstAPIRequest.isEmpty()) {
            // Persist collected API request logs in a single DML operation.
            insert lstAPIRequest;
            
            if(!lstAccountToUpdate.isEmpty()) {
                // Update the Account records (partial success allowed, so use Database.update with allOrNone=false)
                List<Database.SaveResult> results = Database.update(lstAccountToUpdate, false);
                for (Database.SaveResult result : results) {
                    if (!result.isSuccess()){
                        for (Database.Error err : result.getErrors()){
                            // Log individual update errors for debugging/monitoring purposes.
                            System.debug('Error: '+ err.getStatusCode() + ' ' + err.getMessage());
                        }
                    }
                }

                // Chain next batch only in non-test context to avoid interfering with unit tests.
                if(!Test.isRunningTest() && System.Label.Environment == 'Production') {
                    Database.executeBatch(new SyncStudentsOnFresherPortalVITBatch(), 75);
                }
                
            }
        }
        System.debug('Batch Job Completed!');
    }

    /**
    * @description Determines the payment type code used by the external system based on product semesters and full-fee flag.
    * @param optedProductSemesters Semicolon-separated semester string from Product__r.Semester__c
n    * @param isFullFee True when the product is a full-fee program
    * @return Integer Payment type code (3=Full Fee, 0=Yearly/Annual, 1=Semester)
    **/
    private Integer getPaymentType(String optedProductSemesters, Boolean isFullFee) {
        // If product is marked as full-fee, return full fee code.
        if(isFullFee) {
            return 3; // Full Fee
        }
        // If semesters string contains a separator it indicates a yearly/annual selection.
        if (optedProductSemesters.contains(';')) {
            return 0; // Yearly/Annual Fee
        } 
        // Default to semester fee
        return 1; // Semester Fee
    }

    /**
    * @description Converts a decimal scholarship fraction to a percentage expected by the external API.
    *              Example: 0.15 becomes 15.0
    * @param optedScholloarship Scholarship as decimal fraction (e.g., 0.15)
    * @return Decimal Scholarship percentage (e.g., 15) or 0 if none
    **/
    private Decimal getPromotion(Decimal optedScholloarship) {
        if (optedScholloarship > 0) {
            optedScholloarship = optedScholloarship == 0.11 ? 0.10 : optedScholloarship;
            return optedScholloarship * 100;
        } 
        return 0;
    }

    /**
    * @description Formats a Date into 'YYYY-MM-DD' expected by the external system. Pads month/day with leading zeros when needed.
    * @param dateField Date to format (must not be null)
    * @return String formatted date in 'YYYY-MM-DD'
    **/
    private static String getDateInRequiredFormat(Date dateField) {
        // Month and day padded to two digits to satisfy external API format requirements
        String month = dateField.month() < 10 ? '0' + String.valueOf(dateField.month()) : String.valueOf(dateField.month());
        String day = dateField.day() < 10 ? '0' + String.valueOf(dateField.day()) : String.valueOf(dateField.day());
    
        return dateField.year() + '-' + month + '-' + day;
    }

    /**
    * @description Safe helper to return upper-case string. Returns input unchanged when null/blank.
    * @param str Input string
    * @return String upper-cased value or original if null/blank
    **/
    private String getUpperCase(String str) {
        if (str == null || String.isBlank(str)) {
            return str;
        }
        return str.toUpperCase();
    }

    /**
    * @description Extracts the 'vitolApplicationNumber' field from a JSON response. Returns null if missing or on error.
    * @param jsonReponse Raw JSON string from the external API
    * @return String VIT application number or null
    **/
    private String getViolApplicationNumber(String jsonReponse) {
        try {
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(jsonReponse);
            if (responseMap.containsKey('vitolApplicationNumber')) {
                return String.valueOf(responseMap.get('vitolApplicationNumber'));
            } 
        } catch (Exception error) {
            // Log parsing error but do not throw to avoid breaking batch processing
            System.debug('Error on applicant Number conversion =>' + error.getMessage());
        }
        return null;
    }

    /**
    * @description Extracts and classifies payments from the related Payments__r child list.
    *              - Identifies application fee, tuition fee and advance tuition fee payments.
    *              - Sets feePaymentMode: 1=single payment, 2=advance tuition present, 3=both with same online transaction id
    * @param payments Child Payment__c records from Opportunity.Payments__r
    * @return PaymentParts structured container with selected payments and mode
    **/
    private PaymentParts extractPayments(List<Payment__c> payments) {
        PaymentParts parts = new PaymentParts();
        // Default to single payment mode
        parts.feePaymentMode = 1;
        for (Payment__c payment : payments) {
            if(parts.appPayment == null && payment.Payment_Type__c == 'Application Fee') {
                // Capture the first application fee encountered
                parts.appPayment = payment;
            } else if(payment.Payment_Type__c == 'Tuition Fee') {
                // Distinguish advance tuition (fixed amount 10000) from regular tuition payment
                
                if(payment.Amount__c == 10000) {
                    parts.advanceTutionPayment = payment;
                    parts.feePaymentMode = 2; // Indicate advance payment exists
                } else {
                    parts.tutionPayment = payment;
                }
            }
        }
        
        // If both advance and application payments exist and they share the same online payment id,
        // mark feePaymentMode=3 to indicate a combined transaction
        
        if(parts.advanceTutionPayment != null && parts.appPayment != null && 
           parts.appPayment.Online_Payment_Id__c == parts.advanceTutionPayment.Online_Payment_Id__c) {
            parts.feePaymentMode = 3;
        }
        
        return parts;
    }

    /**
    * @description Builds the x-www-form-urlencoded request body expected by the VIT API using Opportunity and PaymentParts.
    *              - Converts scholarship to percentage, maps payment transaction IDs, identifies NEFT payments, and assembles parameters.
    * @param objOpp Opportunity containing Account, Product and related fields
    * @param parts Categorized payments extracted by extractPayments()
    * @return String URL-encoded body for the POST request
    **/
    private String buildRequestBody(Opportunity objOpp, PaymentParts parts) {
        // Convert scholarship fraction to percentage (e.g., 0.15 -> 15)
        Decimal discountPercentage = getPromotion(objOpp.Scholarship_Discount__c);

        // Initialize tuition related variables with default fallbacks
        String tutAdvanceFeeVitolTxnId = '0';
        String tutAdvanceFeeTxnAmount = '0';
        String tutFeeVitolTxnId = '0';
        String tutFeeTxnAmount = '0';
        String tutFeeUTRNumber = 'NA';
        String tutFeePaymentMode = '1';
        Boolean isNEFT = false;

        // If an advance tuition payment exists, extract its transaction id and amount
        if (parts.advanceTutionPayment != null) {
            tutAdvanceFeeVitolTxnId = String.valueOf(parts.advanceTutionPayment.Transaction_ID__c);
            tutAdvanceFeeTxnAmount = getFormatedDecimal(parts.advanceTutionPayment.Amount__c);
        }

        // If a regular tuition payment exists, detect NEFT vs other methods and set fields accordingly
        if(parts.tutionPayment != null) {
            isNEFT = parts.tutionPayment.Payment_Transaction_Mode__c != null && parts.tutionPayment.Payment_Transaction_Mode__c.startsWith('NEFT');
            tutFeeVitolTxnId = isNEFT ? '0' : parts.tutionPayment.Transaction_ID__c;
            tutFeeTxnAmount = getFormatedDecimal(parts.tutionPayment.Amount__c);
            tutFeeUTRNumber = isNEFT ? parts.tutionPayment.Transaction_ID__c : 'NA';
            tutFeePaymentMode = isNEFT ? '2' : '1';
        }

        // Example debug of Decimal formatting (kept for future reference)
        Decimal val = 123.00;
        String formatted = val.stripTrailingZeros().toPlainString();
        System.debug(formatted); // "123"

        // Build the final request string with required parameters. Note: values are concatenated as plain strings here.
        return 'admissionYear=2025'+
            '&admissionBatch=2'+
            '&programme='+ objOpp.Program__r.Program_Name_for_VTOP__c+
            '&emeritusStudentRefNo='+ objOpp.Account.Reference_Number__c+
            '&studentName='+ objOpp.Account.Full_Name_as_per_UG_Certificate__c+
            '&studentDob='+ getDateInRequiredFormat(objOpp.Account.Date_of_Birth__c)+
            '&studentGender='+ getUpperCase(objOpp.Account.Gender__c)+
            '&studentEMail='+objOpp.Account.PersonEmail+
            '&studentMobileNo='+objOpp.Account.PersonMobilePhone+
            '&studentNationality='+ getNationality(objOpp) +
            '&appFeeVitolTxnId='+parts.appPayment.Transaction_ID__c+
            '&appFeeTxnAmount='+ getFormatedDecimal(parts.appPayment.Amount__c) +
            '&tutFeeTerm='+getPaymentType(objOpp.Product__r.Semester__c, objOpp.Product__r.isFullFee__c)+
            '&feeDeductionType='+ feeDeductionType(discountPercentage) +
            '&tutFeePercentage='+ getFormatedDecimal(discountPercentage) +
            '&feePaymentMode='+ String.valueOf(parts.feePaymentMode) +
            '&tutFeeVitolTxnId='+tutFeeVitolTxnId+
            '&tutFeeTxnAmount='+ tutFeeTxnAmount +
            '&tutAdvanceFeeVitolTxnId=' + tutAdvanceFeeVitolTxnId +
            '&tutAdvanceFeeTxnAmount=' + tutAdvanceFeeTxnAmount +
            '&tutFeePaymentMode=' + tutFeePaymentMode +
            '&tutFeeUTRNumber=' + tutFeeUTRNumber;
    }

    private String feeDeductionType(Decimal discountPercentage) {
        if (discountPercentage == 0) {
            return '0';
        } else if (discountPercentage == 15 || discountPercentage == 8.5) {
            return '2';
        } else {
            return '1';
        }
    }

    /**
    * @description Maps internal nationality/citizenship fields to the values expected by the external API.
    *              - 'Others' -> 'FOREIGN'
    *              - Indian citizen living abroad -> 'NRI'
    *              - Otherwise return the upper-case nationality value
    * @param objOpp Opportunity containing Account fields used for mapping
    * @return String mapped nationality value
    **/
    private String getNationality(Opportunity objOpp) {
        if(objOpp.Account.Nationality__c == 'Others') {
            return 'FOREIGN';
        }
        if(objOpp.Account.Are_you_a_citizen_of_India__c == 'Yes' && objOpp.Account.BillingCountry != 'India') {
            return 'NRI';
        }
        return getUpperCase(objOpp.Account.Nationality__c);
    }

    /**
    * @description Safely formats a Decimal to a string without trailing zeros (e.g., 123.00 -> "123").
    *              Returns '0' on any formatting error.
    * @param value Decimal to format
    * @return String formatted decimal
    **/
    private String getFormatedDecimal(Decimal value) {
        try {
            return value.stripTrailingZeros().toPlainString();
        } catch (Exception e) {
            System.debug('Error formatting decimal: ' + e.getMessage());
            return '0';
        }
    }

    /**
    * @description Creates the request body for an Opportunity by first extracting payments and validating required payments.
    *              Returns null when required payments are missing or on error.
    * @param objOpp Opportunity to prepare request for
    * @return String request body or null when missing data
    **/
    private String createRequest(Opportunity objOpp) {
        try {
            PaymentParts parts = extractPayments(objOpp.Payments__r);
            // Ensure both application fee and tuition payment exist before building request
            if (parts.appPayment == null || parts.tutionPayment == null) {
                System.debug('Application or Tuition payment not found for Opportunity: ' + objOpp.Id);
                return null;
            }
            return buildRequestBody(objOpp, parts);
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        return null;
    }

    /**
    * @description Builds and sends the HTTP POST request to the external VIT API and prepares an API_Request__c log record.
    *              - Handles payload creation, sets headers and endpoint, and parses the JSON response for status.
    *              - Any errors are caught and returned on the API_Request__c.Response__c field instead of throwing.
    * @param objOpp Opportunity used to create the request
    * @return API_Request__c Populated log record indicating success/failure and response text
    **/
    private API_Request__c callExternalAPI(Opportunity objOpp) {
        String requestBody = createRequest(objOpp);
        API_Request__c apiReq = new API_Request__c();
        if (String.isBlank(requestBody)) {
            // If we cannot build a valid request body (e.g., missing payments), we mark the request as failed locally
            System.debug('Failed to create request body for Opportunity: ' + objOpp.Id);
            apiReq.Success__c = false;
            apiReq.Response__c = 'Failed to create request body';
            apiReq.Type_of_Request__c= 'VIT';
            apiReq.API_Name__c='VIT Portal Sync';
            apiReq.Account__c = objOpp.AccountId;
            return apiReq;
        }

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        
        // API Endpoint (configured as a named callout in org) and request setup
        request.setEndpoint('callout:VTOPGateway/onlinestudent/emeritus/registerApplicationAndAdmission'); // API path
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        request.setBody(requestBody);
        apiReq.Request__c = requestBody;

        try {
            HttpResponse response = http.send(request);
            String resBody = response.getBody();
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(resBody);
            // Consider 200 + status==SUCCESS as success; otherwise treat as failure and capture details
            if (response.getStatusCode() == 200 && responseMap.containsKey('status') && (String)responseMap.get('status') == 'SUCCESS') {
                System.debug('Success: ' + responseMap);
                apiReq.Success__c = true;
            } else {
                System.debug('Error: ' + response.getStatusCode() + ' - ' + responseMap);
                apiReq.Success__c = false;
            }
            apiReq.Response__c = resBody;
        } catch (Exception e) {
            // Capture exceptions in the response field for later troubleshooting
            System.debug('Exception: ' + e.getMessage());
            apiReq.Success__c = false;
            apiReq.Response__c = e.getMessage();
        }
        apiReq.Type_of_Request__c= 'VIT';
        apiReq.API_Name__c='VIT Portal Sync';
        apiReq.Account__c = objOpp.AccountId;
        return apiReq;
    }

    /**
     * Simple container used to group/expose selected Payment__c records and a payment mode flag.
     * - appPayment: Application Fee payment record
     * - tutionPayment: Primary Tuition payment record
     * - advanceTutionPayment: Advance tuition payment (if present)
     * - feePaymentMode: Mode code computed by extractPayments()
     */
    private class PaymentParts {
        // Application fee payment (first Application Fee found)
        public Payment__c appPayment;
        // Regular tuition payment
        public Payment__c tutionPayment;
        // Advance tuition payment if present (special handling)
        public Payment__c advanceTutionPayment;
        // Integer mode flag describing fee payment combination (1/2/3)
        public Integer feePaymentMode;
    }

    /**
     * Schedulable entry point invoked by the Salesforce scheduler when a CRON job triggers.
     * It starts the batch run and sets the batch size to 75.
     * @param sc SchedulableContext provided by the platform (unused in implementation)
     */
    public void execute(SchedulableContext sc) {
        // Launch the batch job asynchronously to process Opportunities in manageable chunks.
        Database.executeBatch(new StudentDetailsBatchVIT(), 75);
    }
}