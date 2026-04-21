/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-18-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD.ApexCRUDViolation ')
public without sharing class LoanApplicationHelper {

    public static LoanWrapper getLoanWrapperDetails(Account objAccount, String oppId) {
        LoanWrapper objLoanWrapper = new LoanWrapper();
        Map<String,List<Loan_Details__c>> mapOfLoanTypeVsLstLoanDetail = new Map<String,List<Loan_Details__c>>();
        for (Loan_Details__c objLoanDetail : [SELECT Id,Product__c,Is_Applied_For_Financial_Support__c,Loan_Id__c,Down_Payment_Made__c,Lead__c,Opportunity__c,Loan_Application_Cancelled__c,Loan_Type__c, Loan_Disbursement_Approval__c,Tenure__c,Loan_Amount__c,Loan_Application_Request__c, Interest_Rate__c, Loan_Order_Status__c FROM Loan_Details__c WHERE  Opportunity__c = :oppId]) {
            List<Loan_Details__c> lstLoanDetail = mapOfLoanTypeVsLstLoanDetail.containsKey(objLoanDetail.Loan_Type__c) ? mapOfLoanTypeVsLstLoanDetail.get(objLoanDetail.Loan_Type__c) : new List<Loan_Details__c>();
            lstLoanDetail.add(objLoanDetail);
            mapOfLoanTypeVsLstLoanDetail.put(objLoanDetail.Loan_Type__c, lstLoanDetail);
            if (objLoanDetail.Down_Payment_Made__c) {
                objLoanWrapper.recordId = objLoanDetail.Id;
                objLoanWrapper.isDownPaymentMade = true;
                objLoanWrapper.isAppliedForFinancialSupport = objLoanDetail.Is_Applied_For_Financial_Support__c;
                objLoanWrapper.loanType = objLoanDetail.Loan_Type__c;
                objLoanWrapper.noOfDownPaymentMade = objLoanWrapper.noOfDownPaymentMade + 1;
                objLoanWrapper.objLoanDetail = objLoanDetail;
                objLoanWrapper.objType = 'Account';
                objLoanWrapper.applicationId = objLoanDetail.Loan_Id__c;
                objLoanWrapper.referenceNumber = String.isNotBlank(objAccount.Application_Confirmation_Number__c) ? objAccount.Application_Confirmation_Number__c : objAccount.Reference_Number__c;
            }
        }
        objLoanWrapper.mapOfLoanTypeVsLstLoanDetails = mapOfLoanTypeVsLstLoanDetail;
        objLoanWrapper.objAccount = objAccount;
        objLoanWrapper.opportunityId = oppId;
        objLoanWrapper.isLoanCancellationAvailable = String.isNotBlank(objLoanWrapper.loanType) && objLoanWrapper.isDownPaymentMade && !objLoanWrapper.isAppliedForFinancialSupport && !objLoanWrapper.objLoanDetail.Loan_Disbursement_Approval__c && getSetOfLoanCancellationAvailable().contains(objLoanWrapper.loanType) && !isStatusContainedForLoanType(objLoanWrapper.loanType, objLoanWrapper.objLoanDetail.Loan_Order_Status__c, getMapOfLoanTypeVsLoanCancellationNotAllowedStatus());
        objLoanWrapper.loanProviderFullName = getMapOfLoanTypeVsCompanyName().get(objLoanWrapper.loanType);
        String universityType = getMapOfsUniversityType().get(objAccount.School__r.Name);
        objLoanWrapper.universityType = universityType == 'Emeritus' ? 'Emeritus' : objAccount.School__r.Name;
        System.debug('objLoanWrapper --> ' + JSON.serialize(objLoanWrapper));
        return objLoanWrapper;
    }

    public static string getLoanApplication(CandidateApplicationWrapper objCandidateApplication, LoanWrapper objLoanWrapper) {
        if (objLoanWrapper.loanType =='Propelld') {
            return PropelldLoanApplicationRequest(objCandidateApplication, objLoanWrapper);
        } else if (objLoanWrapper.loanType =='Avanse') {
            return AvanseLoanApplicationRequest(objCandidateApplication, objLoanWrapper);
        } else if (objLoanWrapper.loanType == 'Caprion') {
            return CaprionLoanApplicationRequest(objCandidateApplication, objLoanWrapper);
        }
        return null;
    }

    public static Boolean cancelLoanApplication(LoanWrapper objLoanWrapper) {
        Boolean isLoanCancelledByAPI = String.isBlank(objLoanWrapper.applicationId);
        if (String.isNotBlank(objLoanWrapper.loanCancellationReason) && String.isNotBlank(objLoanWrapper.applicationId) && getMapOfLoanTypeVsCompanyName().keySet().contains(objLoanWrapper.loanType)) {
            Response resp = PropelldWebService.updateStatusByQuoteId(objLoanWrapper.applicationId, false, objLoanWrapper.opportunityId);
            ApiRequestHelper.apiRequestsInsertion(new List<ApiRequestHelper.ApiRequestWrapper>{resp.apiRequestWrapper});
            isLoanCancelledByAPI = resp.isSuccess;
        } else if (String.isNotBlank(objLoanWrapper.loanCancellationReason) && objLoanWrapper.loanType == 'Avanse' && String.isNotBlank(objLoanWrapper.applicationId) && !isLoanCancelledByAPI) {
            isLoanCancelledByAPI = AvanseWebService.cancelAvanseLoan(objLoanWrapper.applicationId, objLoanWrapper.objType, objLoanWrapper.opportunityId);
        } else if (String.isNotBlank(objLoanWrapper.loanCancellationReason) && objLoanWrapper.loanType == 'Caprion' && String.isNotBlank(objLoanWrapper.applicationId) && !isLoanCancelledByAPI) {
            isLoanCancelledByAPI = CaprionWebService.cancelCaprionLoan(objLoanWrapper.applicationId, objLoanWrapper.objType, objLoanWrapper.opportunityId);
        }
        if (isLoanCancelledByAPI) {
            return updateLoanDetailAfterLoanCancellation(objLoanWrapper.loanCancellationReason, objLoanWrapper.opportunityId, objLoanWrapper.recordId,null);
        }
        return false;
    }

    public static void restrictLoanProviderForOpportunity(Id opportunityId, Id loanDetailId, String loanType,String loanOrderStatus) {
        try {
            if (OpportunityId != null && loanDetailId != null && isStatusContainedForLoanType(loanType, loanOrderStatus, getMapOfLoanTypeVsRestrictLoanProviderStatus())) {
                List<Opportunity> lstOpp = [SELECT Id, Restricted_Loan_Providers__c  FROM Opportunity WHERE Id = :OpportunityId];
                if (lstOpp.isEmpty()) return;
                List<String> lstRestrictedLoanProvider = String.isNotBlank(lstOpp[0].Restricted_Loan_Providers__c) ? lstOpp[0].Restricted_Loan_Providers__c.split(';') : new List<String>();
                Set<String> setOfRestrictedLoanProvider = new Set<String>(lstRestrictedLoanProvider);
                setOfRestrictedLoanProvider.add(loanType);
                String restrictedLoanProvider = String.join(new List<String>(setOfRestrictedLoanProvider),';');
                update new Opportunity(Id = OpportunityId, Restricted_Loan_Providers__c = restrictedLoanProvider);
            }
        } catch (Exception e) {
            system.debug(e.getMessage());
        }
    }

    public static Boolean updateLoanDetailAfterLoanCancellation(String reason, Id oppId, Id lonDetailId,String loanOrderStatus) {

        reason = String.isNotBlank(reason) ? reason : 'Loan cancelled By user';
        loanOrderStatus = String.isNotBlank(loanOrderStatus) ? loanOrderStatus : 'Cancelled';
        try {
            update new Opportunity(Id = oppId, Loan_Detail__c = null);
            update new Loan_Details__c(
                Id = lonDetailId,
                Down_Payment_Made__c=false,
                Loan_Application_Cancelled__c=true,
                Loan_Application_Approved__c=false,
                Applied_For_Loan__c=false,
                Loan_Last_update_status_date__c = DateTime.now(),
                Reason_For_Loan_Cancellation__c = reason,
                Loan_Order_Status__c = loanOrderStatus
            );
            return true;
        } catch (Exception error ) {
            System.debug(error.getMessage());
            return false;
        }
    }

    public static Boolean createUniversityRebateOnFinancialSupport(Loan_Details__c objLoadDetail,Decimal subventionRate) {
        try {
            List<Program_Scholarship__c> lstProgramScholarship = [SELECT Id, Discount__c FROM Program_Scholarship__c WHERE Program__c = :objLoadDetail.Opportunity__r.Program__c AND Discount__c = :subventionRate AND Is_University_Rebate__c = true LIMIT 1];
            if (lstProgramScholarship.isEmpty()) return false;
            List<Scholarship_Application__c> lstScholarshipApp = [SELECT Id FROM Scholarship_Application__c WHERE Opportunity__c = :objLoadDetail.Opportunity__c AND Is_University_Rebate__c = true AND Scholarship_Status__c = 'Approved' LIMIT 1];
            if (!lstScholarshipApp.isEmpty()) return false;
            
            Scholarship_Application__c objScholarshipApp = new Scholarship_Application__c(
                Account__c = objLoadDetail.Opportunity__r.AccountId,
                Opportunity__c = objLoadDetail.Opportunity__c,
                Scholarship_Status__c = 'Approved',
                Program_Scholarship__c = lstProgramScholarship[0].Id
            );
            insert objScholarshipApp;
            update new Account(Id= objScholarshipApp.Account__c, Scholarship_Application__c = objScholarshipApp.Id);
            update new Opportunity(Id= objScholarshipApp.Opportunity__c, Scholarship_Application__c = objScholarshipApp.Id);
            
            List<OpportunityLineItem> lineItems= [SELECT Id, UnitPrice,ListPrice, OpportunityId FROM OpportunityLineItem WHERE UnitPrice > 0 AND Product2Id=:objLoadDetail.Product__c AND OpportunityId=:objLoadDetail.Opportunity__c LIMIT 1];
            if (lineItems.isEmpty()) return true;
            Decimal loanAmount = Decimal.valueOf(objLoadDetail.Loan_Amount__c);
            Decimal unitPriceAfterDiscount = (loanAmount - (loanAmount * lstProgramScholarship[0].Discount__c /100)).setScale(0, RoundingMode.HALF_UP);
            Decimal unitPrice = lineItems[0].ListPrice != loanAmount ? unitPriceAfterDiscount + 10000 : unitPriceAfterDiscount;
            update new OpportunityLineItem(Id = lineItems[0].Id, UnitPrice = unitPrice);
            
            return true;
        } catch (Exception error) {
            System.debug('Error on => createUniversityRebateOnFinancialSupport');
            System.debug('Error Messgae =>'+error.getMessage());
            System.debug('Error Line Number =>'+error.getLineNumber());
            return false;
        }
    }

    public static void updateLineItemOnDiscount(Id OpportunityId, Id productId, Decimal amount,Decimal discountPercentage) {
         Boolean isLineItemCreatedOfSameProduct = false;
        Decimal calculateGST = 0;
        Id gstProductId = null;
        List<OpportunityLineItem> lstOppLineItemToUpdate = new List<OpportunityLineItem>();
        List<OpportunityLineItem> lineItems= [SELECT Id, UnitPrice,ListPrice, OpportunityId, Product2.Family, Opportunity.Account.Are_you_a_citizen_of_India__c, Product2.Is_GST_applicable__c, Product2.GST__c  FROM OpportunityLineItem WHERE UnitPrice > 0  AND OpportunityId=:OpportunityId];
            if (lineItems.isEmpty()) return;
            for (OpportunityLineItem objLineItem : lineItems) {
                Decimal gstPercentage = objLineItem.Opportunity.Account.Are_you_a_citizen_of_India__c != 'No' && objLineItem.Product2.Is_GST_applicable__c && objLineItem.Product2.GST__c != null ? objLineItem.Product2.GST__c/100 : 1;
                if (objLineItem.Product2Id==productId) {
                    isLineItemCreatedOfSameProduct = true;
                    System.debug('amount =>'+amount);
                    Decimal discountedAmount = ((amount * discountPercentage) /100).setScale(0);
                    System.debug('discountedAmount =>'+discountedAmount);
                    System.debug('gstPercentage =>'+gstPercentage);
                    discountedAmount = gstPercentage != 1 ? discountedAmount / (1 + gstPercentage) : discountedAmount;
                    Decimal unitPrice = objLineItem.ListPrice - discountedAmount;
                    System.debug('unitPrice =>'+unitPrice);
                    System.debug('objLineItem.ListPrice =>'+objLineItem.ListPrice);
                    lstOppLineItemToUpdate.add(new OpportunityLineItem(Id = objLineItem.Id, UnitPrice = unitPrice));
                    calculateGST = objLineItem.Opportunity.Account.Are_you_a_citizen_of_India__c != 'No' && objLineItem.Product2.Is_GST_applicable__c && objLineItem.Product2.GST__c != null ?( unitPrice * objLineItem.Product2.GST__c) / 100 + calculateGST : calculateGST;
                } else if(objLineItem.Product2.Family == 'Application Fee' && gstPercentage != 1) {
                    calculateGST = (objLineItem.UnitPrice * gstPercentage) + calculateGST;
                }  else if (objLineItem.Product2.Family == 'GST') {
                    gstProductId = objLineItem.Id;
                }
            }
            if (!lstOppLineItemToUpdate.isEmpty() && isLineItemCreatedOfSameProduct) {
                if (gstProductId != null && calculateGST > 0) {
                    System.debug('gstProductId =>'+gstProductId);
                    System.debug('calculateGST =>'+calculateGST);
                    lstOppLineItemToUpdate.add(new OpportunityLineItem(Id = gstProductId, UnitPrice = calculateGST));
                }
                update lstOppLineItemToUpdate;
            }
    }

    public static Boolean updateSubventionPaymentOnOppLineItems(Loan_Details__c objLoadDetail,Decimal subventionRate){
        try {
            updateLineItemOnDiscount(objLoadDetail.Opportunity__c, objLoadDetail.Product__c, Decimal.valueOf(objLoadDetail.Loan_Amount__c),subventionRate);
            return true;
        } catch (Exception error ) {  
            System.debug(error.getMessage());
            System.debug('Error message==>'+error);
            System.debug('Error Line Number==>'+error.getLineNumber());
            // return returnMessage(apiReq,requestString,'504','Internal Error Occured.');
            return false;
        }

    }

    public static String PropelldLoanApplicationRequest(CandidateApplicationWrapper objCandidateApplication, LoanWrapper objLoanWrapper) {
        String newOrderId = null;
        if(objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.isEmpty() || objLoanWrapper.noOfDownPaymentMade != 1 || objLoanWrapper.objLoanDetail == null) {
            return null;
        }
        List<Loan_Details__c> lstLoanDetails = objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.containsKey(objLoanWrapper.loanType) ? objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.get(objLoanWrapper.loanType) : new List<Loan_Details__c>();
        
        String callbackurl=System.Label.Site_Url+'apply';
        String firstname=objCandidateApplication.firstName;
        String lastname=objCandidateApplication.lastName;
        String email=objCandidateApplication.email;
        String mobile=objCandidateApplication.mobile;
        Integer totalPrice =Integer.valueOf(objLoanWrapper.objLoanDetail.Loan_Amount__c);
        Integer tenure =Integer.valueOf(objLoanWrapper.objLoanDetail.Tenure__c);
        Integer courseFee =Integer.valueOf(objLoanWrapper.objLoanDetail.Loan_Amount__c);
        String instituteCode = objCandidateApplication.instituteCode;
        String programCode = objCandidateApplication.programCode;
        String orderId = objLoanWrapper.referenceNumber;
        Loan_Details__c loanDetails = new Loan_Details__c();
        Boolean applicatinCancelled =objLoanWrapper.objLoanDetail.Loan_Application_Cancelled__c;

        System.debug('objLoanWrapper.lstLoanDetails===>'+JSON.serialize(objLoanWrapper.mapOfLoanTypeVsLstLoanDetails));
 

        if (objLoanWrapper.objLoanDetail != null && String.isNotBlank(objLoanWrapper.objLoanDetail.Loan_Application_Request__c) && !applicatinCancelled ) {
            return objLoanWrapper.objLoanDetail.Loan_Application_Request__c;
        }
        
         //if Loan Application request Cancelled then allowed him to Re-create New Fresh Request with New Loan Order Id
         if(!applicatinCancelled){
            Integer count =lstLoanDetails.size();
            if(count > 1){
                newOrderId = OrderId.removeStart(String.valueOf(count));
            }else{
                newOrderId = OrderId;
            }
            count = count + 1;
            newOrderId = String.valueOf(count) + newOrderId;
            OrderId = newOrderId;
        }
        PropelldWebService service =new PropelldWebService();
        String jsonString = service.createNewLoanApplication(orderId,email,firstname,lastname,mobile,callbackurl,totalPrice,tenure,courseFee,instituteCode,programCode,objLoanWrapper.opportunityId, objLoanWrapper.isAppliedForFinancialSupport);
        String responseString = '';
        String quoteId = '';
        if(jsonString !=null && jsonString !=''){
            Map<String,Object> mapOfResponseParameters = (Map<String,Object>)JSON.deserializeuntyped(jsonString);
            if(!mapOfResponseParameters.isEmpty()){

                for(String key : mapOfResponseParameters.keySet()) {
                    System.debug('key :-'+key+'---value---'+mapOfResponseParameters.get(key));
                    responseString = String.valueOf(mapOfResponseParameters.get('RedirectionUrl'));
                    quoteId = String.valueOf(mapOfResponseParameters.get('QuoteId'));
                }
                try {
                    loanDetails.Id = objLoanWrapper.objLoanDetail.Id;
                    loanDetails.Loan_Id__c = quoteId;
                    loanDetails.Loan_Application_Request__c = responseString;
                    loanDetails.Loan_Order_Id__c = orderId;
                    loanDetails.Loan_Amount__c = String.valueOf(totalPrice);
                    loanDetails.Student_Consent_Loan__c =true;
                    loanDetails.Student_Consent_Loan_Date__c=Datetime.now();
                    update loanDetails;

                } catch (Exception error) {
                    System.debug('Error on => verifyDEBID');
                    System.debug('Error Messgae =>'+error.getMessage());
                    System.debug('Error Line Number =>'+error.getLineNumber());
                    return null;
                }

            return responseString;

            }
        }
        return null;
    }

    public Static String AvanseLoanApplicationRequest(CandidateApplicationWrapper objCandidateApplication, LoanWrapper objLoanWrapper) {
        System.debug('Avanse');
        String newOrderId = null;
        if(objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.isEmpty() || objLoanWrapper.noOfDownPaymentMade != 1 || objLoanWrapper.objLoanDetail == null) {
            return null;
        }
        List<Loan_Details__c> lstLoanDetails = objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.containsKey(objLoanWrapper.loanType) ? objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.get(objLoanWrapper.loanType) : new List<Loan_Details__c>();

        List<Tenure__c> lstTenure = [SELECT Id, Loan_Plan_Code__c FROM Tenure__c WHERE Product__c = :objLoanWrapper.objLoanDetail.Product__c AND Loan_Type__c   = :objLoanWrapper.objLoanDetail.Loan_Type__c AND Interest_Rate__c = :objLoanWrapper.objLoanDetail.Interest_Rate__c AND Loan_Plan_Code__c != null  LIMIT 1  ];
        if (lstTenure.isEmpty()) {
            return null;
        }
        if (objLoanWrapper.objLoanDetail != null && String.isNotBlank(objLoanWrapper.objLoanDetail.Loan_Application_Request__c) ) {
            return objLoanWrapper.objLoanDetail.Loan_Application_Request__c;
        }
        String orderId = objLoanWrapper.referenceNumber;
        Integer count =lstLoanDetails.size();
        if(count > 1){
            newOrderId = orderId.removeStart(String.valueOf(count));
        }else{
            newOrderId = orderId;
        }
        count = count + 1;
        newOrderId = String.valueOf(count) + newOrderId;
        orderId = newOrderId;

        AvanseWebService.AvanseCreateNewLeadWrapper objAvanseCreateNewLead = new AvanseWebService.AvanseCreateNewLeadWrapper();
        objAvanseCreateNewLead.orderId = orderId;
        objAvanseCreateNewLead.courseCode = objLoanWrapper.objAccount.Program__r.Avanse_Program_Code__c;
        objAvanseCreateNewLead.loanPlanCode = lstTenure[0].Loan_Plan_Code__c;
        objAvanseCreateNewLead.email = objCandidateApplication.email;
        objAvanseCreateNewLead.expectedLoanAmount = Decimal.valueOf(objLoanWrapper.objLoanDetail.Loan_Amount__c);
        objAvanseCreateNewLead.firstName = objCandidateApplication.firstName;
        objAvanseCreateNewLead.lastName = objCandidateApplication.lastName;
        objAvanseCreateNewLead.mobileNumber = objCandidateApplication.mobile;
        objAvanseCreateNewLead.studentName = objCandidateApplication.name;
        objAvanseCreateNewLead.opportunityId = objLoanWrapper.opportunityId;

        AvanseWebService objAvanseWebService = new AvanseWebService();
        AvanseResponseWrapper wrapper = objAvanseWebService.createNewLead(objAvanseCreateNewLead);
        if(wrapper != null && wrapper.status == true){
            try {
                Loan_Details__c objLoanDetail = new Loan_Details__c();
                objLoanDetail.Id = objLoanWrapper.objLoanDetail.Id;
                objLoanDetail.Loan_Id__c = wrapper.data.application_no;
                objLoanDetail.Loan_Application_Request__c = wrapper.data.link;
                objLoanDetail.Loan_Order_Id__c = orderId;
                objLoanDetail.Loan_Amount__c = objLoanWrapper.objLoanDetail.Loan_Amount__c;
                objLoanDetail.Student_Consent_Loan__c =true;
                objLoanDetail.Student_Consent_Loan_Date__c=Datetime.now();
                update objLoanDetail;
            } catch (Exception error) {
                System.debug('Error on => AvanseLoanApplicationRequest');
                System.debug('Error Messgae =>'+error.getMessage());
                System.debug('Error Line Number =>'+error.getLineNumber());
                return null;
            }
            return wrapper.data.link;
        }
        return null;
    }

    public static String CaprionLoanApplicationRequest(CandidateApplicationWrapper objCandidateApplication, LoanWrapper objLoanWrapper) {
        System.debug('Caprion Loan Application Initialization');
        if(objLoanWrapper.mapOfLoanTypeVsLstLoanDetails.isEmpty() || objLoanWrapper.noOfDownPaymentMade != 1 || objLoanWrapper.objLoanDetail == null) {
            return null;
        }

        List<Tenure__c> lstTenure = [SELECT Id, Loan_Plan_Code__c FROM Tenure__c WHERE Product__c = :objLoanWrapper.objLoanDetail.Product__c AND Loan_Type__c = :objLoanWrapper.objLoanDetail.Loan_Type__c AND Interest_Rate__c = :objLoanWrapper.objLoanDetail.Interest_Rate__c AND Loan_Plan_Code__c != null LIMIT 1];
        
        if (lstTenure.isEmpty()) {
            return null;
        }

        if (objLoanWrapper.objLoanDetail != null && String.isNotBlank(objLoanWrapper.objLoanDetail.Loan_Application_Request__c)) {
            return objLoanWrapper.objLoanDetail.Loan_Application_Request__c;
        }

        // --- UNIQUE URN / ORDER ID LOGIC ---
        String uniqueOrderId = objLoanWrapper.referenceNumber + '_' + String.valueOf(DateTime.now().getTime());

        CaprionWebService.CaprionCreateLeadWrapper objCaprionCreateLead = new CaprionWebService.CaprionCreateLeadWrapper();
        objCaprionCreateLead.opportunityId = objLoanWrapper.opportunityId;
        
        // --- Mapping Core Fields ---
        objCaprionCreateLead.name = String.isNotBlank(objCandidateApplication.name) ? objCandidateApplication.name : (objCandidateApplication.firstName + ' ' + objCandidateApplication.lastName);
        objCaprionCreateLead.email = objCandidateApplication.email;
        objCaprionCreateLead.mobile = objCandidateApplication.mobile;
        objCaprionCreateLead.loanAmount = Decimal.valueOf(objLoanWrapper.objLoanDetail.Loan_Amount__c);
        
        // --- Mapping Additional Demographics & Address ---
        objCaprionCreateLead.gender = objCandidateApplication.gender;
        objCaprionCreateLead.dob = objCandidateApplication.dateofBirth; 
        objCaprionCreateLead.houseAddress = objCandidateApplication.street;
        objCaprionCreateLead.houseSecondAddress = objCandidateApplication.currentArea;
        objCaprionCreateLead.city = objCandidateApplication.city;
        objCaprionCreateLead.state = objCandidateApplication.state;
        objCaprionCreateLead.pincode = objCandidateApplication.zipcode;
        
        // Scheme ID mapping from Tenure Loan Plan Code
        objCaprionCreateLead.schemeId = lstTenure[0].Loan_Plan_Code__c; 
        
        // Set the unique URN for the Caprion API payload
        objCaprionCreateLead.urn = uniqueOrderId;

        CaprionWebService objCaprionWebService = new CaprionWebService();
        String redirectUrl = objCaprionWebService.createLeadWebUI(objCaprionCreateLead);
        
        if (String.isNotBlank(redirectUrl)) {
            try {
                Loan_Details__c objLoanDetail = new Loan_Details__c();
                objLoanDetail.Id = objLoanWrapper.objLoanDetail.Id;
                objLoanDetail.Loan_Application_Request__c = redirectUrl;
                
                // Save the exact same unique URN to Salesforce so the Webhook can query it later
                objLoanDetail.Loan_Order_Id__c = uniqueOrderId; 
                
                objLoanDetail.Loan_Amount__c = objLoanWrapper.objLoanDetail.Loan_Amount__c;
                objLoanDetail.Student_Consent_Loan__c = true;
                objLoanDetail.Student_Consent_Loan_Date__c = Datetime.now();
                update objLoanDetail;
            } catch (Exception error) {
                System.debug('Error on => CaprionLoanApplicationRequest');
                System.debug('Error Message =>'+error.getMessage());
                System.debug('Error Line Number =>'+error.getLineNumber());
                return null;
            }
            return redirectUrl;
        }
        return null;
    }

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

    public static Set<String> getSetOfLoanCancellationAvailable() {
        List<String> lstOfLoanCancellation = System.Label.Loan_Cancellation_API_Available.split(';');
        return new Set<String>(lstOfLoanCancellation);
    }

    public static Map<String, Set<String>> getMapOfLoanTypeVsLoanApprovedStatus() {
        return new Map<String, Set<String>>{
            'Propelld' => new Set<String>{'APPROVED', 'READY_FOR_DISBURSAL','PUSHED_FOR_DISBURSAL', 'DISBURSAL_REQUESTED'},
            'Avanse' => new Set<String>{'Ops Under Approval'},
            'Caprion' => new Set<String>{'Approved', 'Ready To Disbursed'}
        };
    }

    public static Map<String, Set<String>> getMapOfLoanTypeVsLoanDisbursementStatus() {
        return new Map<String, Set<String>>{
            'Propelld' => new Set<String>{'DISBURSED'},
            'Avanse' => new Set<String>{'Disbursed'},
            'Caprion' => new Set<String>{'Disbursed'}
        };
    }

    public static Map<String, Set<String>> getMapOfLoanTypeVsLoanCancellationNotAllowedStatus() {
        return new Map<String, Set<String>>{
            'Propelld' => new Set<String>{'DISBURSED', 'READY_FOR_DISBURSAL'},
            'Avanse' => new Set<String>{'Disbursed'},
            'Caprion' => new Set<String>{'Disbursed'}
        };
    }

    public static Map<String, Set<String>> getMapOfLoanTypeVsRestrictLoanProviderStatus() {
        return new Map<String, Set<String>>{
            'Propelld' => new Set<String>{'REJECTED'},
            'Caprion' => new Set<String>{'Rejected'}
        };
    }

    public static Map<String, String> getMapOfLoanTypeVsCompanyName() {
        return new Map<String, String>{
            'Propelld' => 'Bluebear Technology Private Limited',
            'Avanse' => 'Avanse Financial Services Limited',
            'Caprion' => 'Greshma Finvest Private Limited' 
        };
    }

    public static Map<String, String> getMapOfsUniversityType() {
        return new Map<String, String>{
            'VIT' => 'University',
            'UMASS' => 'Emeritus',
            'UWA' => 'Emeritus',
            'BU' => 'University'
        };
    }

    public static Boolean isStatusContainedForLoanType(String loanType, String status, Map<String, Set<String>> mapOfLoanTypeVsSetOfStatus) {
        if (String.isNotBlank(loanType) && mapOfLoanTypeVsSetOfStatus.containsKey(loanType) && String.isNotBlank(status)) {
            Set<String> setOfStatus = mapOfLoanTypeVsSetOfStatus.get(loanType);
            return setOfStatus.contains(status);
        } else {
            return false;
        }
    }

    @InvocableMethod(label='Update Loan Status by Admission Team' description='Call API and push admission team status to API')
    public static List<String> updateLoanStatusByQuoteId(List<Request> requests){
    // return new List<String>{'All Loan Details Updated Successfully'};
        List<Loan_Details__c> lstLoanDetails = [SELECT Id,Opportunity__c,Loan_Order_Id__c,Loan_Order_Status__c,Loan_Type__c,Loan_Id__c FROM Loan_Details__c WHERE Opportunity__c =: requests[0].oppId AND Loan_Application_Cancelled__c = false AND Loan_Id__c != null];
        if(lstLoanDetails.isEmpty()) return new List<String>{'No Loan Details Found'};
        // System.debug('lstLoanDetails.size() ==>' + lstLoanDetails.size() + ' requests[0].selectedLoanDetailId ==>' + requests[0].selectedLoanDetailId);
        List<Response> responses = new List<Response>();
        Boolean successAPIresult = false;
        Boolean cancelAPIresult = false;
        for (Loan_Details__c loanDetails : lstLoanDetails) {
            // System.debug('loanDetails.Loan_Type__c ==>' + loanDetails.Loan_Type__c + ' loanDetails.Loan_Order_Status__c ==>' + loanDetails.Loan_Order_Status__c + ' loanDetails.Id ==>' + loanDetails.Id + ' requests[0].selectedLoanDetailId ==>' + requests[0].selectedLoanDetailId);
            Boolean isValidStatusForApproval = isStatusContainedForLoanType(loanDetails.Loan_Type__c, loanDetails.Loan_Order_Status__c, getMapOfLoanTypeVsLoanApprovedStatus() );
            if(loanDetails.Loan_Type__c == 'Propelld' && loanDetails.Id == requests[0].selectedLoanDetailId && isValidStatusForApproval) {
                Response resp = PropelldWebService.updateStatusByQuoteId(loanDetails.Loan_Id__c,true,loanDetails.Opportunity__c);
                responses.add(resp);
                successAPIresult = resp.isSuccess;
            } else if(loanDetails.Loan_Type__c == 'Avanse' && loanDetails.Id == requests[0].selectedLoanDetailId && isValidStatusForApproval) {
                Response resp = AvanseWebService.updateAvanseLoanStatusByAdmissionTeam(loanDetails.Loan_Id__c,'Account',loanDetails.Opportunity__c);
                responses.add(resp);
                successAPIresult = resp.isSuccess;
            } else if(loanDetails.Loan_Type__c == 'Propelld' && loanDetails.Id != requests[0].selectedLoanDetailId) {
                Response resp = PropelldWebService.updateStatusByQuoteId(loanDetails.Loan_Id__c,false,loanDetails.Opportunity__c);
                responses.add(resp);
                cancelAPIresult = loanDetails.Loan_Order_Status__c == null || loanDetails.Loan_Order_Status__c == '' ? true : resp.isSuccess;
            } else if(loanDetails.Loan_Type__c == 'Avanse' && loanDetails.Id != requests[0].selectedLoanDetailId){
                Response resp = AvanseWebService.cancelAvanseLoanByAdmissionTeam(loanDetails.Loan_Id__c,'Account',loanDetails.Opportunity__c);
                responses.add(resp);
                cancelAPIresult = resp.isSuccess;
            } else if(loanDetails.Loan_Type__c == 'Caprion' && loanDetails.Id == requests[0].selectedLoanDetailId && isValidStatusForApproval) {
                Response resp = CaprionWebService.dealerApprovalByAdmissionTeam(loanDetails.Loan_Id__c, 'Account', loanDetails.Opportunity__c);
                responses.add(resp);
                successAPIresult = resp.isSuccess;
            } else if(loanDetails.Loan_Type__c == 'Caprion' && loanDetails.Id != requests[0].selectedLoanDetailId) {
                Response resp = CaprionWebService.cancelCaprionLoanByAdmissionTeam(loanDetails.Loan_Id__c, 'Account', loanDetails.Opportunity__c);
                responses.add(resp);
                cancelAPIresult = resp.isSuccess;
            }
       }
    //    System.debug('responses ==>' + JSON.serialize(responses));
       List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
       for(Response resp : responses){
           apiRequestWrapperList.add(resp.apiRequestWrapper);
       }
       ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
    //    System.debug('lstLoanDetails.size() ==>'+ lstLoanDetails.size() + ' successAPIresult ==>' + successAPIresult + ' cancelAPIresult ==>' + cancelAPIresult);
       if((lstLoanDetails.size() == 1 && successAPIresult) || (successAPIresult && cancelAPIresult) ) {
           return new List<String>{'All Loan Details Updated Successfully'};
       }else if(successAPIresult && !cancelAPIresult) {
           return new List<String>{'Approved Loan API succeeded, Cancelled Loan API failed.'};
       }else if(!successAPIresult && !cancelAPIresult) {
           return new List<String>{'Failed to update Loan Details'};
       }
       return new List<String>{'Failed to update Loan Details'};
   }

    public class Request {
        @InvocableVariable
        public Id oppId;
        
        @InvocableVariable
        public Id selectedLoanDetailId;
    }

    public class Response {
        public ApiRequestHelper.ApiRequestWrapper apiRequestWrapper {get;set;}
        public Boolean isSuccess{get;set;}
    }



    public class LoanWrapper {
        public Id recordId {get;set;}
        public Boolean isDownPaymentMade {get;set;}
        public Boolean isAppliedForFinancialSupport {get;set;}
        public Boolean isLoanCancellationAvailable {get;set;}
        public Boolean isLoanApproved {get;set;}
        public Map<String, List<Loan_Details__c>> mapOfLoanTypeVsLstLoanDetails {get;set;}
        public String objType {get;set;}
        public String referenceNumber {get;set;}
        public Loan_Details__c objLoanDetail {get;set;}
        public String loanType {get;set;}
        public Integer noOfDownPaymentMade {get;set;}
        public Account objAccount {get;set;}
        public string loanCancellationReason {get;set;}
        public Id opportunityId {get;set;}
        public String applicationId {get;set;}
        public String universityType {get;set;}
        public String loanProviderFullName {get;set;}
        public LoanWrapper() {
            this.recordId =null;
            this.isDownPaymentMade = false;
            this.isAppliedForFinancialSupport = false;
            this.isLoanApproved = false;
            this.mapOfLoanTypeVsLstLoanDetails = new Map<String, List<Loan_Details__c>>();
            this.objType = '';
            this.referenceNumber = '';
            this.objLoanDetail = null;
            this.loanType = '';
            this.isDownPaymentMade = false;
            this.noOfDownPaymentMade = 0;
            this.objAccount = null;
            this.opportunityId = null;
        }
    }

    public static void calloutLoanApplicationForFinancialSupport(Id AccountId, Id OpportunityId, Set<Id> setOfLoanDetailIds) {
        for (Id loanDetailId : setOfLoanDetailIds) {
            System.enqueueJob(new callQueueableForLoanApplicationForFinancialSupport(AccountId, OpportunityId, loanDetailId));
        }
    }

    public class callQueueableForLoanApplicationForFinancialSupport implements Queueable, Database.AllowsCallouts {
      
        public Id AccountId;
        public Id OpportunityId;
        public Id loanDetailId;
                      
        public callQueueableForLoanApplicationForFinancialSupport(Id accountId, Id OpportunityId, Id loanDetailId) {
            this.AccountId = AccountId;
            this.OpportunityId = OpportunityId;
            this.loanDetailId = loanDetailId;

        }
        
        public void execute(QueueableContext queCont) {
            String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
            accountQuery = accountQuery+' WHERE Id = \''+this.AccountId + '\' LIMIT 1';
            List<Account> lstAccount = DataBase.query(accountQuery);
            if (!lstAccount.isEmpty()) {
                CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
                LoanWrapper objLoanWrapper = getLoanWrapperDetailsForFinancialSupport(lstAccount[0], this.OpportunityId, loanDetailId);
                getLoanApplication(objCandidateApplication, objLoanWrapper);
            }
        }
    }

    

    public static LoanWrapper getLoanWrapperDetailsForFinancialSupport(Account objAccount, String oppId, Id loanDetailId) {
        LoanWrapper objLoanWrapper = new LoanWrapper();
        Map<String,List<Loan_Details__c>> mapOfLoanTypeVsLstLoanDetail = new Map<String,List<Loan_Details__c>>();
        for (Loan_Details__c objLoanDetail : [SELECT Id,Product__c,Loan_Id__c, Is_Applied_For_Financial_Support__c, Down_Payment_Made__c,Lead__c,Opportunity__c,Loan_Application_Cancelled__c,Loan_Type__c, Loan_Disbursement_Approval__c,Tenure__c,Loan_Amount__c,Loan_Application_Request__c, Interest_Rate__c, Loan_Order_Status__c FROM Loan_Details__c WHERE  Opportunity__c = :oppId]) {
            List<Loan_Details__c> lstLoanDetail = mapOfLoanTypeVsLstLoanDetail.containsKey(objLoanDetail.Loan_Type__c) ? mapOfLoanTypeVsLstLoanDetail.get(objLoanDetail.Loan_Type__c) : new List<Loan_Details__c>();
            lstLoanDetail.add(objLoanDetail);
            mapOfLoanTypeVsLstLoanDetail.put(objLoanDetail.Loan_Type__c, lstLoanDetail);
            if (objLoanDetail.Id == loanDetailId) {
                objLoanWrapper.recordId = objLoanDetail.Id;
                objLoanWrapper.isDownPaymentMade = true;
                objLoanWrapper.isAppliedForFinancialSupport = objLoanDetail.Is_Applied_For_Financial_Support__c;
                objLoanWrapper.loanType = objLoanDetail.Loan_Type__c;
                objLoanWrapper.noOfDownPaymentMade = objLoanWrapper.noOfDownPaymentMade + 1;
                objLoanWrapper.objLoanDetail = objLoanDetail;
                objLoanWrapper.objType = 'Account';
                objLoanWrapper.applicationId = objLoanDetail.Loan_Id__c;
                objLoanWrapper.referenceNumber = String.isNotBlank(objAccount.Application_Confirmation_Number__c) ? objAccount.Application_Confirmation_Number__c : objAccount.Reference_Number__c;
            }
        }
        objLoanWrapper.mapOfLoanTypeVsLstLoanDetails = mapOfLoanTypeVsLstLoanDetail;
        objLoanWrapper.objAccount = objAccount;
        objLoanWrapper.opportunityId = oppId;
        objLoanWrapper.isLoanCancellationAvailable = false;
        objLoanWrapper.loanProviderFullName = getMapOfLoanTypeVsCompanyName().get(objLoanWrapper.loanType);
        String universityType = getMapOfsUniversityType().get(objAccount.School__r.Name);
        objLoanWrapper.universityType = universityType == 'Emeritus' ? 'Emeritus' : objAccount.School__r.Name;
        System.debug('objLoanWrapper --> ' + JSON.serialize(objLoanWrapper));
        return objLoanWrapper;
    }
}