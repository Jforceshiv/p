/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 19-11-2025
 * @last modified by  : @BK
**/
public without sharing class CaseReplyHandler implements Messaging.InboundEmailHandler {
    public Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        System.debug('Inbound email received from: ' + envelope.fromAddress);
        try {
            // Identify the Case
            // Option 1: Extract Case Number from Subject
            String subject = email.subject != null ? email.subject : '';
            String caseNumberPattern = '\\b\\d{8}\\b'; // Adjust pattern to match your Case Number format
            Matcher m = Pattern.compile(caseNumberPattern).matcher(subject);

            Case relatedCase;
            System.debug('Subject: ' + subject);
            // System.debug('Matcher found: ' + m.find());
            if (m.find()) {
                String caseNumber = m.group(0);
                System.debug('Extracted Case Number: ' + caseNumber);
                List<Case> caseList = [SELECT Id,Internal_Comments__c,Status FROM Case WHERE CaseNumber = :caseNumber LIMIT 1];
                if (!caseList.isEmpty()) {
                    relatedCase = caseList[0];
                }
            }

            // STEP 2 — If Case found, add internal comment and EmailMessage
            if (relatedCase != null) {

                // STEP 3 - Create EmailMessage (Incoming)
                EmailMessage em = new EmailMessage();
                em.ParentId = relatedCase.Id;
                em.FromAddress = envelope.fromAddress;
                em.ToAddress = email.toAddresses != null ? String.join(email.toAddresses, ',') : '';
                em.CcAddress = email.ccAddresses != null ? String.join(email.ccAddresses, ',') : '';
                em.Subject = subject;
                em.TextBody = email.plainTextBody;
                em.HtmlBody = email.htmlBody;
                em.Incoming = true;
                em.MessageDate = System.now();
                em.Status = '1'; // Read
                insert em;

                // STEP 4 - Add Internal Comment to Case
                relatedCase.Internal_Comments__c = (relatedCase.Internal_Comments__c != null ? relatedCase.Internal_Comments__c + '\n' : '') + extractLatestReply(email.plainTextBody) + '\n' + System.now().format('dd-MMMM-yy hh:mm a') + ' by ' + envelope.fromAddress;
                relatedCase.Status = 'University Response Received';
                update relatedCase;

                // STEP 5 - Handle attachments
                if (email.binaryAttachments != null && email.binaryAttachments.size() > 0) {
                    List<Attachment> atts = new List<Attachment>();
                    for (Messaging.InboundEmail.BinaryAttachment a : email.binaryAttachments) {
                        Attachment att = new Attachment();
                        att.ParentId = relatedCase.Id;
                        att.Name = a.fileName != null ? a.fileName : 'attachment';
                        att.Body = a.body;
                        // if (a.contentType != null) {
                        //     att.ContentType = a.contentType;
                        // }
                        atts.add(att);
                    }
                    if (!atts.isEmpty()) {
                        insert atts;
                    }
                }
            } else {
                System.debug('No matching Case found for subject: ' + email.subject);
            }

            result.success = true;
        } catch (Exception e) {
            System.debug('Error processing email: ' + e.getMessage());
            result.success = false;
        }

        return result;
    }

    public static String extractLatestReply(String body) {

        if (String.isBlank(body)) {
            return body;
        }

        String cleaned = body.trim();

        // OUTLOOK + GMAIL reply separators (Apex-compatible patterns)
        List<String> patterns = new List<String>{
            '(?i)(?m)^From:.*',
            '(?i)(?m)^Sent:.*',
            '(?i)(?m)^To:.*',
            '(?i)(?m)^Subject:.*',
            '(?i)-----Original Message-----',
            '(?i)----- Forwarded message -----',
            '(?i)(?m)^On\\s.*wrote:',
            '(?i)(?m)^>.*',
            '(?i)(?m)^_{2,}.*',            // ______ lines
            '(?i)(?m)^On\\s.*at\\s.*',     // mobile reply style
            '(?i)(?m)^On\\s.*\\d{4}.*',    // date-based reply
            '(?i)(?m)^History.*',
            '(?i)(?m)^Case Details:.*'
        };

        Integer cutPosition = -1;

        for (String pat : patterns) {
            Pattern regex = Pattern.compile(pat);
            Matcher m = regex.matcher(cleaned);

            if (m.find()) {
                Integer idx = m.start();
                if (cutPosition == -1 || idx < cutPosition) {
                    cutPosition = idx;
                }
            }
        }

        // Trim off everything after separator
        if (cutPosition > 0) {
            cleaned = cleaned.substring(0, cutPosition).trim();
        }

        // Remove any remaining quoted lines
        cleaned = cleaned.replaceAll('(?i)(?m)^>.*', '').trim();

        return cleaned;
    }


}