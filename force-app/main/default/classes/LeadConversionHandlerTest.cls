/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 21-07-2025
 * @last modified by  : @BK
**/
@IsTest
public class LeadConversionHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        // Id studentCounsellorId = GenericMethodTest.createServiceProviderCounsellor('Test', 'test@test.com', '9984524122').Id;
        // Create Lead records
        // Lead lead1 = new Lead(FirstName = 'Test', LastName = 'Lead1', Email = 'test@test.com', Student_Counsellor__c = studentCounsellorId);
        // Lead lead2 = new Lead(FirstName = 'Test', LastName = 'Lead2', Email = 'test@test.com', Student_Counsellor__c = studentCounsellorId);
        Lead lead1 = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Lead lead2 = GenericMethodTest.createLeadByProgramNameAndSchoolName('test1@test.com', '9854120100', 'Web', 'MBA', 'VIT');
        // insert new List<Lead> {lead1, lead2};
        
        // Create related records for the Leads
        Work_Experience__c workExp1 = new Work_Experience__c(Lead__c = lead1.Id);
        Work_Experience__c workExp2 = new Work_Experience__c(Lead__c = lead2.Id);
        insert new List<Work_Experience__c> {workExp1, workExp2};
        
        Document__c doc1 = new Document__c(Lead__c = lead1.Id);
        Document__c doc2 = new Document__c(Lead__c = lead2.Id);
        insert new List<Document__c> {doc1, doc2};

        Scholarship_Application__c schApp1 = new Scholarship_Application__c(Lead__c = lead1.Id);
        Scholarship_Application__c schApp2 = new Scholarship_Application__c(Lead__c = lead2.Id);
        insert new List<Scholarship_Application__c> {schApp1, schApp2};
        
        Payment_Initiated__c paymentInit1 = new Payment_Initiated__c(Lead__c = lead1.Id);
        Payment_Initiated__c paymentInit2 = new Payment_Initiated__c(Lead__c = lead2.Id);
        insert new List<Payment_Initiated__c> {paymentInit1, paymentInit2};
        
        Payment__c payment1 = new Payment__c(Lead__c = lead1.Id, Email__c = 'test@test.com');
        Payment__c payment2 = new Payment__c(Lead__c = lead2.Id, Email__c = 'test@test.com');
        insert new List<Payment__c> {payment1, payment2};

        String ticket = Schema.SObjectType.Case.getRecordTypeInfosByName().get('VIT Case').getRecordTypeId();

        List<Case> caseRecords = new List<Case>{
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Product-test',
                Lead__c = lead1.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test@test.com'
            ),
            new Case(
                Lead_Category__c = 'Need More Information',
                Lead_Sub_Category__c = 'Regarding Program',
                Status = 'New',
                Description = 'test',
                Subject = 'Marketing-Loan Query',
                Lead__c = lead2.Id,
                recordTypeId =ticket,
                Expected_Close_Date__c = System.today().addDays(2),
                SuppliedEmail = 'test1@test.com'
            )
        };
        insert caseRecords;
    }
    
    @IsTest
    static void testLeadConversion() {
        // Get the Lead IDs
        Set<Id> leadIds = new Set<Id>();
        for (Lead objLead : [SELECT Id FROM Lead]) {
            leadIds.add(objLead.Id);
        }
        
        // Create instance of LeadConversionHandler and convert the Leads
        LeadConversionHandler handler = new LeadConversionHandler();
        Test.startTest();
        handler.convertLead(leadIds);
        Test.stopTest();
        
        // Verify that Leads were converted and related records were transferred
        List<Lead> convertedLeads = [SELECT Id, IsConverted FROM Lead WHERE Id IN :leadIds];
        for (Lead lead : convertedLeads) {
            System.assertEquals(true, lead.IsConverted, 'Lead should be converted');
        }
        
        List<Work_Experience__c> workExperiences = [SELECT Lead__c, Account__c FROM Work_Experience__c];
        for (Work_Experience__c workExp : workExperiences) {
            System.assertEquals(null, workExp.Lead__c, 'Lead__c should be null');
            System.assertNotEquals(null, workExp.Account__c, 'Account__c should be populated');
        }

        List<Document__c> documents = [SELECT Lead__c, Account__c FROM Document__c];
        for (Document__c doc : documents) {
            System.assertEquals(null, doc.Lead__c, 'Lead__c should be null');
            System.assertNotEquals(null, doc.Account__c, 'Account__c should be populated');
        }

        List<Scholarship_Application__c> scholarships = [SELECT Lead__c, Account__c FROM Scholarship_Application__c];
        for (Scholarship_Application__c sch : scholarships) {
            System.assertEquals(null, sch.Lead__c, 'Lead__c should be null');
            System.assertNotEquals(null, sch.Account__c, 'Account__c should be populated');
        }

        List<Payment_Initiated__c> paymentsInitiated = [SELECT Lead__c, Opportunity__c FROM Payment_Initiated__c];
        for (Payment_Initiated__c paymentInit : paymentsInitiated) {
            System.assertEquals(null, paymentInit.Lead__c, 'Lead__c should be null');
            System.assertNotEquals(null, paymentInit.Opportunity__c, 'Opportunity__c should be populated');
        }

        List<Payment__c> payments = [SELECT Lead__c, Opportunity__c FROM Payment__c];
        for (Payment__c payment : payments) {
            System.assertEquals(null, payment.Lead__c, 'Lead__c should be null');
            System.assertNotEquals(null, payment.Opportunity__c, 'Opportunity__c should be populated');
        }
        
        // Verify Opportunity Line Items
        // List<OpportunityLineItem> oppLineItems = [SELECT OpportunityId FROM OpportunityLineItem];
        // System.assertNotEquals(0, oppLineItems.size(), 'Opportunity Line Items should be created');
    }
}