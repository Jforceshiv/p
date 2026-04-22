/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-27-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class VCIneligibleStudentDecisionControlleTest {

   @TestSetup
    static void makeData(){
        GenericMethodTest.createAccountByProgramNameAndSchoolName('pendingforApproval@gmail.com', '0054120124', 'Emeritus - Web', 'MBA', 'BU');
        GenericMethodTest.createAccountByProgramNameAndSchoolName('norequest@gmail.com', '9855120124', 'Emeritus - Web', 'MBA', 'BU');
    }

    @isTest
    static void testUpdateVCDecisionWithIncorrectParameter(){
        Test.startTest();
        VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
        objVCIneligibleStudentDecisionController.updateVCDecision();
        Test.stopTest();
    }

    // @isTest
    // static void testUpdateVCDecisionWithIncorrectStudent(){
    //     Test.startTest();
    //     ApexPages.currentPage().getParameters().put('rec', '5285552855d');
    //     ApexPages.currentPage().getParameters().put('ac', 'ap');
    //     VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
    //     objVCIneligibleStudentDecisionController.updateVCDecision();
    //     Test.stopTest();
    // }

    @isTest
    static void testUpdateVCDecisionNoPendingApproval(){
        Account objAccount = [SELECT Id FROM Account WHERE PersonEmail = 'norequest@gmail.com' LIMIT 1];
        Test.startTest();
        ApexPages.currentPage().getParameters().put('rec', objAccount.Id);
        ApexPages.currentPage().getParameters().put('ac', 'ap');
        VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
        objVCIneligibleStudentDecisionController.updateVCDecision();
        Test.stopTest();
    }

    @isTest
    static void testUpdateVCDecisionAsApprove(){
        Account objAccount = [SELECT Id FROM Account WHERE PersonEmail = 'pendingforApproval@gmail.com' LIMIT 1];

        objAccount.VC_Ineligible_Student_Decision__c = 'Pending VC Approval';
        update objAccount;
        Test.startTest();
        ApexPages.currentPage().getParameters().put('rec', objAccount.Id);
        ApexPages.currentPage().getParameters().put('ac', 'ap');
        VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
        objVCIneligibleStudentDecisionController.updateVCDecision();
        Test.stopTest();
    }

    @isTest
    static void testUpdateVCDecisionAsReject(){
        Account objAccount = [SELECT Id FROM Account WHERE PersonEmail = 'pendingforApproval@gmail.com' LIMIT 1];

        objAccount.VC_Ineligible_Student_Decision__c = 'Pending VC Approval';
        update objAccount;
        Test.startTest();
        ApexPages.currentPage().getParameters().put('rec', objAccount.Id);
        ApexPages.currentPage().getParameters().put('ac', 're');
        VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
        objVCIneligibleStudentDecisionController.updateVCDecision();
        Test.stopTest();
    }

     @isTest
    static void testUpdateVCDecisionAsIncorrectParmeter(){
        Account objAccount = [SELECT Id FROM Account WHERE PersonEmail = 'pendingforApproval@gmail.com' LIMIT 1];

        objAccount.VC_Ineligible_Student_Decision__c = 'Pending VC Approval';
        update objAccount;
        Test.startTest();
        ApexPages.currentPage().getParameters().put('rec', objAccount.Id);
        ApexPages.currentPage().getParameters().put('ac', 'r5e');
        VCIneligibleStudentDecisionController objVCIneligibleStudentDecisionController = new VCIneligibleStudentDecisionController();
        objVCIneligibleStudentDecisionController.updateVCDecision();
        Test.stopTest();
    }
}