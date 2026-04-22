/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-07-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD')
public without sharing class SPPaymentShareHandler {

    /**
    * @description 
    * @author @BK | 17-03-2025 
    * @param mapOfOppIdsVsOpp 
    * @param mapOfOppIdsVsOldOpp 
    **/
    public void createSharesAfterOpportunityClosedWon(Map<Id, Opportunity> mapOfOppIdsVsOpp, Map<Id, Opportunity> mapOfOppIdsVsOldOpp ) {
        system.debug('createSharesAfterOpportunityClosedWon called.');
        if(mapOfOppIdsVsOpp.isEmpty()){
            return;
        }
        Map<Id,Program__c> mapOfProgramIdVsProgram = new Map<Id,Program__c>();
        List<SP_Payment_Transaction__c> lstSPPaymentTransition = new List<SP_Payment_Transaction__c>();
        List<Opportunity> lstOppToUpdate = new List<Opportunity>();

        // Collect all Program Ids
        Map<Id,Program__c> programs = getPrograms(mapOfOppIdsVsOpp.values());
        
        // Query all OpportunityLineItems at once
        Map<Id, Decimal> oppIdToTotalShareAmount = getTotalShareAmount(mapOfOppIdsVsOpp.keySet());

        // Collect all Key for SP Payment Share
        Set<String> setOfShareKey = getSetOfShareKey(mapOfOppIdsVsOpp.values(), oppIdToTotalShareAmount, programs);
        
        Map<string,Id> mapOfSPShareKeyVsSPShareId = getMapShareKeyVsShareIdForSP(setOfShareKey);
        
        for (Id oppId : mapOfOppIdsVsOpp.keySet()) {
            Opportunity objOpp = mapOfOppIdsVsOpp.get(oppId);
            Opportunity oldOpp = mapOfOppIdsVsOldOpp.get(oppId);
            Opportunity updateOpp = new Opportunity(Id = oppId);
            Date todayDate = Date.today();
            
            Program__c program = programs.get(objOpp.Program__c);
            Decimal totalShareAmount = oppIdToTotalShareAmount.get(oppId);
            
            if (totalShareAmount > 0 && program != null && program.SP_Share_Percentage__c != null && !objOpp.Is_SP_Share_Processed__c) {
                totalShareAmount = totalShareAmount / (program.School__r.Inclusion_Type__c  == 'Exclusive' && objOpp.Semester__c != '1' && objOpp.School_Name__c == 'UMASS' ? 1.18 : 1);
                Decimal totalSharePrice = (totalShareAmount * program.SP_Share_Percentage__c) / 100;
                List<ShareMonthlyDetails> lstShareMonthlyDetails = getLstOfShareOfMonth(objOpp.Service_Provider__c, todayDate, program.SP_Number_Of_Share__c, program.SP_First_Month_Percentage__c, objOpp.School__c, mapOfSPShareKeyVsSPShareId);
                for (ShareMonthlyDetails objShareMonthlyDetails: lstShareMonthlyDetails) {
                    System.debug(objShareMonthlyDetails);
                    System.debug('objShareMonthlyDetails --> ' +JSON.serialize(objShareMonthlyDetails) );
                    Decimal shareAmount = (totalSharePrice * objShareMonthlyDetails.percentage) / 100;
                    lstSPPaymentTransition.add(createSPPaymentTransition('Admission Commission - Credit', shareAmount.setScale(2, RoundingMode.HALF_UP), objShareMonthlyDetails.recordId, objShareMonthlyDetails.dueDate, oppId, objOpp.Student_Name__c + ' - Share', objOpp.AccountId, objShareMonthlyDetails.percentage, objOpp.School_Name__c, totalSharePrice.setScale(2, RoundingMode.HALF_UP), totalShareAmount.setScale(2, RoundingMode.HALF_UP), objOpp.School__c));
                }
                updateOpp.Is_SP_Share_Processed__c = true;
            }

            if (updateOpp.Is_SP_Share_Processed__c) {
                lstOppToUpdate.add(updateOpp);
            }
        }
        if (lstOppToUpdate.size() > 0) {
            update lstOppToUpdate;
        }
        if (lstSPPaymentTransition.size() > 0) {
            insert lstSPPaymentTransition;
        }
    }

    /**
    * @description 
    * @author @BK | 17-03-2025 
    * @param lstOppDetails 
    * @return Map<String, Id> 
    **/
    private Set<String> getSetOfShareKey(List<Opportunity> lstOpps, Map<Id, Decimal> oppIdToTotalShareAmount, Map<Id,Program__c> programs) {
        Set<String> setOfShareKey = new Set<String>();
        for (Opportunity opp : lstOpps) {
            Date dueDate = Date.today();
            Program__c program = programs.get(opp.Program__c);
            Decimal noOfShare = program.SP_Number_Of_Share__c;
            Decimal totalShareAmount = oppIdToTotalShareAmount.containsKey(opp.Id) ? oppIdToTotalShareAmount.get(opp.Id) : 0;

            for (Integer i = 1; i <= noOfShare; i++) { 
                dueDate = getDateOfMonthlyShare(dueDate);
                if (totalShareAmount > 0 && program != null && program.SP_Share_Percentage__c != null && !opp.Is_SP_Share_Processed__c) {
                    String key = opp.Service_Provider__c + '_' + OpportunityAndLineItemHelper.getMonthNameFromMonthKey(dueDate.month()) + '_' + String.valueOf(dueDate.year()) + '_' + opp.School__c;
                    setOfShareKey.add(key);
                }
                dueDate.addMonths(1);
            }
        }
        return setOfShareKey;
    }

    private Set<String> getSetOfShareKeyToTransfer(Id serviceProvider, Program__c objProgram, Date todayDueDate, Integer noOfShares) {
        Set<String> setOfShareKey = new Set<String>();
        Decimal noOfShare = noOfShares;
        Date dueDate = todayDueDate;
        for (Integer i = 1; i <= noOfShare; i++) { 
            dueDate = getDateOfMonthlyShare(dueDate);
            String key = serviceProvider + '_' + OpportunityAndLineItemHelper.getMonthNameFromMonthKey(dueDate.month()) + '_' + String.valueOf(dueDate.year()) + '_' + objProgram.School__c;
            setOfShareKey.add(key);
            dueDate.addMonths(1);
        }
        return setOfShareKey;
    }

    /**
    * @description 
    * @author @BK | 17-03-2025 
    * @param lstOpps 
    * @return Map<Id, Program__c> 
    **/
    private Map<Id, Program__c> getPrograms(List<Opportunity> lstOpps) {
        Set<Id> programIds = new Set<Id>();
        for (Opportunity opp : lstOpps) {
            if (opp.Program__c != null) {
                programIds.add(opp.Program__c);
            }
        }
        
        // Query all Programs at once
        Map<Id, Program__c> programs = new Map<Id, Program__c>([
            SELECT Id, SP_Share_Percentage__c, SP_Number_Of_Share__c, SP_First_Month_Percentage__c, School__r.Inclusion_Type__c 
            FROM Program__c 
            WHERE Id IN :programIds
        ]);

        return programs;
    }

    /**
    * @description 
    * @author @BK | 17-03-2025 
    * @param opportunityIds 
    * @return Map<Id, Decimal> 
    **/
    private Map<Id, Decimal> getTotalShareAmount(Set<Id> opportunityIds) {
        Set<String> setOfProductToBeIncludedForShare = new Set<String>{'Tuition Fee'};
        
        // Query all OpportunityLineItems at once
        Map<Id, Decimal> oppIdToTotalShareAmount = new Map<Id, Decimal>();
        for (AggregateResult ar : [
            SELECT OpportunityId, SUM(UnitPrice) unitPrice 
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :opportunityIds 
            AND (Product2.Family IN :setOfProductToBeIncludedForShare) 
            GROUP BY OpportunityId
        ]) {
            oppIdToTotalShareAmount.put((Id)ar.get('OpportunityId'), (Decimal)ar.get('unitPrice'));
        }

        return oppIdToTotalShareAmount;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param recordId 
    * @param todayDate 
    * @param noOfShare 
    * @param firstMonthPercentage 
    * @param shareTo 
    * @return List<ShareMonthlyDetails> 
    **/
    private List<ShareMonthlyDetails> getLstOfShareOfMonth(Id recordId, Date todayDate, Decimal noOfShare, Decimal firstMonthPercentage, Id schoolId, Map<string, Id> mapOfSPShareKeyVsSPShareId) {
        // Map<string, Id> mapOfSPShareKeyVsSPShareId = new Map<string, Id>();
        System.debug('mapOfSPShareKeyVsSPShareId --> ' +JSON.serialize(mapOfSPShareKeyVsSPShareId) );
        Decimal getRemainingPercentage = 100.00;
        List<ShareMonthlyDetails> lstShareMonthlyDetails = new List<ShareMonthlyDetails>();
        Date dueDate = todayDate;
        for (Integer i = 1; i <= noOfShare; i++) {
            dueDate = getDateOfMonthlyShare(dueDate);
            String key = recordId + '_' + OpportunityAndLineItemHelper.getMonthNameFromMonthKey(dueDate.month()) + '_' + String.valueOf(dueDate.year()) + '_' + schoolId;
            System.debug('Payment key ==>'+key);
            // mapOfSPShareKeyVsSPShareId.put(key, null);
            ShareMonthlyDetails objShareMonthlyDetails = new ShareMonthlyDetails();
            objShareMonthlyDetails.shareKey = key;
            objShareMonthlyDetails.dueDate = dueDate;
            objShareMonthlyDetails.recordId = mapOfSPShareKeyVsSPShareId.containsKey(objShareMonthlyDetails.shareKey) ? mapOfSPShareKeyVsSPShareId.get(objShareMonthlyDetails.shareKey) : null;
            if (i == 1) {
                objShareMonthlyDetails.percentage = firstMonthPercentage;
                getRemainingPercentage = getRemainingPercentage - firstMonthPercentage;

            } else {
                objShareMonthlyDetails.percentage = getRemainingPercentage / (noOfShare -1);
            }
            lstShareMonthlyDetails.add(objShareMonthlyDetails);
            dueDate.addMonths(1);
        }
        // if (shareTo == 'ServiceProvider') {
        //     mapOfSPShareKeyVsSPShareId = getMapShareKeyVsShareIdForSP(mapOfSPShareKeyVsSPShareId.keySet());
        // }
        // for (ShareMonthlyDetails objShareMonthlyDetails : lstShareMonthlyDetails) {
        //     objShareMonthlyDetails.recordId = mapOfSPShareKeyVsSPShareId.containsKey(objShareMonthlyDetails.shareKey) ? mapOfSPShareKeyVsSPShareId.get(objShareMonthlyDetails.shareKey) : null;
        // }
        return lstShareMonthlyDetails;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param setOfShareKey 
    * @return Map<string, Id> 
    **/
    private Map<string, Id> getMapShareKeyVsShareIdForSP(Set<String> setOfShareKey) {
        if(setOfShareKey.isEmpty()){
            return new Map<string, Id>();
        }
        System.debug('setOfShareKey --> ' +JSON.serialize(setOfShareKey) );
        Map<string, Id> mapOfSPShareKeyVsSPShareId = new Map<string, Id>();
        List<SP_Payment_Share__c> lstSpPayShareToCreate = new List<SP_Payment_Share__c>();
        for (SP_Payment_Share__c objSPPayShare :  [SELECT Id, Key__c FROM SP_Payment_Share__c WHERE Key__c IN:setOfShareKey]) {
            mapOfSPShareKeyVsSPShareId.put(objSPPayShare.Key__c, objSPPayShare.Id);
        }
        Set<String> setOfIdSpPayShareNotFound = new Set<String>();
        Set<String> spKeys = new Set<String>();
        for (String key : setOfShareKey) {
            spKeys.add(key.split('_')[0]);
            if (!mapOfSPShareKeyVsSPShareId.containsKey(key)) {
                setOfIdSpPayShareNotFound.add(key);
            }
        }
        Map<Id,String> mapOfServiceProvider = new Map<Id,String>();
      
        for(Service_Provider__c regionalName : [SELECT id,Reports_To__r.Name FROM Service_Provider__c WHERE Id IN :spKeys]){
            mapOfServiceProvider.put(regionalName.id,regionalName.Reports_To__r.Name);
        }
        for (String key : setOfIdSpPayShareNotFound) {
            List<String> lstKeySplit = key.split('_');         
            String regional_Office = lstKeySplit[0] != null ? mapOfServiceProvider.get(lstKeySplit[0]) : null;
            lstSpPayShareToCreate.add(createSPPaymentShare(lstKeySplit[0], lstKeySplit[1], lstKeySplit[2], lstKeySplit[3], regional_Office));
        }
        insert lstSpPayShareToCreate;
        for (SP_Payment_Share__c objSPPayShare :  [SELECT Id, Key__c FROM SP_Payment_Share__c WHERE Key__c IN:setOfShareKey]) {
            mapOfSPShareKeyVsSPShareId.put(objSPPayShare.Key__c, objSPPayShare.Id);
        }
        return mapOfSPShareKeyVsSPShareId;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param serviceProvider 
    * @param month 
    * @param year 
    * @return Id 
    **/
    public Id getSPPaymentShareId(Id serviceProvider, String month, String year, Id schoolId) {
        String key = serviceProvider + '_' + month + '_' + year + '_' + schoolId;
        List<SP_Payment_Share__c> lstPayShare = [SELECT Id FROM SP_Payment_Share__c WHERE Key__c=:key];
        if (lstPayShare.isEmpty()) {
            return createSPPaymentShareAndGetId(serviceProvider, month, year, schoolId);
        } else {
            return lstPayShare[0].Id;
        }

    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param serviceProvider 
    * @param month 
    * @param year 
    * @return SP_Payment_Share__c 
    **/
    private SP_Payment_Share__c createSPPaymentShare(String serviceProvider, String month, String year, String schoolId, String regionalOffice) { 
        return new SP_Payment_Share__c(Service_Provider__c = serviceProvider, Payment_Month__c = month, Payment_Year__c = year, School__c = schoolId,Regional_Office__c = regionalOffice);
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param transitionType 
    * @param Amount 
    * @param spSharePaymentId 
    * @param dueDate 
    * @param oppId 
    * @param narration 
    * @param accId 
    * @param commissionPercentage 
    * @param schoolName 
    * @param actualAmount 
    * @param productAmount 
    * @return SP_Payment_Transaction__c 
    **/
    private SP_Payment_Transaction__c createSPPaymentTransition(String transitionType, Decimal Amount, Id spSharePaymentId, Date dueDate, Id oppId, String narration, Id accId, Decimal commissionPercentage, String schoolName, Decimal actualAmount, Decimal productAmount, Id schoolId) {
        return new SP_Payment_Transaction__c(Account__c = accId, Amount__c = Amount, Date__c = Date.today(), Narration__c = narration, Opportunity__c = oppId, SP_Payment_Share__c = spSharePaymentId, Transaction_Type__c = transitionType, Due_Date__c = dueDate, Commission_Percentage__c = commissionPercentage, School__c = schoolName, Actual_Amount__c= actualAmount, Product_Amount__c=productAmount, University__c = schoolId);
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param serviceProvider 
    * @param month 
    * @param year 
    * @return Id 
    **/
    public Id createSPPaymentShareAndGetId(String serviceProvider, String month, String year, String schoolId) {
        SP_Payment_Share__c spPaymentShare = new SP_Payment_Share__c(Service_Provider__c = serviceProvider, Payment_Month__c = month, Payment_Year__c = year, School__c = schoolId);
        insert spPaymentShare;
        return spPaymentShare.Id;
    }

    /**
    * @description 
    * @author @BK | 19-03-2025 
    * @param mapOfOppIdVsRefundDetails 
    **/
    public void createSPShareDebitEntries(Map<Id,RefundDetails> mapOfOppIdVsRefundDetails) {
        Set<String> setSPName = new Set<String>();
        Map<String,Integer> mapSPNamevs = new Map<String,Integer>();
        List<Id> lstOppIds = new List<Id>(mapOfOppIdVsRefundDetails.keySet());
        List<SP_Payment_Transaction__c> lstSPTransaction = [SELECT id,Amount__c,Transaction_Type__c,Opportunity__c,Due_Date__c,SP_Payment_Share__r.Payment_Month__c,SP_Payment_Share__r.Payment_Year__c FROM SP_Payment_Transaction__c 
                                                            WHERE (Transaction_Type__c='Admission Commission - Credit' 
                                                            OR Transaction_Type__c='Adjustment - Debit')
                                                            AND Opportunity__c IN :lstOppIds];
        Map<Id,List<SP_Payment_Transaction__c>> mapOppIdVsSPTransaction = new Map<Id,List<SP_Payment_Transaction__c>>();
        if(!lstSPTransaction.isEmpty()) {
            for(SP_Payment_Transaction__c objSPTransaction : lstSPTransaction) {

                if(!mapOppIdVsSPTransaction.containsKey(objSPTransaction.Opportunity__c)) {
                    mapOppIdVsSPTransaction.put(objSPTransaction.Opportunity__c, new List<SP_Payment_Transaction__c>());
                }
                List<SP_Payment_Transaction__c> lst = mapOppIdVsSPTransaction.get(objSPTransaction.Opportunity__c);
                lst.add(objSPTransaction);
                mapOppIdVsSPTransaction.put(objSPTransaction.Opportunity__c, lst);

            }
            createICTransactionDebitRecord(mapOppIdVsSPTransaction, mapOfOppIdVsRefundDetails); 
        }   
    }

    /**
    * @description 
    * @author @BK | 07-04-2025 
    * @param mapOppIdVsSPTransaction 
    * @param mapOfOppIdVsRefundDetails 
    **/
    // public void createICTransactionDebitRecord(
    //     Map<Id, List<SP_Payment_Transaction__c>> mapOppIdVsSPTransaction,
    //     Map<Id, RefundDetails> mapOfOppIdVsRefundDetails
    // ) {
    //     final String CREDIT_TYPE = 'Admission Commission - Credit';
    //     final String DEBIT_TYPE = 'Adjustment - Debit';
    //     final String TRANSACTION_REASON = ' - Admission Cancelled';
    //     final Decimal EIGHTY_PERCENT = 0.8;
    //     // final Decimal TWENTY_PERCENT = 0.2;

    //     List<SP_Payment_Transaction__c> spPaymentTransactionsToInsert = new List<SP_Payment_Transaction__c>();
    //     Set<String> shareKeys = new Set<String>();

    //     Date today = Date.today();
    //     Boolean allowCurrentMonthShare = today.day() <= 10;

    //     Date currentMonthDueDate = getDueDateOfMonth(today);
    //     Date nextMonthDueDate = getDueDateOfNextMonth(currentMonthDueDate);

    //     // Prepare share keys
    //     for (RefundDetails refundDetail : mapOfOppIdVsRefundDetails.values()) {
    //         Opportunity opp = refundDetail.objOpp;
    //         if (allowCurrentMonthShare) {
    //             shareKeys.add(buildShareKey(opp, currentMonthDueDate));
    //         }
    //         shareKeys.add(buildShareKey(opp, nextMonthDueDate));
    //     }

    //     Map<String, Id> shareKeyToShareIdMap = getMapShareKeyVsShareIdForSP(shareKeys);

    //     for (Id oppId : mapOppIdVsSPTransaction.keySet()) {
    //         if (!mapOfOppIdVsRefundDetails.containsKey(oppId)) {
    //             continue;
    //         }

    //         RefundDetails refundDetail = mapOfOppIdVsRefundDetails.get(oppId);
    //         Opportunity opp = refundDetail.objOpp;
    //         Decimal refundedAmount = refundDetail.refundedAmount;
    //         Decimal spSharePercent = opp.Program__r.SP_Share_Percentage__c;

    //         if (spSharePercent == null || refundedAmount == null || refundedAmount <= 0) { 
    //             continue;
    //         }

    //         Decimal spRefundDebitAmount = refundedAmount * (spSharePercent / 100);
    //         if (spRefundDebitAmount <= 0) { 
    //             continue;
    //         }

    //         List<SP_Payment_Transaction__c> transactions = mapOppIdVsSPTransaction.get(oppId);
    //         Integer creditTotal = 0;
    //         Integer debitTotal = 0;
    //         Boolean futureCreditExists = false;

    //         for (SP_Payment_Transaction__c txn : transactions) {
    //             if (CREDIT_TYPE.equals(txn.Transaction_Type__c)) {
    //                 creditTotal += Integer.valueOf(txn.Amount__c);
    //                 if (txn.Due_Date__c != null && txn.Due_Date__c > today) {
    //                     futureCreditExists = true;
    //                 }
    //             } else if (DEBIT_TYPE.equals(txn.Transaction_Type__c)) {
    //                 debitTotal += Integer.valueOf(txn.Amount__c);
    //             }
    //         }

    //         Integer availableToDebit = creditTotal - debitTotal;
    //         if (availableToDebit <= 0) {
    //             continue;
    //         }

    //         if (futureCreditExists && allowCurrentMonthShare) {
    //             // 80-20 split across current + next month
    //             Decimal amount80 = (spRefundDebitAmount * EIGHTY_PERCENT).setScale(2, RoundingMode.HALF_UP);
    //             Decimal amount20 = spRefundDebitAmount - amount80;

    //             addSPTransaction(
    //                 spPaymentTransactionsToInsert,
    //                 DEBIT_TYPE,
    //                 Integer.valueOf(amount80),
    //                 shareKeyToShareIdMap.get(buildShareKey(opp, currentMonthDueDate)),
    //                 currentMonthDueDate,
    //                 opp,
    //                 oppId,
    //                 TRANSACTION_REASON
    //             );

    //             addSPTransaction(
    //                 spPaymentTransactionsToInsert,
    //                 DEBIT_TYPE,
    //                 Integer.valueOf(amount20),
    //                 shareKeyToShareIdMap.get(buildShareKey(opp, nextMonthDueDate)),
    //                 nextMonthDueDate,
    //                 opp,
    //                 oppId,
    //                 TRANSACTION_REASON
    //             );
    //         } else {
    //             // 100% debit for next month only
    //             addSPTransaction(
    //                 spPaymentTransactionsToInsert,
    //                 DEBIT_TYPE,
    //                 Integer.valueOf(spRefundDebitAmount),
    //                 shareKeyToShareIdMap.get(buildShareKey(opp, nextMonthDueDate)),
    //                 nextMonthDueDate,
    //                 opp,
    //                 oppId,
    //                 TRANSACTION_REASON
    //             );
    //         }
    //     }

    //     if (!spPaymentTransactionsToInsert.isEmpty()) {
    //         insert spPaymentTransactionsToInsert;
    //     }
    // }

    /**
    * @description 
    * @author @BK | 16-04-2025 
    * @param mapOppIdVsSPTransaction 
    * @param mapOfOppIdVsRefundDetails 
    **/
    public void createICTransactionDebitRecord(
        Map<Id, List<SP_Payment_Transaction__c>> mapOppIdVsSPTransaction,
        Map<Id, RefundDetails> mapOfOppIdVsRefundDetails
    ) {
        final String CREDIT_TYPE = 'Admission Commission - Credit';
        final String DEBIT_TYPE = 'Adjustment - Debit';
        final String TRANSACTION_REASON = ' - Admission Cancelled';

        List<SP_Payment_Transaction__c> spPaymentTransactionsToInsert = new List<SP_Payment_Transaction__c>();
        Set<String> shareKeys = new Set<String>();

        Date today = Date.today();

        // Prepare all share keys based on possible future dates
        for (RefundDetails refundDetail : mapOfOppIdVsRefundDetails.values()) {
            Opportunity opp = refundDetail.objOpp;

            Date thisMonthDue = getDueDateOfMonth(today);
            Date nextMonthDue = getDueDateOfNextMonth(thisMonthDue);
            Date nextToNextMonthDue = getDueDateOfNextMonth(nextMonthDue);

            shareKeys.add(buildShareKey(opp, thisMonthDue));
            shareKeys.add(buildShareKey(opp, nextMonthDue));
            shareKeys.add(buildShareKey(opp, nextToNextMonthDue));
        }

        Map<String, Id> shareKeyToShareIdMap = getMapShareKeyVsShareIdForSP(shareKeys);

        for (Id oppId : mapOppIdVsSPTransaction.keySet()) {
            if (!mapOfOppIdVsRefundDetails.containsKey(oppId)) {
                continue;
            }

            RefundDetails refundDetail = mapOfOppIdVsRefundDetails.get(oppId);
            Opportunity opp = refundDetail.objOpp;
            Decimal refundedAmount = refundDetail.refundedAmount;
            Decimal refundPercentage = refundDetail.refundPercentage;
            Decimal tuitionFee = refundDetail.tuitionFee;
            Decimal spSharePercent = opp.Program__r.SP_Share_Percentage__c;
            Decimal fmPercentage = (opp.Program__r.SP_First_Month_Percentage__c / 100); // First Month Percentage
            Decimal expectedReversal = (tuitionFee * (spSharePercent/100)) * (refundPercentage / 100);

            if (spSharePercent == null || refundedAmount == null || refundedAmount <= 0 || tuitionFee == null || tuitionFee <= 0) {
                continue;
            }

            if(refundPercentage == null || refundPercentage <= 0) {
                continue;
            }

            List<SP_Payment_Transaction__c> transactions = mapOppIdVsSPTransaction.get(oppId);
            Integer creditTotal = 0;
            Integer debitTotal = 0;
            List<Date> futureCreditDueDates = new List<Date>();

            for (SP_Payment_Transaction__c txn : transactions) {
                if (CREDIT_TYPE.equals(txn.Transaction_Type__c)) {
                    creditTotal += Integer.valueOf(txn.Amount__c);
                    if (txn.Due_Date__c != null) {
                        futureCreditDueDates.add(txn.Due_Date__c);
                    }
                } else if (DEBIT_TYPE.equals(txn.Transaction_Type__c)) {
                    debitTotal += Integer.valueOf(txn.Amount__c);
                }
            }

            if(debitTotal >= expectedReversal) {
                continue;
            }

            Integer availableToDebit = creditTotal - debitTotal;
            if (availableToDebit <= 0 || futureCreditDueDates.isEmpty()) {
                continue;
            }

            Decimal debitAmount = availableToDebit * (refundPercentage / 100);
            if (debitAmount <= 0) {
                continue;
            }

            futureCreditDueDates.sort(); // Sort to get earliest

            // First credit due date
            Date creditMonthDueDate = futureCreditDueDates[0];
            Boolean isAfter10thOfCreditMonth = today > Date.newInstance(creditMonthDueDate.year(), creditMonthDueDate.month(), Integer.valueOf(Label.Last_Date_For_SP_Share));
            Date nextMonthDueDate = !isAfter10thOfCreditMonth ? getDueDateOfNextMonth(creditMonthDueDate) : getDateOfMonthlyShare(today);

            System.debug('creditMonthDueDate --> ' + creditMonthDueDate);
            System.debug('nextMonthDueDate --> ' + nextMonthDueDate);
            System.debug('debitAmount --> ' + debitAmount);
            System.debug('availableToDebit --> ' + availableToDebit);
            System.debug('refundPercentage --> ' + refundPercentage);
            System.debug('spSharePercent --> ' + spSharePercent);
            System.debug('tuitionFee --> ' + tuitionFee);
            System.debug('expectedReversal --> ' + expectedReversal);
            System.debug('refundDetail --> ' + JSON.serialize(refundDetail));
            System.debug('isAfter10thOfCreditMonth --> ' + isAfter10thOfCreditMonth);
            System.debug('buildShareKey(opp, creditMonthDueDate) --> ' + buildShareKey(opp, creditMonthDueDate));
            System.debug('buildShareKey(opp, nextMonthDueDate) --> ' + buildShareKey(opp, nextMonthDueDate));

            if (isAfter10thOfCreditMonth) {
                // After 10th => 100% debit in next month of the credit share
                addSPTransaction(
                    spPaymentTransactionsToInsert,
                    DEBIT_TYPE,
                    Integer.valueOf(debitAmount),
                    shareKeyToShareIdMap.get(buildShareKey(opp, nextMonthDueDate)),
                    nextMonthDueDate,
                    opp,
                    oppId,
                    TRANSACTION_REASON
                );
            } else {
                // Before or on 10th => Split 80-20 across credit month and next
                Decimal amount80 = (debitAmount * fmPercentage).setScale(2, RoundingMode.HALF_UP);
                Decimal amount20 = debitAmount - amount80;

                addSPTransaction(
                    spPaymentTransactionsToInsert,
                    DEBIT_TYPE,
                    Integer.valueOf(amount80),
                    shareKeyToShareIdMap.get(buildShareKey(opp, creditMonthDueDate)),
                    creditMonthDueDate,
                    opp,
                    oppId,
                    TRANSACTION_REASON
                );

                // Check if amount20 is valid
                if(amount20 == null || amount20 <= 0) {
                    continue;
                }
                // Add 20% to next month
                addSPTransaction(
                    spPaymentTransactionsToInsert,
                    DEBIT_TYPE,
                    Integer.valueOf(amount20),
                    shareKeyToShareIdMap.get(buildShareKey(opp, nextMonthDueDate)),
                    nextMonthDueDate,
                    opp,
                    oppId,
                    TRANSACTION_REASON
                );
            }
        }

        System.debug('spPaymentTransactionsToInsert size --> ' + spPaymentTransactionsToInsert.size());
        if (!spPaymentTransactionsToInsert.isEmpty()) {
            insert spPaymentTransactionsToInsert;
        }
    }


    // Helper to build SP Share Key
    private Date getDueDateOfMonth(Date dueDate) {
        return Date.newInstance(dueDate.year(), dueDate.month(), 20);
    }
    
    /**
    * @description 
    * @author @BK | 07-04-2025 
    * @param date 
    * @return Date 
    **/
    private Date getDueDateOfNextMonth(Date dueDate) {
        Integer nextMonth = dueDate.month() == 12 ? 1 : dueDate.month() + 1;
        Integer nextYear = dueDate.month() == 12 ? dueDate.year() + 1 : dueDate.year();
        return Date.newInstance(nextYear, nextMonth, 20);
    }
    
    /**
    * @description 
    * @author @BK | 07-04-2025 
    * @param opp 
    * @param date 
    * @return String 
    **/
    private String buildShareKey(Opportunity opp, Date dueDate) {
        return opp.Service_Provider__c + '_' +
            OpportunityAndLineItemHelper.getMonthNameFromMonthKey(dueDate.month()) + '_' +
            String.valueOf(dueDate.year()) + '_' +
            opp.School__c;
    }
    
    /**
    * @description 
    * @author @BK | 07-04-2025 
    * @param txns 
    * @param txnType 
    * @param amount 
    * @param shareId 
    * @param dueDate 
    * @param opp 
    * @param oppId 
    * @param reason 
    **/
    private void addSPTransaction(
        List<SP_Payment_Transaction__c> txns,
        String txnType,
        Integer amount,
        Id shareId,
        Date dueDate,
        Opportunity opp,
        Id oppId,
        String reason
    ) {
        System.debug('addSPTransaction called. - ' + txnType + ' - ' + amount + ' - ' + shareId + ' - ' + dueDate + ' - ' + oppId);
        System.debug('addSPTransaction called. - ' + oppId + ' - ' + opp.Student_Name__c + ' - ' + reason);
        System.debug(txns.size() + ' - ' + txnType + ' - ' + amount + ' - ' + shareId + ' - ' + dueDate + ' - ' + oppId);
        if (shareId == null || amount == null || amount <= 0) {
            return;
        }
    
        txns.add(createSPPaymentTransition(
            txnType,
            amount,
            shareId,
            dueDate,
            oppId,
            opp.Student_Name__c + reason,
            opp.AccountId,
            null,
            opp.School_Name__c,
            null,
            null,
            opp.School__c
        ));
    }


    /**
    * @description 
    * @author @BK | 19-03-2025 
    * @param lstRefundDetails 
    * @return Set<String> 
    **/
    // private Set<String> getSetOfShareKeyForDebitEntires(List<RefundDetails> lstRefundDetails) {
    //     Set<String> setOfShareKey = new Set<String>();
    //     for (RefundDetails rd : lstRefundDetails) {
    //         Opportunity opp = rd.objOpp;
    //         Date dueDate = getDateOfMonthlyShare(Date.today());
    //         String key = opp.Service_Provider__c + '_' + OpportunityAndLineItemHelper.getMonthNameFromMonthKey(dueDate.month()) + '_' + String.valueOf(dueDate.year()) + '_' + opp.School__c;
    //         setOfShareKey.add(key);
    //     }
    //     return setOfShareKey;
    // }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @param today 
    * @return Date 
    **/
    private Date getDateOfMonthlyShare(Date today) {
        Integer day = today.day(); 
        Integer month;
        Integer year;
        if (day <= Integer.valueOf(Label.Last_Date_For_SP_Share)) {
            // If today is before the 10th, use the current month and year
            month = today.month();
            year = today.year();
        } else {
            // If today is the 11th or later, get the next month
            month = today.month() + 1;
            year = today.year();
            
            // If the next month is January (13th month of the year), increment the year and set month to 1 (January)
            if (month > 12) {
                month = 1;
                year += 1;
            }
        }
        return Date.newInstance(year, month, 20);
    }

    @InvocableMethod(label='Transfer to Another SP' description='Transfer to Another SP')
    public static List<showToastResponse> transferSharesToAnotherSP(List<TransferShareDetail> lstTransferShareDetail){
        final String CREDIT_TYPE = 'Admission Commission - Credit';
        final String DEBIT_TYPE = 'Adjustment - Debit';
        final String TRANSACTION_REASON = ' - Admission Cancelled';
        Set<String> setOfProductToBeIncludedForShare = new Set<String>{'Tuition Fee'};
        Date todayDate = Date.today();
        Savepoint spRB = Database.setSavepoint();
        try {
            Id accId = lstTransferShareDetail[0].accId;
            Id newSpId = lstTransferShareDetail[0].spId;
            List<Opportunity> lstOpp = [SELECT Id, AccountId, Account.Program__c, Account.Service_Provider__c, Account.Program__r.SP_Number_Of_Share__c, Account.Program__r.SP_First_Month_Percentage__c, School__c, Student_Name__c, School_Name__c, (SELECT Id, Transaction_Type__c, Amount__c, SP_Payment_Share__c, SP_Payment_Share__r.Service_Provider__c FROM SP_Payment_Transactions__r), (select unitPrice 
                                        from OpportunityLineItems
                                        where (Product2.Family IN :setOfProductToBeIncludedForShare) ) FROM Opportunity WHERE AccountId = :accId];
            Id oldSPId = lstOpp[0].Account.Service_Provider__c;
            Program__c objProgram = [SELECT Id, School__c, SP_Number_Of_Share__c, SP_Share_Percentage__c FROM Program__c WHERE Id = :lstOpp[0].Account.Program__c LIMIT 1];

            Service_Provider_Counsellor__c spCounsellor = [SELECT Id, OwnerId FROM Service_Provider_Counsellor__c WHERE Service_Provider__c = :newSpId AND IsActive__c = true LIMIT 1];
            List<Document__c> lstDoc = new List<Document__c>();
            List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
            for (Account objAccount : [SELECT Id, (SELECT Id FROM Documents__r), (SELECT Id FROM Loan_Details__r) FROM Account WHERE Id = :accId LIMIT 1]) {
                if (objAccount.Documents__r.size() > 0) {
                    for (Document__c objDoc : objAccount.Documents__r) {
                        lstDoc.add(new Document__c(Id = objDoc.Id, OwnerId = spCounsellor.OwnerId));
                    }
                }
                if (objAccount.Loan_Details__r.size() > 0) {
                    for (Loan_Details__c objLoanDetail : objAccount.Loan_Details__r) {
                        lstLoanDetails.add(new Loan_Details__c(Id = objLoanDetail.Id, OwnerId = spCounsellor.OwnerId));
                    }
                }
            }

            SPPaymentShareHandler SPPaymentShareHandler = new SPPaymentShareHandler();
            Set<String> setOfShareKey = SPPaymentShareHandler.getSetOfShareKeyToTransfer(oldSPId, objProgram, todayDate, 1);
            setOfShareKey.addAll(SPPaymentShareHandler.getSetOfShareKeyToTransfer(newSpId, objProgram, todayDate, Integer.valueOf(objProgram.SP_Number_Of_Share__c)));
            Map<string,Id> mapOfSPShareKeyVsSPShareId = SPPaymentShareHandler.getMapShareKeyVsShareIdForSP(setOfShareKey);
            List<SP_Payment_Transaction__c> lstSPPaymentTransition = new List<SP_Payment_Transaction__c>();
            Map<Id, Opportunity> mapOfIdVsOpp = new Map<Id, Opportunity>();
            Map<Id, Account> mapOfIdVsAcc = new Map<Id, Account>();
            List<Service_Provider__c> lstSP = [SELECT Id, Reports_To__r.Name FROM Service_Provider__c WHERE Id =:newSpId LIMIT 1 ];
            for (Opportunity objOpp : lstOpp) {
                oldSPId = objOpp.Account.Service_Provider__c;
                mapOfIdVsOpp.put(objOpp.Id, new Opportunity(Id = objOpp.Id, Service_Provider__c = newSpId));
                mapOfIdVsAcc.put(objOpp.AccountId, new Account(Id = objOpp.AccountId, Service_Provider__c = newSpId, Regional_Sales__c = lstSP[0].Reports_To__r.Name, Student_Counsellor__c = spCounsellor.Id ));
                if (objOpp.SP_Payment_Transactions__r.size() > 0) {
                    Decimal creditAmount = 0;
                    Decimal debitAmount = 0;
                    for (SP_Payment_Transaction__c objSPaymentTransition : objOpp.SP_Payment_Transactions__r) {
                        if (objSPaymentTransition.SP_Payment_Share__r.Service_Provider__c == oldSPId) {
                            if (objSPaymentTransition.Transaction_Type__c == CREDIT_TYPE) {
                                creditAmount += objSPaymentTransition.Amount__c;
                            } else if (objSPaymentTransition.Transaction_Type__c == DEBIT_TYPE) {
                                debitAmount += objSPaymentTransition.Amount__c;
                            }
                        }
                    }
                    if (creditAmount > 0) {
                        Decimal totalSharePrice = creditAmount;
                        List<ShareMonthlyDetails> lstShareMonthlyDetails = SPPaymentShareHandler.getLstOfShareOfMonth(oldSPId, todayDate, objOpp.Account.Program__r.SP_Number_Of_Share__c, objOpp.Account.Program__r.SP_First_Month_Percentage__c, objOpp.School__c, mapOfSPShareKeyVsSPShareId);
                        ShareMonthlyDetails objShareMonthlyDetails = lstShareMonthlyDetails[0];
                        lstSPPaymentTransition.add(SPPaymentShareHandler.createSPPaymentTransition(DEBIT_TYPE, totalSharePrice.setScale(2, RoundingMode.HALF_UP), objShareMonthlyDetails.recordId, objShareMonthlyDetails.dueDate, objOpp.Id, objOpp.Student_Name__c + ' - Share', objOpp.AccountId, objShareMonthlyDetails.percentage, objOpp.School_Name__c, totalSharePrice.setScale(2, RoundingMode.HALF_UP), creditAmount.setScale(2, RoundingMode.HALF_UP), objOpp.School__c));
                    }
                    if (debitAmount > 0) {
                        Decimal totalSharePrice = debitAmount;
                        List<ShareMonthlyDetails> lstShareMonthlyDetails = SPPaymentShareHandler.getLstOfShareOfMonth(oldSPId, todayDate, objOpp.Account.Program__r.SP_Number_Of_Share__c, objOpp.Account.Program__r.SP_First_Month_Percentage__c, objOpp.School__c, mapOfSPShareKeyVsSPShareId);
                        for (ShareMonthlyDetails objShareMonthlyDetails: lstShareMonthlyDetails) {
                            System.debug(objShareMonthlyDetails);
                            System.debug('objShareMonthlyDetails --> ' +JSON.serialize(objShareMonthlyDetails) );
                            Decimal shareAmount = (totalSharePrice * objShareMonthlyDetails.percentage) / 100;
                            lstSPPaymentTransition.add(SPPaymentShareHandler.createSPPaymentTransition(CREDIT_TYPE, shareAmount.setScale(2, RoundingMode.HALF_UP), objShareMonthlyDetails.recordId, objShareMonthlyDetails.dueDate, objOpp.Id, objOpp.Student_Name__c + ' - Share', objOpp.AccountId, objShareMonthlyDetails.percentage, objOpp.School_Name__c, totalSharePrice.setScale(2, RoundingMode.HALF_UP), debitAmount.setScale(2, RoundingMode.HALF_UP), objOpp.School__c));
                        }
                    }
                }
                if (objOpp.OpportunityLineItems.size() > 0) {
                    Decimal totalShareAmount = 0;
                    for (OpportunityLineItem objOppLineItem : objOpp.OpportunityLineItems) {
                        totalShareAmount += objOppLineItem.unitPrice;
                    }
                    if (totalShareAmount > 0) {
                        Decimal totalSharePrice = (totalShareAmount * objProgram.SP_Share_Percentage__c) / 100;
                        List<ShareMonthlyDetails> lstShareMonthlyDetails = SPPaymentShareHandler.getLstOfShareOfMonth(newSpId, todayDate, objOpp.Account.Program__r.SP_Number_Of_Share__c, objOpp.Account.Program__r.SP_First_Month_Percentage__c, objOpp.School__c, mapOfSPShareKeyVsSPShareId);
                        for (ShareMonthlyDetails objShareMonthlyDetails: lstShareMonthlyDetails) {
                            System.debug(objShareMonthlyDetails);
                            System.debug('objShareMonthlyDetails --> ' +JSON.serialize(objShareMonthlyDetails) );
                            Decimal shareAmount = (totalSharePrice * objShareMonthlyDetails.percentage) / 100;
                            lstSPPaymentTransition.add(SPPaymentShareHandler.createSPPaymentTransition(CREDIT_TYPE, shareAmount.setScale(2, RoundingMode.HALF_UP), objShareMonthlyDetails.recordId, objShareMonthlyDetails.dueDate, objOpp.Id, objOpp.Student_Name__c + ' - Share', objOpp.AccountId, objShareMonthlyDetails.percentage, objOpp.School_Name__c, totalSharePrice.setScale(2, RoundingMode.HALF_UP), totalShareAmount.setScale(2, RoundingMode.HALF_UP), objOpp.School__c));
                        }
                    }
                }
            }
            if (!mapOfIdVsOpp.isEmpty()) {
                update mapOfIdVsOpp.values();
            }
            if (!mapOfIdVsAcc.isEmpty()) {
                update mapOfIdVsAcc.values();
            }

            if (lstSPPaymentTransition.size() > 0) {
                insert lstSPPaymentTransition;
            }
            if (lstDoc.size() > 0) {
                update lstDoc;
            }
            if (lstLoanDetails.size() > 0) {
                update lstLoanDetails;
            }
            showToastResponse showToastResponse = new showToastResponse();
            showToastResponse.mode = 'dismissable';
            showToastResponse.variant = 'success';
            showToastResponse.title = 'Success';
            showToastResponse.toastMessage = 'Transferred to Another SP Successfully';
            return new List<showToastResponse>{showToastResponse};
        } catch (Exception e) {
            Database.rollback(spRB);
            showToastResponse showToastResponse = new showToastResponse();
            showToastResponse.mode = 'dismissable';
            showToastResponse.variant = 'error';
            showToastResponse.title = 'Error';
            showToastResponse.toastMessage = 'Failed to Transfer ' + e.getMessage() + ' ' + e.getStackTraceString() + ' ' + e.getLineNumber() + ' ' + e.getCause() + ' ';
            return new List<showToastResponse>{showToastResponse};
        }
    }

    

    public class ShareMonthlyDetails {
        public Id recordId; //recordId
        public Date dueDate;
        public decimal percentage;
        public string shareKey;
        public string shareTo;
    }

    public class RefundDetails {
        public Opportunity objOpp;
        public Decimal refundedAmount;
        public Decimal refundPercentage;
        public Decimal tuitionFee;
    }

    public class TransferShareDetail {
        @InvocableVariable
        public Id accId;
        @InvocableVariable
        public Id spId;
    }

    public class showToastResponse {
        @InvocableVariable
        public String mode;
        @InvocableVariable
        public String variant;
        @InvocableVariable
        public String title;
        @InvocableVariable
        public String toastMessage;
    }
}