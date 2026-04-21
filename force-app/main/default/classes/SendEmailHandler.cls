/**
 * @description       :
 * @author            : Suyog Deshmukh
 * @group             :
 * @last modified on  : 04-20-2026
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class SendEmailHandler {
    
    public static void sendErrorEmailToSFDCDeveloper(String subject, String body){
        try {
            /* * */
            String mailBody = 'Hi Team,\n\n'+
                subject+'\n'+
                body+'\n\n'+
                'Regards' +'\n'+
                'SFDC Developer';
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            OrgWideEmailAddress owe = [SELECT id,Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'Emeritus Noreply' LIMIT 1];
            List<String> toAddress = new List<String>();
            if (System.Label.Developer_Email_Id != null) {
                toAddress.addAll(System.Label.Developer_Email_Id.split(','));
            }
            System.debug('Developer_Email_Id' +subject);
            if (subject == 'Payment Revalidation Report') {
                if (System.Label.Product_Manger_Email_Id != null) {
                    toAddress.addAll(System.Label.Product_Manger_Email_Id.split(','));
                }
                mail.setHtmlBody(mailBody);
            }
            else{
                mail.setPlainTextBody(mailBody);
                
            }
            System.debug('toAddress'+toAddress);
            
            mail.setToAddresses(toAddress);
            mail.setSubject(subject);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            
            
            
        } catch (Exception e) {
            system.debug('sendErrorEmailToSFDCDeveloper --> ');
            System.debug(e.getMessage());
            System.debug('Error message==>'+e);
            System.debug('Error Line Number==>'+e.getLineNumber());
        }
        
    }
}