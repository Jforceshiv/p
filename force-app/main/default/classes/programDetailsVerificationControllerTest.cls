/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 01-22-2026
 * @last modified by  : SHIV GUPTA
 **/
@IsTest
public class programDetailsVerificationControllerTest {
    
    /* ---------------------------------------------------------
     * Test Data Setup
     * --------------------------------------------------------- */
    @testSetup
    static void setupData() {
        
        // School
        School__c school = new School__c(
            Name = 'Test School',
        Brand_Color__c = '#000000',
        SMS_API_Code_Feed_Id__c = 'TEST123'
            );
        insert school;
        
        // Program
        Program__c program = new Program__c(
            Name = 'MBA',
        Program_Name__c = 'MBA Program'
            );
        insert program;
        
        // Batch
        Batch__c batch = new Batch__c(
            Name = 'Batch 2026',
        Start_Date__c = Date.today().addMonths(-6),
        End_Date__c = Date.today().addMonths(6),
        Brochure_Link__c = 'https://example.com'
            );
        insert batch;
        
        // Account
        Account acc = new Account(
            Name = 'Test Student',
        Salutation = 'Mr.',
        Student_Verified_Name__c = 'Test Student',
        Date_of_Birth__c = Date.newInstance(1995, 1, 1),
        Program__c = program.Id,
        Batch__c = batch.Id,
        School__c = school.Id,
        Specialization__c = 'Finance',
        Country_Dialing_Code__c = '+91',
        PersonMobilePhone = '9999999999'
            );
        insert acc;
        
        // Payment
        Payment__c pay = new Payment__c(
            //Account_Id__c = acc.Id,
        Payment_Status__c = 'Payment Made',
        Amount__c = 1000,
        Product__c = null
            );
        insert pay;
        
        // Program Detail Verification
        Program_Details_Verification__c pdv = new Program_Details_Verification__c(
            Account__c = acc.Id,
        Status__c = 'In Progress'
            );
        insert pdv;
        
        // Store Question
        VVC_Store__c store = new VVC_Store__c(
            Account__c = acc.Id,
        Question__c = 'Test Question',
        Answer__c = 'Yes',
        Program_Details_Verification__c = pdv.Id,
        Display_to_Student__c = true
            );
        insert store;
    }
    
    /* ---------------------------------------------------------
     * Main Controller Test
     * --------------------------------------------------------- */
    @IsTest
    static void testControllerFlow() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        
        programDetailsVerificationController ctrl =
            new programDetailsVerificationController();
        
        // simulate VF binding
        ctrl.setObjectId(acc.Id);
        
        // set answers
        ctrl.dobVal = 'Yes';
        ctrl.enrolledVal = 'Yes';
        ctrl.durationVal = 'Yes';
        ctrl.endDateVal = 'Yes';
        ctrl.examsVal = 'Yes';
        ctrl.ugcGuidelineVal = 'Yes';
        ctrl.passingCriteriaVal = 'Yes';
        ctrl.failCriteriaVal = 'Yes';
        ctrl.endTermExaminationVal = 'Yes';
        ctrl.refundPolicyVal = 'Yes';
        ctrl.placementPromisesVal = 'Yes';
        
        // validate blanks
        ctrl.CheckFieldValue();
        System.assertEquals(false, ctrl.isBlankQuestion);
        
        // save flow
        ctrl.saveDetail();
        
        // fetch questions
        ctrl.getPDVQuestion();
        
        // check verification state
        ctrl.checkVerificationState();
        
        Test.stopTest();
        
        // assertions
        System.assertNotEquals(null, ctrl.mapOfIdAndQuestion);
        System.assertEquals(true, ctrl.isQuestionProcessCompleted);
    }
    
    /* ---------------------------------------------------------
     * Retake Verification Test
     * --------------------------------------------------------- */
    @IsTest
    static void testRetakeProgramVerification() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        
        programDetailsVerificationController ctrl =
            new programDetailsVerificationController();
        
        ctrl.setObjectId(acc.Id);
        ctrl.retakeProgramVerification();
        
        Test.stopTest();
        
        List<Program_Details_Verification__c> records = [
            SELECT Id, Status__c
            FROM Program_Details_Verification__c
            WHERE Account__c = :acc.Id
        ];
        
        System.assert(records.size() > 0);
    }
}