/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-17-2025
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public class OpportunityTriggerHandlerTest {

    @testSetup
    static void setupData() {
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 50000, 'Semester 1 & 2');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        update new Product2(Id = pbEntry2.Product2Id, Semester__c = '1;2', Program__c = objAccount.Program__c);
        update new Product2(Id = pbEntry1.Product2Id, Semester__c = '1', Program__c = objAccount.Program__c);
        update new Batch__c(Id= objAccount.Batch__c, Price_Book__c = customPB.Id);
    }

    @isTest
    static void testOnAfterUpdate() {
        Opportunity objOpp = [SELECT Id FROM Opportunity LIMIT 1];
        PricebookEntry pbEntry = [SELECT Id, Product2Id FROM PricebookEntry WHERE Product2.Family = 'Tuition Fee' LIMIT 1];
        update new Opportunity(Id = objOpp.Id, Product__c = pbEntry.Product2Id);
    }

    @isTest
    static void testForOpportunityAndLineHelper() {
        Opportunity objOpp = [SELECT Id, Name, AccountId, Semester__c, Product__c, Program__c, StageName, Tagged_PriceBook__c, Scholarship_Application__c, School__c, Batch__c, Service_Provider__c   FROM Opportunity LIMIT 1];
        objOpp.StageName = 'Closed Won - Re-registration Pending';
        objOpp.Product__c = [SELECT Id FROM Product2 WHERE Product_Name__c='Semester 1 & 2' LIMIT 1].Id;
        update objOpp;
        Opportunity objOpp3 = objOpp.clone();
        objOpp3.Semester__c = '3';
        objOpp3.CloseDate = Date.today();
        insert objOpp3;
        PricebookEntry pbEntry = [SELECT Id, Product2Id FROM PricebookEntry WHERE Product2.Family = 'Tuition Fee' LIMIT 1];
        Map<Id, Id> mapOfOppIdVsProductId = new Map<Id, Id>{objOpp.Id => pbEntry.Product2Id};
        Map<Id, Opportunity> mapOfOppIdVsOpp = new Map<Id, Opportunity>{objOpp.Id => objOpp};
        OpportunityAndLineItemHelper.generateFutureSemester(mapOfOppIdVsProductId, mapOfOppIdVsOpp, new Set<Id> {objOpp.Program__c});
        system.debug(objOpp);
        OpportunityAndLineItemHelper.insertZeroAmountLineItemForClosedWonReRegPending(new List<Opportunity>{objOpp});
        OpportunityAndLineItemHelper.getGenerateNextOpportunity('2', objOpp, Date.today(), 'Pending Payment', true, true);
        OpportunityAndLineItemHelper.getMonthKeyFromMonthName('January');
        OpportunityAndLineItemHelper.getMonthNameFromMonthKey(1);
        OpportunityAndLineItemHelper.verifyOpportunityAsPerPaymentVerification(new Set<Id>{objOpp.Id});
        objOpp3.Is_Future_Semester_Generated__c = false;
        objOpp3.Product__c = pbEntry.Product2Id;
        objOpp3.StageName = 'Closed Won';
        update objOpp3;
    }

    @isTest
    static void testAccountTriggerHandlerForStatusOfScholarship() {
        AccountTriggerHandler AccountTriggerHandler = new AccountTriggerHandler();
        AccountTriggerHandler.getStatusOfScholarship(null);
        AccountTriggerHandler.getStatusOfScholarship('Not Applied');
        AccountTriggerHandler.getStatusOfScholarship('Applied');

        Account objAcc = [SELECT Id, Program__c FROM Account LIMIT 1];
        Program_Scholarship__c programScholarship =GenericMethodTest.createProgramScholarshipByProgramIdAndRecordTypeNameAndScholarshipNameAndScholarshipDescAndScholarshipDiscount(objAcc.Program__c, 'General', 'test', 'test', 10);
        Scholarship_Application__c objScholarshipApplication = GenericMethodTest.createScholarshipApplicationByProgramScholarshipIdAndStatusAndLeadAndAccountAndDocumentUrl(programScholarship.Id, 'Withdrawn', null, objAcc.Id, 'www.google.com');
        objScholarshipApplication.Scholarship_Status__c = 'Approved';
        objScholarshipApplication.Reason__c = 'Approved';
        update objScholarshipApplication;
        objAcc.Scholarship_Approved_Status__c = 'Approved';
        update objAcc;
    }

    // @isTest
    // static void testUpdateLineItemOnProductChange() {
    //     OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    //     // Get an Opportunity for testing
    //     Opportunity opp = [SELECT Id, Name, StageName, Product__c FROM Opportunity LIMIT 1];
    //     opp.Product__c = [SELECT Id FROM Product2 LIMIT 1].Id;

    //     // Create the triggerOldMap
    //     Map<Id, Opportunity> triggerOldMap = new Map<Id, Opportunity>();
    //     triggerOldMap.put(opp.Id, [SELECT Id, StageName, Product__c FROM Opportunity WHERE Id = :opp.Id]);

    //     // Call the updateLineItemOnProductChange method
    //     handler.updateLineItemOnProductChange(new List<Opportunity>{opp}, triggerOldMap);

    //     // Validate that the OpportunityLineItem was updated
    //     List<OpportunityLineItem> oppLineItems = [SELECT Id, OpportunityId FROM OpportunityLineItem WHERE OpportunityId = :opp.Id];
    //     System.assertEquals(1, oppLineItems.size());
    // }

    // @isTest
    // static void testOnChangeStageToClosedWon() {
    //     OpportunityTriggerHandler handler = new OpportunityTriggerHandler();

    //     // Get an Opportunity for testing
    //     Opportunity opp = [SELECT Id, Name, StageName, Product__c FROM Opportunity LIMIT 1];
    //     opp.StageName = 'Closed Won';

    //     // Create the triggerOldMap
    //     Map<Id, Opportunity> triggerOldMap = new Map<Id, Opportunity>();
    //     triggerOldMap.put(opp.Id, [SELECT Id, StageName, Product__c FROM Opportunity WHERE Id = :opp.Id]);

    //     // Call the onChangeStageToClosedWon method
    //     handler.onChangeStageToClosedWon(new List<Opportunity>{opp}, triggerOldMap);

    //     // Validate that the Opportunity's future semester was generated
    //     Opportunity updatedOpp = [SELECT Id, Is_Future_Semester_Generated__c FROM Opportunity WHERE Id = :opp.Id];
    //     System.assert(updatedOpp.Is_Future_Semester_Generated__c);
    // }
}