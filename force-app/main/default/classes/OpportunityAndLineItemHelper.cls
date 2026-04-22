/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-30-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation, PMD.CognitiveComplexity')
public without sharing class OpportunityAndLineItemHelper {

    /**
    * @description 
    * @author Suyog Deshmukh | 07-26-2024 
    * @param opportunityId 
    * @param objPricebookEntry 
    * @param amount 
    * @return OpportunityLineItem 
    **/
    public static OpportunityLineItem createOppLineItem(Id opportunityId, PricebookEntry objPricebookEntry, Decimal amount) {
        return new OpportunityLineItem(OpportunityId= opportunityId, Quantity = 1, PriceBookEntryId = objPricebookEntry.Id, UnitPrice = amount);
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-26-2024 
    * @param setOfOppIds 
    **/
    public static void changeOpportunityPaymentStatusOnProductChange(Set<Id> setOfOppIds) {
        Map<Id, Decimal> mapOfOppIdVsLineItemsAmount = new Map<Id, Decimal>();
        Map<Id, Decimal> mapOfOppIdVsPaymentsAmount = new Map<Id, Decimal>();
        Map<Id, Payment__c> mapOfOppIdVsPayment = new Map<Id, Payment__c>();
        Map<Id, Id> maoOfOppIdVsAccId = new Map<Id, Id>();
        List<Opportunity> lstOppToUpdate = new List<Opportunity>();
        Map<Id, Account> mapOfAccountToUpdate = new Map<Id, Account>();
        ChangeRequestWrapper objChangeRequestWrapper = new ChangeRequestWrapper();
        for (OpportunityLineItem objOppLineItem : [SELECT Id, UnitPrice, OpportunityId, Opportunity.Semester__c, Opportunity.StageName, Opportunity.Account.Admission_Status__c, Opportunity.AccountId  FROM OpportunityLineItem WHERE OpportunityId IN :setOfOppIds]) {
            Decimal lineItemsAmount = mapOfOppIdVsLineItemsAmount.containsKey(objOppLineItem.OpportunityId) ? mapOfOppIdVsLineItemsAmount.get(objOppLineItem.OpportunityId) : 0;
            lineItemsAmount += objOppLineItem.UnitPrice;
            mapOfOppIdVsLineItemsAmount.put(objOppLineItem.OpportunityId, lineItemsAmount);
            if (objOppLineItem.Opportunity.Semester__c == '1' && objOppLineItem.Opportunity.Account.Admission_Status__c != 'Confirmed') {
                maoOfOppIdVsAccId.put(objOppLineItem.OpportunityId, objOppLineItem.Opportunity.AccountId);
            }
        }
        for (Payment__c objPayment : [SELECT Id, Amount__c, Opportunity__r.AccountId, Opportunity__c, Opportunity__r.Semester__c, Opportunity__r.Account.Admission_Payment_Status__c, Opportunity__r.Account.School__r.Name, Opportunity__r.Installment_Due__c, Opportunity__r.StageName, Product__r.Min_Amt_To_ClosedWon_On_Installment_Due__c, Opportunity__r.Installment_Due_Date__c, Opportunity__r.Re_Registration_Status__c, Opportunity__r.School__r.Name  FROM Payment__c WHERE Opportunity__c IN :setOfOppIds AND Payment_Status__c IN  :ProductHelper.getSetOfPaymentForApprovedStatusForPaymentObject()]) {
            Decimal paymentsAmount = mapOfOppIdVsPaymentsAmount.containsKey(objPayment.Opportunity__c) ? mapOfOppIdVsPaymentsAmount.get(objPayment.Opportunity__c) : 0;
            paymentsAmount += objPayment.Amount__c;
            mapOfOppIdVsPaymentsAmount.put(objPayment.Opportunity__c, paymentsAmount);
            mapOfOppIdVsPayment.put(objPayment.Opportunity__c,objPayment );
        }
        for (Id oppId : setOfOppIds) {
            Opportunity objOpp = new Opportunity(Id = oppId);
            Payment__c objPay = mapOfOppIdVsPayment.containsKey(oppId) ? mapOfOppIdVsPayment.get(oppId) : null;
            if (mapOfOppIdVsLineItemsAmount.containsKey(oppId) && mapOfOppIdVsPaymentsAmount.containsKey(oppId)) {
                if (mapOfOppIdVsPaymentsAmount.get(oppId) >= mapOfOppIdVsLineItemsAmount.get(oppId)) {
                    objOpp.StageName = 'Payment Made';
                    if (maoOfOppIdVsAccId.containsKey(oppId)) {
                        mapOfAccountToUpdate.put(maoOfOppIdVsAccId.get(oppId), new Account(Id=maoOfOppIdVsAccId.get(oppId), Admission_Payment_Status__c = 'Payment Made'));
                    }
                    if (objPay != null && objPay.Opportunity__r.StageName == 'Closed Won With Installment Due') {
                        objOpp.StageName = 'Closed Won';
                        objOpp.CloseDate = system.today();
                        objOpp.Installment_Due__c = false;
                        if (objPay.Opportunity__r.Account.Admission_Payment_Status__c == 'Installment Due' && objPay.Opportunity__r.Semester__c == '1') {
                            mapOfAccountToUpdate.put(maoOfOppIdVsAccId.get(oppId), new Account(Id=objPay.Opportunity__r.AccountId, Admission_Payment_Status__c = 'Payment Made'));
                        }
                    }
                    if (objPay != null && objPay.Opportunity__r.Semester__c != null && objPay.Opportunity__r.Semester__c != '1' && objOpp.StageName == 'Payment Made' && (objPay.Opportunity__r.Installment_Due_Date__c != null || objPay.Opportunity__r.Re_Registration_Status__c == 'Completed')) {
                        if (objPay.Opportunity__r.Semester__c == '3' && objPay.Opportunity__r.School__r.Name == 'VIT') {
                            objChangeRequestWrapper.setOfAccIdToChangeSpecialisation.add(objPay.Opportunity__r.AccountId);
                        }
                        objChangeRequestWrapper.setOfOppIdToChangeBatchOption.add(oppId);
                        objOpp.StageName = 'Closed Won';
                        objOpp.CloseDate = system.today();
                    }
                } else if(objPay.Product__r.Min_Amt_To_ClosedWon_On_Installment_Due__c != null && objPay.Product__r.Min_Amt_To_ClosedWon_On_Installment_Due__c > 0 && mapOfOppIdVsPaymentsAmount.get(oppId) >= objPay.Product__r.Min_Amt_To_ClosedWon_On_Installment_Due__c && objPay != null && objPay.Opportunity__r.Account.School__r.Name != null && ProductHelper.getSetOfSchoolWhereInstallmentDueIsAllowed().contains(objPay.Opportunity__r.Account.School__r.Name) && objPay.Opportunity__r.Installment_Due__c  ) {
                    objOpp.StageName = 'Closed Won With Installment Due';
                    if (maoOfOppIdVsAccId.containsKey(oppId)) {
                        mapOfAccountToUpdate.put(maoOfOppIdVsAccId.get(oppId), new Account(Id=maoOfOppIdVsAccId.get(oppId), Admission_Payment_Status__c = 'Installment Due'));
                    }
                } else {
                    objOpp.StageName = 'Pending Payment';
                    if (maoOfOppIdVsAccId.containsKey(oppId)) {
                        mapOfAccountToUpdate.put(maoOfOppIdVsAccId.get(oppId), new Account(Id=maoOfOppIdVsAccId.get(oppId), Admission_Payment_Status__c = 'Pending Payment'));
                    }
                }
            } else {
                objOpp.StageName = 'Pending Payment';
                if (maoOfOppIdVsAccId.containsKey(oppId)) {
                    mapOfAccountToUpdate.put(maoOfOppIdVsAccId.get(oppId),new Account(Id=maoOfOppIdVsAccId.get(oppId), Admission_Payment_Status__c = 'Pending Payment'));
                }
            }
            lstOppToUpdate.add(objOpp);
        }

        checkAndApproveChangeRequest(objChangeRequestWrapper);

        if (!lstOppToUpdate.isEmpty()) {
            update lstOppToUpdate;
        }
        if (!mapOfAccountToUpdate.values().isEmpty()) {
            update mapOfAccountToUpdate.values();
        }

    }

    public static void checkAndApproveChangeRequest(ChangeRequestWrapper objChangeRequestWrapper) {
        List<Change_Request__c> lstChangeRequestToUpdate = new List<Change_Request__c>();

        Set<Id> setOfAccIdToChangeSpecialisation = objChangeRequestWrapper.setOfAccIdToChangeSpecialisation;
        Set<Id> setOfOppIdToChangeBatchOption = objChangeRequestWrapper.setOfOppIdToChangeBatchOption;

        List<String> orConditions = new List<String>();
        
        if (setOfAccIdToChangeSpecialisation != null && !setOfAccIdToChangeSpecialisation.isEmpty()) {
            orConditions.add('(Account__c IN :setOfAccIdToChangeSpecialisation AND Type_of_Request__c = \'Specialisation Change - VIT\' AND New_Program_Specialisation__c != null)');
        }
        
        if (setOfOppIdToChangeBatchOption != null && !setOfOppIdToChangeBatchOption.isEmpty()) {
            orConditions.add('(Opportunity__c IN :setOfOppIdToChangeBatchOption AND Type_of_Request__c = \'Batch Option Change - VIT\' AND New_Batch_Option__c != null)');
        }

        if (orConditions.isEmpty()) {
            return;
        }
        
        String query = 'SELECT Id FROM Change_Request__c WHERE Status__c = \'New\'';
        
        query += ' AND (' + String.join(orConditions, ' OR ') + ')';
        
        List<Change_Request__c> lstChangeRequest = Database.query(query);
        
        for (Change_Request__c objChangeRequest : lstChangeRequest) {
            objChangeRequest.Status__c = 'Approved';
            lstChangeRequestToUpdate.add(objChangeRequest);
        }
        
        if (!lstChangeRequestToUpdate.isEmpty()) {
            update lstChangeRequestToUpdate;
        }
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 09-23-2024 
    * @param mapOfOppIdVsOpp 
    * @param setOfAccIds 
    **/
    public static void updateLineItemOnChanges( Map<Id, Opportunity> mapOfOppIdVsOpp, set<Id> setOfAccIds) {

        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry = new Map<Id, Map<Id, List<PricebookEntry>>>();
        List<OpportunityLineItem> lstOppLineItemToDelete = new List<OpportunityLineItem>();
        Map<Id, Scholarship_Application__c> mapOfAccIdVsDiscountPercent = new Map<Id, Scholarship_Application__c>();
        Map<Id, Scholarship_Application__c> mapOfOppIdVsUniversityRebateDiscount = new Map<Id, Scholarship_Application__c>();
        List<OpportunityLineItem> lstOppLineItemToInsert = new List<OpportunityLineItem>();
        Map<Id,Account> mapOfAccIdVsAcc = new Map<Id,Account>();

        if(!setOfAccIds.isEmpty()){
            mapOfAccIdVsAcc = new Map<Id,Account>([SELECT Id,Are_you_a_citizen_of_India__c FROM Account WHERE Id IN :setOfAccIds]);
        }

        if (!mapOfOppIdVsOpp.isEmpty() && !setOfAccIds.isEmpty()) {
            for (Scholarship_Application__c objScholarshipApp : [SELECT Id, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Account__c, Opportunity__c, Is_University_Rebate__c, Program_Scholarship__r.Discount_Amount__c, Program_Scholarship__r.Discount_Type__c FROM Scholarship_Application__c WHERE Account__c IN :setOfAccIds AND Scholarship_Status__c IN :ScholarshipApplicationHandler.setOfSchAppApprovedStatus ]) {
                if (objScholarshipApp.Is_University_Rebate__c && objScholarshipApp.Opportunity__c != null) {
                    mapOfOppIdVsUniversityRebateDiscount.put(objScholarshipApp.Opportunity__c, objScholarshipApp);
                } else {
                    mapOfAccIdVsDiscountPercent.put(objScholarshipApp.Account__c, objScholarshipApp);
                }
            }
            mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry = PricebookHelper.getTuitionProductPriceBookLst();
            lstOppLineItemToDelete = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :mapOfOppIdVsOpp.keySet() AND Product2.Family = 'Tuition Fee'];
            for (Id oppId : mapOfOppIdVsOpp.keySet()) {
                Opportunity objOpp = mapOfOppIdVsOpp.get(oppId);
                String taggedPriceBookId = String.isNotBlank(objOpp.Tagged_PriceBook__c) ? objOpp.Tagged_PriceBook__c : null;
                List<PricebookEntry> lstPriceBookEntry = mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry.get(taggedPriceBookId).get(objOpp.Program__c);

                Account objAccount = mapOfAccIdVsAcc.containsKey(objOpp.AccountId) ? mapOfAccIdVsAcc.get(objOpp.AccountId) : null;
                Decimal gstAmount = 0;
                PricebookEntry objGstPriceBookEntry = null;
                
                for (PricebookEntry objPriceBookEntry : lstPriceBookEntry) {
                    Decimal gstPercentage = objAccount.Are_you_a_citizen_of_India__c != 'No' && objPriceBookEntry.Product2.Is_GST_applicable__c && objPriceBookEntry.Product2.GST__c != null ? objPriceBookEntry.Product2.GST__c/100 : 1;
                    if (objOpp.Product__c != null && objPriceBookEntry.Product2Id == objOpp.Product__c && objAccount != null && objPriceBookEntry.Product2.Family == 'Tuition Fee' ) {
                        Decimal discountedAmount = mapOfAccIdVsDiscountPercent.containsKey(objOpp.AccountId) ? getDiscountedProductAmount(objPriceBookEntry.UnitPrice, mapOfAccIdVsDiscountPercent.containsKey(objOpp.AccountId), mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount__c, objPriceBookEntry.Product2.Family, mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount_Type__c, mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount_Amount__c) : 0;
                        Decimal discountAmountForUniversityRebate = mapOfOppIdVsUniversityRebateDiscount.containsKey(objOpp.Id) ? getDiscountedProductAmount(objPriceBookEntry.UnitPrice, mapOfOppIdVsUniversityRebateDiscount.containsKey(objOpp.Id), mapOfOppIdVsUniversityRebateDiscount.get(objOpp.Id).Program_Scholarship__r.Discount__c, objPriceBookEntry.Product2.Family, mapOfOppIdVsUniversityRebateDiscount.get(objOpp.Id).Program_Scholarship__r.Discount_Type__c, mapOfOppIdVsUniversityRebateDiscount.get(objOpp.Id).Program_Scholarship__r.Discount_Amount__c) : 0;
                        Decimal productPrice = objPriceBookEntry.UnitPrice - discountedAmount - discountAmountForUniversityRebate;
                        lstOppLineItemToInsert.add(createOppLineItem(objOpp.Id, objPriceBookEntry, productPrice));
                        gstAmount = gstPercentage != 1 ? ( productPrice * gstPercentage) + gstAmount : gstAmount;
                    } else if (objOpp.Semester__c == '1' && objAccount != null && objPriceBookEntry.Product2.Family == 'Application Fee' && gstPercentage != 1 ) {
                        gstAmount = (objPriceBookEntry.UnitPrice * gstPercentage) + gstAmount;
                    } else if (objPriceBookEntry.Product2.Family == 'GST') {
                        objGstPriceBookEntry = objPriceBookEntry;
                    }
                }
                if (objGstPriceBookEntry != null && gstAmount > 0) {
                    lstOppLineItemToInsert.add(createOppLineItem(objOpp.Id, objGstPriceBookEntry, gstAmount));
                }
            }
        }
        if (lstOppLineItemToDelete.size() > 0) {
            delete lstOppLineItemToDelete;
        }

        if (lstOppLineItemToInsert.size() > 0) {
            insert lstOppLineItemToInsert;
            Set<Id> setOfOppIds = new Set<Id>();
            for (OpportunityLineItem objOppLineItem : lstOppLineItemToInsert) {
                setOfOppIds.add(objOppLineItem.OpportunityId);
            }
            if (setOfOppIds.size() > 0) {
                changeOpportunityPaymentStatusOnProductChange(setOfOppIds);
            }
        }
    }

    public static void generateFutureSemester(Map<Id, Id> mapOfOppIdVsProductId, Map<Id, Opportunity> mapOfOppIdVsOpp, Set<Id> setOfProgramId) {
        List<Opportunity> lstOppToUpdate = new List<Opportunity>();
        Map<Id, Product2> mapOfProductIdVsProduct = new Map<Id, Product2>([SELECT Id, Semester__c FROM Product2 WHERE Id IN :mapOfOppIdVsProductId.values()]);
        Map<Id, Program__c> mapOfProgramIdVsProgram = new Map<Id, Program__c>([SELECT Id, Session_Gap__c FROM Program__c WHERE Id IN :setOfProgramId]);
        for (Id oppId : mapOfOppIdVsProductId.keySet()) {
            Product2 objProduct = mapOfProductIdVsProduct.get(mapOfOppIdVsProductId.get(oppId));
            Opportunity objOpp = mapOfOppIdVsOpp.get(oppId);
            Program__c objProgram = mapOfProgramIdVsProgram.get(objOpp.Program__c);
            if (objProduct != null && objProgram != null && String.isNotBlank(objProduct.Semester__c)) {
                List<String> semesters = objProduct.Semester__c.split(';');

                if (semesters.size() >= 2) {
                    lstOppToUpdate.add(new Opportunity(Id = oppId, Is_Future_Semester_Generated__c = true));
                    
                    Integer i = 1;
                    for (String sem : semesters) {
                        if (sem != objOpp.Semester__c) {
                            Date sessionDate = getSessionDate(Integer.valueOf(objOpp.Session_Year__c), objOpp.Session_Month__c, Integer.valueOf(i * objProgram.Session_Gap__c));
                            lstOppToUpdate.add(getGenerateNextOpportunity(sem, objOpp, sessionDate, 'Closed Won - Re-registration Pending', true, true));
                            i++;
                        }
                    }
                }
            }
        }
        if (lstOppToUpdate.size() > 0) {
            upsert lstOppToUpdate;
            insertZeroAmountLineItemForClosedWonReRegPending(lstOppToUpdate);
        }
    }

    public Static Date getSessionDate(Integer sessionYear, String sessionMonth, Integer sessionGap) {
        Date sessionDate = Date.newInstance(sessionYear, getMonthKeyFromMonthName(sessionMonth), 1);
        return sessionDate.addMonths(sessionGap);
    }

    public static void insertZeroAmountLineItemForClosedWonReRegPending(list<Opportunity> lstOpps) {
        List<OpportunityLineItem> lstOppLineItemToInsert = new List<OpportunityLineItem>();
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry = new Map<Id, Map<Id, List<PricebookEntry>>>();
        set<Id> setOfOppIds = new Set<Id>();
        for (Opportunity objOpp : lstOpps) {
            if (objOpp.Product__c != null && objOpp.StageName == 'Closed Won - Re-registration Pending' && objOpp.Program__c != null ) {
                setOfOppIds.add(objOpp.Id);
            }
        }
        if (!setOfOppIds.isEmpty()) {
            mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry = PricebookHelper.getTuitionProductPriceBookLst();
            for (Opportunity objOpp : [SELECT Id, Tagged_PriceBook__c, Program__c, Product__c, School__c, Batch__c FROM Opportunity WHERE ID IN :setOfOppIds]) {
                List<PricebookEntry> lstPriceBookEntry = mapOfPricebookIdVsMapOfProgramIdVsLstPricebookEntry.get(objOpp.Tagged_PriceBook__c).get(objOpp.Program__c);
                for (PricebookEntry objPriceBookEntry : lstPriceBookEntry) {
                    if (objPriceBookEntry.Product2Id == objOpp.Product__c) {
                        lstOppLineItemToInsert.add(createOppLineItem(objOpp.Id, objPriceBookEntry, 0));
                    }
                }
            }
            if (lstOppLineItemToInsert.size() > 0) {
                insert lstOppLineItemToInsert;
            }
        }
    }

    public static void verifyOpportunityAsPerPaymentVerification(Set<Id> setOfOppIds) {
        if (setOfOppIds == null || setOfOppIds.isEmpty()) return;

        List<Opportunity> lstOppToUpdate = new List<Opportunity>();
        Map<Id, Account> mapAccToUpdate = new Map<Id, Account>();

        for (Opportunity objOpp : [SELECT Id, Payment_Verified__c, AccountId, Semester__c, StageName, 
                                Account.Admission_Status__c, 
                                (SELECT Id, Amount__c FROM Payments__r WHERE Payment_Verified__c = true), 
                                (SELECT Id, UnitPrice FROM OpportunityLineItems) 
                                FROM Opportunity WHERE Id IN :setOfOppIds]) {

            if (objOpp.StageName == 'Closed Won') {
                continue; 
            }

            Decimal totalPaymentVerifiedAmount = 0;
            Decimal totalLineItemsAmount = 0;

            for (Payment__c objPayment : objOpp.Payments__r) {
                totalPaymentVerifiedAmount += (objPayment.Amount__c != null ? objPayment.Amount__c : 0);
            }
            for (OpportunityLineItem objOppLineItem : objOpp.OpportunityLineItems) {
                totalLineItemsAmount += (objOppLineItem.UnitPrice != null ? objOppLineItem.UnitPrice : 0);
            }

            Boolean isVerified = (totalLineItemsAmount > 0 && totalPaymentVerifiedAmount > 0 && totalPaymentVerifiedAmount >= totalLineItemsAmount);

            if (objOpp.Payment_Verified__c != isVerified) {
                lstOppToUpdate.add(new Opportunity(Id = objOpp.Id, Payment_Verified__c = isVerified));
            }

            if (objOpp.AccountId != null && objOpp.Semester__c == '1' && objOpp.Account.Admission_Status__c != 'Confirmed') {
                mapAccToUpdate.put(objOpp.AccountId, new Account(Id = objOpp.AccountId, Payment_Verified__c = isVerified)); 
            }
        }

        if (!lstOppToUpdate.isEmpty()) {
            update lstOppToUpdate;
        }
        if (!mapAccToUpdate.isEmpty()) {
            update mapAccToUpdate.values();
        }
    }

    public static Opportunity getGenerateNextOpportunity(String semester, Opportunity objOpp, Date sessionDate, String status, Boolean isReRegistration, Boolean isFutureSem) {
        Opportunity newOpportunity = new Opportunity();
        newOpportunity.Name = objOpp.Name + ' - ' + semester;
        newOpportunity.AccountId = objOpp.AccountId;
        newOpportunity.Semester__c = semester;
        newOpportunity.Session_Year__c = String.valueOf(sessionDate.year());
        newOpportunity.Session_Month__c = getMonthNameFromMonthKey(sessionDate.Month());
        newOpportunity.Product__c = objOpp.Product__c;
        newOpportunity.Program__c = objOpp.Program__c;
        newOpportunity.School__c = objOpp.School__c;
        newOpportunity.Batch__c = objOpp.Batch__c;
        newOpportunity.Service_Provider__c = objOpp.Service_Provider__c;
        newOpportunity.Is_Re_Registered__c = isReRegistration;
        newOpportunity.Is_Future_Semester_Generated__c = isFutureSem;
        newOpportunity.StageName = status;
        newOpportunity.CloseDate = Date.today();
        return newOpportunity;
    }

    public static Decimal getDiscountedProductAmount(Decimal productPrice, Boolean isDiscountApplicable, Decimal discountPercent, String productFamily, String discountType, Decimal discountAmount) {
        if (isDiscountApplicable && discountType == 'Amount' && discountAmount != null && discountAmount > 0 && productPrice != null && productPrice > 0 && productFamily == 'Tuition Fee') {
            return discountAmount;
        } else if (isDiscountApplicable && discountType != 'Amount' && discountPercent != null && discountPercent > 0 && productPrice != null && productPrice > 0 && productFamily == 'Tuition Fee') {
            return productPrice * discountPercent / 100;
        } else {
            return 0;
        }
    }

    public static Map<Integer, String> getMapOfMonthKeyVsMonth() {
        return  new Map<Integer, String>{
            1 => 'January',
            2 => 'February',
            3 => 'March',
            4 => 'April',
            5 => 'May',
            6 => 'June',
            7 => 'July',
            8 => 'August',
            9 => 'September',
            10 => 'October',
            11 => 'November',
            12 => 'December'
        };
    }

    public static Map<String, Integer> getMapOfMonthVsMonthKey() {
        return new Map<String, Integer>{
            'January' => 1,
            'February' => 2,
            'March' => 3,
            'April' => 4,
            'May' => 5,
            'June' => 6,
            'July' => 7,
            'August' => 8,
            'September' => 9,
            'October' => 10,
            'November' => 11,
            'December' => 12
        };
    }

    public static Integer getMonthKeyFromMonthName(String monthName) {
        return getMapOfMonthVsMonthKey().containsKey(monthName) ? getMapOfMonthVsMonthKey().get(monthName) : null;
    }

    public static String getMonthNameFromMonthKey(Integer monthKey) {
        return getMapOfMonthKeyVsMonth().containsKey(monthKey) ? getMapOfMonthKeyVsMonth().get(monthKey) : null;
    }

    public class ChangeRequestWrapper {
        public Set<Id> setOfAccIdToChangeSpecialisation {get; set;}
        public Set<Id> setOfOppIdToChangeBatchOption {get; set;}

        public ChangeRequestWrapper() {
            this.setOfAccIdToChangeSpecialisation = new Set<Id>();
            this.setOfOppIdToChangeBatchOption = new Set<Id>();
        }
    }
}