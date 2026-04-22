@isTest
public class VerifyProgramAdvisorControllerTest {

    @testSetup
    static void setupData() {
        
        // Create School
        School__c school = GenericMethodTest.createSchoolBySchoolName('BU');
        //insert school;

        // Create Counselor
            Service_Provider_Counsellor__c counselor = GenericMethodTest.createServiceProviderCounsellor('karan gupta', 'karan101@gmail.com', '9970823891');
    }

    @isTest
    static void testConstructorWithId() {

        Service_Provider_Counsellor__c counselor =
            [SELECT Id FROM Service_Provider_Counsellor__c LIMIT 1];
System.debug('--->'+counselor);
        Test.startTest();

        ApexPages.currentPage().getParameters().put('Id', counselor.Id);

        VerifyProgramAdvisorController controller =
            new VerifyProgramAdvisorController();

        Test.stopTest();

        //System.assertEquals(true, controller.showResult);
        //System.assertEquals(true, controller.isActive);
        //System.assertNotEquals(null, controller.counselorName);
    }

    @isTest
    static void testGetProfileWithMobileNumber() {

        VerifyProgramAdvisorController controller =
            new VerifyProgramAdvisorController();

        controller.mobileNumber = '9999999999';

        Test.startTest();
        controller.getCPProfile();
        Test.stopTest();

        System.assertEquals(true, controller.showResult);
        System.assertEquals(false, controller.isActive);
    }

    @isTest
    static void testNoRecordFound() {

        VerifyProgramAdvisorController controller =
            new VerifyProgramAdvisorController();

        controller.mobileNumber = '1111111111';

        Test.startTest();
        controller.getCPProfile();
        Test.stopTest();

        System.assertEquals(true, controller.showResult);
        System.assertEquals(false, controller.isExists);
    }

    @isTest
    static void testCounselorNameMethod() {

        VerifyProgramAdvisorController controller =
            new VerifyProgramAdvisorController();

        String result = controller.getCounselorName('john', 'doe');

        System.assertEquals('John D.', result);
    }

 //   @isTest
 //   static void testBlankInputNameMethod() {

 //       VerifyProgramAdvisorController controller =
 //           new VerifyProgramAdvisorController();

   //     String result = controller.getCounselorName('', '');

        //System.assertEquals('', result);
   // }
}