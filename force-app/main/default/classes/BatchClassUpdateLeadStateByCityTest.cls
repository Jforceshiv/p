/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-25-2025
 * @last modified by  : Hrithik Gupta
**/
@IsTest
public class BatchClassUpdateLeadStateByCityTest {
    @TestSetup
    static void makeData(){
        Lead newLead = new Lead();
        newLead.FirstName = 'Test';
        newLead.LastName = 'Test';
        newLead.Email = 'test'+Math.random().intValue()+'@test.com';
        newLead.MobilePhone = '98543210';
        newLead.City = 'Agra';
        newLead.CreatedDate = System.now();
        insert newLead;
    }

    @IsTest
    static void testBatchExecution(){
        Test.startTest();
        Database.executeBatch(new BatchClassUpdateLeadStateByCity(), 5);
        Test.stopTest();
    }
}