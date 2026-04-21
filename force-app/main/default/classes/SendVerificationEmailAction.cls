/**
 * @description  Invocable Apex action to send Program Awareness Verification
 *               summary email to student with all filteredQuestion and answers.
 *
 * @author       [Your Name]
 * @date         2026-02-22
 */
public class SendVerificationEmailAction {
    
    // ── Invocable Input Parameters ────────────────────────────────────────────
    public class EmailRequest {
        @InvocableVariable(label='PDV Record Id' required=true)
        public Id pdvRecordId;
        
        @InvocableVariable(label='Service Provider Email' required=true)
        public String serviceProviderEmail;
        
        @InvocableVariable(label='Service Provider Name' required=true)
        public String serviceProviderName;
    }
    
    // ── Invocable Output Parameters ───────────────────────────────────────────
    public class EmailResponse {
        @InvocableVariable(label='Is Success')
        public Boolean isSuccess;
        
        @InvocableVariable(label='Error Message')
        public String errorMessage;
    }
    
    // ── Main Invocable Method ─────────────────────────────────────────────────
    @InvocableMethod(
    label='Send Verification Email'
        description='Sends all VVC filteredQuestion and answers in a formatted HTML email to student'
        )
    public static List<EmailResponse> sendEmail(List<EmailRequest> requests) {
        
        List<EmailResponse> responses = new List<EmailResponse>();
        List<PAV_Student_Response__c> filteredQuestion = new List<PAV_Student_Response__c>();
        for (EmailRequest req : requests) {
            EmailResponse res = new EmailResponse();
            
            try {
                // ── Step 1: Get all filteredQuestion ─────────────────────────────────
                List<PAV_Student_Response__c> questions = getQuestions(req.pdvRecordId);
                for(PAV_Student_Response__c ques : questions){
                    // Check if answer contains "No" (case-insensitive)
                    if(ques.Answer__c != null && ques.Answer__c.toLowerCase().contains('no')){
                        filteredQuestion.add(ques);
                    }
                }
                
                System.debug('Get Question of all PAV'+filteredQuestion);
                if (filteredQuestion.isEmpty()) {
                    res.isSuccess    = false;
                    res.errorMessage = 'No filteredQuestion found for this record.';
                    responses.add(res);
                    continue;
                }
                
                OrgWideEmailAddress owe = [SELECT id,Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'Bennett University' LIMIT 1];
                System.debug('owe'+owe);
                
                // ── Step 2: Build email ───────────────────────────────────────
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new List<String>{ req.serviceProviderEmail });
                email.setSubject(
                    'Clarification Required – ' +
                    filteredQuestion[0].Program_Details_Verification__r.Account__r.Program__r.Program_Name__c +
                    ' Programme Awareness Verification | ' +
                    filteredQuestion[0].Program_Details_Verification__r.Account__r.Reference_Number__c
                    );
                email.setHtmlBody(buildEmailBody(req.serviceProviderName, filteredQuestion));
                email.setOrgWideEmailAddressId(owe.id);
                
                // ── Step 3: Send email ────────────────────────────────────────
                Messaging.SendEmailResult[] results = Messaging.sendEmail(
                new List<Messaging.SingleEmailMessage>{ email }
                );
                
                if (results[0].isSuccess()) {
                    res.isSuccess    = true;
                    System.debug('res.isSuccess'+res.isSuccess);
                    //System.debug('res.errorMessage'+res.errorMessage());
                    res.errorMessage = null;
                } else {
                    res.isSuccess    = false;
                    res.errorMessage = results[0].getErrors()[0].getMessage();
                }
                
            } catch (Exception e) {
                res.isSuccess    = false;
                System.debug('res.isSuccess'+res.isSuccess);
                //System.debug('res.errorMessage'+e.errorMessage());
                System.debug('Error: ' + e.getMessage());
                System.debug('Error: ' + e.getStackTraceString());
                System.debug('Error: ' + e.getLineNumber());
                //System.debug('Error:);
                res.errorMessage = 'Error: ' + e.getMessage();
            }
            
            responses.add(res);
        }
        
        return responses;
    }
    
    // ── Get Questions from PAV_Student_Response__c ───────────────────────────────────────
    private static List<PAV_Student_Response__c> getQuestions(Id pdvRecordId) {
        return [
            SELECT Question__c,
                   Answer__c,
                   reason_For_Unawareness__c,Program_Details_Verification__r.Account__r.Program__r.Program_Name__c, Program_Details_Verification__r.Account__r.Reference_Number__c
  
            FROM   PAV_Student_Response__c
            WHERE  Program_Details_Verification__c = :pdvRecordId
            AND    Display_to_Student__c = true 
            
            
            ORDER BY CreatedDate ASC
        ];
    }
    
    // ── Build HTML Email Body ─────────────────────────────────────────────────
    private static String buildEmailBody(String serviceProviderName, List<PAV_Student_Response__c> filteredQuestion) {
        
        String body = '';
        
        body += '<html>';
        body += '<body style="font-family:Arial, Helvetica, sans-serif; font-size:14px; color:#333;">';
        
        // Header
        body += '<p>Dear ' + serviceProviderName + ',</p>';
        body += '<p>During the Program Awareness Verification for candidate ' +
            filteredQuestion[0].Program_Details_Verification__r.Account__r.Reference_Number__c +
            ', we observed that a few responses require further clarification.</p>';
        body += ' Kindly connect with the candidate and assist them in addressing the queries mentioned below. </p>';
        
        // Table Start
        body += '<table width="100%" border="1" cellpadding="8" cellspacing="0" style="border-collapse:collapse; border:1px solid #dddddd;">';
        
        // Table Header
        body += '<thead>';
        body += '<tr style="background-color:#8B0000; color:#ffffff; font-weight:bold;">';
        body += '<th style="text-align:center;">SNo</th>';
        body += '<th style="text-align:left;">Question Details</th>';
        body += '<th style="text-align:left;">Response</th>';
        body += '<th style="text-align:left;">Reason</th>';
        body += '</tr>';
        body += '</thead>';
        
        body += '<tbody>';
        
        Integer count = 1;
        
        for (PAV_Student_Response__c qw : filteredQuestion) {
            
            String rowColor = (Math.mod(count, 2) == 0) ? '#f2f2f2' : '#ffffff';
            
            String answerColor = (qw.Answer__c != null && qw.Answer__c.toLowerCase().contains('no'))
                ? '#cc0000'
                : '#007700';
            
            body += '<tr style="background-color:' + rowColor + ';">';
            
            body += '<td style="text-align:center;">' + count + '</td>';
            
            body += '<td>' + (qw.Question__c != null ? qw.Question__c : '-') + '</td>';
            
            body += '<td style="color:' + answerColor + '; font-weight:bold;">'
                + (qw.Answer__c != null ? qw.Answer__c : '-') +
                '</td>';
            
            body += '<td>' + (qw.reason_For_Unawareness__c != null ? qw.reason_For_Unawareness__c : '-') + '</td>';
            
            body += '</tr>';
            
            count++;
        }
        
        body += '</tbody>';
        body += '</table>';
        
        // Footer
        body += '<br/>';
        body += '<p>Once the necessary clarification has been provided, please request the candidate to re-attempt the Program Awareness Verification through the application portal to ensure a smooth progression of their admission process.</p>';
        
        body += '<p>Additionally, we request you to ensure that all applicants are provided with complete and accurate information during the counselling stage.</p>';
        
        body += '<p>Warm regards,<br/>';
        body += 'Admissions Team,<br/>';
        body += '<strong>Bennett Online</strong></p>';
        
        body += '</body></html>';
        
        return body;
    }
}
// ```

// **How to set it up in Flow:**
// ```
// 1. Setup → Flows → New Flow
//         │
//         ▼
// 2. Add Get Records → Program_Details_Verification__c
//         │
//         ▼
// 3. Add Action Element
//    └── Action Type  : Apex Action
//    └── Apex Class   : SendVerificationEmailAction
//    └── Inputs:
//        ├── pdvRecordId   = {!recordId}
//        ├── studentEmail  = {!Get_PDV_Record.Account__r.PersonEmail}
//        └── studentName   = {!Get_PDV_Record.Account__r.Name}
//         │
//         ▼
// 4. Add Decision Element — check isSuccess
//    ├── TRUE  → Send success notification
//    └── FALSE → Log error / show message