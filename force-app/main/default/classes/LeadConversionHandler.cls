/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 03-30-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class LeadConversionHandler {
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param setOfleadIdsToConvert
     **/
    public void convertLead(Set<Id> setOfleadIdsToConvert) {
        List<Database.LeadConvert> leadConvertLst = new List<Database.LeadConvert>();
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        
        
        for(Id leadId : setOfleadIdsToConvert) {
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(leadId);
            leadConvert.setConvertedStatus(convertStatus.MasterLabel);
            leadConvertLst.add(leadConvert);
        }
        
        if (!leadConvertLst.isEmpty()) {
            List<Database.LeadConvertResult> leadConvertedResults = Database.convertLead(leadConvertLst);
            transferRelatedRecordsFromLeadToAccountOrOpportunity(leadConvertedResults);
        }
        
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param leadConvertedResults
     **/
    public void transferRelatedRecordsFromLeadToAccountOrOpportunity(List<Database.LeadConvertResult> leadConvertedResults) {
        Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId = new Map<Id, Map<String, Id>>();
        for (Database.LeadConvertResult leadConvertResult : leadConvertedResults) {
            if (leadConvertResult.isSuccess()) {
                mapOfLeadIdVsMapOfObjectNameVsObjectId.put(leadConvertResult.getLeadId(), new Map<String, Id>{'AccountId' => leadConvertResult.getAccountId(), 'OpportunityId' => leadConvertResult.getOpportunityId(), 'ContactId' => leadConvertResult.getContactId()});
            } else {
                System.debug('Lead conversion failed for lead Id: ' + leadConvertResult.getLeadId());
                System.debug(leadConvertResult.getErrors());
            }
        }
        copyFieldsFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferWorkExperienceFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferDocumentsFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferScholarshipApplicationFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferDEBDetailsFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferPaymentInitiatedFromLeadToOpportunity(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferPaymentsFromLeadToOpportunity(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        updateAccountFieldsOnChanges(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        createLineItemOnDefaultProduct(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferLoanDetailsFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferCasesFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
        transferErrorLogFromLeadToAccount(mapOfLeadIdVsMapOfObjectNameVsObjectId);
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 04-11-2025
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void copyFieldsFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Account> lstAccountToUpdate = new List<Account>();
        List<Lead> lstLead = [SELECT Id, Aadhar_Number__c,School__r.Name,Countrycode,PostalCode,Street,Current_Area__c,City,StateCode,Residential_Address__City__s,Residential_Address__StateCode__s, Document_Submitted_Date_Time__c, Residential_Address__PostalCode__s, Residential_Address__CountryCode__s,Residential_Address__Street__s,
        Degree_Institution_Address__City__s,Degree_Institution_Address__StateCode__s, Degree_Institution_Address__PostalCode__s, Degree_Institution_Address__CountryCode__s,Degree_Institution_Address__Street__s,
        Permanent_Address__City__s,Permanent_Address__StateCode__s, Permanent_Address__PostalCode__s, Permanent_Address__CountryCode__s,Permanent_Address__Street__s FROM Lead WHERE Id IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet()];
        for (Lead objLead : lstLead) {
            Account objAcc = new Account();
            objAcc.Id = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objLead.Id).get('AccountId');
            
            objAcc.Aadhar_Number__c = objLead.Aadhar_Number__c;
            objAcc.First_Document_Submitted_Date_Time__c = objLead.Document_Submitted_Date_Time__c;
            objAcc.ShippingStreet = objLead.Street;
            objAcc.ShippingCity = objLead.City;
            objAcc.ShippingStateCode = objLead.StateCode;
            objAcc.ShippingPostalCode = objLead.PostalCode;
            objAcc.ShippingCountryCode = objLead.Countrycode;
            if(String.isNotBlank(objLead.Residential_Address__PostalCode__s)){
                objAcc.ShippingStreet = objLead.Residential_Address__Street__s;
                objAcc.ShippingCity = objLead.Residential_Address__City__s;
                objAcc.ShippingStateCode = objLead.Residential_Address__StateCode__s;
                objAcc.ShippingPostalCode = objLead.Residential_Address__PostalCode__s;
                objAcc.ShippingCountryCode = objLead.Residential_Address__CountryCode__s;
            }
            
            
            
            if (String.isNotBlank(objLead.Permanent_Address__PostalCode__s)) {
                objAcc.BillingStreet = objLead.Permanent_Address__Street__s;
                objAcc.BillingCity = objLead.Permanent_Address__City__s;
                objAcc.BillingStateCode = objLead.Permanent_Address__StateCode__s;
                objAcc.BillingPostalCode = objLead.Permanent_Address__PostalCode__s;
                objAcc.BillingCountryCode = objLead.Permanent_Address__CountryCode__s;
            }
            
            objAcc.Degree_Institution_Address__Street__s = objLead.Degree_Institution_Address__Street__s;
            objAcc.Degree_Institution_Address__City__s = objLead.Degree_Institution_Address__City__s;
            objAcc.Degree_Institution_Address__StateCode__s = objLead.Degree_Institution_Address__StateCode__s;
            objAcc.Degree_Institution_Address__PostalCode__s = objLead.Degree_Institution_Address__PostalCode__s;
            objAcc.Degree_Institution_Address__CountryCode__s = objLead.Degree_Institution_Address__CountryCode__s;
            
            lstAccountToUpdate.add(objAcc);
        }
        if (lstAccountToUpdate.size() > 0) {
            update lstAccountToUpdate;
        }
    }
    
    
    
    /**
     * @description
     * @author
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferLoanDetailsFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Loan_Details__c> lstLoanDetails = new List<Loan_Details__c>();
        List<Loan_Details__c> lstLoanDetailsToTransfer = [SELECT Id,Lead__c,Opportunity__c,Account__c FROM Loan_Details__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Opportunity__c = null];
        
        for (Loan_Details__c objLoanDetails : lstLoanDetailsToTransfer) {
            objLoanDetails.Opportunity__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objLoanDetails.Lead__c).get('OpportunityId');
            objLoanDetails.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objLoanDetails.Lead__c).get('AccountId');
            objLoanDetails.Lead__c = null;
            lstLoanDetails.add(objLoanDetails);
        }
        if (!lstLoanDetails.isEmpty()) {
            update lstLoanDetails;
        }
    }
    
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferWorkExperienceFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Work_Experience__c> lstWorkExpUpdate = new List<Work_Experience__c>();
        List<Work_Experience__c> lstWorkToTransfer = [SELECT Id,Lead__c,Account__c FROM Work_Experience__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Account__c = null];
        
        for (Work_Experience__c objWork : lstWorkToTransfer) {
            objWork.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objWork.Lead__c).get('AccountId');
            objWork.Lead__c = null;
            lstWorkExpUpdate.add(objWork);
        }
        if (!lstWorkExpUpdate.isEmpty()) {
            update lstWorkExpUpdate;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferDocumentsFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Document__c> lstDocumentUpdate = new List<Document__c>();
        List<Document__c> lstDocumentToTransfer = [SELECT Id,Lead__c,Account__c, Lead__r.Email FROM Document__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Account__c = null];
        
        for (Document__c objDoc : lstDocumentToTransfer) {
            objDoc.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objDoc.Lead__c).get('AccountId');
            objDoc.Lead__c = null;
            objDoc.Email__c = objDoc.Lead__r.Email;
            lstDocumentUpdate.add(objDoc);
        }
        if (!lstDocumentUpdate.isEmpty()) {
            update lstDocumentUpdate;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 08-12-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferScholarshipApplicationFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Scholarship_Application__c> lstSchApplicationUpdate = new List<Scholarship_Application__c>();
        List<Scholarship_Application__c> lstSchApplicationToTransfer = [SELECT Id,Lead__c,Account__c FROM Scholarship_Application__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Account__c = null];
        
        for (Scholarship_Application__c objSchApp : lstSchApplicationToTransfer) {
            objSchApp.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objSchApp.Lead__c).get('AccountId');
            objSchApp.Lead__c = null;
            lstSchApplicationUpdate.add(objSchApp);
        }
        if (!lstSchApplicationUpdate.isEmpty()) {
            update lstSchApplicationUpdate;
        }
    }
    
    public void transferDEBDetailsFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<DEB_Detail__c> lstDEBDetailsUpdate = new List<DEB_Detail__c>();
        List<DEB_Detail__c> lstDEBDetialsToTransfer = [SELECT Id,Lead__c,Account__c FROM DEB_Detail__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Account__c = null];
        
        for (DEB_Detail__c objDEBDetails : lstDEBDetialsToTransfer) {
            objDEBDetails.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objDEBDetails.Lead__c).get('AccountId');
            objDEBDetails.Lead__c = null;
            lstDEBDetailsUpdate.add(objDEBDetails);
        }
        if (!lstDEBDetailsUpdate.isEmpty()) {
            update lstDEBDetailsUpdate;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferPaymentInitiatedFromLeadToOpportunity(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Payment_Initiated__c> lstPayInitiatedUpdate = new List<Payment_Initiated__c>();
        List<Payment_Initiated__c> lstPayInitiatedToTransfer = [SELECT Id,Lead__c,Opportunity__c FROM Payment_Initiated__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Opportunity__c = null];
        
        for (Payment_Initiated__c objPayInitiated : lstPayInitiatedToTransfer) {
            objPayInitiated.Opportunity__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objPayInitiated.Lead__c).get('OpportunityId');
            objPayInitiated.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objPayInitiated.Lead__c).get('AccountId');
            objPayInitiated.Lead__c = null;
            lstPayInitiatedUpdate.add(objPayInitiated);
        }
        if (!lstPayInitiatedUpdate.isEmpty()) {
            update lstPayInitiatedUpdate;
        }
    }
    
    public void transferErrorLogFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Error_Log__c> lstErrorLogDetails = new List<Error_Log__c>();
        List<Error_Log__c> lstErrorLogToTransfer = [Select Account__c,Assigned_To__c,CreatedById,Comments__c,Error__c,Error_Code__c,Name,Error_Context__c,Error_Timestamp__c,LastModifiedById,Lead__c,OwnerId,User_Error_Message__c,
Error_Status__c,Error_Source__c,Error_Name__c,Error_Message__c from Error_Log__c where Lead__c IN : mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Account__c = null];
        
        for (Error_Log__c objErrorLogDetails : lstErrorLogToTransfer) {
            //objLoanDetails.Opportunity__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objLoanDetails.Lead__c).get('OpportunityId');
            objErrorLogDetails.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objErrorLogDetails.Lead__c).get('AccountId');
            objErrorLogDetails.Lead__c = null;
            lstErrorLogDetails.add(objErrorLogDetails);
        }
        if (!lstErrorLogDetails.isEmpty()) {
            update lstErrorLogDetails;
        }
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-25-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void transferPaymentsFromLeadToOpportunity(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Payment__c> lstPaymentUpdate = new List<Payment__c>();
        List<Payment__c> lstPaymentToTransfer = [SELECT Id,Lead__c,Opportunity__c FROM Payment__c WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND Opportunity__c = null];
        
        for (Payment__c objPayment : lstPaymentToTransfer) {
            objPayment.Opportunity__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objPayment.Lead__c).get('OpportunityId');
            objPayment.Account__c = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objPayment.Lead__c).get('AccountId');
            objPayment.Lead__c = null;
            lstPaymentUpdate.add(objPayment);
        }
        if (!lstPaymentUpdate.isEmpty()) {
            update lstPaymentUpdate;
        }
    }
    
    /**
     * @description
     * @author @BK | 21-07-2025
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    private void transferCasesFromLeadToAccount(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        List<Case> lstCaseUpdate = new List<Case>();
        List<Case> lstCaseToTransfer = [SELECT Id, Lead__c, AccountId, ContactId FROM Case WHERE Lead__c IN :mapOfLeadIdVsMapOfObjectNameVsObjectId.keySet() AND AccountId = null];
        
        for (Case objCase : lstCaseToTransfer) {
            objCase.AccountId = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objCase.Lead__c).get('AccountId');
            objCase.ContactId = mapOfLeadIdVsMapOfObjectNameVsObjectId.get(objCase.Lead__c).get('ContactId');
            objCase.Lead__c = null;
            lstCaseUpdate.add(objCase);
        }
        if (!lstCaseUpdate.isEmpty()) {
            update lstCaseUpdate;
        }
    }
    
    public void updateAccountFieldsOnChanges(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        Set<Id> setOfAccIds = new Set<Id>();
        for (Map<String, Id> mapOfObjectNameVsObjectId: mapOfLeadIdVsMapOfObjectNameVsObjectId.values()) {
            setOfAccIds.add(mapOfObjectNameVsObjectId.get('AccountId'));
        }
        ScholarshipApplicationHandler.updateScholarshipStatusOnAccount(setOfAccIds);
    }
    
    /**
     * @description
     * @author Suyog Deshmukh | 07-26-2024
     * @param mapOfLeadIdVsMapOfObjectNameVsObjectId
     **/
    public void createLineItemOnDefaultProduct(Map<Id, Map<String, Id>> mapOfLeadIdVsMapOfObjectNameVsObjectId) {
        Set<Id> setOfOppIds = new Set<Id>();
        Set<Id> setOfAccIds = new Set<Id>();
        List<OpportunityLineItem> lstOppLineItemInsert = new List<OpportunityLineItem>();
        List<Opportunity> lstOppToUpdate = new List<Opportunity>();
        Map<Id, Date> mapOfPayIdVsCrestedDate = new Map<Id, Date>();
        Map<Id, Scholarship_Application__c> mapOfAccIdVsDiscountPercent = new Map<Id, Scholarship_Application__c>();
        Map<Id, Map<Id, List<PricebookEntry>>> mapPriceboookVsprgramAndLst = new Map<Id, Map<Id, List<PricebookEntry>>>();
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfGSTPricebookVsPrgramAndLst = new Map<Id, Map<Id, List<PricebookEntry>>>();
        for (Map<String, Id> mapOfObjectNameVsObjectId: mapOfLeadIdVsMapOfObjectNameVsObjectId.values()) {
            setOfOppIds.add(mapOfObjectNameVsObjectId.get('OpportunityId'));
            setOfAccIds.add(mapOfObjectNameVsObjectId.get('AccountId'));
        }
        if (setOfOppIds.size() > 0) {
            for (Payment__c objPayment : [SELECT Id, createdDate, Opportunity__c FROM Payment__c WHERE Opportunity__c IN :setOfOppIds AND Product__r.Family = 'Application Fee' AND Payment_Status__c IN :ProductHelper.getSetOfPaymentMadeStatus()]) {
                mapOfPayIdVsCrestedDate.put(objPayment.Opportunity__c, objPayment.createdDate.date());
            }
            
            for (Scholarship_Application__c objScholarshipApp : [SELECT Id, Scholarship_Status__c, Program_Scholarship__r.Discount__c, Account__c, Program_Scholarship__r.Discount_Amount__c, Program_Scholarship__r.Discount_Type__c FROM Scholarship_Application__c WHERE Account__c IN :setOfAccIds AND Account__r.Scholarship_Approved_Status__c IN :ScholarshipApplicationHandler.setOfSchAppApprovedStatus AND Is_University_Rebate__c = false ]) {
                mapOfAccIdVsDiscountPercent.put(objScholarshipApp.Account__c, objScholarshipApp);
            }
            
            mapPriceboookVsprgramAndLst = PricebookHelper.getDefaultProductPriceBookLstForFirstOpportnityOnLeadConversion();
            mapOfGSTPricebookVsPrgramAndLst = PricebookHelper.getGSTProductPriceBookList();
            System.debug('mapOfGSTPricebookVsPrgramAndLst size --> '+mapOfGSTPricebookVsPrgramAndLst.size());
        }
        for (Opportunity objOpp : [SELECT Id, Tagged_PriceBook__c, Program__c, Account.Batch__r.Admission_Session_Year__c, Account.Batch__r.Admission_Session_Month__c, Account.Batch__r.Early_Registration_Date__c, Account.Batch__r.Early_Registration_Discount__c,Account.Are_you_a_citizen_of_India__c,Account.School__r.Name, AccountId FROM Opportunity WHERE ID IN :setOfOppIds]) {
            String taggedPriceBookId = String.isNotBlank(objOpp.Tagged_PriceBook__c) ? objOpp.Tagged_PriceBook__c : null;
            Opportunity newOpp = new Opportunity(Id= objOpp.Id, Session_Year__c = objOpp.Account.Batch__r.Admission_Session_Year__c, Session_Month__c = objOpp.Account.Batch__r.Admission_Session_Month__c);
            if (String.isNotBlank(taggedPriceBookId)) {
                List<PricebookEntry> lstPriceBookEntry = mapPriceboookVsprgramAndLst.containsKey(taggedPriceBookId) && mapPriceboookVsprgramAndLst.get(taggedPriceBookId).containsKey(objOpp.Program__c)
                    ? mapPriceboookVsprgramAndLst.get(taggedPriceBookId).get(objOpp.Program__c)
                    : new List<PricebookEntry>();
                for (PricebookEntry objPriceBookEntry : lstPriceBookEntry) {
                    Decimal unitPrice = objPriceBookEntry.UnitPrice;
                    if (objOpp.Account.Batch__r.Early_Registration_Date__c != null && objOpp.Account.Batch__r.Early_Registration_Discount__c > 0 && objPriceBookEntry.Product2.Family == 'Application Fee' && mapOfPayIdVsCrestedDate.containsKey(objOpp.Id) && mapOfPayIdVsCrestedDate.get(objOpp.Id) != null && mapOfPayIdVsCrestedDate.get(objOpp.Id) <= objOpp.Account.Batch__r.Early_Registration_Date__c) {
                        unitPrice -= objOpp.Account.Batch__r.Early_Registration_Discount__c;
                    }
                    // if (objPriceBookEntry.Product2.Is_GST_applicable__c && objPriceBookEntry.Product2.GST__c != null && objPriceBookEntry.Product2.GST__c >0) {
                        //     Decimal calculateGst = unitPrice * objPriceBookEntry.Product2.GST__c / 100;
                        //     unitPrice +=calculateGst;
                    // }
                    Decimal discountedAmount = mapOfAccIdVsDiscountPercent.containsKey(objOpp.AccountId) ? OpportunityAndLineItemHelper.getDiscountedProductAmount(unitPrice, mapOfAccIdVsDiscountPercent.containsKey(objOpp.AccountId), mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount__c, objPriceBookEntry.Product2.Family, mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount_Type__c, mapOfAccIdVsDiscountPercent.get(objOpp.AccountId).Program_Scholarship__r.Discount_Amount__c) : 0;
                    unitPrice = unitPrice - discountedAmount;
                    lstOppLineItemInsert.add(OpportunityAndLineItemHelper.createOppLineItem(objOpp.Id, objPriceBookEntry, unitPrice));
                    if (objPriceBookEntry.Product2.Family == 'Tuition Fee') {
                        newOpp.Product__c = objPriceBookEntry.Product2Id;
                    }
                }
                
                if (objOpp.Account.Are_you_a_citizen_of_India__c == null || objOpp.Account.Are_you_a_citizen_of_India__c.equalsIgnoreCase('Yes')) {
                    List<PricebookEntry> lstGSTPriceBookEntry = mapOfGSTPricebookVsPrgramAndLst.containsKey(taggedPriceBookId) && mapOfGSTPricebookVsPrgramAndLst.get(taggedPriceBookId).containsKey(objOpp.Program__c)
                        ? mapOfGSTPricebookVsPrgramAndLst.get(taggedPriceBookId).get(objOpp.Program__c)
                        : new List<PricebookEntry>();
                    for (PricebookEntry objPriceBookEntry : lstGSTPriceBookEntry) {
                        Decimal unitPrice = objPriceBookEntry.UnitPrice;
                        lstOppLineItemInsert.add(OpportunityAndLineItemHelper.createOppLineItem(objOpp.Id, objPriceBookEntry, unitPrice));
                        System.debug('GST Product is added');
                    }
                }
            }
            lstOppToUpdate.add(newOpp);
            
        }
        
        if (lstOppLineItemInsert.size() > 0) {
            insert lstOppLineItemInsert;
        }
        if (lstOppToUpdate.size() > 0) {
            update lstOppToUpdate;
        }
        
    }
    
}