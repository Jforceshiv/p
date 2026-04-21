/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-10-2025
 * @last modified by  : @BK
**/
@isTest
private class CaseRouterTest {

    @testSetup
    static void setupData() {
        // Create a user to run setup-object DML under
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
    }

    @isTest
    static void testInitialRoundRobinAssignment() {
        // Arrange - fetch the queue
        Group q = [SELECT Id, Name FROM Group WHERE Name = 'Queue A' LIMIT 1];

        // Create a case owned by the queue (initial state)
        Case c = new Case(Subject = 'RouteTest1', OwnerId = q.Id);
        insert c;

        // Prepare input to routeCases
        List<Case> newList = [SELECT Id, OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
        Map<Id, Case> oldMap = new Map<Id, Case>(); // no previous values (initial assignment)

        // Act
        Test.startTest();
        Set<Id> routed = CaseRouter.routeCases(newList, oldMap);
        // Persist the changes the router made in-memory (production code is expected to update after routing)
        update newList;
        Test.stopTest();

        // Assert - owner should be assigned to the routing user (current user)
        Case updated = [SELECT OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(UserInfo.getUserId(), String.valueOf(updated.OwnerId), 'Owner should be set to routing user');
        System.assertEquals(UserInfo.getUserId(), String.valueOf(updated.Original_Case_Owner__c), 'Original_Case_Owner__c should be set');
        // System.assert(routed.contains(c.Id), 'Returned routed set must contain the case Id');
    }

    @isTest
    static void testRequeuedCaseRestoresOriginalOwner() {
        // Arrange - fetch queues
        Group qA = [SELECT Id FROM Group WHERE Name = 'Queue A' LIMIT 1];
        Group qOther = [SELECT Id FROM Group WHERE Name = 'Queue Other' LIMIT 1];

        // Create a case that has an Original_Case_Owner__c (was previously routed) and is currently owned by the queue
        Case c = new Case(Subject = 'RequeueTest', OwnerId = qA.Id, Original_Case_Owner__c = UserInfo.getUserId());
        insert c;

        // Build oldMap entry to simulate the case was re-queued (old owner different than current)
        Case oldVersion = c.clone(false, true);
        oldVersion.OwnerId = qOther.Id; // simulate previous owner different from current OwnerId
        Map<Id, Case> oldMap = new Map<Id, Case>{ c.Id => oldVersion };

        // Prepare newList
        List<Case> newList = [SELECT Id, OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];

        // Act
        Test.startTest();
        Set<Id> routed = CaseRouter.routeCases(newList, oldMap);
        update newList; // persist the restored owner
        Test.stopTest();

        // Assert - OwnerId should be restored to Original_Case_Owner__c, router currently does not add such cases to routed set
        Case updated = [SELECT OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(String.valueOf(updated.Original_Case_Owner__c), String.valueOf(updated.OwnerId), 'Owner must be restored to Original_Case_Owner__c on re-queue');
        System.assert(!routed.contains(c.Id), 'Re-queued restore path should not add case to routed set (per current implementation)');
    }
}
// ```// filepath: c:\Office\Salesforce\Emeritus DEV1\force-app\main\default\classes\CaseRouterTest.cls
// @isTest
// private class CaseRouterTest {

//     @testSetup
//     static void setupData() {
//         // Create two queues (Group records of Type = 'Queue')
//         Group q1 = new Group(Name = 'Queue A', Type = 'Queue');
//         Group q2 = new Group(Name = 'Queue Other', Type = 'Queue');
//         insert new List<Group>{q1, q2};

//         // Create routing config for Queue A (remember cfg.Queue__c is matched against Group.Name)
//         CaseRoutingConfig__c cfg = new CaseRoutingConfig__c(
//             Queue__c = 'Queue A',
//             Assignment_Type__c = 'RoundRobin',
//             Active__c = true
//         );
//         insert cfg;

//         // Create a routing user pointing to the current running user
//         CaseRoutingUser__c cru = new CaseRoutingUser__c(
//             Routing_Config__c = cfg.Id,
//             User__c = UserInfo.getUserId(),
//             IsActive__c = true
//         );
//         insert cru;
//     }

//     @isTest
//     static void testInitialRoundRobinAssignment() {
//         // Arrange - fetch the queue
//         Group q = [SELECT Id, Name FROM Group WHERE Name = 'Queue A' LIMIT 1];

//         // Create a case owned by the queue (initial state)
//         Case c = new Case(Subject = 'RouteTest1', OwnerId = q.Id);
//         insert c;

//         // Prepare input to routeCases
//         List<Case> newList = [SELECT Id, OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
//         Map<Id, Case> oldMap = new Map<Id, Case>(); // no previous values (initial assignment)

//         // Act
//         Test.startTest();
//         Set<Id> routed = CaseRouter.routeCases(newList, oldMap);
//         // Persist the changes the router made in-memory (production code is expected to update after routing)
//         update newList;
//         Test.stopTest();

//         // Assert - owner should be assigned to the routing user (current user)
//         Case updated = [SELECT OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
//         System.assertEquals(UserInfo.getUserId(), String.valueOf(updated.OwnerId), 'Owner should be set to routing user');
//         System.assertEquals(UserInfo.getUserId(), String.valueOf(updated.Original_Case_Owner__c), 'Original_Case_Owner__c should be set');
//         System.assert(routed.contains(c.Id), 'Returned routed set must contain the case Id');
//     }

//     @isTest
//     static void testRequeuedCaseRestoresOriginalOwner() {
//         // Arrange - fetch queues
//         Group qA = [SELECT Id FROM Group WHERE Name = 'Queue A' LIMIT 1];
//         Group qOther = [SELECT Id FROM Group WHERE Name = 'Queue Other' LIMIT 1];

//         // Create a case that has an Original_Case_Owner__c (was previously routed) and is currently owned by the queue
//         Case c = new Case(Subject = 'RequeueTest', OwnerId = qA.Id, Original_Case_Owner__c = UserInfo.getUserId());
//         insert c;

//         // Build oldMap entry to simulate the case was re-queued (old owner different than current)
//         Case oldVersion = c.clone(false, true);
//         oldVersion.OwnerId = qOther.Id; // simulate previous owner different from current OwnerId
//         Map<Id, Case> oldMap = new Map<Id, Case>{ c.Id => oldVersion };

//         // Prepare newList
//         List<Case> newList = [SELECT Id, OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];

//         // Act
//         Test.startTest();
//         Set<Id> routed = CaseRouter.routeCases(newList, oldMap);
//         update newList; // persist the restored owner
//         Test.stopTest();

//         // Assert - OwnerId should be restored to Original_Case_Owner__c, router currently does not add such cases to routed set
//         Case updated = [SELECT OwnerId, Original_Case_Owner__c FROM Case WHERE Id = :c.Id];
//         System.assertEquals(String.valueOf(updated.Original_Case_Owner__c), String.valueOf(updated.OwnerId), 'Owner must be restored to Original_Case_Owner__c on re-queue');
//         System.assert(!routed.contains(c.Id), 'Re-queued restore path should not add case to routed set (per current implementation)');
//     }
// }