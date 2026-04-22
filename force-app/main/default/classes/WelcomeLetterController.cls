/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-07-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class WelcomeLetterController {
    public Id recordId;
    public String schoolName {get;set;}
    public String emailHtmlBody {get;set;}
    public String programName;

    public WelcomeLetterController() {
        emailHtmlBody = '';
    }

    public Id getRecordId() {
        System.debug('get Id');
        return this.recordId;
    }

 
    public void setRecordId(Id recordId) {
        system.debug('setRecordId --> ' );
        this.recordId = recordId;
        programName = getProgramName(recordId);
        //System.debug('programName-->'+ programName);
        if(String.isNotBlank(this.recordId) && String.isNotBlank(schoolName)) {
            getEmailBody(recordId, schoolName, programName);
            System.debug('body-->'+ emailHtmlBody);
        }
    }

    public String getProgramName(String recordId) {
        return [SELECT Program__r.Name FROM Account WHERE Id=:recordId LIMIT 1].Program__r.Name;
    }

    public void getEmailBody(Id recordId, String schoolName, String programName) {
        String templateName = getTemplateName(schoolName, programName);
        List<EmailTemplate> emailTemplate = [SELECT Id FROM EmailTemplate WHERE name=:templateName LIMIT 1];
        Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(emailTemplate[0].Id, null, recordId);
        emailHtmlBody = email.getHtmlBody();
        System.debug('body-->'+ emailHtmlBody);
    }

    public PageReference sentWelcomeLetter() {
        update new Account(Id=recordId, Send_Welcome_mail_to_Student__c = false);
        update new Account(Id=recordId, Send_Welcome_mail_to_Student__c = true);
        return null;
    }

    public String getTemplateName(String school, String programName) {
        if(school == 'VIT') {
            return 'VIT : Account : Welcome to University Name Program Name – Admission Confirmed !';
        } else if(school == 'BU' && programName == 'BU-CDOE MBA') {
            return 'BU : Account : Welcome to University Name MBA – Admission Confirmed !';
        }else if(school == 'BU' && programName == 'BU-CDOE BBA'){
            return 'BU : Account : Welcome to University Name BBA – Admission Confirmed !';
        }else if(school == 'BU'){
            return 'BU : Account : Welcome to University Name MBA – Admission Confirmed !';
        }
        return null;
    }
}