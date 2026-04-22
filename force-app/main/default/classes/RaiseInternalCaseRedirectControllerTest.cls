/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-02-2026
 * @last modified by  : @BK
**/
@IsTest
private class RaiseInternalCaseRedirectControllerTest {

    @TestSetup
    static void makeData(){
        
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test177@gmail.com','9000000001','WEB','VIT-MBA','VIT');

        List<School__c> schoolLst = [SELECT Id, Name, Case_Record_Type__c, Student_Communication_Email__c FROM School__c];
        for (School__c school : schoolLst) {
            school.Case_Record_Type__c = 'VIT Case';
            school.Student_Communication_Email__c = 'donotreply@emeritus.org';
        }
        update schoolLst;
    }

    @IsTest
    static void testLightningRedirect() {
        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();

        Lead objLead = [SELECT id FROM Lead LIMIT 1];
        // Test data
        Case c = new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Lead__c = objLead.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test177@gmail.com'
        );
        insert c;

        ApexPages.StandardSetController ssc =
            new ApexPages.StandardSetController(new List<Case>{ c });

        RaiseInternalTicketRedirectController controller =
            new RaiseInternalTicketRedirectController(ssc);

        Test.startTest();
        PageReference pr = controller.redirect();
        Test.stopTest();

        System.assertNotEquals(null, pr, 'PageReference should not be null');
        
    }

}