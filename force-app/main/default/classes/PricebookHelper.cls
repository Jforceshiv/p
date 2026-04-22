/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-30-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD.ApexCRUDViolation')
public without sharing class PricebookHelper {

    /**
    * @description 
    * @author Suyog Deshmukh | 07-26-2024 
    * @param pricebookId 
    * @param programId 
    * @return List<PricebookEntry> 
    **/
    public static List<PricebookEntry> getProgramPricebookLstForNewApplicaition(Id pricebookId, Id programId) {
        return [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Is_Partial_Payment_Option_Available__c, Product2.Installment_Option__c, Product2.Semester__c, Product2.Program__c , Product2.Product_Name__c, Product2.Family, Product2.Is_Default_Product__c, Product2.Minimum_Installment_Amount__c, Product2.No_Of_Installment_Available__c,Product2.Minimum_Down_Payment_Amount__c,Product2.Minimum_Down_Payment_Percentage__c,Product2.Minimum_Down_Payment_Selection__c, Product2.Is_Loan_Option_Applicable__c, Product2.isFullFee__c, Product2.Do_Not_Allow_Online_Payment__c, Product2.Is_Installment_Amount_Fixed__c, Product2.Is_University_Rebate_Applicable__c, Product2.Product_Type__c  FROM PricebookEntry WHERE Pricebook2Id =:pricebookId AND Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Product2.Program__c = :programId AND Product2.Available_for_New_Admission__c = true Order By Product2.Product_Name__c ];
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-26-2024 
    * @return Map<Id, Map<Id, List<PricebookEntry>>> 
    **/
    public static Map<Id, Map<Id, List<PricebookEntry>>> getTuitionProductPriceBookLst() { 
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst = new Map<Id, Map<Id, List<PricebookEntry>>>();
        for (PricebookEntry objPricebookEntry : [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Semester__c, Product2.Program__c , Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Do_Not_Allow_Online_Payment__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Product2.Family = 'Tuition Fee' ]) {
            Map<Id, List<PricebookEntry>> mapOfProductIdVsLstPricebookEntry = mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.containsKey(objPricebookEntry.Pricebook2Id)  ? mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.get(objPricebookEntry.Pricebook2Id) : new Map<Id, List<PricebookEntry>>();
            List<PricebookEntry> lstPricebookEntry = mapOfProductIdVsLstPricebookEntry.containsKey(objPricebookEntry.Product2.Program__c) ? mapOfProductIdVsLstPricebookEntry.get(objPricebookEntry.Product2.Program__c) : new List<PricebookEntry>();
            lstPricebookEntry.add(objPricebookEntry);
            mapOfProductIdVsLstPricebookEntry.put(objPricebookEntry.Product2.Program__c, lstPricebookEntry);
            mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.put(objPricebookEntry.Pricebook2Id, mapOfProductIdVsLstPricebookEntry);
        }
        return mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-26-2024 
    * @return Map<Id, Map<Id, List<PricebookEntry>>> 
    **/
    public static Map<Id, Map<Id, List<PricebookEntry>>> getDefaultProductPriceBookLstForFirstOpportnityOnLeadConversion() { 
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst = new Map<Id, Map<Id, List<PricebookEntry>>>();
        for (PricebookEntry objPricebookEntry : [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Semester__c, Product2.Program__c , Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Do_Not_Allow_Online_Payment__c, Product2.Product_Type__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Product2.Is_Default_Product__c = true ]) {
            Map<Id, List<PricebookEntry>> mapOfPrgvsPLList = mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.containsKey(objPricebookEntry.Pricebook2Id)  ? mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.get(objPricebookEntry.Pricebook2Id) : new Map<Id, List<PricebookEntry>>();
            List<PricebookEntry> lstPricebookEntry = mapOfPrgvsPLList.containsKey(objPricebookEntry.Product2.Program__c) ? mapOfPrgvsPLList.get(objPricebookEntry.Product2.Program__c) : new List<PricebookEntry>();
            lstPricebookEntry.add(objPricebookEntry);
            mapOfPrgvsPLList.put(objPricebookEntry.Product2.Program__c, lstPricebookEntry);
            mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.put(objPricebookEntry.Pricebook2Id, mapOfPrgvsPLList);
        }
        return mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst;
    }

    public static List<PricebookEntry> getLstProcebookByPriceBookNameAndProductFamily(String strPriceBookName, String strProductFamily) {
        return [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Do_Not_Allow_Online_Payment__c, Product2.Product_Type__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Pricebook2.Name =:strPriceBookName AND Product2.Family = :strProductFamily];
    }
    
    public static List<PricebookEntry> getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(String strPriceBookName, Boolean isOnlyDeposite) {
        return [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Do_Not_Allow_Online_Payment__c, Product2.Product_Type__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Pricebook2.Name =:strPriceBookName AND Product2.Only_Deposit_No_License_Fees__c = :isOnlyDeposite AND Product2.Family = 'License Fee'];
    }

    public static Map<Id, Map<String, List<Payment_Option__c>>> getMapProductIdMapOfNoOfInstallmentVsLstProductOption(Id batchId) {
        Map<Id, Map<String, List<Payment_Option__c>>> mapProductIdMapOfNoOfInstallmentVsLstProductOption = new Map<Id, Map<String, List<Payment_Option__c>>>();
        for (Payment_Option__c paymentOption : [SELECT Id, Due_Date__c, Batch__c, Pay_Installment_In__c,Product__c, Minimum_Installment_Amount__c  FROM Payment_Option__c  WHERE Batch__c =: batchId AND Active__c = true ORDER BY Due_Date__c ASC]) {
            Map<String, List<Payment_Option__c>> mapOfNoOfInstallmentVsLstPaymentOption = mapProductIdMapOfNoOfInstallmentVsLstProductOption.containsKey(paymentOption.Product__c) ? mapProductIdMapOfNoOfInstallmentVsLstProductOption.get(paymentOption.Product__c) : new Map<String, List<Payment_Option__c>>();

            
            List<Payment_Option__c> lstPayOption = mapOfNoOfInstallmentVsLstPaymentOption.containsKey(paymentOption.Pay_Installment_In__c) ? mapOfNoOfInstallmentVsLstPaymentOption.get(paymentOption.Pay_Installment_In__c) : new List<Payment_Option__c>();
            lstPayOption.add(paymentOption);
            mapOfNoOfInstallmentVsLstPaymentOption.put(paymentOption.Pay_Installment_In__c, lstPayOption);
            mapProductIdMapOfNoOfInstallmentVsLstProductOption.put( paymentOption.Product__c,mapOfNoOfInstallmentVsLstPaymentOption);
        }
        return mapProductIdMapOfNoOfInstallmentVsLstProductOption;
    }

    public static Map<Id, Map<Id, List<PricebookEntry>>> getGSTProductPriceBookList() { 
        Map<Id, Map<Id, List<PricebookEntry>>> mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst = new Map<Id, Map<Id, List<PricebookEntry>>>();
        for (PricebookEntry objPricebookEntry : [SELECT Id, UnitPrice, Product2Id, Product2.Program__c , Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Product_Type__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND Product2.Family = 'GST'  ]) {
            Map<Id, List<PricebookEntry>> mapOfPrgvsPLList = mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.containsKey(objPricebookEntry.Pricebook2Id)  ? mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.get(objPricebookEntry.Pricebook2Id) : new Map<Id, List<PricebookEntry>>();
            List<PricebookEntry> lstPricebookEntry = mapOfPrgvsPLList.containsKey(objPricebookEntry.Product2.Program__c) ? mapOfPrgvsPLList.get(objPricebookEntry.Product2.Program__c) : new List<PricebookEntry>();
            
            lstPricebookEntry.add(objPricebookEntry);
            mapOfPrgvsPLList.put(objPricebookEntry.Product2.Program__c, lstPricebookEntry);
            mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst.put(objPricebookEntry.Pricebook2Id, mapOfPrgvsPLList);
        }
        return mapOfPriceboookIdVsMapOfProgramIdVsPriceBookEntryLst;
    }
    
    public static PricebookEntry getPriceBookEntryForCurrentSem(Id pricebookId, Id programId, String semester) {
        List<PricebookEntry> lstPricebookEntry = [SELECT Id, UnitPrice, Product2Id, Product2.GST__c, Product2.Is_GST_applicable__c, Product2.Semester__c, Product2.Program__c , Product2.Product_Name__c, Pricebook2Id, Product2.Family, Product2.Do_Not_Allow_Online_Payment__c, Product2.Product_Type__c FROM PricebookEntry WHERE Pricebook2.IsActive = true AND Pricebook2.IsStandard = false AND IsActive = true AND Product2.IsActive = true AND  Product2.Program__c =:programId AND Pricebook2Id =:pricebookId AND Product2.Semester__c = :semester LIMIT 1 ];

        return lstPricebookEntry.size() > 0 ? lstPricebookEntry[0] : null;
    }
}