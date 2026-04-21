/**
 * @description : Test class for CaseRouterBatch
 * @author      : @BK
 * @last modified on  : 27-10-2025
 * @last modified by  : @BK
**/
@isTest
public class CaseRouterBatchTest {
    
    @TestSetup
    static void setupTestData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User runAsUser = new User(
            Alias = 'runa',
            Email = 'runas' + System.currentTimeMillis() + '@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'RunAs',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'runas' + System.currentTimeMillis() + '@example.com'
        );
        insert runAsUser;

        // Perform setup-object DML (Group / QueueSobject) inside runAs to avoid mixed DML
        System.runAs(runAsUser) {
            Group q1 = new Group(Name = 'Queue A', Type = 'Queue');
            Group q2 = new Group(Name = 'Queue Other', Type = 'Queue');
            insert new List<Group>{q1, q2};

            List<QueueSobject> qs = new List<QueueSobject>{
                new QueueSobject(QueueId = q1.Id, SobjectType = 'Case'),
                new QueueSobject(QueueId = q2.Id, SobjectType = 'Case')
            };
            insert qs;
        }

        // Non-setup object DML (custom metadata / custom objects) - outside runAs
        CaseRoutingConfig__c cfg = new CaseRoutingConfig__c(
            Queue__c = 'Queue A',
            Assignment_Type__c = 'Round Robin',
            Active__c = true
        );
        insert cfg;

        CaseRoutingUser__c cru = new CaseRoutingUser__c(
            Routing_Config__c = cfg.Id,
            User__c = UserInfo.getUserId(),
            IsActive__c = true
        );
        insert cru;
        
        // // Create test cases
        // List<Case> testCases = new List<Case>();
        // for(Integer i = 0; i < 5; i++) {
        //     Case c = new Case(
        //         Subject = 'Test Case ' + i,
        //         Status = 'New',
        //         Origin = 'Email'
        //     );
        //     testCases.add(c);
        // }
        // insert testCases;
    }
    
    @isTest
    static void testScheduler() {
        Test.startTest();
        // Arrange - fetch the queue
        Group q = [SELECT Id, Name FROM Group WHERE Name = 'Queue A' LIMIT 1];

        // Create a case owned by the queue (initial state)
        Case c = new Case(Subject = 'RouteTest1');
        insert c;
        
        // Execute the job
        List<Case> casesToRoute = [SELECT Id, OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
        casesToRoute[0].OwnerId = q.Id;

        CaseRouterBatch batch = new CaseRouterBatch();
        batch.execute(null, casesToRoute);
        batch.finish(null);
        Test.stopTest();
        
    }
    
    
}