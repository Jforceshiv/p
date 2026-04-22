/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 11-20-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest(SeeAllData=false)
public class BatchClassOpportunitySessionUpdateTest {

    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntryOfApplicationFee = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntryOfSem1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntryOfFullPrgFee = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 100000, 'Full Program Fee');
        PricebookEntry pbEntryOfSem2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 2');

        // Create School and Program
        School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c program = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'MBA');
        program.Total_Semester__c = '4';
        program.Session_Gap__c = 6;
        update new List<Program__c>{program};

        Program__c programMca = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'MCA');
        
        // Update Products Semester and Program fields
        Product2 updateProduct1 = new Product2(Id = pbEntryOfSem1.Product2Id, Semester__c = '1', Program__c = program.Id);
        Product2 updateProduct2 = new Product2(Id = pbEntryOfFullPrgFee.Product2Id, Semester__c = '1;2;3;4', Program__c = program.Id);
        Product2 updateProduct3 = new Product2(Id = pbEntryOfSem2.Product2Id, Semester__c = '2',Program__c = program.Id);
        update new List<Product2>{updateProduct1, updateProduct2, updateProduct3};
        
        Batch__c previousBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id, program.Id);
        previousBatch.Name = 'Pervious Batch';
        previousBatch.Price_Book__c = customPB.Id;
        previousBatch.Is_Re_registration_Applicable__c = true;
        previousBatch.Admission_Session_Year__c = '2026';
        previousBatch.Admission_Session_Month__c = 'January';
        previousBatch.Start_Date__c = Date.newInstance(2026, 2, 1);

        Batch__c nextBatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id, program.Id);
        nextBatch.Name = 'Next Batch';
        nextBatch.Price_Book__c = customPB.Id;
        nextBatch.Is_Re_registration_Applicable__c = true;
        nextBatch.Admission_Session_Year__c = '2026';
        nextBatch.Admission_Session_Month__c = 'July';
        nextBatch.Start_Date__c = Date.newInstance(2026, 8, 1);

        Batch__c mCABatch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id, programMca.Id);
        mCABatch.Name = 'MCA Next Batch';
        mCABatch.Price_Book__c = customPB.Id;
        mCABatch.Is_Re_registration_Applicable__c = true;
        mCABatch.Admission_Session_Year__c = '2026';
        mCABatch.Admission_Session_Month__c = 'July';
        mCABatch.Start_Date__c = Date.newInstance(2026, 8, 1);

        update new List<Batch__c>{previousBatch, nextBatch,mCABatch};
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithPendingConfirmation(){

        Test.startTest();
        // Fetch Batch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntryOfSem1 = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Semester 1' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');

        // Create Account and Opportunity with pending Confirmation
        Account accountPendingConfirmation = GenericMethodTest.createAccountByProgramNameAndSchoolName('accountPendingConfirmation@test.com', '99999999', 'Web', 'MBA', 'VIT');
        accountPendingConfirmation.Admission_Status__c = 'Application In Progress';
        accountPendingConfirmation.Program__c = previousBatch.Program__c;
        accountPendingConfirmation.Batch__c = previousBatch.Id;  
        accountPendingConfirmation.BatchOption__c = batchOption.Id;
        accountPendingConfirmation.Account_Record_Type_Lead_Conversion__c = 'VIT';
        accountPendingConfirmation.School__c = previousBatch.School__c;
        accountPendingConfirmation.Is_Email_Verified__c = true;

        //Update Opportunity Stage for Pending Confirmation Account
        Opportunity oppPendingConfirmation = GenericMethodTest.createOpportunityByAccount(accountPendingConfirmation,pbEntryOfSem1 , '1', false, 'Pending Payment');
        oppPendingConfirmation.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppPendingConfirmation.Session_Month__c = previousBatch.Admission_Session_Month__c;

        update new List<Account>{accountPendingConfirmation};
        update new List<Opportunity>{oppPendingConfirmation};

        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();

        Account account = [SELECT Id,Admission_Status__c,Admission_Payment_Status__c,Student_Valid_Till__c FROM Account WHERE Id =: accountPendingConfirmation.Id];
        System.Assert.areEqual('Registration Cancelled', account.Admission_Status__c);
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithConfirmedToCreateOpporunity(){

        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntryOfSem1 = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Semester 1' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');


        // Create Account with Confirmation
        Account accountConfirmation = GenericMethodTest.createAccountByProgramNameAndSchoolName('accountConfirmation@test.com', '1234567890', 'Web', 'MBA', 'VIT');
        accountConfirmation.Document_Status__c = 'Approved';
        accountConfirmation.Is_Email_Verified__c = true;
        accountConfirmation.Is_DEB_Verified__c = true;
        accountConfirmation.Admission_Payment_Status__c = 'Payment Made';
        accountConfirmation.Admission_Status__c = 'Confirmed';
        accountConfirmation.Batch__c = previousBatch.Id;
        accountConfirmation.Program__c = previousBatch.Program__c;
        accountConfirmation.Student_Valid_Till__c= Date.today().addMonths(40);
        accountConfirmation.BatchOption__c = batchOption.Id;
        accountConfirmation.Account_Record_Type_Lead_Conversion__c = 'VIT';
        accountConfirmation.School__c = previousBatch.School__c;
        
       

        //Update Opportunity Stage for Confirmation Account
        Opportunity oppConfirmation = GenericMethodTest.createOpportunityByAccount(accountConfirmation,pbEntryOfSem1 , '1', false, 'Closed Won');
        oppConfirmation.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppConfirmation.Session_Month__c = previousBatch.Admission_Session_Month__c;
        
        update new List<Account>{accountConfirmation};
        update new List<Opportunity>{oppConfirmation};
        
        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();

        Opportunity Opp = [SELECT Id FROM Opportunity WHERE AccountId =: accountConfirmation.Id AND Session_Month__c =: nextBatch.Admission_Session_Month__c AND Session_Year__c  =: nextBatch.Admission_Session_Year__c];
        System.Assert.areEqual(true, Opp != null);
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithPendingPaymentOpportunity(){

        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntryOfSem2 = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Semester 2' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');


        // Create Account Confirmation and Pending Payment
        Account accountConfirmationWithPendingPaymentOpp = GenericMethodTest.createAccountByProgramNameAndSchoolName('aaccountConfirmationWithPendingPaymentOppn@test.com', '1234567800', 'Web', 'MBA', 'VIT');
        accountConfirmationWithPendingPaymentOpp.Document_Status__c = 'Approved';
        accountConfirmationWithPendingPaymentOpp.Is_Email_Verified__c = true;
        accountConfirmationWithPendingPaymentOpp.Is_DEB_Verified__c = true;
        accountConfirmationWithPendingPaymentOpp.Admission_Payment_Status__c = 'Payment Made';
        accountConfirmationWithPendingPaymentOpp.Student_Valid_Till__c= Date.today().addMonths(40);
        accountConfirmationWithPendingPaymentOpp.Admission_Status__c = 'Confirmed';
        accountConfirmationWithPendingPaymentOpp.Batch__c = previousBatch.Id;
        accountConfirmationWithPendingPaymentOpp.Program__c = previousBatch.Program__c;
        accountConfirmationWithPendingPaymentOpp.BatchOption__c = batchOption.Id;
        accountConfirmationWithPendingPaymentOpp.Account_Record_Type_Lead_Conversion__c = 'VIT';
        accountConfirmationWithPendingPaymentOpp.School__c = previousBatch.School__c;

        //Update Opportunity Stage for Confirmation with Pending Payment Account
        Opportunity oppConfirmationWithPendingPaymentOpp = GenericMethodTest.createOpportunityByAccount(accountConfirmationWithPendingPaymentOpp,pbEntryOfSem2, '2', false, 'Pending Payment');
        oppConfirmationWithPendingPaymentOpp.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppConfirmationWithPendingPaymentOpp.Session_Month__c = previousBatch.Admission_Session_Month__c;
        
        update new List<Account>{accountConfirmationWithPendingPaymentOpp};
        update new List<Opportunity>{oppConfirmationWithPendingPaymentOpp};

        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();

        Opportunity opp = [SELECT Id,Session_Month__c FROM Opportunity WHERE Id =: oppConfirmationWithPendingPaymentOpp.Id];
        System.Assert.areEqual(nextBatch.Admission_Session_Month__c, opp.Session_Month__c);

    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithClosedWonReRegistrationPending(){
        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntry = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Full Program Fee' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');


        // Create Account Confirmation and Pending Payment
        Account account = GenericMethodTest.createAccountByProgramNameAndSchoolName('aaccountConfirmationWithPendingPaymentOppn@test.com', '1234567800', 'Web', 'MBA', 'VIT');
        account.Document_Status__c = 'Approved';
        account.Is_Email_Verified__c = true;
        account.Is_DEB_Verified__c = true;
        account.Admission_Payment_Status__c = 'Payment Made';
        account.Student_Valid_Till__c= Date.today().addMonths(40);
        account.Admission_Status__c = 'Confirmed';
        account.Batch__c = previousBatch.Id;
        account.Program__c = previousBatch.Program__c;
        account.BatchOption__c = batchOption.Id;
        account.Account_Record_Type_Lead_Conversion__c = 'VIT';
        account.School__c = previousBatch.School__c;

        //Update Opportunity Stage for Confirmation with Pending Payment Account
        Opportunity oppSem1 = GenericMethodTest.createOpportunityByAccount(account,pbEntry, '1', false, 'Close Won');
        oppSem1.Session_Year__c = '2025';
        oppSem1.Session_Month__c = 'July';
        Opportunity oppSem2 = GenericMethodTest.createOpportunityByAccount(account,pbEntry, '2', true, 'Closed Won - Re-registration Pending');
        oppSem2.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppSem2.Session_Month__c = PreviousBatch.Admission_Session_Month__c;
        Opportunity oppSem3 = GenericMethodTest.createOpportunityByAccount(account,pbEntry, '3', true, 'Closed Won - Re-registration Pending');
        oppSem3.Session_Year__c = '2027';
        oppSem3.Session_Month__c = 'July';
        
        update new List<Account>{account};
        update new List<Opportunity> {oppSem1,oppSem2,oppSem3};

        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();

        Opportunity opp = [SELECT Id,Session_Month__c FROM Opportunity WHERE Id =: oppSem2.Id];
        System.Assert.areEqual(nextBatch.Admission_Session_Month__c, opp.Session_Month__c);
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithValidityEndStudent(){

        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntryOfSem1 = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Semester 1' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');


        // Create Account and Opportunity with End Validity Today
        Account accountWithEndValidity = GenericMethodTest.createAccountByProgramNameAndSchoolName('accountWithEndValidity@test.com', '1234567800', 'Web', 'MBA', 'VIT');
        accountWithEndValidity.Document_Status__c = 'Approved';
        accountWithEndValidity.Is_Email_Verified__c = true;
        accountWithEndValidity.Is_DEB_Verified__c = true;
        accountWithEndValidity.Admission_Payment_Status__c = 'Payment Made';
        accountWithEndValidity.Admission_Status__c = 'Confirmed';
        accountWithEndValidity.Program__c = previousBatch.Program__c;
        accountWithEndValidity.Batch__c = previousBatch.Id;
        accountWithEndValidity.BatchOption__c = batchOption.Id;
        accountWithEndValidity.Account_Record_Type_Lead_Conversion__c = 'VIT';
        accountWithEndValidity.School__c = previousBatch.School__c;

        accountWithEndValidity.Student_Valid_Till__c= Date.newInstance(2026, 3, 1);
        
        //Update Opportunity Stage for Account with End Validity Today
        Opportunity oppWithEndValidity = GenericMethodTest.createOpportunityByAccount(accountWithEndValidity,pbEntryOfSem1 , '1', false, 'Pending Payment');
        oppWithEndValidity.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppWithEndValidity.Session_Month__c = previousBatch.Admission_Session_Month__c;
        
        update new List<Account>{accountWithEndValidity};
        update new List<Opportunity>{oppWithEndValidity};
        
        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();

        Opportunity oppWithEndValidityAfterBatch = [SELECT Id,Session_Year__c,Session_Month__c,StageName FROM Opportunity WHERE Id =: oppWithEndValidity.Id];
        System.Assert.areEqual('Closed Lost', oppWithEndValidityAfterBatch.StageName);
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithDuplicateOpportunity(){

        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c,Program__c,School__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        PricebookEntry pbEntryOfSem1 = [SELECT Id,Product2Id FROM PricebookEntry WHERE Product2.Product_Name__c = 'Semester 1' LIMIT 1];
        Batch_Option__c batchOption = GenericMethodTest.createBatchOptionByBatchId(previousBatch.Id,'TEST');

      
        // Create Account and Opportunity with Duplicate Opportunity
        Account accountWithDuplicateOpportunity = GenericMethodTest.createAccountByProgramNameAndSchoolName('accountWithDuplicateOpportunity@test.com', '1234567800', 'Web', 'MBA', 'VIT');
        accountWithDuplicateOpportunity.Document_Status__c = 'Approved';
        accountWithDuplicateOpportunity.Is_Email_Verified__c = true;
        accountWithDuplicateOpportunity.Is_DEB_Verified__c = true;
        accountWithDuplicateOpportunity.Admission_Payment_Status__c = 'Payment Made';
        accountWithDuplicateOpportunity.Student_Valid_Till__c= Date.today().addMonths(40);
        accountWithDuplicateOpportunity.Admission_Status__c = 'Confirmed';
        accountWithDuplicateOpportunity.Batch__c = previousBatch.Id;
        accountWithDuplicateOpportunity.Program__c = previousBatch.Program__c;
        accountWithDuplicateOpportunity.BatchOption__c = batchOption.Id;
        accountWithDuplicateOpportunity.Account_Record_Type_Lead_Conversion__c = 'VIT';
        accountWithDuplicateOpportunity.School__c = previousBatch.School__c;
        
        //Update Opportunity Stage for Account with Duplicate Opportunity
        Opportunity oppDuplicate1 = GenericMethodTest.createOpportunityByAccount(accountWithDuplicateOpportunity,pbEntryOfSem1 , '1', false, 'Pending Payment');
        oppDuplicate1.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppDuplicate1.Session_Month__c = previousBatch.Admission_Session_Month__c;

        Opportunity oppDuplicate2 = GenericMethodTest.createOpportunityByAccount(accountWithDuplicateOpportunity,pbEntryOfSem1 , '1', false, 'Pending Payment');
        oppDuplicate2.Session_Year__c = previousBatch.Admission_Session_Year__c;
        oppDuplicate2.Session_Month__c = previousBatch.Admission_Session_Month__c;

        update new List<Account>{accountWithDuplicateOpportunity};
        update new List<Opportunity>{oppDuplicate1, oppDuplicate2};

        
        BatchClassOpportunitySessionUpdate batchInstance = new BatchClassOpportunitySessionUpdate(nextBatch.Id, previousBatch.Id);
        Database.executeBatch(batchInstance, 20);
        Test.stopTest();
    }

    @IsTest
    static void testBatchClassOpportunitySessionUpdateWithIncorrectParameters(){
        Test.startTest();
        // Fetch Records
        Batch__c previousBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Pervious Batch' LIMIT 1];
        Batch__c nextBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'Next Batch' LIMIT 1];
        Batch__c incorrectBatch = [SELECT Id,Admission_Session_Year__c,Admission_Session_Month__c FROM Batch__c WHERE Name = 'MCA Next Batch' LIMIT 1];

        BatchClassOpportunitySessionUpdate batchInstance1 = new BatchClassOpportunitySessionUpdate(previousBatch.Id,nextBatch.Id);
        Database.executeBatch(batchInstance1, 20);

        BatchClassOpportunitySessionUpdate batchInstance2 = new BatchClassOpportunitySessionUpdate(incorrectBatch.Id, nextBatch.Id);
        Database.executeBatch(batchInstance2, 20);

        Test.stopTest();
    }
}