/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-11-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class ApplicationPaymentControllerTest {

    private class RestMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            if (req.getEndpoint().contains('onlinestudent/generatePaymentHash')) {
                res.setBody('ValidHashKey');
            } 
            res.setStatusCode(200);
            return res;
        }
    }

    @TestSetup
    static void makeData(){
        
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry, '1', false, 'Pending Payment');
        GenericMethodTest.createErrorCatalog('400','SYSTEM_Exception','SYSTEM_Exception','ApplicationPaymentController.configurePaymentOptions');
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAccount.Program__c, 'General', 'University Rebate - Full Fee', 'test', 10);
        update new Program_Scholarship__c(Id=programScholarship.Id, Is_University_Rebate__c = true);
        update new Batch__c(Id= objLead.Batch__c, Price_Book__c = customPB.Id);
        update new Product2(Id=pbEntry.Product2Id, Available_for_New_Admission__c = true, Program__c = objLead.Program__c);
        insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead@test.com');
        Service_Provider_Counsellor__c objSPC = new Service_Provider_Counsellor__c();
        objSPC = [SELECT Id,Last_Name__c, Email__c,Mobile_Number__c  FROM Service_Provider_Counsellor__c LIMIT 1];
        objSPC.Last_Name__c = 'testLead';
        objSPC.Email__c = 'testleadsp@test.com';
        objSPC.Mobile_Number__c = '9999999988';
        update objSPC;

       

        Lead objLead2 = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead12@test.com', '9284511528', 'Web', 'MBA', 'VIT');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('One Sem Fee', customPB.Id, 10000, 'One Sem Fee');
        update new Product2(Id = pbEntry2.Product2Id, Is_Partial_Payment_Option_Available__c = true, Is_Default_Product__c = true, Minimum_Installment_Amount__c = 10000);
        PricebookEntry pbEntry3 = GenericMethodTest.createProductPricebookEntry('Full Program Fee', customPB.Id, 1200, 'Full Program Fee');
        // update new Batch__c(Id= objLead2.Batch__c, Price_Book__c = customPB.Id);
        // update new Product2(Id=pbEntry.Product2Id, Available_for_New_Admission__c = true, Program__c = objLead2.Program__c);
        insert new Payment__c(Lead__c = objLead2.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
        Tenure__c objTenure = new Tenure__c();
        objTenure.Interest_Rate__c = 0.00;
        objTenure.Loan_Type__c = 'Propelld';
        objTenure.Subvention_rate__c = 8.6;
        objTenure.Tenure__c = '8';
        objTenure.IsActive__c = true;
        objTenure.Program__c = objLead2.Program__c;
        objTenure.Product__c = pbEntry2.Product2Id;
        insert objTenure;
        System.debug('objTenure.Program__c-->' +  objLead2.Program__r.Name + ' ' + pbEntry2.Product2.Name + ' '+ JSON.serialize(objTenure));
    }

    @IsTest
    static void methodName(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead@test.com' LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController ApplicationPaymentController = new ApplicationPaymentController();
        ApplicationPaymentController.initializePage();
        ApplicationPaymentController.productSelected = 'Application Fee';
        ApplicationPaymentController.paymentGateWayName = 'VTOP GateWay';
        ApplicationPaymentController.makeOnlinePayment();
        ApplicationPaymentController.getPendingAmountForLoan();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
        Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1200, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        ApplicationPaymentController.makePaymentAfterResponse(objResponse);
        ApplicationPaymentController.PaymentWrapper objWrapper = new ApplicationPaymentController.PaymentWrapper();
        ApplicationPaymentController.ErrorMessageWrapper ErrorMessageWrapper = new ApplicationPaymentController.ErrorMessageWrapper();
        ErrorMessageWrapper.clearErrorMessage();
        Test.stopTest();
    }

    @IsTest
   	static void methodName2(){
        Test.startTest();
        Lead objLead = [SELECT Id, Program__r.Name FROM Lead WHERE Email='testlead12@test.com' LIMIT 1];
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        //ApexPages.currentPage().getParameters().put('downPaymentAmount','35000');
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
        Map<String, ApplicationPaymentController.ProductDetailsWrapper> mapOfProductNameVsProductDetails1 = new Map<String, ApplicationPaymentController.ProductDetailsWrapper>();
        ApplicationPaymentController.ProductDetailsWrapper obj = new ApplicationPaymentController.ProductDetailsWrapper();
        obj.productId = objproduct.Id;
        mapOfProductNameVsProductDetails1.put('Full Program Fee', obj);
        objApplicationPaymentController.mapOfProductNameVsProductDetails = mapOfProductNameVsProductDetails1;
        objApplicationPaymentController.downPaymentAmount = '{"currentDownPayment":"1500","tenure":"8","loanType":"Propelld","totalLoanAmount":"30000","totalAmount":"3000","EMI":"1454","interestRate":"0.0"}';
        objApplicationPaymentController.setDownPaymentAmount();       
        GetLoanDetailsService.getLoanDetails(objLead.Program__r.Name);
        objApplicationPaymentController.paymentOptions.lstLoanOption.add('Avanse');
        
        objApplicationPaymentController.createFinancialSupport();
        objApplicationPaymentController.createLoanOnDownPaymentOnZeroAmount();
        
       Test.stopTest();
    }

	@IsTest
    static void methodName3(){
        Test.startTest();
			Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead12@test.com' LIMIT 1];
			Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
			PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
			insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
			Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
			PageReference pageRef = Page.license_fee_payment;

			ApexPages.currentPage().getParameters().put('id',objLead.Id);
			ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
            objApplicationPaymentController.initializePage();
			objApplicationPaymentController.productSelected = 'Full Program Fee';
			objApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
			Map<String, ApplicationPaymentController.ProductDetailsWrapper> mapOfProductNameVsProductDetails1 = new Map<String, ApplicationPaymentController.ProductDetailsWrapper>();
			ApplicationPaymentController.ProductDetailsWrapper obj = new ApplicationPaymentController.ProductDetailsWrapper();
			obj.productId = objproduct.Id;
			mapOfProductNameVsProductDetails1.put('Full Program Fee', obj);
			objApplicationPaymentController.mapOfProductNameVsProductDetails = mapOfProductNameVsProductDetails1;
			objApplicationPaymentController.downPaymentAmount = '{"currentDownPayment":"1500","tenure":"8","loanType":"Propelld","totalLoanAmount":"30000","totalAmount":"3000","EMI":"1454","interestRate":"0.0"}';
			objApplicationPaymentController.setDownPaymentAmount();       
		Test.stopTest();
    }

    @IsTest
    static void methodName4(){
        Test.setMock(HttpCalloutMock.class, new RestMock());
        Test.startTest();
            Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead@test.com' LIMIT 1];
            PageReference pageRef = Page.license_fee_payment;

            ApexPages.currentPage().getParameters().put('id',objLead.Id);
            ApplicationPaymentController ApplicationPaymentController = new ApplicationPaymentController();
            ApplicationPaymentController.initializePage();
            ApplicationPaymentController.productSelected = 'Application Fee';
            ApplicationPaymentController.paymentGateWayName = 'VTOP GateWay';
            ApplicationPaymentController.makeOnlinePayment();
            Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
            Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
            PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1200, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
            ApplicationPaymentController.makePaymentAfterResponse(objResponse);
            ApplicationPaymentController.PaymentWrapper objWrapper = new ApplicationPaymentController.PaymentWrapper();
            ApplicationPaymentController.ErrorMessageWrapper ErrorMessageWrapper = new ApplicationPaymentController.ErrorMessageWrapper();
            ErrorMessageWrapper.clearErrorMessage();
        Test.stopTest();
    }

    @IsTest
   	static void methodName5(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead12@test.com' LIMIT 1];
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        //ApexPages.currentPage().getParameters().put('downPaymentAmount','35000');
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'VTOP GateWay';
        Map<String, ApplicationPaymentController.ProductDetailsWrapper> mapOfProductNameVsProductDetails1 = new Map<String, ApplicationPaymentController.ProductDetailsWrapper>();
        ApplicationPaymentController.ProductDetailsWrapper obj = new ApplicationPaymentController.ProductDetailsWrapper();
        obj.productId = objproduct.Id;
        mapOfProductNameVsProductDetails1.put('Full Program Fee', obj);
        objApplicationPaymentController.mapOfProductNameVsProductDetails = mapOfProductNameVsProductDetails1;
        objApplicationPaymentController.downPaymentAmount = '{"currentDownPayment":"1500","tenure":"8","loanType":"Propelld","totalLoanAmount":"30000","totalAmount":"3000","EMI":"1454","interestRate":"0.0"}';
        objApplicationPaymentController.loanSelected = 'Propelld';
        objApplicationPaymentController.setDownPaymentAmount();      
        
       Test.stopTest();
    }

	@IsTest
    static void methodName6(){
        Test.startTest();
			Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead12@test.com' LIMIT 1];
			Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
			PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
			insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
			Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
			PageReference pageRef = Page.license_fee_payment;

			ApexPages.currentPage().getParameters().put('id',objLead.Id);
			ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
            objApplicationPaymentController.initializePage();
			objApplicationPaymentController.productSelected = 'Full Program Fee';
			objApplicationPaymentController.paymentGateWayName = 'VTOP GateWay';
			Map<String, ApplicationPaymentController.ProductDetailsWrapper> mapOfProductNameVsProductDetails1 = new Map<String, ApplicationPaymentController.ProductDetailsWrapper>();
			ApplicationPaymentController.ProductDetailsWrapper obj = new ApplicationPaymentController.ProductDetailsWrapper();
			obj.productId = objproduct.Id;
			mapOfProductNameVsProductDetails1.put('Full Program Fee', obj);
			objApplicationPaymentController.mapOfProductNameVsProductDetails = mapOfProductNameVsProductDetails1;
			objApplicationPaymentController.downPaymentAmount = '{"currentDownPayment":"1500","tenure":"8","loanType":"Propelld","totalLoanAmount":"30000","totalAmount":"3000","EMI":"1454","interestRate":"0.0"}';
			objApplicationPaymentController.setDownPaymentAmount();       
		Test.stopTest();
    }

    @IsTest
   	static void methodName7(){ 
        Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead12@test.com' LIMIT 1];
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
        insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'VTOP GateWay';
        Map<String, ApplicationPaymentController.ProductDetailsWrapper> mapOfProductNameVsProductDetails1 = new Map<String, ApplicationPaymentController.ProductDetailsWrapper>();
        ApplicationPaymentController.ProductDetailsWrapper obj = new ApplicationPaymentController.ProductDetailsWrapper();
        obj.productId = objproduct.Id;

        objApplicationPaymentController.getFeePercentage();
        objApplicationPaymentController.scholarshipDiscount.isScholarshipDiscountApplicable = true;
        objApplicationPaymentController.scholarshipDiscount.discountApplicable = 8.50;
        objApplicationPaymentController.getFeePercentage();
        objApplicationPaymentController.scholarshipDiscount.discountApplicable = 10;
        objApplicationPaymentController.getFeePercentage();
        objApplicationPaymentController.scholarshipDiscount.discountApplicable = null;
        objApplicationPaymentController.getFeePercentage();
        objApplicationPaymentController.getIsPaymentAllowedOnInitialDocumentApproval();
    }

    @isTest
    static void methodName8() {
        Account objAcc = [SELECT Id FROM Account LIMIT 1];
        Opportunity objOpp = [SELECT Id FROM Opportunity LIMIT 1];
        ApexPages.currentPage().getParameters().put('id',objAcc.Id);
        ApexPages.currentPage().getParameters().put('oppId',objOpp.Id);
        Test.startTest();
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        Test.stopTest();
    }

    @IsTest
    static void methodName9(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead@test.com' LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController ApplicationPaymentController = new ApplicationPaymentController();
        ApplicationPaymentController.initializePage();
        ApplicationPaymentController.productSelected = 'Application Fee';
        ApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
        ApplicationPaymentController.makeOnlinePayment();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
        Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1200, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        ApplicationPaymentController.makePaymentAfterResponse(objResponse);
        ApplicationPaymentController.PaymentWrapper objWrapper = new ApplicationPaymentController.PaymentWrapper();
        ApplicationPaymentController.ErrorMessageWrapper ErrorMessageWrapper = new ApplicationPaymentController.ErrorMessageWrapper();
        ErrorMessageWrapper.clearErrorMessage();
        ApplicationPaymentController.WarningMessageWrapper WarningMessageWrapper = new ApplicationPaymentController.WarningMessageWrapper();
        WarningMessageWrapper.clearWarningMessage();
        WarningMessageWrapper.setWarningInJSON();
        WarningMessageWrapper.setWarningMessage('Test');
        Test.stopTest();
    }

    @IsTest
    static void methodNamePaytm(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead WHERE Email='testlead@test.com' LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController ApplicationPaymentController = new ApplicationPaymentController();
        ApplicationPaymentController.initializePage();
        ApplicationPaymentController.productSelected = 'Application Fee';
        ApplicationPaymentController.paymentGateWayName = 'Paytm GateWay';
        ApplicationPaymentController.makeOnlinePayment();
        Payment_Initiated__c objPayInitial = [SELECT Id,Payment_Status__c,Mode_Of_Payment__c,
        Amount__c,Actual_Payment_Amount__c,Payment_Gateway_Name__c,Merchant_Track_Id__c, Product__c FROM Payment_Initiated__c LIMIT 1];
        PaymentDetailWrapper objResponse =GenericMethodTest.getPaymentDetailWrapper('test', 'udf2', 'udf3',1200, 'opportunityId', 'captured', objPayInitial.Merchant_Track_Id__c, 'INR', 'test');
        ApplicationPaymentController.makePaymentAfterResponse(objResponse);
        ApplicationPaymentController.PaymentWrapper objWrapper = new ApplicationPaymentController.PaymentWrapper();
        ApplicationPaymentController.ErrorMessageWrapper ErrorMessageWrapper = new ApplicationPaymentController.ErrorMessageWrapper();
        ErrorMessageWrapper.clearErrorMessage();
        ApplicationPaymentController.WarningMessageWrapper WarningMessageWrapper = new ApplicationPaymentController.WarningMessageWrapper();
        WarningMessageWrapper.clearWarningMessage();
        WarningMessageWrapper.setWarningInJSON();
        WarningMessageWrapper.setWarningMessage('Test');
        Test.stopTest();
    }

    @IsTest

    static void methodName10(){
        Test.startTest();
        Account objAccount = [SELECT Id FROM Account LIMIT 1];
        PageReference pageRef = Page.license_fee_payment;

        ApexPages.currentPage().getParameters().put('id',objAccount.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage(); 
        objApplicationPaymentController.getStringFeePercentage(50);
        objApplicationPaymentController.getStringFeePercentage(50.30);
        objApplicationPaymentController.getStringFeePercentage(null);
        Test.stopTest();        
    }

    @IsTest
    static void methodName11(){
        Test.startTest();
        Opportunity objOpp = [SELECT Id,AccountId,Program__c,Product__c FROM Opportunity LIMIT 1];
        System.debug('objOpp-->' + JSON.serialize(objOpp));
        PageReference pageRef = Page.license_fee_payment;
        ApexPages.currentPage().getParameters().put('id',objOpp.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        // objApplicationPaymentController.initializePage();
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objOpp.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Rejected by L1', null,objOpp.AccountId, 'www.google.com');
        objApplicationPaymentController.createFinancialSupport();
        objApplicationPaymentController.createUniversityRebate(objOpp.Id,objOpp.AccountId, objOpp.Program__c, objOpp.Product__c, 'University Rebate - Full Fee', 'Account');
        Test.stopTest();
    }

    @IsTest
    static void methodName12(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead LIMIT 1];
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
        insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        update new Lead( Id = objLead.Id,SDN_Screen_Status__c = 'Blocked');

        PageReference pageRef = Page.license_fee_payment;
        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
        objApplicationPaymentController.initializePage();
        Test.stopTest();
    }

    @IsTest
    static void methodName13(){
        Test.startTest();
        Lead objLead = [SELECT Id FROM Lead LIMIT 1];
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
        insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        update new Lead( Id = objLead.Id,Service_Provider__c = null);

        PageReference pageRef = Page.license_fee_payment;
        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
        objApplicationPaymentController.initializePage();
        Test.stopTest();
    }

    @IsTest
    static void methodName14(){
        Test.startTest();
        Lead objLead = [SELECT Id,Batch__r.Id FROM Lead LIMIT 1];
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
        insert new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com');
        Product2 objproduct = [SELECT Id FROM Product2 LIMIT 1];
        update new Batch__c( Id = objLead.Batch__r.Id,Block_Payment__c = true);
        PageReference pageRef = Page.license_fee_payment;
        ApexPages.currentPage().getParameters().put('id',objLead.Id);
        ApplicationPaymentController objApplicationPaymentController = new ApplicationPaymentController();
        // objApplicationPaymentController.paymentOptions.isDownPaymentMade = true;
        // objApplicationPaymentController.checkPaymentRemainingAfterLoanApproved();
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.productSelected = 'Full Program Fee';
        objApplicationPaymentController.paymentGateWayName = 'Razorpay GateWay';
        objApplicationPaymentController.initializePage();
        objApplicationPaymentController.getLoanDetails(true);
        Test.stopTest();
    }
    
    // Test method for createUniversityRebate
    @isTest
    static void testCreateUniversityRebate() {
        // Create test data
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Opportunity testOpp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = testAccount.Id
        );
        insert testOpp;
        
        Product2 testProduct = new Product2(Name = 'Test Product', IsActive = true, Product_Name__c = 'Test Product');
        insert testProduct;
        
        Program__c testProgram = new Program__c(Name = 'Test Program');
        insert testProgram;
        
        // Create Program Scholarship
        Program_Scholarship__c testScholarship = new Program_Scholarship__c(
            Program__c = testProgram.Id,
            Scholarship_Name__c = 'University Rebate - Full Fee',
            Is_University_Rebate__c = true,
            Is_Enabled__c = true,
            Discount__c = 10
        );
        insert testScholarship;
        
        // Create PricebookEntry and OpportunityLineItem

        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry testPBE = GenericMethodTest.createProductPricebookEntry('Full Fee Program', customPB.Id, 1200, 'Full Fee Program');
        
        OpportunityLineItem testOLI = new OpportunityLineItem(
            OpportunityId = testOpp.Id,
            PricebookEntryId = testPBE.Id,
            Quantity = 1,
            UnitPrice = 1000
        );
        insert testOLI;
        
        Test.startTest();
        // Call the method - you'll need to make the method static or create an instance
        ApplicationPaymentController processor = new ApplicationPaymentController();
        processor.createUniversityRebate(testOpp.Id, testProgram.Id, testAccount.Id, testProduct.Id, 'University Rebate - Full Fee', 'Account');
        Test.stopTest();
    }

    @IsTest
    static void testSpecificSchoolConditions(){
        School__c objSchool = new School__c();
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 1200, 'Full Program Fee');
        PricebookEntry objPricebook = [SELECT Id, Product2.Family FROM PricebookEntry LIMIT 1];
        Test.startTest();
        ApplicationPaymentController.RecordDetails RecordDetails = new ApplicationPaymentController.RecordDetails();
        RecordDetails.recordType = 'Account';
        
        ApplicationPaymentController processor = new ApplicationPaymentController();
        objSchool.Name = 'BU';
        processor.checkSpecificSchoolAllowPaymentLogic(objSchool, RecordDetails, objPricebook, new ApplicationPaymentController.paymentOptions());
        processor.allowPaymentOnlyOnAccountBySchool(objSchool, RecordDetails);
        
        Test.stopTest();
        
    }

    @IsTest
    static void testCreateLstPaymentRecordsForFutureInstallmentOption() {
        // 1. Setup Data: Get existing records from @TestSetup
        Lead objLead = [SELECT Id, Batch__c, Program__c FROM Lead WHERE Email='testlead@test.com' LIMIT 1];
        Product2 objProduct = [SELECT Id FROM Product2 WHERE Name = 'Application Fee' LIMIT 1];
        
        // 2. Setup Installment Configuration
        // The controller looks for this map which is populated in getRecordDetails -> PricebookHelper
        Payment_Option__c payOpt = new Payment_Option__c(
            Batch__c = objLead.Batch__c,
            Product__c = objProduct.Id,
            Due_Date__c = System.today().addDays(30),
            Minimum_Installment_Amount__c = 5000,
            Pay_Installment_In__c = '4'
        );
        insert payOpt;

        Test.startTest();
        // 3. Initialize Controller
        ApexPages.currentPage().getParameters().put('id', objLead.Id);
        ApplicationPaymentController controller = new ApplicationPaymentController();
        controller.initializePage();

        // 4. Manually populate the internal map that the method depends on
        List<Payment_Option__c> lstOptions = new List<Payment_Option__c>{ payOpt };
        Map<String, List<Payment_Option__c>> mapInstallmentOptions = new Map<String, List<Payment_Option__c>>();
        mapInstallmentOptions.put('Option 1', lstOptions);
        controller.mapProductIdMapOfNoOfInstallmentVsLstProductOption.put(objProduct.Id, mapInstallmentOptions);

        // 5. Create a Mock Payment_Initiated__c record mimicking a user selecting future installments
        Payment_Initiated__c mockInitiated = new Payment_Initiated__c(
            Lead__c = objLead.Id,
            Product__c = objProduct.Id,
            Amount__c = 10000,
            Actual_Payment_Amount__c = 10000,
            Future_Installment_Selected__c = '5000', // Amount for the future installment
            Installment_Option_Selected__c = 'Option 1',
            Payment_Status__c = 'Payment Captured'
        );

        // 6. Create a Mock PaymentDetailWrapper (Captured Response)
        PaymentDetailWrapper mockResponse = new PaymentDetailWrapper();
        mockResponse.status = 'CAPTURED';
        mockResponse.transactionId = 'TXN12345';
        mockResponse.merchantId = 'MERCH123';
        mockResponse.transactionDateTime = System.now();

        // 7. Call the target method
        List<Payment__c> futurePayments = controller.createLstPaymentRecordsForFutureInstallmentOption(
            mockInitiated, 
            mockResponse, 
            new List<Payment__c>()
        );

        Test.stopTest();
    }
        
}