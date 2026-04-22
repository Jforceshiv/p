/**
 * @description       : Batch class to verify payments via CSV upload. Checks Merchant Track IDs, 
 * Amount sums, CSV Verification flags, Opp Line Items, and updates Verification flags.
 * @group             : Payment Management
 */
public class PaymentVerificationFromCSVBatch implements Database.Batchable<List<String>>, Database.Stateful {
    
    private Integer totalRecords = 0;
    private Integer successfulRecords = 0;
    private Integer failedRecords = 0;
    private Boolean hasValidColumns = true;
    private String validationError = '';
    
    private Id recordId;
    private Integer batchSize = 200; 
    
    // Using Lists to retain duplicate CSV rows and exact formats
    private List<String> errorCsvLines = new List<String>();
    private List<String> successCsvLines = new List<String>();

    // Wrapper class to handle row-by-row data
    public class CsvRow {
        public String originalLine;
        public String merchantId;
        public Decimal amount;
        public String verificationFlag;
        public Boolean isValid;
        public String errorMessage;
    }

    @InvocableMethod(label='Verify Payments from CSV' description='Calls the Payment Verification Batch Class')
    public static void callPaymentVerificationFromCSVBatch(List<String> recordIds) {
        Id recId = (recordIds != null && !recordIds.isEmpty()) ? (Id)recordIds[0] : null;
        if(recId == null) {
            throw new IllegalArgumentException('recordId is required');
        }
        Database.executeBatch(new PaymentVerificationFromCSVBatch(recId), 1);
    }

    public PaymentVerificationFromCSVBatch(Id recId) {
        this.recordId = recId;
    }

    public Iterable<List<String>> start(Database.BatchableContext BC) {
        List<List<String>> batches = new List<List<String>>();
        List<String> allRows = new List<String>();
        
        List<ContentVersion> contentVersions = [SELECT Id, VersionData FROM ContentVersion WHERE FirstPublishLocationId = :recordId 
                                                AND FileType = 'CSV' AND IsLatest = true LIMIT 1];
        
        if(!contentVersions.isEmpty()) {
            ContentVersion cv = contentVersions[0];
            String csvContent = cv.VersionData.toString();
            csvContent = csvContent.replace('\r\n', '\n').replace('\r', '\n');
            
            List<String> lines = new List<String>();
            Integer startPos = 0;
            Integer endPos = csvContent.indexOf('\n', startPos);
            
            while(endPos != -1) {
                String line = csvContent.substring(startPos, endPos);
                lines.add(line);
                startPos = endPos + 1;
                endPos = csvContent.indexOf('\n', startPos);
            }
            if(startPos < csvContent.length()) {
                lines.add(csvContent.substring(startPos));
            }
            
            // Blank File Check
            if(lines.size() <= 1) {
                hasValidColumns = false;
                validationError = 'The uploaded CSV file is blank or contains no data rows.';
                return batches;
            }
            
            if(lines.size() > 1) {
                String headerLine = lines[0].trim();
                List<String> headerColumns = parseCSVLine(headerLine);
                
                // Strict Column Ordering Check
                if (headerColumns.size() < 3 || 
                    !headerColumns[0].trim().equalsIgnoreCase('Merchant Id') ||
                    !headerColumns[1].trim().equalsIgnoreCase('Amount') ||
                    !headerColumns[2].trim().equalsIgnoreCase('Payment Verification')) {
                    
                    hasValidColumns = false;
                    validationError = 'Invalid file format. Columns must be exactly: "Merchant Id" (Column 1), "Amount" (Column 2), "Payment Verification" (Column 3).';
                    return batches;
                }
                
                for(Integer i = 1; i < lines.size(); i++) {
                    String line = lines[i].trim();
                    if(String.isNotBlank(line)) {
                        allRows.add(line);
                    }
                }
                
                totalRecords = allRows.size();
                if(totalRecords >= 10000){
                    hasValidColumns = false;
                    validationError = 'Your file contains more than 10,000 records. Please upload a smaller file.';
                    return batches;
                }

                List<String> currentBatch = new List<String>();
                for(Integer i = 0; i < allRows.size(); i++) {
                    currentBatch.add(allRows[i]);
                    if(currentBatch.size() == batchSize || i == allRows.size() - 1) {
                        batches.add(currentBatch);
                        currentBatch = new List<String>();
                    }
                }
            }
        } else {
            hasValidColumns = false;
            validationError = 'No CSV file found attached to the record.';
        }
        return batches;
    }

    public void execute(Database.BatchableContext BC, List<List<String>> scope) {
        if(!hasValidColumns) return;

        List<CsvRow> parsedRows = new List<CsvRow>();
        Set<String> merchantIdsToQuery = new Set<String>();

        // 1. Extract Data row-by-row
        // FIXED: Added the outer loop back to iterate through the scope correctly
        for(List<String> currentBatch : scope) {
            for(String csvLine : currentBatch) {
                CsvRow rowData = new CsvRow();
                rowData.originalLine = csvLine;
                rowData.isValid = true;
                
                try {
                    List<String> values = parseCSVLine(csvLine);
                    for(Integer i = 0; i < values.size(); i++) {
                        values[i] = values[i].trim().replaceAll('^"|"$', '');
                    }

                    if (values.size() <= 0 || String.isBlank(values[0])) {
                        rowData.isValid = false;
                        rowData.errorMessage = 'Blank or missing Merchant Id';
                    } else {
                        rowData.merchantId = values[0];
                    }

                    if (values.size() <= 1 || String.isBlank(values[1])) {
                        rowData.isValid = false;
                        rowData.errorMessage = (rowData.errorMessage == null ? '' : rowData.errorMessage + '; ') + 'Blank or missing Amount';
                    } else {
                        String amountStr = values[1].replaceAll('[^0-9.]', '');
                        rowData.amount = String.isNotBlank(amountStr) ? Decimal.valueOf(amountStr) : 0.0;
                    }

                    if (values.size() <= 2 || String.isBlank(values[2])) {
                        rowData.isValid = false;
                        rowData.errorMessage = (rowData.errorMessage == null ? '' : rowData.errorMessage + '; ') + 'Blank or missing Payment Verification';
                    } else {
                        rowData.verificationFlag = values[2];
                    }

                    if (rowData.isValid) {
                        merchantIdsToQuery.add(rowData.merchantId);
                    }

                } catch(Exception e) {
                    rowData.isValid = false;
                    rowData.errorMessage = 'Error parsing row: ' + e.getMessage();
                }
                
                parsedRows.add(rowData);
            }
        }

        // 2. Query Payments & calculate sums for matching Merchant IDs
        Map<String, List<Payment__c>> merchantIdVsPaymentsMap = new Map<String, List<Payment__c>>();
        Map<String, Decimal> merchantIdVsTotalAmountMap = new Map<String, Decimal>();

        if (!merchantIdsToQuery.isEmpty()) {
            List<Payment__c> queriedPayments = [SELECT Id, Amount__c, Merchant_Track_Id__c, Opportunity__c, Payment_Verified__c 
                                                FROM Payment__c 
                                                WHERE Merchant_Track_Id__c IN :merchantIdsToQuery];
            
            for(Payment__c pay : queriedPayments) {
                String mId = pay.Merchant_Track_Id__c;
                
                if(!merchantIdVsPaymentsMap.containsKey(mId)) {
                    merchantIdVsPaymentsMap.put(mId, new List<Payment__c>());
                    merchantIdVsTotalAmountMap.put(mId, 0.0);
                }
                merchantIdVsPaymentsMap.get(mId).add(pay);
                
                Decimal currentSum = merchantIdVsTotalAmountMap.get(mId);
                Decimal payAmount = pay.Amount__c != null ? pay.Amount__c : 0.0;
                merchantIdVsTotalAmountMap.put(mId, currentSum + payAmount);
            }
        }

        // 3. Evaluate and Update Payments
        List<Payment__c> paymentsToUpdate = new List<Payment__c>();
        Set<Id> processedPaymentIds = new Set<Id>(); // CRITICAL: Prevents double-updating the same Payment record
        
        for(CsvRow row : parsedRows) {
            
            // If row failed parsing initially
            if (!row.isValid) {
                failedRecords++;
                // Exact original row + Error column
                errorCsvLines.add(row.originalLine + ',' + escapeCSV(row.errorMessage));
                continue; 
            }
            
            String mId = row.merchantId;
            
            // Check if the Merchant ID exists in Salesforce
            if(!merchantIdVsPaymentsMap.containsKey(mId)) {
                failedRecords++;
                errorCsvLines.add(row.originalLine + ',' + escapeCSV('Merchant Id not found in system'));
                continue; 
            }
            
            Decimal salesforceCalculatedSum = merchantIdVsTotalAmountMap.get(mId);
            Boolean isVerified = false;
            Boolean rowSucceeded = false;
            String errorMsg = '';
            
            // Logic: Evaluate "Yes" / "No" from CSV
            if(row.verificationFlag.equalsIgnoreCase('No')) {
                isVerified = false;
                rowSucceeded = true;
            } 
            else if (row.verificationFlag.equalsIgnoreCase('Yes')) {
                if(row.amount == salesforceCalculatedSum) {
                    isVerified = true;
                    rowSucceeded = true;
                } else {
                    isVerified = false;
                    rowSucceeded = false;
                    errorMsg = 'Amount mismatch. CSV: ' + row.amount + ' vs System: ' + salesforceCalculatedSum;
                }
            } 
            else {
                rowSucceeded = false;
                errorMsg = 'Invalid flag in CSV: ' + row.verificationFlag;
            }
            
            // Tally counts and prep file lines
            if(rowSucceeded) {
                successfulRecords++;
                // Exact original row for Success file
                successCsvLines.add(row.originalLine);
                
                for(Payment__c pay : merchantIdVsPaymentsMap.get(mId)) {
                    // This prevents duplicate updates for the same Payment record if the CSV has duplicate rows
                    if(!processedPaymentIds.contains(pay.Id)) {
                        pay.Payment_Verified__c = isVerified;
                        paymentsToUpdate.add(pay);
                        processedPaymentIds.add(pay.Id);
                    }
                }
            } else {
                failedRecords++;
                // Exact original row + Error Reason
                errorCsvLines.add(row.originalLine + ',' + escapeCSV(errorMsg));
            }
        }
        
        if(!paymentsToUpdate.isEmpty()) {
            update paymentsToUpdate;
        }
    }

    public void finish(Database.BatchableContext BC) {
        Lead_Recreation_Request__c objTracker = new Lead_Recreation_Request__c(); 
        objTracker.Id = recordId;
        
        if(!hasValidColumns) {
            objTracker.Processing_Status__c = 'Failed'; 
            objTracker.Error_Details__c = validationError; 
            objTracker.Successfully_Processed__c = 0;
            objTracker.Failed_Records__c = 0;
            objTracker.Total_Records__c = totalRecords;
        } else {
            objTracker.Processing_Status__c = 'Completed';
            objTracker.Successfully_Processed__c = successfulRecords;
            objTracker.Failed_Records__c = failedRecords;
            objTracker.Total_Records__c = totalRecords;
        }
        
        try {
            update objTracker;
            
            // File Creation Rules
            if (hasValidColumns && successfulRecords > 0) {
                
                // Create Success File: Exact 3 columns
                if(!successCsvLines.isEmpty()) {
                    createCSVAttachment(successCsvLines, 'Merchant Id,Amount,Payment Verification', 'Success_File', recordId);
                }
                
                // Create Error file ONLY if there are failed records: Exact 3 columns + Error Reason
                if (failedRecords > 0 && !errorCsvLines.isEmpty()) {
                    createCSVAttachment(errorCsvLines, 'Merchant Id,Amount,Payment Verification,Error Reason', 'Error_File', recordId);
                }
            }

        } catch(Exception e) {
            System.debug('Error updating tracking record: ' + e.getMessage());
        }
    }

    private List<String> parseCSVLine(String line) {
        List<String> result = new List<String>();
        Boolean insideQuote = false;
        String currentValue = '';
        
        for(Integer i = 0; i < line.length(); i++) {
            String currentChar = line.substring(i, i+1);
            if(currentChar == '"') {
                if(i + 1 < line.length() && line.substring(i+1, i+2) == '"') {
                    currentValue += '"';
                    i++; 
                } else {
                    insideQuote = !insideQuote;
                }
            } else if(currentChar == ',' && !insideQuote) {
                result.add(currentValue);
                currentValue = '';
            } else {
                currentValue += currentChar;
            }
        }
        result.add(currentValue);
        return result;
    }

    public static Id createCSVAttachment(List<String> dataLines, String headerRow, String fileName, Id parentRecordId) {
        if(dataLines == null || dataLines.isEmpty()) return null;
        
        List<String> csvLines = new List<String>();
        csvLines.add(headerRow);
        csvLines.addAll(dataLines);
        
        String csv = String.join(csvLines, '\n');
        ContentVersion cv = new ContentVersion();
        cv.Title = fileName;
        cv.PathOnClient = fileName + '.csv';
        cv.VersionData = Blob.valueOf(csv);
        cv.IsMajorVersion = true;
        cv.FirstPublishLocationId = parentRecordId;
        
        insert cv;
        return cv.Id;
    }

    private static String escapeCSV(String value) {
        if(value == null) return '';
        if(value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r')) {
            value = value.replace('"', '""');
            return '"' + value + '"';
        }
        return value;
    }
}