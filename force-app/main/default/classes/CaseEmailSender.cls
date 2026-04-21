/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 19-11-2025
 * @last modified by  : @BK
**/
public without sharing class CaseEmailSender {
    @AuraEnabled
    public static Boolean sendEmail(String caseId, String body, String ccEmailAddress, Date closeDate) {
        // Validate input
        if (String.isBlank(caseId) || String.isBlank(body) || String.isBlank(ccEmailAddress) || closeDate == null) {
            throw new AuraHandledException('Case ID, body, CC email address, and Expected Close Date are required');
        }

        // Fetch Case details
        List<Case> caseList = [
            SELECT Id, CaseNumber, Subject, Description, Account.Program__r.HOD_Email__c,  Account.School__r.Name, Expected_Close_Date__c,
            Status, Account.Name, Account.Batch__r.Name, Account.VIT_Registration_Number__c, Account.School__r.Case_Support_Email__c
            FROM Case 
            WHERE Id = :caseId 
            LIMIT 1
        ];
        
        if (caseList.isEmpty()) {
            throw new AuraHandledException('Case not found with Id: ' + caseId);
        }
        
        Case relatedCase = caseList[0];

        // Validate required fields
        if (String.isBlank(relatedCase.Account.Program__r.HOD_Email__c)) {
            throw new AuraHandledException('HOD Email not found for this case');
        }

        // Get the Reply-To address from Email Services
        String replyToAddress = replyToAddress(relatedCase.Account.School__r.Name);
        if (String.isBlank(replyToAddress)) {
            throw new AuraHandledException('Reply-to address not found');
        }

        // Get School Support Email
        String schoolSupportEmail = relatedCase.Account.School__r.Case_Support_Email__c;
        if(String.isBlank(schoolSupportEmail)) {
            throw new AuraHandledException('School Support Email not configured');
        }

        // Get Org-Wide Email Address
        List<OrgWideEmailAddress> oweList = [
            SELECT Id, Address 
            FROM OrgWideEmailAddress 
            WHERE Address = :schoolSupportEmail
            LIMIT 1
        ];
        
        if (oweList.isEmpty()) {
            throw new AuraHandledException('Org-Wide Email Address not configured');
        }

        try {
            OrgWideEmailAddress owe = oweList[0];
            String subject = relatedCase.Subject + ' [Case: ' + relatedCase.CaseNumber + ']';
            String[] toAddresses = new List<String>{relatedCase.Account.Program__r.HOD_Email__c};
            
            List<String> ccAddresses = ccEmailAddress.split(',');

            // Set email body with case details
            body = setBody(relatedCase, body);
            
            // Create EmailMessage record
            EmailMessage em = new EmailMessage();
            em.Subject = subject;
            em.TextBody = body;
            em.ToAddress = String.join(toAddresses, ',');
            em.CcAddress = String.join(ccAddresses, ',');
            em.FromAddress = owe.Address;
            em.Status = '3';
            em.Incoming = false;
            em.ParentId = caseId;
            insert em;

            // Update Status of Case
            relatedCase.Status = 'Sent to University';
            relatedCase.Expected_Close_Date__c = closeDate;
            update relatedCase;

            // Send email
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(toAddresses);
            mail.setCcAddresses(ccAddresses);
            mail.setSubject(subject);
            mail.setPlainTextBody(body);
            mail.setOrgWideEmailAddressId(owe.Id);
            mail.setReplyTo(replyToAddress);
            mail.setSaveAsActivity(true);

            Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
        } catch (Exception error) {
            throw new AuraHandledException('Error sending email: ' + error.getMessage());
        }

        return true;
    }

    private static String setBody(Case relatedCase, String body) {
        String caseDetails = '\n\nCase Details:\n' +
                             'Case Number: ' + relatedCase.CaseNumber + '\n' +
                             'Description: ' + relatedCase.Description + '\n' +
                             'Student Name: ' + relatedCase.Account.Name + '\n' +
                             'Batch: ' + relatedCase.Account.Batch__r.Name + '\n' +
                             'VIT Registration Number: ' + relatedCase.Account.VIT_Registration_Number__c + '\n\n';
        body = body + caseDetails;
        return body;
    }

    /**
    * @description 
    * @author @BK | 18-11-2025 
    * @return String 
    **/
    private static String replyToAddress(String schoolCode) {
        if(String.isBlank(schoolCode)) {
            return null;
        }

        // 1) find the Email Service (function) for your handler class
        List<EmailServicesFunction> func = [
            SELECT Id, FunctionName
            FROM EmailServicesFunction
            WHERE FunctionName = 'Case Reply Handler' 
            LIMIT 1
        ];

        if(func.isEmpty()) {
            System.debug('No Email Services Function found for Case Reply Handler');
            return null;
        }

        String developerName = schoolCode + '_Degree_Support';

        // 2) query the addresses attached to that function
        List<EmailServicesAddress> addresses = [
            SELECT Id, LocalPart, EmailDomainName, AuthorizedSenders, IsActive, DeveloperName
            FROM EmailServicesAddress
            WHERE IsActive = true AND DeveloperName = :developerName AND FunctionId = :func[0].Id
        ];

        String fullAddress = null;
        if(!addresses.isEmpty()) {
            EmailServicesAddress esa = addresses[0];
            String local = esa.LocalPart == null ? '' : esa.LocalPart;
            String domain = esa.EmailDomainName == null ? '' : esa.EmailDomainName;
            fullAddress = local + (domain != '' ? '@' + domain : '');
        } else {        
            System.debug('No Email Services Address found for Function: ' + func[0].FunctionName);
        }

        return fullAddress;
    }

    @AuraEnabled(cacheable=true)
    public static Case getCaseDetail(String caseId) {
        return [
            SELECT Id, Owner.Email, Original_Case_Owner__r.Email, Expected_Close_Date__c
            FROM Case 
            WHERE Id = :caseId 
            LIMIT 1
        ];
    }
}