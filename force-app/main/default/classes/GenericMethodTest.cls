/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 03-04-2026
 * @last modified by  : SHIV GUPTA
 **/
@SuppressWarnings('PMD')
@IsTest
public class GenericMethodTest {
    public static Lead createLeadByProgramNameAndSchoolName(String emailId, String mobile, String leadSource, String programName, String schoolName) {
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Test';
        newLead.Email = emailId;
        newLead.MobilePhone = mobile;
        newLead.LeadSource = leadSource;
        newLead.School__c = createSchoolBySchoolName(schoolName).Id;
        newLead.Program__c = createProgramBySchoolIdAndProgramName(newLead.School__c, programName).Id;
        newLead.Batch__c = createBatchBySchoolIdAndProgramId(newLead.School__c, newLead.Program__c).Id;
        newLead.Service_Provider__c = createServiceProviderWithRegionalSales('Mumbai', 'Testing Service Provider').Id;
        newLead.Student_Counsellor__c = createServiceProviderCounsellor(newLead.LastName, emailId, mobile).Id;
        createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(newLead.Program__c, true, 'Test', 'Test');
        insert newLead;
        return newLead;
    }
    
    public static Account createAccountByProgramNameAndSchoolName(String emailId, String mobile, String leadSource, String programName, String schoolName) {
        Account newAccount = new Account();
        newAccount.FirstName = 'Test';
        newAccount.LastName = 'Test';
        newAccount.PersonEmail = emailId;
        newAccount.PersonMobilePhone = mobile;
        newAccount.PersonLeadSource = leadSource;
        newAccount.Date_of_Birth__c = Date.today().addYears(-25);
        newAccount.School__c = createSchoolBySchoolName(schoolName).Id;
        newAccount.Program__c = createProgramBySchoolIdAndProgramName(newAccount.School__c, programName).Id;
        newAccount.Batch__c = createBatchBySchoolIdAndProgramId(newAccount.School__c, newAccount.Program__c).Id;
        newAccount.Service_Provider__c = createServiceProviderWithRegionalSales('Mumbai', 'Testing Service Provider').Id;
        newAccount.Student_Counsellor__c = createServiceProviderCounsellor(newAccount.LastName, emailId, mobile).Id;
        createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(newAccount.Program__c, true, 'Test', 'Test');
        insert newAccount;
        return newAccount;
    }
    
    /**
     * @description
     * @author @BK | 18-03-2025
     * @param objAccount
     * @param objPricebookEntry
     * @param semester
     * @param isReReg
     * @param stageName
     * @return Opportunity
     **/
    public static Opportunity createOpportunityByAccount(Account objAccount, PricebookEntry  objPricebookEntry,String semester, Boolean isReReg, String stageName) {
        Opportunity newOpportunity = new Opportunity();
        newOpportunity.Name = objAccount.Name + ' - ' + semester;
        newOpportunity.AccountId = objAccount.Id;
        newOpportunity.Semester__c = semester;
        newOpportunity.Product__c = objPricebookEntry.Product2Id;
        newOpportunity.Program__c = objAccount.Program__c;
        newOpportunity.School__c = objAccount.School__c;
        newOpportunity.Batch__c = objAccount.Batch__c;
        newOpportunity.Service_Provider__c = objAccount.Service_Provider__c;
        newOpportunity.StageName = stageName;
        newOpportunity.CloseDate = Date.today();
        insert newOpportunity;
        return newOpportunity;
    }
    
    public static School__c createSchoolBySchoolName(String schoolName){
        School__c newSchool = new School__c();
        newSchool.Name = schoolName;
        newSchool.School_Name__c = schoolName;
        newSchool.Logo__c = 'www.google.com';
        newSchool.Is_Active__c = true;
        newSchool.Domain_Url__c = 'www.google.com';
        newSchool.Folder_Name__c = schoolName;
        newSchool.Sync_with_Canvas_LMS__c = true;
        insert newSchool;
        return newSchool;
    }
    
    public static Program__c createProgramBySchoolIdAndProgramName(Id schoolId, String programName){
        Program__c newProgram = new Program__c();
        newProgram.Name = programName;
        newProgram.School__c = schoolId;
        newProgram.Program_Name__c = programName;
        newProgram.Total_Semester__c = '4';
        newProgram.Is_Active__c = true;
        newProgram.Program_Name_for_VTOP__c = programName;
        insert newProgram;
        return newProgram;
    }
    
    public static Batch__c createBatchBySchoolIdAndProgramId(Id schoolId, Id programId) {
        Batch__c newBatch = new Batch__c();
        newBatch.Is_Active__c = true;
        newBatch.School__c = schoolId;
        newBatch.Program__c = programId;
        newBatch.Start_Date__c = System.today();
        newBatch.End_Date__c = System.today().addDays(30);
        newBatch.Application_Start_Date__c = System.today();
        newBatch.Application_End_Date__c = System.today().addDays(180);
        Datetime dt = Datetime.now();
        newBatch.Admission_Session_Year__c = dt.addDays(45).format('YYYY');
        newBatch.Admission_Session_Month__c = 'July';
        newBatch.Is_Visible_On_Landing_Page__c = true;
        insert newBatch;
        return newBatch;
    }
    
    public static Eligible_Documents__c createEligibleDocumentByDocNameAndDocDescription(String docName, String docDescription) {
        Eligible_Documents__c eligibleDocuments = new Eligible_Documents__c();
        eligibleDocuments.Document_Name__c = docName;
        eligibleDocuments.Document_Name__c = docDescription;
        insert eligibleDocuments;
        return eligibleDocuments;
    }
    
    public static Program_Eligible_Documents__c createProgrameligibleDocumentsByProgramIdAndIsMandatoryAndDocNameAndDocDescription(Id programId, Boolean isMandatory, String docName, String docDescription) {
        Program_Eligible_Documents__c programEligibleDocuments = new Program_Eligible_Documents__c();
        programEligibleDocuments.Program__c = programId;
        programEligibleDocuments.Eligible_Documents__c = createEligibleDocumentByDocNameAndDocDescription(docName, docDescription).Id;
        programEligibleDocuments.isMandatory__c = isMandatory;
        insert programEligibleDocuments;
        return programEligibleDocuments;
    }
    
    public static Program_Scholarship__c createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(Id programId, String recordTypeName, String scholarshipName, string description, Decimal discount) {
        Program_Scholarship__c programScholarship = new Program_Scholarship__c();
        programScholarship.Program__c = programId;
        programScholarship.RecordTypeId = Schema.SObjectType.Program_Scholarship__c.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
        programScholarship.Scholarship_Name__c = scholarshipName;
        programScholarship.Scholarship_Description__c = description;
        programScholarship.Discount__c = discount;
        programScholarship.Is_Active__c = true;
        insert programScholarship;
        return programScholarship;
    }
    
    public static Scholarship_Application__c createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(Id programScholarshipId, String status, Id leadId, Id accountId, String documentUrl) {
        Scholarship_Application__c objScholarshipApplication = new Scholarship_Application__c();
        objScholarshipApplication.Program_Scholarship__c = programScholarshipId;
        objScholarshipApplication.Scholarship_Status__c = status;
        objScholarshipApplication.Lead__c = leadId;
        objScholarshipApplication.Account__c = accountId;
        objScholarshipApplication.Document_Url__c = documentUrl;
        insert objScholarshipApplication;
        return objScholarshipApplication;
    }
    
    public static Service_Provider_Onboarding__c createSPOnBoarding(String companyName, String spType, String email, String rsName) {
        Service_Provider_Onboarding__c objSPOnBoarding = new Service_Provider_Onboarding__c();
        objSPOnBoarding.Service_Provider_Type__c = spType;
        objSPOnBoarding.Company_Name__c = companyName;
        objSPOnBoarding.Email__c = email;
        objSPOnBoarding.Report_To__c = createSpForRegionalsales(rsName).Id;
        objSPOnBoarding.User_First_Name__c = 'test';
        objSPOnBoarding.User_Last_Name__c = 'test';
        objSPOnBoarding.Contact_Number__c = '0000000000';
        objSPOnBoarding.GST_Registration_Number__c = '26USJBB7743K2Z8';
        objSPOnBoarding.Permanent_Account_Number_PAN__c = 'BAJPC4350M';
        objSPOnBoarding.MICR_Code__c = '423002394';
        objSPOnBoarding.IFSC_Code__c = 'ICIC0988834';
        insert objSPOnBoarding;
        return objSPOnBoarding;
    }
    
    public static Service_Provider__c createSpForRegionalsales(String rsName) {
        Service_Provider__c objSP = new Service_Provider__c();
        objSP.Name =rsName;
        objSP.User_FirstName__c ='test';
        objSP.User_LastName__c ='test';
        objSP.Contact_Number__c ='0000000000';
        objSP.Is_Active__c = true;
        objSP.Email__c = 'test@test.com';
        objSP.Emeritus_Email__c = 'test@test.com';
        objSP.Password__c = 'password';
        objSP.GST_Type__c = '	CGST + SGST';
        objSP.RecordTypeId = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Regional Sales').getRecordTypeId();
        insert objSP;
        return objSP;
    }
    
    public static Service_Provider_Counsellor__c createServiceProviderCounsellor(String name, String email, string mobile) {
        Service_Provider_Counsellor__c objSPC = new Service_Provider_Counsellor__c();
        objSPC.Last_Name__c = name;
        objSPC.Email__c = email;
        objSPC.Mobile_Number__c = mobile;
        objSPC.IsActive__c = true;
        insert objSPC;
        return objSPC;
    }
    
    public static Service_Provider__c createServiceProviderWithRegionalSales(string rsName, String spName) {
        Service_Provider__c objSP = new Service_Provider__c();
        objSP.Name =spName;
        objSP.User_FirstName__c ='test';
        objSP.User_LastName__c ='test';
        objSP.Contact_Number__c ='0000000000';
        objSP.Is_Active__c = true;
        objSP.Email__c = 'test@test.com';
        objSP.Emeritus_Email__c = 'test@test.com';
        objSP.API_Key__c = 'test-api-key';
        objSP.Reports_To__c = createSpForRegionalsales(rsName).Id;
        objSP.RecordTypeId = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Service Provider').getRecordTypeId();
        insert objSP;
        return objSP;
    }
    
    public static Pricebook2 createCustomPriceBook(String priceBookName) {
        Pricebook2 customPB = new Pricebook2(Name = priceBookName, IsActive = true);
        insert customPB;
        return customPB;
    }
    
    public static PricebookEntry createProductPricebookEntry(String licenseType, string priceBookId, Decimal unitPrice, string productName) {
        Product2 objProduct = new Product2(Name=productName, Family=licenseType, IsActive=true, Product_Name__c=productName);
        insert objProduct;
        Id stdPricebookId = Test.getStandardPricebookId();
        
        PriceBookEntry  standardPriceBookEntry = new PricebookEntry(Pricebook2Id = stdPricebookId, Product2Id = objProduct.Id, UnitPrice = unitPrice, IsActive = true);
        insert standardPriceBookEntry;
        
        PricebookEntry pbEntry = new PricebookEntry(Pricebook2Id = priceBookId, Product2Id = objProduct.Id, UnitPrice = unitPrice, IsActive = true  );
        insert pbEntry;
        return pbEntry;
    }
    
    public static PaymentDetailWrapper getPaymentDetailWrapper(String udf1, string udf2, string udf3, decimal depositAmount, string opportunityId,String status, string merchantId, String countryCode, String redirectPaymentPage) {
        PaymentDetailWrapper paymentDetailWrapper = new PaymentDetailWrapper();
        paymentDetailWrapper.postPaymentPage = 'test';
        paymentDetailWrapper.udf1 = udf1;
        paymentDetailWrapper.udf2 = udf2;
        paymentDetailWrapper.udf3 = udf3;
        paymentDetailWrapper.depositAmount = depositAmount;
        paymentDetailWrapper.redirectPaymentPage = redirectPaymentPage;
        paymentDetailWrapper.apiKeyName = 'test';
        paymentDetailWrapper.transactionId ='test';
        paymentDetailWrapper.opportunityId = opportunityId;
        paymentDetailWrapper.modeOfPayment = 'test';
        paymentDetailWrapper.merchantId = merchantId;
        paymentDetailWrapper.bankTXNId = 'test';
        paymentDetailWrapper.status = status;
        paymentDetailWrapper.responseDescription = 'test';
        paymentDetailWrapper.responseCode = 'test';
        paymentDetailWrapper.detailedGatewayResponse = 'test';
        paymentDetailWrapper.currencyCode = countryCode;
        paymentDetailWrapper.feeChrages =0;
        paymentDetailWrapper.tax= 0;
        paymentDetailWrapper.transactionDateTime = Datetime.now();
        return paymentDetailWrapper;
    }
    
    public static SP_Payment_Share__c createSPPaymentShareBySchoolAndMonthAndYearAndSP(Id schoolId, Id ServiceProviderId, string month, string year) {
        Date convertedDate = Date.newInstance(Integer.valueOf(year), OpportunityAndLineItemHelper.getMonthKeyFromMonthName(month), 25);
        SP_Payment_Share__c spPS = new SP_Payment_Share__c (
            Service_Provider__c = ServiceProviderId,
        Payment_Month__c = month,
        Payment_Year__c = year,
        Payment_Due_Date__c = convertedDate,
        School__c = schoolId
            );
        insert spPS;
        return spPS;
    }
    
    public static Service_Provider_Invoice__c createServiceProviderInvoiceBySpPaymentShare(SP_Payment_Share__c objSpPaymentShare) {
        Service_Provider_Invoice__c objServicePaymentInvoice = new Service_Provider_Invoice__c(
            SP_Payment_Share__c = objSpPaymentShare.Id,
        Service_Provider__c = objSpPaymentShare.Service_Provider__c,
        Payment_Month__c = objSpPaymentShare.Payment_Month__c,
        Payment_Year__c = objSpPaymentShare.Payment_Year__c,
        School__c = objSpPaymentShare.school__c
            
        );
        insert objServicePaymentInvoice;
        return objServicePaymentInvoice;
    }
    
    public static SP_Payment_Transaction__c createSPPaymentTransition(SP_Payment_Share__c objSpPaymentShare, Account objAccount, Date transDate, String schoolName, Decimal amount, String TransitionType) {
        SP_Payment_Transaction__c spPaymentTransition = new SP_Payment_Transaction__c(
            Account__c = objAccount.Id,
        Narration__c = objAccount.Name + ' - Share',
        Date__c = transDate,
        Transaction_Type__c = TransitionType,
        School__c = schoolName,
        SP_Payment_Share__c = objSpPaymentShare.Id,
        University__c = objAccount.school__c,
        Amount__c = amount
            );
        insert spPaymentTransition;
        return spPaymentTransition;
    }
    
    public static Loan_Details__c createLoanDetails(Id opportunityId, String loanAmount, String loanType, String loanId, Boolean isDownPayment, Boolean isLoanCancelled, Id ProductId) {
        Loan_Details__c loanDetail = new Loan_Details__c(
            Opportunity__c = opportunityId ,
        EMI__c = 15000,
        Down_Payment_Made__c = isDownPayment,
        Loan_Type__c = loanType,
        Interest_Rate__c = 2,
        Tenure__c = '12',
        Loan_Id__c = loanId,
        Loan_Last_update_status_date__c = Date.today(),
        Loan_Order_Id__c = '',
        Loan_Amount__c = loanAmount,
        Loan_Application_Cancelled__c = isLoanCancelled,
        Loan_Order_Status__c = '',
        Product__c = ProductId,
        Subvention_rate__c =10
            );
        insert loanDetail;
        return loanDetail;
    }
    
    public static Error_Catalog__c createErrorCatalog(String errorCode, String errorMessage,String errorName, String errorCategory) {
        
        Error_Catalog__c errorCatalog = new Error_Catalog__c(
            Error_Code__c = errorCode,
        Error_Message__c = errorMessage,
        Error_Name__c = errorName,
        Error_Category__c = errorCategory
            );
        insert errorCatalog;
        return errorCatalog;
    }
    
    /**
     * @description
     * @author Hrithik Gupta | 11-21-2025
     * @param batchId
     * @param Name
     * @return Batch_Option__c
     **/
    public static Batch_Option__c createBatchOptionByBatchId(Id batchId, String Name) {
        Batch_Option__c batchOption = new Batch_Option__c(
            Batch__c = batchId,
        Name = Name
            );
        insert batchOption;
        return batchOption;
    }
    
}