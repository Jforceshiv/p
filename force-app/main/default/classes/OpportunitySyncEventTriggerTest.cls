/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-11-2025
 * @last modified by  : @BK
**/
@IsTest
private class OpportunitySyncEventTriggerTest {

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

    // Mock class to simulate API callout
    private class CanvasCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            System.assertNotEquals(null, req.getBody(), 'Request body should not be null');
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status": "success", "message": "Sync completed"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @IsTest
    static void testClosedWonSyncEvent() {
        List<Account> accounts = [SELECT Id FROM Account LIMIT 1];
        // Prepare some test Account Ids (fake ones)
        Set<Id> accountIds = new Set<Id>{
            accounts[0].Id
        };

        // Create a Platform Event with ClosedWonSync operation
        OpportunitySyncEvent__e eventMsg = new OpportunitySyncEvent__e(
            Operation__c = 'ClosedWonSync',
            AccountIds__c = JSON.serialize(accountIds)
        );

        // Register the mock callout
        Test.setMock(HttpCalloutMock.class, new CanvasCalloutMock());

        // Publish event inside test context
        Test.startTest();
        Database.SaveResult sr = EventBus.publish(eventMsg);
        Test.stopTest(); // ensures the trigger executes

        // Assert publish success
        System.assertEquals(true, sr.isSuccess(), 'Platform event should be published successfully');
    }

    @IsTest
    static void testNonClosedWonEvent_NoCallout() {
        // Mock is not required since Operation is not ClosedWonSync
        List<Account> accounts = [SELECT Id FROM Account LIMIT 1];
        // Prepare some test Account Ids (fake ones)
        Set<Id> accountIds = new Set<Id>{
            accounts[0].Id
        };

        OpportunitySyncEvent__e eventMsg = new OpportunitySyncEvent__e(
            Operation__c = 'OtherOperation',
            AccountIds__c = JSON.serialize(accountIds)
        );

        Test.startTest();
        Database.SaveResult sr = EventBus.publish(eventMsg);
        Test.stopTest();

        System.assertEquals(true, sr.isSuccess(), 'Event should still publish successfully');
        // Optionally, verify that no callout was made
        // (since our trigger doesn't perform any other DMLs or logs)
    }
}