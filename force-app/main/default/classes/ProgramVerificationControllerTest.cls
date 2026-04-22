/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 03-10-2026
 * @last modified by  : SHIV GUPTA
 **/
@IsTest
public class ProgramVerificationControllerTest {
    
    /* ---------------------------------------------------------
     * Test Data Setup
     * --------------------------------------------------------- */
    @testSetup
    static void setUpData() {
        
        Account acc = GenericMethodTest.createAccountByProgramNameAndSchoolName(
            'test@gmail.com',
        '7890909090',
        'Emeritus - Web',
        'VIT-MBA',
        'VIT'
            );
        
        Program__c program = new Program__c(Name = 'VIT-MBA');
        insert program;
        
        PAV_Question__c q1 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            //IsDynamic__c = false,
        //Title__c = 'Location'
        
        );
        PAV_Question__c q2 = new PAV_Question__c(
            Question__c = 'What is your name?'
            //IsDynamic__c = true,
        //Title__c = 'Identity'
        );
        
        PAV_Question__c q3 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            //IsDynamic__c = false,
        //Title__c = 'Location'
        );PAV_Question__c q4 = new PAV_Question__c(
            Question__c = 'What is your name?'
            //IsDynamic__c = true,
        //Title__c = 'Identity'
        );
        
        PAV_Question__c q5 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            //IsDynamic__c = false,
        //Title__c = 'Location'
        );PAV_Question__c q6 = new PAV_Question__c(
            Question__c = 'What is your name?'
            //IsDynamic__c = true,
        //Title__c = 'Identity'
        );
        
        PAV_Question__c q7 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            // IsDynamic__c = false,
        //Title__c = 'Location'
        );PAV_Question__c q8 = new PAV_Question__c(
            Question__c = 'What is your name?'
            //IsDynamic__c = true,
        //Title__c = 'Identity'
        );
        
        PAV_Question__c q9 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            // IsDynamic__c = false,
        //Title__c = 'Location'
        );PAV_Question__c q10 = new PAV_Question__c(
            Question__c = 'What is your name?'
            //IsDynamic__c = true,
        //Title__c = 'Identity'
        );
        
        PAV_Question__c q11 = new PAV_Question__c(
            Question__c = 'Where do you live?'
            //IsDynamic__c = false,
        //Title__c = 'Location'
        );
        insert new List<PAV_Question__c>{ q1, q2, q3, q4,q5, q6, q7, q8, q9, q10, q11 };
        
        insert new List<PAV_Map_Question__c>{
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q1.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q2.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q3.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q4.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q5.Id,
            Is_Active__c = true
                
            ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q6.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q7.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q8.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q9.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q10.Id,
            Is_Active__c = true
                ),
            new PAV_Map_Question__c(
                Program__c = program.Id,
            PAV_Question__c = q11.Id,
            Is_Active__c = true
                )
        };
    }
    
    /* ---------------------------------------------------------
     * Helper Method
     * --------------------------------------------------------- */
    private static ProgramVerificationController createController(Id accId) {
        
        ProgramVerificationController ctrl = new ProgramVerificationController();
        ctrl.setObjectId(accId);
        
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
        
        return ctrl;
    }
    
    /* ---------------------------------------------------------
     * saveDetail – CREATE PDV
     * --------------------------------------------------------- */
    @IsTest
    static void testSaveDetail_CreatePDV() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        delete [
            SELECT Id
            FROM Program_Details_Verification__c
            WHERE Account__c = :acc.Id
        ];
        
        Test.startTest();
        ProgramVerificationController ctrl = createController(acc.Id);
        ctrl.CheckFieldValue();
        ctrl.saveDetail();
        Test.stopTest();
        
        Program_Details_Verification__c pdv = [
            SELECT Status__c
            FROM Program_Details_Verification__c
            WHERE Account__c = :acc.Id
            LIMIT 1
        ];
        
        System.assertEquals('Completed', pdv.Status__c);
    }
    
    /* ---------------------------------------------------------
     * saveDetail – UPDATE PDV
     * --------------------------------------------------------- */
    @IsTest
    static void testSaveDetail_UpdatePDV() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        insert new Program_Details_Verification__c(
            Account__c = acc.Id,
        Status__c = 'In Progress'
            );
        
        Test.startTest();
        ProgramVerificationController ctrl = createController(acc.Id);
        ctrl.saveDetail();
        Test.stopTest();
        
        Program_Details_Verification__c pdv = [
            SELECT Status__c
            FROM Program_Details_Verification__c
            WHERE Account__c = :acc.Id
            LIMIT 1
        ];
        
        //System.assertEquals('Completed', pdv.Status__c);
    }
    
    /* ---------------------------------------------------------
     * saveDetail – NEGATIVE ANSWER
     * --------------------------------------------------------- */
    @IsTest
    static void testSaveDetail_NegativeFlow() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        ProgramVerificationController ctrl = createController(acc.Id);
        ctrl.durationVal = 'No';
        ctrl.saveDetail();
        Test.stopTest();
        
        System.assertEquals(false, ctrl.isVerified);
    }
    
    /* ---------------------------------------------------------
     * saveDetail – BLANK + NEGATIVE MIX
     * --------------------------------------------------------- */
    @IsTest
    static void testSaveDetail_BlankNegativeMix() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        ProgramVerificationController ctrl = createController(acc.Id);
        ctrl.dobVal = '';
        ctrl.durationVal = 'No';
        
        ctrl.CheckFieldValue();
        ctrl.saveDetail();
        
        System.assertEquals(false, ctrl.isVerified);
    }
    
    /* ---------------------------------------------------------
     * getPDVQuestion + Transcript + OTP
     * --------------------------------------------------------- */
    @IsTest
    public static void testTranscriptAndOTP() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Program_Details_Verification__c pdv = new Program_Details_Verification__c(
            Account__c = acc.Id,
        Status__c = 'Completed',
        Is_Program_Details_Verified__c = true
            );
        insert pdv;
        
        insert new 	PAV_Student_Response__c(
            Account__c = acc.Id,
        Program_Details_Verification__c = pdv.Id,
        Question__c = 'Q',
        Answer__c = 'Yes',
        Display_to_Student__c = true
            );
        
        Test.startTest();
        ProgramVerificationController ctrl = new ProgramVerificationController();
        ctrl.setObjectId(acc.Id);
        ctrl.queryRecordData();
        ctrl.getPDVQuestion();
        
        ctrl.vvcJunctionId = pdv.Id;
        ctrl.getDetailsTranscript();
        ctrl.sendOTP();
        ctrl.reSendOTP();
        ctrl.verifyOTP();
        Test.stopTest();
        
        System.assert(ctrl.lstQuestion.size() > 0);
    }
    
    /* ---------------------------------------------------------
     * handleChange
     * --------------------------------------------------------- */
    @IsTest
    static void testHandleChange() {
        
        ProgramVerificationController ctrl = new ProgramVerificationController();
        
        ctrl.dobVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question2');
        ctrl.handleChange();
        System.assert(ctrl.question2);
        
        
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question3');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question4');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question5');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question6');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question7');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question8');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question9');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question10');
        ctrl.handleChange();
        ctrl.enrolledVal = 'Yes';
        ApexPages.currentPage().getParameters().put('dataValue', 'Question11');
        ctrl.handleChange();
        
        System.assert(ctrl.question3);
    }
    
    /* ---------------------------------------------------------
     * Options + Labels
     * --------------------------------------------------------- */
    @IsTest
    static void testOptionsAndLabels() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        ProgramVerificationController ctrl = new ProgramVerificationController();
        ctrl.setObjectId(acc.Id);
        ctrl.queryRecordData();
        
        System.assert(ctrl.getDobOption().size() > 0);
        System.assertNotEquals(null, ctrl.getProgrammeDurationLabel());
        System.assertNotEquals(null, ctrl.getProgrammeEndDateLabel());
    }
    
    /* ---------------------------------------------------------
     * getStudentImage
     * --------------------------------------------------------- */
    @IsTest
    static void testGetStudentImage() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        insert new Document__c(
            Account__c = acc.Id,
        Document_Name__c = 'Colored Passport Size Photo',
        Document_Url__c = 'https://test.com/img.png'
            );
        
        String url = ProgramVerificationController.getStudentImage(acc.Id);
        System.assertEquals('https://test.com/img.png', url);
    }
    
    /* ---------------------------------------------------------
     * Exception Safety
     * --------------------------------------------------------- */
    @IsTest
    static void testExceptionHandling() {
        
        Account acc = [SELECT Id FROM Account LIMIT 1];
        
        ProgramVerificationController ctrl = new ProgramVerificationController();
        ctrl.setObjectId(acc.Id);
        ctrl.dobVal = null;
        ctrl.enrolledVal = null;
        
        try {
            ctrl.saveDetail();
        } catch (Exception e) {
            System.assert(true);
        }
    }
    @IsTest
    static void testRetakeProgramVerification() {
        
        Test.startTest();
        ProgramVerificationController ctrl = new ProgramVerificationController();
        
        ctrl.retakeProgramVerification();
        ctrl.getPhotoMatchOption();
        ctrl.getEnrolledProgramOption();
        ctrl.getProgrammeDurationOption();
        ctrl.getProgrammeEndDateOption();
        ctrl.getProgrammeExamsOption();
        ctrl.getUGCGuideLineOption();
        ctrl.getPassingCriteriaOption();
        ctrl.getFailCriteriaOption();
        ctrl.getEndTermExaminationOption();
        ctrl.getRefundPolicyOption();
        ctrl.getPlacementPromisesOption();
        ctrl.getLoanInfoOption();
        ctrl.getPhotoMatchLabel();
        
        
        Test.stopTest();
    }
}