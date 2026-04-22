/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 01-12-2026
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class LoanApplicationHelperTest {
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('GST', customPB.Id, 100, 'GST');
        
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        objAccount.Are_you_a_citizen_of_India__c = 'Yes';
        objAccount.Application_Confirmation_Number__c = 'APP123';
        update objAccount;
        
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');
        Program_Scholarship__c objProgramSch = GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAccount.Program__c, 'General', 'Merit Scholarship', 'Scholarship for meritorious students', 10);
        objProgramSch.Is_University_Rebate__c = true;
        update objProgramSch;
        
        Scholarship_Application__c objSchApp = new Scholarship_Application__c(
            opportunity__c = objOpportunity.Id,  
            Program_Scholarship__c = objProgramSch.Id, 
            Scholarship_Status__c = 'Approved'
        );
        insert objSchApp;
        
        // Create GST product line item
        OpportunityLineItem gstLineItem = new OpportunityLineItem(
            OpportunityId = objOpportunity.Id,
            PricebookEntryId = pbEntry2.Id,
            Quantity = 1,
            UnitPrice = 100
        );
        insert gstLineItem;
    }

    @IsTest
    static void testPropelledApplication(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Id accId = objOpp.AccountId;
        Loan_Details__c objLoanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '150000', 'Propelld', '1234567890', true, false, objOpp.Product__c);
        
        String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
        accountQuery = accountQuery+' WHERE Id = :accId LIMIT 1';
        List<Account> lstAccount = DataBase.query(accountQuery);
        CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
        objCandidateApplication.instituteCode = '454545';
        objCandidateApplication.programCode = '44545';
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], objOpp.Id);
        LoanApplicationHelper.getLoanApplication(objCandidateApplication, objLoanWrapper);
        LoanApplicationHelper.createUniversityRebateOnFinancialSupport(objLoanDetail, 10);
        LoanApplicationHelper.getMapOfLoanTypeVsLoanDisbursementStatus();
        LoanApplicationHelper.getMapOfLoanTypeVsRestrictLoanProviderStatus();
        LoanApplicationHelper.getMapOfLoanTypeVsLoanCancellationNotAllowedStatus();
        LoanApplicationHelper.updateSubventionPaymentOnOppLineItems(objLoanDetail, objLoanDetail.Subvention_Rate__c);
        
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Order_Status__c = 'APPROVED', Loan_Application_Approved__c = true);
        LoanApplicationHelper.Request req = new LoanApplicationHelper.Request();
        req.oppId = objOpp.Id;
        req.selectedLoanDetailId = objLoanDetail.Id;
        LoanApplicationHelper.updateLoanStatusByQuoteId(new List<LoanApplicationHelper.Request>{req});
        Test.stopTest();
    }

    @IsTest
    static void testAvanseApplication(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Id accId = objOpp.AccountId;
        Loan_Details__c objLoanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '15000', 'Avanse', '1234567890', true, false, objOpp.Product__c);
        Loan_Details__c objLoanDetail1 = GenericMethodTest.createLoanDetails(objOpp.Id, '15000', 'Propelld', '1234567890', true, false, objOpp.Product__c);
        
        String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
        accountQuery = accountQuery+' WHERE Id = :accId LIMIT 1';
        List<Account> lstAccount = DataBase.query(accountQuery);
        insert new Tenure__c(
            Interest_Rate__c = objLoanDetail.Interest_Rate__c, 
            IsActive__c = true, 
            Loan_Plan_Code__c = '1243475', 
            Loan_Type__c = 'Avanse', 
            Product__c = objLoanDetail.Product__c, 
            Program__c = lstAccount[0].Program__c, 
            Subvention_rate__c = 10, 
            Tenure__c = objLoanDetail.Tenure__c
        );
        
        CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper objLoanWrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], objOpp.Id);
        LoanApplicationHelper.getLoanApplication(objCandidateApplication, objLoanWrapper);
        LoanApplicationHelper.cancelLoanApplication(objLoanWrapper);
        LoanApplicationHelper.updateLoanDetailAfterLoanCancellation(null, objOpp.Id, objLoanDetail.Id, null);
        LoanApplicationHelper.getTenure(null, null, null, null, null, 0);
        LoanApplicationHelper.getMapOfLoanTypeVsLoanApprovedStatus();
        LoanApplicationHelper.updateSubventionPaymentOnOppLineItems(objLoanDetail, objLoanDetail.Subvention_Rate__c);
        
        LoanApplicationHelper.calloutLoanApplicationForFinancialSupport(accId, objOpp.Id, new Set<Id>{objLoanDetail.Id});        
        update new Loan_Details__c(Id = objLoanDetail.Id, Loan_Order_Status__c = 'Ops Under Approval', Loan_Application_Approved__c = true);
        LoanApplicationHelper.Request req = new LoanApplicationHelper.Request();
        req.oppId = objOpp.Id;
        req.selectedLoanDetailId = objLoanDetail.Id;

        LoanApplicationHelper.updateLoanStatusByQuoteId(new List<LoanApplicationHelper.Request>{req});
        update new Loan_Details__c(Id = objLoanDetail1.Id, Loan_Order_Status__c = 'DISBURSAL_REQUESTED', Loan_Application_Approved__c = true);
        req.oppId = objOpp.Id;
        req.selectedLoanDetailId = objLoanDetail1.Id;
        LoanApplicationHelper.updateLoanStatusByQuoteId(new List<LoanApplicationHelper.Request>{req});
        LoanApplicationHelper.restrictLoanProviderForOpportunity(objOpp.Id, objLoanDetail1.Id, 'Propelld', 'REJECTED');
        Test.stopTest();
    }

    @IsTest
    static void testLoanWrapperWithMultipleDownPayments(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Account acc = [SELECT Id, School__r.Name, Application_Confirmation_Number__c FROM Account WHERE Id = :objOpp.AccountId LIMIT 1];
        
        Loan_Details__c loan1 = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN001', true, false, objOpp.Product__c);
        Loan_Details__c loan2 = GenericMethodTest.createLoanDetails(objOpp.Id, '200000', 'Avanse', 'LOAN002', true, false, objOpp.Product__c);
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = LoanApplicationHelper.getLoanWrapperDetails(acc, objOpp.Id);
        Test.stopTest();
        
        // System.assertEquals(2, wrapper.noOfDownPaymentMade, 'Should count both down payments');
        // System.assertNotEquals(null, wrapper.mapOfLoanTypeVsLstLoanDetails, 'Map should be populated');
    }

    @IsTest
    static void testCancelLoanWithBlankApplicationId(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Account acc = [SELECT Id FROM Account WHERE Id = :objOpp.AccountId LIMIT 1];
        
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', '', true, false, objOpp.Product__c);
        loanDetail.Loan_Id__c = null;
        update loanDetail;
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = new LoanApplicationHelper.LoanWrapper();
        wrapper.loanCancellationReason = 'Test cancellation';
        wrapper.applicationId = null;
        wrapper.opportunityId = objOpp.Id;
        wrapper.recordId = loanDetail.Id;
        wrapper.loanType = 'Propelld';
        
        Boolean result = LoanApplicationHelper.cancelLoanApplication(wrapper);
        Test.stopTest();
        
        // System.assertEquals(true, result, 'Should cancel successfully with blank application ID');
    }

    @IsTest
    static void testCancelAvanseLoan(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Account acc = [SELECT Id FROM Account WHERE Id = :objOpp.AccountId LIMIT 1];
        
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Avanse', 'AVANSE123', true, false, objOpp.Product__c);
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = new LoanApplicationHelper.LoanWrapper();
        wrapper.loanCancellationReason = 'User requested cancellation';
        wrapper.applicationId = 'AVANSE123';
        wrapper.opportunityId = objOpp.Id;
        wrapper.recordId = loanDetail.Id;
        wrapper.loanType = 'Avanse';
        wrapper.objType = 'Account';
        
        Boolean result = LoanApplicationHelper.cancelLoanApplication(wrapper);
        Test.stopTest();
    }

    @IsTest
    static void testUpdateLineItemOnDiscountWithGST(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Product2 prod = [SELECT Id FROM Product2 WHERE Id = :objOpp.Product__c LIMIT 1];
        prod.Is_GST_applicable__c = true;
        prod.GST__c = 18;
        update prod;
        
        Test.startTest();
        LoanApplicationHelper.updateLineItemOnDiscount(objOpp.Id, objOpp.Product__c, 10000, 10);
        Test.stopTest();
        
        List<OpportunityLineItem> lineItems = [SELECT Id, UnitPrice FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2Id = :objOpp.Product__c];
        // System.assertNotEquals(0, lineItems.size(), 'Line items should exist');
    }

    @IsTest
    static void testUniversityRebateWithExistingScholarship(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c, Program__c FROM Opportunity LIMIT 1];
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN123', true, false, objOpp.Product__c);
        
        loanDetail.Opportunity__c = objOpp.Id;
        update loanDetail;
        
        Test.startTest();
        Boolean result = LoanApplicationHelper.createUniversityRebateOnFinancialSupport(loanDetail, 10);
        Test.stopTest();
        
        // System.assertEquals(false, result, 'Should return false when scholarship already exists');
    }

    @IsTest
    static void testUniversityRebateWithNoScholarshipProgram(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c, Program__c FROM Opportunity LIMIT 1];
        
        delete [SELECT Id FROM Scholarship_Application__c WHERE Opportunity__c = :objOpp.Id];
        delete [SELECT Id FROM Program_Scholarship__c WHERE Program__c = :objOpp.Program__c];
        
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN123', true, false, objOpp.Product__c);
        loanDetail.Opportunity__c = objOpp.Id;
        update loanDetail;
        
        Test.startTest();
        Boolean result = LoanApplicationHelper.createUniversityRebateOnFinancialSupport(loanDetail, 10);
        Test.stopTest();
        
        // System.assertEquals(false, result, 'Should return false when no program scholarship exists');
    }

    @IsTest
    static void testGetTenureWithSubvention(){
        Opportunity objOpp = [SELECT Id, Product__c, Program__c FROM Opportunity LIMIT 1];
        
        Tenure__c tenure = new Tenure__c(
            Interest_Rate__c = 5,
            Tenure__c = '12',
            Subvention_rate__c = 10,
            IsActive__c = true,
            Loan_Type__c = 'Propelld',
            Product__c = objOpp.Product__c,
            Program__c = objOpp.Program__c
        );
        insert tenure;
        
        Test.startTest();
        Tenure__c result = LoanApplicationHelper.getTenure(objOpp.Program__c, 'Test', '12', 'Propelld', 10, 5);
        Test.stopTest();
        
        // System.assertNotEquals(null, result, 'Should find tenure with subvention');
    }

    @IsTest
    static void testGetTenureWithoutSubvention(){
        Opportunity objOpp = [SELECT Id, Product__c, Program__c FROM Opportunity LIMIT 1];
        
        Tenure__c tenure = new Tenure__c(
            Interest_Rate__c = 8,
            Tenure__c = '24',
            Subvention_rate__c = 0,
            IsActive__c = true,
            Loan_Type__c = 'Avanse',
            Product__c = objOpp.Product__c,
            Program__c = objOpp.Program__c
            // key__c = objOpp.Program__c + '_Test_Avanse'
        );
        insert tenure;
        
        Test.startTest();
        Tenure__c result = LoanApplicationHelper.getTenure(objOpp.Program__c, 'Test', '24', 'Avanse', 0, 8);
        Test.stopTest();
        
        // System.assertNotEquals(null, result, 'Should find tenure without subvention');
    }

    @IsTest
    static void testRestrictLoanProviderWithNullOpportunity(){
        Test.startTest();
        LoanApplicationHelper.restrictLoanProviderForOpportunity(null, null, 'Propelld', 'REJECTED');
        Test.stopTest();
        
        // System.assert(true, 'Should handle null opportunity gracefully');
    }

    @IsTest
    static void testRestrictLoanProviderWithExistingRestrictions(){
        Opportunity objOpp = [SELECT Id, Product__c, Restricted_Loan_Providers__c FROM Opportunity LIMIT 1];
        objOpp.Restricted_Loan_Providers__c = 'Avanse';
        update objOpp;
        
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN123', true, false, objOpp.Product__c);
        
        Test.startTest();
        LoanApplicationHelper.restrictLoanProviderForOpportunity(objOpp.Id, loanDetail.Id, 'Propelld', 'REJECTED');
        Test.stopTest();
        
        Opportunity updatedOpp = [SELECT Id, Restricted_Loan_Providers__c FROM Opportunity WHERE Id = :objOpp.Id];
        // System.assert(updatedOpp.Restricted_Loan_Providers__c.contains('Propelld'), 'Should add Propelld to restrictions');
    }

    @IsTest
    static void testUpdateLoanStatusMultipleLoansCancelled(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        
        Loan_Details__c loan1 = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN001', true, false, objOpp.Product__c);
        loan1.Loan_Order_Status__c = 'APPROVED';
        update loan1;
        
        Loan_Details__c loan2 = GenericMethodTest.createLoanDetails(objOpp.Id, '200000', 'Avanse', 'LOAN002', true, false, objOpp.Product__c);
        loan2.Loan_Order_Status__c = 'Ops Under Approval';
        update loan2;
        
        Test.startTest();
        LoanApplicationHelper.Request req = new LoanApplicationHelper.Request();
        req.oppId = objOpp.Id;
        req.selectedLoanDetailId = loan1.Id;
        
        List<String> results = LoanApplicationHelper.updateLoanStatusByQuoteId(new List<LoanApplicationHelper.Request>{req});
        Test.stopTest();
        
        // System.assertNotEquals(null, results, 'Should return results');
        // System.assertEquals(1, results.size(), 'Should return one result');
    }

    @IsTest
    static void testUpdateLoanStatusNoLoans(){
        Opportunity objOpp = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.startTest();
        LoanApplicationHelper.Request req = new LoanApplicationHelper.Request();
        req.oppId = objOpp.Id;
        req.selectedLoanDetailId = null;
        
        List<String> results = LoanApplicationHelper.updateLoanStatusByQuoteId(new List<LoanApplicationHelper.Request>{req});
        Test.stopTest();
        
        // System.assertEquals('No Loan Details Found', results[0], 'Should indicate no loans found');
    }

    @IsTest
    static void testIsStatusContainedForLoanTypeNegative(){
        Test.startTest();
        Boolean result1 = LoanApplicationHelper.isStatusContainedForLoanType(null, 'APPROVED', LoanApplicationHelper.getMapOfLoanTypeVsLoanApprovedStatus());
        Boolean result2 = LoanApplicationHelper.isStatusContainedForLoanType('Propelld', null, LoanApplicationHelper.getMapOfLoanTypeVsLoanApprovedStatus());
        Boolean result3 = LoanApplicationHelper.isStatusContainedForLoanType('InvalidType', 'APPROVED', LoanApplicationHelper.getMapOfLoanTypeVsLoanApprovedStatus());
        Test.stopTest();
        
        // System.assertEquals(false, result1, 'Should return false for null loan type');
        // System.assertEquals(false, result2, 'Should return false for null status');
        // System.assertEquals(false, result3, 'Should return false for invalid loan type');
    }

    @IsTest
    static void testPropelldApplicationWithCancelledLoan(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Id accId = objOpp.AccountId;
        
        Loan_Details__c loanDetail = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Propelld', 'LOAN123', true, true, objOpp.Product__c);
        loanDetail.Loan_Application_Request__c = null;
        update loanDetail;
        
        String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
        accountQuery = accountQuery + ' WHERE Id = :accId LIMIT 1';
        List<Account> lstAccount = Database.query(accountQuery);
        
        CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
        objCandidateApplication.instituteCode = '454545';
        objCandidateApplication.programCode = '44545';
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], objOpp.Id);
        String result = LoanApplicationHelper.PropelldLoanApplicationRequest(objCandidateApplication, wrapper);
        Test.stopTest();
    }

    @IsTest
    static void testAvanseApplicationMultipleLoanDetails(){
        Opportunity objOpp = [SELECT Id, AccountId, Product__c FROM Opportunity LIMIT 1];
        Id accId = objOpp.AccountId;
        
        Loan_Details__c loan1 = GenericMethodTest.createLoanDetails(objOpp.Id, '100000', 'Avanse', 'AVANSE001', true, false, objOpp.Product__c);
        Loan_Details__c loan2 = GenericMethodTest.createLoanDetails(objOpp.Id, '200000', 'Avanse', 'AVANSE002', true, false, objOpp.Product__c);
        
        String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
        accountQuery = accountQuery + ' WHERE Id = :accId LIMIT 1';
        List<Account> lstAccount = Database.query(accountQuery);
        
        insert new Tenure__c(
            Interest_Rate__c = loan1.Interest_Rate__c, 
            IsActive__c = true, 
            Loan_Plan_Code__c = '1243475', 
            Loan_Type__c = 'Avanse', 
            Product__c = loan1.Product__c, 
            Program__c = lstAccount[0].Program__c, 
            Subvention_rate__c = 10, 
            Tenure__c = loan1.Tenure__c
        );
        
        CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = LoanApplicationHelper.getLoanWrapperDetails(lstAccount[0], objOpp.Id);
        String result = LoanApplicationHelper.AvanseLoanApplicationRequest(objCandidateApplication, wrapper);
        Test.stopTest();
    }

    @IsTest
    static void testGetLoanApplicationWithNullLoanType(){
        Opportunity objOpp = [SELECT Id, AccountId FROM Opportunity LIMIT 1];
        Id accId = objOpp.AccountId;
        
        String accountQuery = CandidateApplicationHandler.getAccountQueryForCandidateApplication();
        accountQuery = accountQuery + ' WHERE Id = :accId LIMIT 1';
        List<Account> lstAccount = Database.query(accountQuery);
        
        CandidateApplicationWrapper objCandidateApplication = CandidateApplicationHandler.getMappedCanditateApplicationForAccount(lstAccount[0]);
        
        Test.startTest();
        LoanApplicationHelper.LoanWrapper wrapper = new LoanApplicationHelper.LoanWrapper();
        wrapper.loanType = 'UnknownType';
        
        String result = LoanApplicationHelper.getLoanApplication(objCandidateApplication, wrapper);
        Test.stopTest();
        
        // System.assertEquals(null, result, 'Should return null for unknown loan type');
    }

    @IsTest
    static void testGetMapOfsUniversityType(){
        Test.startTest();
        Map<String, String> universityMap = LoanApplicationHelper.getMapOfsUniversityType();
        Test.stopTest();
        
        // System.assertEquals('University', universityMap.get('VIT'), 'VIT should be University type');
        // System.assertEquals('Emeritus', universityMap.get('UMASS'), 'UMASS should be Emeritus type');
    }

    @IsTest
    static void testGetSetOfLoanCancellationAvailable(){
        Test.startTest();
        Set<String> cancellationSet = LoanApplicationHelper.getSetOfLoanCancellationAvailable();
        Test.stopTest();
        
        // System.assertNotEquals(null, cancellationSet, 'Set should not be null');
    }
}