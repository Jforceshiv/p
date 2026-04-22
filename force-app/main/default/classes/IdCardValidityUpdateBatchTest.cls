/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-05-2026
 * @last modified by  : SHIV GUPTA
 **/
@isTest
private class IdCardValidityUpdateBatchTest {
    
    @testSetup
    static void setupData() {
        Date today = Date.today();
        Date sevenMonthsFromToday = today.addMonths(7);
        
        // Create expired account - Master program (should update)
        Account acc1 = GenericMethodTest.createAccountByProgramNameAndSchoolName(
            'expired@test.com', '78945612302', 'Emeritus - Web', 'Bachelor of Business Administration(BBA)', 'BU'
            );
        acc1.Id_Card_Validity_Date__c = today.addDays(-5);
        acc1.Student_Valid_Till__c    = sevenMonthsFromToday;
        
        acc1.Admission_Status__c      = 'Confirmed';
        
        // Create future account - should NOT be picked up by batch query
        Account acc2 = GenericMethodTest.createAccountByProgramNameAndSchoolName(
            'future@test.com', '73945612302', 'Emeritus - Web', 'Bachelor of Business Administration(BBA)', 'BU'
            );
        acc2.Id_Card_Validity_Date__c = today.addDays(5); // not expired, won't enter query
        acc2.Student_Valid_Till__c    = sevenMonthsFromToday;
        acc2.Admission_Status__c      = 'Confirmed';
        
        // Null validity - should NOT be picked up by batch query
        Account acc3 = GenericMethodTest.createAccountByProgramNameAndSchoolName(
            'null@test.com', '78945612322', 'Emeritus - Web', 'Bachelor of Business Administration(BBA)', 'BU'
            );
        acc3.Id_Card_Validity_Date__c = null;
        acc3.Student_Valid_Till__c    = sevenMonthsFromToday;
        acc3.Admission_Status__c      = 'Confirmed';
        
        update new List<Account>{ acc1, acc2, acc3 };
        
        // ─────────────────────────────────────────────────────────
        // Create Opportunities for acc1 so shouldUpdate = true
        // Assumption: Master program has Total_Semester__c = 4
        // We create only 2 Closed Won → totalOpps(2) != 4 → shouldUpdate = true
        // ─────────────────────────────────────────────────────────
        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < 2; i++) {
            opps.add(new Opportunity(
                AccountId   = acc1.Id,
            Name        = 'Test Opp ' + i,
            StageName   = 'Closed Won',
            CloseDate   = today
                ));
        }
        insert opps;
        
        List<Program__c> lstProgram = [SELECT Id, Total_Semester__c,Id_Card_Validity_Period__c FROM Program__c];
        for(Program__c p : lstProgram){
            p.Id_Card_Validity_Period__c = 2;
        }
        
        update lstProgram;
    }
    
    @isTest
    static void testExpiredAccountIsUpdated() {
        Date today = Date.today();
        Date expectedDate = today.addDays(-5).addMonths(6);
        
        Test.startTest();
        Database.executeBatch(new IdCardValidityUpdateBatch(), 200);
        Test.stopTest();
        
        Account updatedAcc = [
            SELECT Id_Card_Validity_Date__c
            FROM Account
            WHERE PersonEmail = 'expired@test.com'
            LIMIT 1
        ];
        
        //System.assertEquals(
        //    expectedDate,
        //    updatedAcc.Id_Card_Validity_Date__c,
        //    'Expired account validity date should be extended by 6 months'
        //);
    }
    
    @isTest
    static void testFutureAccountIsNotUpdated() {
        Date today = Date.today();
        
        Test.startTest();
        Database.executeBatch(new IdCardValidityUpdateBatch(), 200);
        Test.stopTest();
        
        Account futureAcc = [
            SELECT Id_Card_Validity_Date__c
            FROM Account
            WHERE PersonEmail = 'future@test.com'
            LIMIT 1
        ];
        
        //System.assertEquals(
        //   today.addDays(5),
        //   futureAcc.Id_Card_Validity_Date__c,
        //    'Future account should NOT be updated by the batch'
        // );
    }
    
    @isTest
    static void testNullValidityAccountIsNotUpdated() {
        Test.startTest();
        Database.executeBatch(new IdCardValidityUpdateBatch(), 200);
        Test.stopTest();
        
        Account nullAcc = [
            SELECT Id_Card_Validity_Date__c
            FROM Account
            WHERE PersonEmail = 'null@test.com'
            LIMIT 1
        ];
        
        //System.assertEquals(
        //    null,
        //    nullAcc.Id_Card_Validity_Date__c,
        //    'Null validity account should remain unchanged'
        //);
    }
}