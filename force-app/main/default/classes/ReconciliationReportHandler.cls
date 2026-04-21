/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 01-20-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class ReconciliationReportHandler {
    
    @AuraEnabled
    public static List<DataWrapper> getReconciliationReport(String searchFilter) {

        RequestWrapper objWrapper = (RequestWrapper) JSON.deserialize(searchFilter, RequestWrapper.class);

        // Execute the dynamic query
        List<Account> lstAccounts = getAccounts(objWrapper);

        if(lstAccounts.isEmpty()) {
            return new List<DataWrapper>();
        }

        Set<Id> lstAccountId = new Set<Id>();
        for (Account account : lstAccounts) {
            lstAccountId.add(account.Id);
        }

        // To get Leads against Account
        Map<Id,Lead> mapOfIdVsLeads = getLeads(lstAccountId);
        
        // To get Products against Program
        List<PricebookEntry> lstProducts = getProducts();

        List<DataWrapper> reconciliationReportList = new List<DataWrapper>();
        for (Account objAccount : lstAccounts) {
            System.debug('objAccount==>'+objAccount);
            List<Opportunity> lstOpportunities = objAccount.Opportunities;
            System.debug('lstOpportunities==>'+lstOpportunities);
            String productId = objAccount.School__r.Name == 'UMASS' && !lstOpportunities.isEmpty() ? lstOpportunities[0].Product__c : null;
            String productType = String.isNotBlank(productId) ? lstOpportunities[0].Product__r.Product_Name__c : 'Full Program Fee';
            String PricingType = String.isNotBlank(productId)? lstOpportunities[0].Product__r.Pricing_Type__c : '';
            DataWrapper re = new DataWrapper();
            re.grossCollections = re.admissionFees = re.vtopCollection = re.loanCollection = re.otherCollection = re.bankReceiptsCollection = re.razorPayCollection = re.discountAmount = re.grossSubventionAmount = re.tax = re.feeChange =
            re.refundAmount = re.sem1Collection = re.sem2Collection = re.sem3Collection = re.sem4Collection = re.netCollections = re.esplRevenue = re.esplCost = re.manualAdjustments = re.spShareProcessed = re.spShareDisbursed=  0;
            re.id = objAccount.Id;
            re.name = objAccount.Name;
            re.batchName = objAccount.Batch__r.Name;
            re.nameAsPerUGC = objAccount.Full_Name_as_per_UG_Certificate__c;
            re.email = objAccount.PersonEmail;
            re.state = objAccount.BillingState;
            re.country = objAccount.BillingCountry;
            re.serviceProvider = objAccount.Service_Provider__r.Name;
            re.school = objAccount.School__r.Name;
            re.program = objAccount.Program__r.Name;
            re.spoNumber = objAccount.Service_Provider__r.Service_Provider_Onboarding__r.Name;
            re.batchId = objAccount.BatchOption__r.Emeritus_Salesforce_Batch_ID__c; 
            re.referenceNo = objAccount.Reference_Number__c;
            re.spGSTType = objAccount.Service_Provider__r.GST_Type__c;
            re.startDate = objAccount.Batch__r.Start_Date__c;
            re.endDate = objAccount.Batch__r.End_Date__c;
            if(mapOfIdVsLeads.containsKey(objAccount.Id)) {
                re.createdDate = mapOfIdVsLeads.get(objAccount.Id).CreatedDate.date();
            }
            re.accCreatedDate = objAccount.CreatedDate.date();
            re.vitRegistrationNumber = objAccount.VIT_Registration_Number__c;
            re.admissionConfirmationDate = objAccount.Admission_Confirmation_Date__c;
            re.admissionStatus = objAccount.Admission_Status__c;
            re.applicationConfirmationNumber = objAccount.Application_Confirmation_Number__c;
            re.currencyFormat = 'INR';
            re.discountCode = '';
            re.discountCode = re.school == 'VIT' ? objAccount.Scholarship_Application__r.Scholarship_Name__c : PricingType == 'With GST & Fee Waiver' ? 'Fee Waiver': '';
            Decimal listPrice = getListPrice(objAccount.Program__c,objAccount.Batch__r.Price_Book__c, productId, lstProducts);
            re.listPrice = re.school == 'VIT' ? listPrice : PricingType == 'With GST & Fee Waiver' ? (listPrice / (1 + 0.18)) + 28000 : PricingType == 'With GST' ? listPrice / (1 + 0.18) : listPrice;
            re.discountAmount = re.school == 'VIT'? !lstOpportunities.isEmpty() && lstOpportunities[0].Loan_Detail__r.Loan_Amount__c != null ? getDiscountAmount(objAccount.Scholarship_Application__r.Program_Scholarship__r.Discount__c,listPrice,lstOpportunities[0].Loan_Detail__r.Loan_Amount__c,re.discountCode) : 
                                                    getDiscountAmount(objAccount.Scholarship_Application__r.Program_Scholarship__r.Discount__c,listPrice,null,re.discountCode) : PricingType == 'With GST & Fee Waiver' ? 28000 : 0 ;
            re.grossSubventionAmount = !lstOpportunities.isEmpty() && lstOpportunities[0].Subvention_Amount__c != null ? lstOpportunities[0].Subvention_Amount__c : 0;
            re.netSubventionAmount = re.grossSubventionAmount == 0 ? 0 : re.grossSubventionAmount / (1+0.18);
            re.netPayable = re.listPrice - re.discountAmount - re.manualAdjustments;    
            re.gst = re.school == 'VIT' ? 0 :( re.netPayable * 0.18).round();
            re.grossPayable = re.netPayable + re.gst;
            Decimal refundPercentage = 0;
            for(Refund_Payment__c objRefundPayments : objAccount.Refund_Payments__r) {
                re.refundAmount += objRefundPayments.Refunded_Amount__c == null ? 0 : objRefundPayments.Refunded_Amount__c;
                refundPercentage += objRefundPayments.Refund_Percentage__c == null ? 0 : objRefundPayments.Refund_Percentage__c;
            }
            re.refundPercentage = refundPercentage.format() + '%';
            re.netCollectionInUSD = 0;
            for (Payment__c objPayment : objAccount.Payments__r) {
                Decimal amount = objPayment.Amount__c;
                re.netCollectionInUSD += objPayment.Amount_in_USD__c == null ? 0 : objPayment.Amount_in_USD__c;
                if (objPayment.Payment_Type__c == 'Application Fee') {
                    re.admissionFees += amount;
                } else {
                    re.grossCollections += amount;
                    
                    if (re.school == 'VIT' || re.school == 'UMASS') {
                        switch on objPayment.Opportunity__r.Semester__c {
                            when '1'{ re.sem1Collection += (re.school == 'UMass') ? (amount / (1 + 0.18)).round() : amount;
                                        re.sem1PaymentDate = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ;}   
                            when '2' { re.sem2Collection += (re.school == 'UMass') ? (amount / (1 + 0.18)).round() : amount; 
                                        re.sem2PaymentDate = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ; }
                            when '3' { re.sem3Collection += (re.school == 'UMass') ? (amount / (1 + 0.18)).round() : amount;
                                        re.sem3PaymentDate = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ; }
                            when '4' { re.sem4Collection += (re.school == 'UMass') ? (amount / (1 + 0.18)).round() : amount; 
                                        re.sem4PaymentDate = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ;}
                        }
                    }
                }
    
                if (String.isNotBlank(objPayment.Payment_Gateway_Name__c)) {
                    if (objPayment.Payment_Gateway_Name__c.contains('VTOP')) {
                        re.vtopCollection += amount;
                    } else if (objPayment.Payment_Gateway_Name__c.contains('Razorpay')) {
                        re.razorPayCollection += amount;
                        System.debug('objPayment.Tax__c: ' + objPayment.Tax__c  );
                        re.tax += objPayment.Tax__c == null ? 0 : objPayment.Tax__c;
                        re.feeChange += objPayment.Fee_Charges__c == null ? 0 : objPayment.Fee_Charges__c;
                    }
                } else if (objPayment.Payment_Transaction_Mode__c == 'NEFT - Propelld') {
                    re.loanCollection += amount;
                } else {
                    re.otherCollection += amount;
                }
                

            }

            for(SP_Payment_Transaction__c objSPPaymentTransaction : objAccount.SP_Payment_Transactions__r) {
                String txnType = objSPPaymentTransaction.Transaction_Type__c != null ? objSPPaymentTransaction.Transaction_Type__c.trim() : '';
                if (txnType == 'Admission Commission - Credit') {
                    re.spShareProcessed = objSPPaymentTransaction.Actual_Amount__c == null ? 0 : objSPPaymentTransaction.Actual_Amount__c;
                    if (objSPPaymentTransaction.Share_Processed__c) {
                        re.spShareDisbursed += objSPPaymentTransaction.Amount__c == null ? 0 : objSPPaymentTransaction.Amount__c;
                    }
                } else if (txnType == 'Adjustment - Debit' && objSPPaymentTransaction.Share_Processed__c) {
                    re.spShareDisbursed -= objSPPaymentTransaction.Amount__c == null ? 0 : objSPPaymentTransaction.Amount__c;
                }
            }
            
            re.netCollections = (re.school == 'UMass') ? (re.grossCollections / (1 + 0.18)).round() : re.grossCollections.round();
            re.balance = (re.admissionStatus == 'Confirmed' || re.admissionStatus == 'Application in Progress') ? (re.school == 'UMass') ? re.grossPayable - re.grossCollections - re.grossSubventionAmount : re.grossPayable - re.grossCollections : 0;
            re.paymentStatus = re.balance > 0 ? 'Partially Paid' : 'Full Paid';
            // re.spShareProcessed = getSpShares(re.school,re.netCollections);
            re.spSharePending = getSpShares(re.school,re.netPayable);
            re.esplCost = getESPLCost(re.school,re.admissionStatus,re.spGSTType,re.netPayable,re.netCollections,re.refundAmount,re.netSubventionAmount);
            re.esplRevenue = getESPLRevenue(re.school,re.admissionStatus,re.admissionFees,re.netPayable,re.netCollections,re.refundAmount,re.netSubventionAmount);
            re.refundAmount = re.refundAmount == 0 ? 0 : re.refundAmount * -1;
            re.discountAmount = re.discountAmount == 0 ? 0 : re.discountAmount * -1 ;
            re.netSubventionAmount = re.netSubventionAmount == 0 ? 0 : re.netSubventionAmount * -1; 
            re.grossSubventionAmount = re.grossSubventionAmount == 0 ? 0 : re.grossSubventionAmount * -1; 
            reconciliationReportList.add(re);
        }
        return reconciliationReportList;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 01-06-2026 
    * @param lstAccounts 
    * @return List<Reconciliation_Data__c> 
    **/
    public static List<Reconciliation_Data__c> getReconciliationData(List<Account> lstAccounts) {
        if(lstAccounts.isEmpty()) {
            return new List<Reconciliation_Data__c>();
        }
        System.debug('getReconciliationData lstAccounts Size ==>'+lstAccounts.size());
        List<Reconciliation_Data__c> lstReconciliationData = new List<Reconciliation_Data__c>();
        try{
            Set<Id> lstAccountId = new Set<Id>();
            for(Account acc : lstAccounts) {
                lstAccountId.add(acc.Id);
            }

            // To get Leads against Account
            Map<Id,Lead> mapOfIdVsLeads = getLeads(lstAccountId);

            // To get Products against Program
            List<PricebookEntry> lstProducts = getProducts();

            for(Account objAccount : lstAccounts) {
                Reconciliation_Data__c recData = new Reconciliation_Data__c();
                recData.Account__c = objAccount.Id;
                recData.Account_Id__c = objAccount.Id;
                List<Opportunity> lstOpportunities = objAccount.Opportunities;
                String productId = objAccount.School__r.Name == 'UMASS' && !lstOpportunities.isEmpty() ? lstOpportunities[0].Product__c : null;
                String productType = String.isNotBlank(productId) ? lstOpportunities[0].Product__r.Product_Name__c : 'Full Program Fee';
                String pricingType = String.isNotBlank(productId)? lstOpportunities[0].Product__r.Pricing_Type__c : '';
                String schoolName = objAccount.School__r.Name;
                recData.Net_Collection_in_USD__c = recData.Admission_Fees_Application_Fee__c = recData.Gross_Collections__c =  recData.Sem1_Collection__c = recData.Sem2_Collection__c = 
                recData.Gross_Subvention_Amount__c = recData.Refund_Amount__c = recData.Refund_Percentage__c = recData.SP_Share_Disbursed__c = recData.SP_Share_on_collection__c =
                recData.Sem3_Collection__c = recData.Sem4_Collection__c = recData.VTOP_Collection__c = recData.Loan_Collection__c = recData.Other_Collection__c = recData.Razorpay_Collection__c = recData.Tax_RazorPay__c = recData.Fee_Changes_Razorpay__c = 0;
                if(mapOfIdVsLeads.containsKey(objAccount.Id)) {
                    recData.Lead_Create_Date__c = mapOfIdVsLeads.get(objAccount.Id).CreatedDate.date();
                }
                Decimal listPrice = getListPrice(objAccount.Program__c,objAccount.Batch__r.Price_Book__c, productId, lstProducts);
                recData.List_Price_Full_Fee__c = objAccount.School__r.Name == 'UMASS' ? PricingType == 'With GST & Fee Waiver' ? (listPrice / (1 + 0.18)) + 28000 : PricingType == 'With GST' ? listPrice / (1 + 0.18) : listPrice : listPrice;
                recData.Currency_Format_Type__c = 'INR';
                recData.Discount_Type__c = schoolName == 'UMASS' || schoolName == 'UMass' ? PricingType == 'With GST & Fee Waiver' ? 'Fee Waiver': '' : objAccount.Scholarship_Application__r.Scholarship_Name__c ;
                recData.Discount_Amount__c = schoolName == 'UMASS' || schoolName == 'UMass' ? PricingType == 'With GST & Fee Waiver' ? 28000 : 0 : !lstOpportunities.isEmpty() && lstOpportunities[0].Loan_Detail__r.Loan_Amount__c != null ? 
                                            getDiscountAmount(objAccount.Scholarship_Application__r.Program_Scholarship__r.Discount__c,recData.List_Price_Full_Fee__c,lstOpportunities[0].Loan_Detail__r.Loan_Amount__c,recData.Discount_Type__c) : 
                                            getDiscountAmount(objAccount.Scholarship_Application__r.Program_Scholarship__r.Discount__c,recData.List_Price_Full_Fee__c,null,recData.Discount_Type__c);
                recData.Gross_Subvention_Amount__c = !lstOpportunities.isEmpty() && lstOpportunities[0].Subvention_Amount__c != null ? lstOpportunities[0].Subvention_Amount__c : 0;

                // Calculating Refund Amount and Percentage
                for(Refund_Payment__c objRefundPayments : objAccount.Refund_Payments__r) {
                    recData.Refund_Amount__c += objRefundPayments.Refunded_Amount__c == null ? 0 : objRefundPayments.Refunded_Amount__c;
                    recData.Refund_Percentage__c += objRefundPayments.Refund_Percentage__c == null ? 0 : objRefundPayments.Refund_Percentage__c;
                }
                
                // Calculating Payments
                for (Payment__c objPayment : objAccount.Payments__r) {
                    Decimal amount = objPayment.Amount__c;
                    recData.Net_Collection_in_USD__c += objPayment.Amount_in_USD__c == null ? 0 : objPayment.Amount_in_USD__c;
                    if (objPayment.Payment_Type__c == 'Application Fee') {
                        recData.Admission_Fees_Application_Fee__c += amount;
                    } else {
                        recData.Gross_Collections__c += amount;
                        
                        if (schoolName == 'VIT' || schoolName == 'UMASS' || schoolName == 'UMass') {
                            switch on objPayment.Opportunity__r.Semester__c {
                                when '1'{ recData.Sem1_Collection__c += (schoolName == 'UMass') ? (amount / (1 + 0.18)).round() : amount;
                                            recData.Sem1_Date__c = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ;}   
                                when '2' { recData.Sem2_Collection__c += (schoolName == 'UMass') ? (amount / (1 + 0.18)).round() : amount; 
                                            recData.Sem2_Date__c = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ; }
                                when '3' { recData.Sem3_Collection__c += (schoolName == 'UMass') ? (amount / (1 + 0.18)).round() : amount;
                                            recData.Sem3_Date__c = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ; }
                                when '4' { recData.Sem4_Collection__c += (schoolName == 'UMass') ? (amount / (1 + 0.18)).round() : amount; 
                                            recData.Sem4_Date__c = objPayment.Transaction_Date__c != null ? (objPayment.Transaction_Date__c).date() : null ;}
                            }
                        }
                    }
        
                    if (String.isNotBlank(objPayment.Payment_Gateway_Name__c)) {
                        if (objPayment.Payment_Gateway_Name__c.contains('VTOP')) {
                            recData.VTOP_Collection__c += amount;
                        } else if (objPayment.Payment_Gateway_Name__c.contains('Razorpay')) {
                            recData.Razorpay_Collection__c += amount;
                            // System.debug('objPayment.Tax__c: ' + objPayment.Tax__c  );
                            recData.Tax_RazorPay__c += objPayment.Tax__c == null ? 0 : objPayment.Tax__c;
                            recData.Fee_Changes_Razorpay__c += objPayment.Fee_Charges__c == null ? 0 : objPayment.Fee_Charges__c;
                        }
                    } else if (objPayment.Payment_Transaction_Mode__c == 'NEFT - Propelld') {
                        recData.Loan_Collection__c += amount;
                    } else {
                        recData.Other_Collection__c += amount;
                    }
                }
                // Calculating SP Payment Transactions
                for(SP_Payment_Transaction__c objSPPaymentTransaction : objAccount.SP_Payment_Transactions__r) {
                    String txnType = objSPPaymentTransaction.Transaction_Type__c != null ? objSPPaymentTransaction.Transaction_Type__c.trim() : '';
                    if (txnType == 'Admission Commission - Credit') {
                        recData.SP_Share_on_collection__c = objSPPaymentTransaction.Actual_Amount__c == null ? 0 : objSPPaymentTransaction.Actual_Amount__c;
                        if (objSPPaymentTransaction.Share_Processed__c) {
                            recData.SP_Share_Disbursed__c += objSPPaymentTransaction.Amount__c == null ? 0 : objSPPaymentTransaction.Amount__c;
                        }
                    } else if (txnType == 'Adjustment - Debit' && objSPPaymentTransaction.Share_Processed__c) {
                        recData.SP_Share_Disbursed__c -= objSPPaymentTransaction.Amount__c == null ? 0 : objSPPaymentTransaction.Amount__c;
                    }
                }

                recData.Discount_Amount__c = recData.Discount_Amount__c == 0 ? 0 : recData.Discount_Amount__c * -1 ;
                recData.Gross_Subvention_Amount__c = recData.Gross_Subvention_Amount__c == 0 ? 0 : recData.Gross_Subvention_Amount__c * -1;
                recData.Refund_Amount__c = recData.Refund_Amount__c == 0 ? 0 : recData.Refund_Amount__c * -1;

                lstReconciliationData.add(recData);
            }
        } catch (Exception error) {
            System.debug('Error in getReconciliationData : '+error.getMessage());
        }
        return lstReconciliationData;
    }

    @InvocableMethod(label='Update Reconciliation Data' description='Update Reconciliation Data')
    public static List<Boolean> updateReconciliationData(List<Id> lstIds) {
        List<Reconciliation_Data__c> lstReconciliationData = [ SELECT Id,Account__r.Id FROM Reconciliation_Data__c WHERE Id IN :lstIds ];

        if(lstReconciliationData.isEmpty()) {
            return new List<Boolean>{false};
        }
        try{
            Map<Id,Id> mapOfAccountIdVsRecDataId = new Map<Id,Id>();
            for(Reconciliation_Data__c recData : lstReconciliationData) {
                mapOfAccountIdVsRecDataId.put(recData.Account__r.Id,recData.Id);
            }
            
            List<Account> lstAccounts = [SELECT Id,School__r.Name,Batch__r.Price_Book__c,Program__c,Scholarship_Application__r.Program_Scholarship__r.Discount__c,Scholarship_Application__r.Scholarship_Name__c,
                                        (SELECT id,Product__c,Product__r.isFullFee__c,Product__r.Product_Name__c,Subvention_Amount__c,Loan_Detail__r.Loan_Amount__c,Product__r.Pricing_Type__c FROM Opportunities WHERE Is_Re_Registered__c=false AND Product__r.isFullFee__c=true),
                                        (SELECT id, Payment_Type__c, Amount__c,	Opportunity__r.Semester__c,Payment_Gateway_Name__c,Payment_Transaction_Mode__c,Amount_in_USD__c,Transaction_Date__c,Tax__c,Fee_Charges__c FROM Payments__r WHERE Payment_Status__c IN ('Payment Made','Payment Approved')),
                                        (SELECT id,Refunded_Amount__c,Refund_Percentage__c,Type_of_Refund__c FROM Refund_Payments__r WHERE Refund_Status__c = 'Payment Refunded' ),
                                        (SELECT id,Share_Processed__c,Transaction_Type__c,Amount__c,Actual_Amount__c FROM SP_Payment_Transactions__r)
                                        FROM Account WHERE IsPersonAccount=true AND Service_Provider__r.Name != 'Testing Service Provider' AND Id IN :mapOfAccountIdVsRecDataId.keySet() ];
            List<Reconciliation_Data__c> lstUpdatedReconciliationData = getReconciliationData(lstAccounts);
            for (Reconciliation_Data__c recData : lstUpdatedReconciliationData) {
                recData.Id = mapOfAccountIdVsRecDataId.containsKey(recData.Account__c) ? mapOfAccountIdVsRecDataId.get(recData.Account__c) : null;
            }
             update lstUpdatedReconciliationData;
            return new List<Boolean>{true};
        } catch (Exception error) {
            System.debug('Error in updateReconciliationData : '+error.getMessage());
            return new List<Boolean>{false};
        }
    }


    /**
    * @description 
    * @author @BK | 21-02-2025 
    * @param objWrapper 
    * @return List<Account> 
    **/
    private static List<Account> getAccounts(RequestWrapper objWrapper) {
        String programId = objWrapper.programId;
        String schoolId = objWrapper.schoolId;
        Date fromMonthYear = objWrapper.fromMonthYear;
        Date toMonthYear = objWrapper.toMonthYear;
        System.debug('programId-->'+programId);
        System.debug('schoolId-->'+schoolId);
        System.debug('fromMonthYear-->'+fromMonthYear);
        System.debug('toMonthYear-->'+toMonthYear);
        System.debug('isCreatedDate-->'+objWrapper.isCreatedDate);


        // Start building the basic query
        String baseQuery = 'SELECT Id, Name, PersonEmail, BillingState, BillingCountry, Service_Provider__r.Name, Service_Provider__r.Service_Provider_Onboarding__r.Name,Service_Provider__r.GST_Type__c,' + 
                           'School__r.Name, Program__r.Name, Batch__r.Name, BatchOption__r.Emeritus_Salesforce_Batch_ID__c,Full_Name_as_per_UG_Certificate__c,' + 
                           'Batch__r.Start_Date__c, Batch__r.End_Date__c, CreatedDate, Batch__r.Price_Book__c, VIT_Registration_Number__c,' + 
                           'Admission_Confirmation_Date__c, Admission_Status__c, Application_Confirmation_Number__c, Reference_Number__c,' + 
                           'Scholarship_Application__r.Program_Scholarship__r.Discount__c,Scholarship_Application__r.Scholarship_Name__c, ' + 
                           '(SELECT id,Product__c,Product__r.isFullFee__c,Product__r.Product_Name__c,Subvention_Amount__c,Loan_Detail__r.Loan_Amount__c,Product__r.Pricing_Type__c FROM Opportunities WHERE Is_Re_Registered__c=false AND Product__r.isFullFee__c=true), ' +
                           '(SELECT id, Payment_Type__c, Amount__c,	Opportunity__r.Semester__c,Payment_Gateway_Name__c,Payment_Transaction_Mode__c,Amount_in_USD__c,Transaction_Date__c,Tax__c,Fee_Charges__c FROM Payments__r WHERE Payment_Status__c IN (\'Payment Made\',\'Payment Approved\')),' +
                           '(SELECT id,Refunded_Amount__c,Refund_Percentage__c,Type_of_Refund__c FROM Refund_Payments__r WHERE Refund_Status__c=\'Payment Refunded\' ),'+
                           '(SELECT id,Share_Processed__c,Transaction_Type__c,Amount__c,Actual_Amount__c FROM SP_Payment_Transactions__r)'+
                           'FROM Account WHERE IsPersonAccount=true AND Service_Provider__r.Name != \'Testing Service Provider\' ';

        // Add date filters
        if(objWrapper.isCreatedDate) { 
            // System.debug('Filter by Created Date');
            baseQuery += 'AND CreatedDate >= :fromMonthYear AND CreatedDate <= :toMonthYear ';
        } else {
            // System.debug('Filter by Admission Confirmation Date');
            baseQuery += 'AND Admission_Confirmation_Date__c != null AND Admission_Confirmation_Date__c >= :fromMonthYear AND Admission_Confirmation_Date__c <= :toMonthYear ';
        }

        // Handle different cases for schoolId and programId
        if(String.isNotBlank(objWrapper.schoolId) && objWrapper.schoolId != 'All') {
            baseQuery += 'AND School__c = :schoolId ';
        }

        if(String.isNotBlank(objWrapper.programId) && objWrapper.programId != 'All') {
            baseQuery += 'AND Program__c = :programId ';
        }

        // Return the final dynamic query string
        return Database.query(baseQuery);
    }
    /**
    * @description 
    * @author @BK | 20-02-2025 
    * @param lstAccountId 
    * @return Map<Id, Lead> 
    **/
    private static Map<Id,Lead> getLeads(Set<Id> lstAccountId) {
        Map<Id,Lead> mapOfIdVsLeads = new Map<Id,Lead>();
        List<Lead> lstLeads = [SELECT id,CreatedDate,ConvertedAccountId FROM Lead WHERE ConvertedAccountId IN :lstAccountId];
        for (Lead ld : lstLeads) {
            mapOfIdVsLeads.put(ld.ConvertedAccountId,ld);
        }
        return mapOfIdVsLeads;
    }


    /**
    * @description 
    * @author @BK | 25-02-2025 
    * @param programId 
    * @param Pricebook2Id 
    * @param products 
    * @return Decimal 
    **/
    private static Decimal getListPrice(String programId, String pricebook2Id, String productId, List<PricebookEntry> products) {
        try {
            Map<String,Decimal> mapOfProgramVsListPrice = new Map<String,Decimal>();
            Map<String,Id> mapOfPriceBookProgramIdVsProduct2Id = new Map<String,Id>();
            for (PricebookEntry pbEntry : products) {
                String mKey = pbEntry.Pricebook2Id +'-'+ pbEntry.Product2Id +'-'+ pbEntry.Product2.Program__c;
                mapOfProgramVsListPrice.put(mKey,pbEntry.UnitPrice);

                String mKey2 = pbEntry.Pricebook2Id +'-'+ pbEntry.Product2.Program__c;
                mapOfPriceBookProgramIdVsProduct2Id.put(mKey2,pbEntry.Product2Id);
            }

            if(String.isBlank(programId) || String.isBlank(pricebook2Id) 
                || !mapOfPriceBookProgramIdVsProduct2Id.containsKey(pricebook2Id +'-'+ programId)) {
                return 0;
            }
            String mapKey = '';
            if(String.isBlank(productId)) {
                mapKey = pricebook2Id +'-'+ mapOfPriceBookProgramIdVsProduct2Id.get(pricebook2Id +'-'+ programId) +'-'+ programId;
            } else {
                mapKey = pricebook2Id +'-'+ productId +'-'+ programId;
            }

            
            if(mapOfProgramVsListPrice.containsKey(mapKey)) {
                return mapOfProgramVsListPrice.get(mapKey);
            }
            
            return 0;

            
        } catch (Exception error) {
            System.debug('Error in getListPrice : '+error.getMessage());
            return 0;
        }
    }

    /**
    * @description 
    * @author @BK | 25-02-2025 
    * @return List<PricebookEntry> 
    **/
    private static List<PricebookEntry> getProducts() {
        return [SELECT Id, Product2Id, Pricebook2Id, UnitPrice, Product2.Program__c FROM PricebookEntry 
            WHERE Product2.Available_for_New_Admission__c = true AND Product2.isFullFee__c = true];
    }

    /**
    * @description 
    * @author Hrithik Gupta | 04-02-2025 
    * @param percentage 
    * @param listPrice 
    * @return Decimal 
    **/
    private static Decimal getDiscountAmount(Decimal percentage, Decimal listPrice,String loanAmount,String discountCode) {
        Decimal discountAmount = 0;
        if (percentage == null || percentage == 0) {
            discountAmount = 0;
        }else if(discountCode == 'University Rebate - Full Fee' && loanAmount != null ){
           discountAmount = ((Integer.valueOf(loanAmount) * percentage) / 100);
        }else{
            discountAmount = ((listPrice * percentage) / 100);
        }
        return discountAmount.round();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 04-02-2025 
    * @param school 
    * @param collectionAmount 
    * @return Decimal 
    **/
    private static Decimal getSpShares(String school,Decimal collectionAmount){
        Decimal spShare = school == 'VIT' ? collectionAmount * 0.35 : collectionAmount * 0.25;
        return spShare.round();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 04-02-2025        
    * @param school 
    * @param status 
    * @param netPayable 
    * @param netCollection 
    * @param refundAmount 
    * @return Decimal 
    **/
    private static Decimal getESPLCost(String school,String status,String spGSTType,Decimal netPayable,Decimal netCollection,Decimal refundAmount,Decimal subventionAmout){ 
        if (school == 'VIT') {
            Decimal baseAmount = (status == 'Confirmed') ? netPayable : netCollection  ;
            Decimal percentage = (spGSTType == 'No GST') ? 0.35 : (35/1.18)/100;
            return ((baseAmount - refundAmount) * percentage).round();
        } else {
            Decimal baseAmount = (status == 'Confirmed') ? netPayable : netCollection;
            return ((baseAmount - (refundAmount/1.18)) * 0.25).round();
        }        
    }

    private static Decimal getESPLRevenue(String school,String status,Decimal admissionFees,Decimal netPayable,Decimal netCollection,Decimal refundAmount,Decimal subventionAmout){
        if (school == 'VIT') {
            Decimal baseAmount = (status == 'Confirmed') ? netPayable : netCollection;
            return ((admissionFees + baseAmount - refundAmount) * (60/1.18)/100).round();
        } else {
            Decimal baseAmount = (status == 'Confirmed') ? netPayable : netCollection;
            return (admissionFees + baseAmount - (refundAmount/1.18)).round();   
        }  
    }

    public class DataWrapper {
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String email {get;set;}
        @AuraEnabled public String state {get;set;}
        @AuraEnabled public String country {get;set;}
        @AuraEnabled public String referenceNo {get;set;}
        @AuraEnabled public String serviceProvider {get;set;}
        @AuraEnabled public String school {get;set;}
        @AuraEnabled public String program {get;set;}
        @AuraEnabled public String batchId {get;set;}
        @AuraEnabled public String spoNumber {get;set;}
        @AuraEnabled public Date startDate {get;set;}
        @AuraEnabled public String spGSTType {get;set;}
        @AuraEnabled public Date endDate {get;set;}
        @AuraEnabled public Date createdDate {get;set;}
        @AuraEnabled public Date accCreatedDate {get;set;}
        @AuraEnabled public Date admissionConfirmationDate {get;set;}
        @AuraEnabled public String currencyFormat {get;set;}
        @AuraEnabled public Decimal listPrice {get;set;}
        @AuraEnabled public String admissionStatus {get;set;}
        @AuraEnabled public String applicationConfirmationNumber {get;set;}
        @AuraEnabled public Decimal admissionFees {get;set;}
        @AuraEnabled public Decimal grossCollections {get;set;}
        @AuraEnabled public String discountCode {get;set;}
        @AuraEnabled public Decimal discountAmount {get;set;}
        @AuraEnabled public Decimal netPayable {get;set;}
        @AuraEnabled public Decimal refundAmount {get;set;}
        @AuraEnabled public String refundPercentage {get;set;}
        @AuraEnabled public Decimal esplRevenue {get;set;}
        @AuraEnabled public Decimal esplCost {get;set;}
        @AuraEnabled public Decimal gst {get;set;}
        @AuraEnabled public Decimal grossPayable {get;set;}
        @AuraEnabled public Decimal grossSubventionAmount {get;set;}
        @AuraEnabled public Decimal netSubventionAmount{get;set;}
        @AuraEnabled public Decimal balance {get;set;}
        @AuraEnabled public Decimal spShareProcessed {get;set;}
        @AuraEnabled public Decimal spSharePending {get;set;}
        @AuraEnabled public Decimal manualAdjustments {get;set;}
        @AuraEnabled public Decimal netCollections {get;set;}
        @AuraEnabled public Decimal bankReceiptsCollection {get;set;}
        @AuraEnabled public Decimal razorpayCollection {get;set;}
        @AuraEnabled public Decimal loanCollection {get;set;}
        @AuraEnabled public Decimal vtopCollection {get;set;}
        @AuraEnabled public Decimal otherCollection {get;set;}
        @AuraEnabled public Decimal spShareDisbursed {get;set;}
        @AuraEnabled public String paymentStatus {get;set;}
        @AuraEnabled public Decimal sem1Collection {get;set;}
        @AuraEnabled public Date sem1PaymentDate {get;set;}
        @AuraEnabled public Decimal sem2Collection {get;set;}
        @AuraEnabled public Date sem2PaymentDate {get;set;}
        @AuraEnabled public Decimal sem3Collection {get;set;}
        @AuraEnabled public Date sem3PaymentDate {get;set;}
        @AuraEnabled public Decimal sem4Collection {get;set;}
        @AuraEnabled public Date sem4PaymentDate {get;set;}
        @AuraEnabled public Decimal netCollectionInUSD {get;set;}
        @AuraEnabled public String vitRegistrationNumber {get;set;}
        @AuraEnabled public String nameAsPerUGC {get;set;}
        @AuraEnabled public String batchName {get;set;}
        @AuraEnabled public Decimal tax {get;set;}
        @AuraEnabled public Decimal feeChange {get;set;}

    }

    public class RequestWrapper {
        @AuraEnabled public String programId;
        @AuraEnabled public String schoolId;
        @AuraEnabled public Date fromMonthYear;
        @AuraEnabled public Date toMonthYear;
        @AuraEnabled public Boolean isCreatedDate;

        public RequestWrapper() {
            programId = '';
            schoolId = '';
            fromMonthYear = null;
            toMonthYear = null;
            isCreatedDate = false;
        }
    }
        
}