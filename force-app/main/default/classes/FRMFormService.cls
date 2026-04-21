/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 06-03-2026
 * @last modified by  : @BK
**/
public without sharing class FRMFormService {

    public String formId { get; set; }
    public String respondentDetail { get; set; }
    public FormWrapper wrapper { get; set; }
    public String error { get; set; }
    public String studentDetails { get; set; }
    public String submissionInputJSON { get; set; }

    public FRMFormService() {
        // Default constructor
        wrapper = new FormWrapper();
        respondentDetail = '';
        error = '';
        studentDetails = '';
        submissionInputJSON = '';
        formId = ApexPages.currentPage().getParameters().get('fId');
        getFormDetails(formId);
    }

    public class StudentDetails {
        public String name { get; set; }
        public String program { get; set; }
        public String id { get; set; }
        public Decimal batchNumber { get; set; }
    }

    /*
     * Wrapper for returning form structure
     */
    public class FormWrapper {
        public FRM_Form__c formRecord { get; set; }
        public List<FormItemWrapper> items { get; set; }
    }

    /*
     * Wrapper for form item details
     */
    public class FormItemWrapper {
        public FRM_Form_Item__c itemRecord { get; set; }
        public List<FRM_Form_Item_Option__c> options { get; set; }
        public String questionText { get; set; }
        public Boolean isRadio { get; set; }
        public Boolean isMultiSelect { get; set; }
        public Boolean isText { get; set; }
        public Boolean isRating { get; set; }
        public List<Integer> maxRatings { get; set; }
        public Boolean isRequired { get; set; }
    }

    /**
    * @description FETCH FORM DETAILS
    * @author @BK | 04-03-2026 
    * @param formId 
    **/
    public void getFormDetails(Id formId) {

        if (formId == null) {
            System.debug('Form Id is required.');
            error = 'Form Id is required to load the feedback form.';
            return;
        }

        FRM_Form__c formRec = [
            SELECT Id, Name, Allow_Multiple_Submissions__c, Name__c
            FROM FRM_Form__c
            WHERE Id = :formId
            AND Status__c = 'Active'
            LIMIT 1
        ];

        List<FRM_Form_Item__c> items = [
            SELECT Id, Question_Text__c, Item_Type__c, Is_Required__c, Max_Rating__c
            FROM FRM_Form_Item__c
            WHERE Form__c = :formId
            ORDER BY Display_Order__c ASC
        ];

        Map<Id, List<FRM_Form_Item_Option__c>> optionMap = new Map<Id, List<FRM_Form_Item_Option__c>>();

        for (FRM_Form_Item_Option__c opt : [
            SELECT Id, Option_Text__c, Form_Item__c
            FROM FRM_Form_Item_Option__c
            WHERE Form_Item__c IN :items
            ORDER BY Display_Order__c ASC
        ]) {
            if (!optionMap.containsKey(opt.Form_Item__c)) {
                optionMap.put(opt.Form_Item__c, new List<FRM_Form_Item_Option__c>());
            }
            optionMap.get(opt.Form_Item__c).add(opt);
        }

        wrapper.formRecord = formRec;
        wrapper.items = new List<FormItemWrapper>();

        for (FRM_Form_Item__c item : items) {
            FormItemWrapper itemWrap = new FormItemWrapper();
            itemWrap.itemRecord = item;
            itemWrap.questionText = item.Question_Text__c;
            itemWrap.isRadio = item.Item_Type__c == 'Radio';
            itemWrap.isMultiSelect = item.Item_Type__c == 'Checkbox';
            itemWrap.isText = item.Item_Type__c == 'Text';
            itemWrap.isRating = item.Item_Type__c == 'Rating';
            itemWrap.isRequired = item.Is_Required__c;
            itemWrap.options = optionMap.containsKey(item.Id)
                ? optionMap.get(item.Id)
                : new List<FRM_Form_Item_Option__c>();
            itemWrap.maxRatings = new List<Integer>();
            if(itemWrap.isRating == true) {
                for (Integer i = 1; i <= item.Max_Rating__c; i++) {
                    itemWrap.maxRatings.add(i);
                }
            }
            wrapper.items.add(itemWrap);
        }
    }
    
    public void verifyRespondent() {
        System.debug('Verifying respondent details: ' + respondentDetail);
        error = '';
        if(String.isBlank(respondentDetail)) {
            System.debug('Respondent detail is blank.');
            error = 'Please enter your Student UID/Registered Email/Mobile Number to proceed.';
            return;
        }

        List<Account> accList = [
            SELECT Id, Name, UMass_Id__c, PersonEmail, PersonMobilePhone, Program__r.Name, Batch__r.Batch_Number__c
            FROM Account
            WHERE 
            School__r.Name = 'UMASS' AND 
            Admission_Status__c = 'Confirmed'
            AND (UMass_Id__c = :respondentDetail
            OR PersonEmail = :respondentDetail
            OR PersonMobilePhone = :respondentDetail)
            LIMIT 1
        ];

        if (accList.isEmpty()) {
            System.debug('No matching account found for respondent detail: ' + respondentDetail);
            error = 'No matching student record found. Please check your Student UID/Registered Email/Mobile Number and try again.';
            return;
        } 
        StudentDetails stu = new StudentDetails();
        stu.name = accList[0].Name;
        stu.id = accList[0].Id;
        stu.program = accList[0].Program__r.Name;
        stu.batchNumber = accList[0].Batch__r.Batch_Number__c;
        studentDetails = JSON.serialize(stu);
    }

    /**
    * @description SAVE SUBMISSION
    * @author @BK | 04-03-2026 
    **/
    public void submitForm() {
        error = '';
        if (String.isBlank(submissionInputJSON)) {
            System.debug('Invalid submission payload.');
            error = 'Invalid submission payload.';
            return;
        }

        try {
            SurveyResponseWrapper requestObj = (SurveyResponseWrapper) JSON.deserialize(
                                            submissionInputJSON,
                                            SurveyResponseWrapper.class
                                        );


            if(!wrapper.formRecord.Allow_Multiple_Submissions__c) {
                List<FRM_Submission__c> existingSubmissions = [
                    SELECT Id
                    FROM FRM_Submission__c
                    WHERE Form__c = :formId
                    AND Account__c = :requestObj.respondentId
                    LIMIT 1
                ];

                if (!existingSubmissions.isEmpty()) {
                    System.debug('Respondent has already submitted feedback for this form.');
                    error = 'You have already submitted feedback for this course. Thank you!';
                    return;
                }
            }

            FRM_Submission__c submission = new FRM_Submission__c(
                Form__c = formId,
                Account__c = requestObj.respondentId,
                Status__c = 'Submitted',
                Submitted_On__c = System.now(),
                Course_Name__c = requestObj.course,
                Student_Detail__c = respondentDetail
            );

            insert submission;

            List<FRM_Response__c> responseList = new List<FRM_Response__c>();
            List<SurveyResponseWrapper.ResponseWrapper> resp = requestObj.responses;
            
            for (SurveyResponseWrapper.ResponseWrapper r : resp) {

                if (r.formItemId == null) continue;

                FRM_Response__c response = new FRM_Response__c(
                    Submission__c = submission.Id,
                    Form_Item__c = r.formItemId,
                    Text_Response__c = r.textResponse,
                    Selected_Options__c = r.selectedOptions,
                    Selected_Option__c = r.selectedOption,
                    Rating_Value__c = r.ratingValue
                );

                responseList.add(response);
            }

            if (!responseList.isEmpty()) {
                insert responseList;
            }
        } catch (Exception e) {
            System.debug('Error processing submission: ' + e.getMessage());
            error = 'An error occurred while processing your submission. Please try again later.';
        }
    }
}