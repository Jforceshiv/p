/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-03-2026
 * @last modified by  : @BK
**/
@isTest
public class FRMFormServiceTest {

    @testSetup
    static void setup() {
        FRM_Form__c form = new FRM_Form__c(Name__c = 'Test Form',Type__c = 'Survey', Allow_Multiple_Submissions__c = false, Status__c = 'Active');
        insert form;

        FRM_Form_Item__c item1 = new FRM_Form_Item__c(Form__c = form.Id, Question_Text__c = 'How would you rate the course content?', Item_Type__c = 'Text', Is_Required__c = true, Display_Order__c = 1);
        FRM_Form_Item__c item2 = new FRM_Form_Item__c(Form__c = form.Id, Question_Text__c = 'What did you like about the course?', Item_Type__c = 'Text', Is_Required__c = false, Display_Order__c = 2);
        insert new List<FRM_Form_Item__c>{item1, item2};

        Account objAcc = GenericMethodTest.createAccountByProgramNameAndSchoolName('krishnabala771@gmail.com', '8850232890', 'Web', 'MBA', 'UMASS');
        objAcc.Admission_Status__c = 'Confirmed';
        update objAcc;
    }

    @isTest
    public static void testGetFormDetails() {

        Test.startTest();
            List<FRM_Form__c> forms = [SELECT Id FROM FRM_Form__c LIMIT 1];
            FRMFormService service = new FRMFormService();
            service.getFormDetails(forms[0].Id);

            service.verifyRespondent();
            service.respondentDetail = 'krishnabala@gmail.com';
            service.verifyRespondent();
            service.respondentDetail = '8850232890';
            service.verifyRespondent();
        Test.stopTest();
        System.assertNotEquals(null, service.wrapper.formRecord, 'Form record should be populated');
        System.assertEquals(2, service.wrapper.items.size(), 'There should be 2 form items');
    }

    @isTest
    public static void testSubmitForm() {
        Test.startTest();
            List<FRM_Form__c> forms = [SELECT Id FROM FRM_Form__c LIMIT 1];
            List<Account> accounts = [SELECT Id FROM Account LIMIT 1];
            ApexPages.currentPage().getParameters().put('fId', forms[0].Id);
            FRMFormService service = new FRMFormService();
            String responses = '[';
            List<FRM_Form_Item__c> items = [SELECT Id FROM FRM_Form_Item__c WHERE Form__c = :forms[0].Id ORDER BY Display_Order__c ASC];
            for (FRM_Form_Item__c item : items) {
                responses += '{"formItemId":"' + item.Id + '","textResponse":"Great course!","selectedOption":null,"selectedOptions":null},';
            }
            responses = responses.removeEnd(',') + ']';
            service.submitForm();
            service.submissionInputJSON = '{"respondentId":"'+accounts[0].Id+'","course":"Test Course","responses":' + responses + '}';
            service.submitForm();
            service.submitForm();
            String submissionStatus = [SELECT Status__c FROM FRM_Submission__c WHERE Form__c = :forms[0].Id AND Account__c = :accounts[0].Id].Status__c;
        Test.stopTest();
        System.assertEquals('Submitted', submissionStatus, 'Submission status should be Submitted');
    }

}