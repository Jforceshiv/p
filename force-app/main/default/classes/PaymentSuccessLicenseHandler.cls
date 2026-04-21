/**
 * @description       : Covered by AdditionalPaymentControllerTest
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-08-2025
 * @last modified by  : @BK
**/
public without sharing class PaymentSuccessLicenseHandler {

    public static Boolean sendNotificationEmail(Id spServiceRequestId, String merchantTrackId){
        List<Service_Provider_Change_Request__c> lstSPCR = [SELECT Id,Number_of_Licenses_Requested__c,Status__c,Applicable_Charges__c,Mode_of_Payment__c,Payload_Data__c,License_Duration__c,License_Billing_Start_Date__c,
            Email__c,RO_Email__c,Service_Provider__r.Name,Service_Provider__c FROM Service_Provider_Change_Request__c 
            WHERE Id = :spServiceRequestId AND Type_of_Change__c = 'Purchase License' AND  RecordType.Name = 'License Purchase' LIMIT 1];
        if(lstSPCR.isEmpty()){
            System.debug('No SP Service Request found');
            return false;
        }

        Boolean result = false;
        String displayName = System.Label.Environment == 'Production' ? 'Emeritus Noreply' : 'Dummy';
        OrgWideEmailAddress owe = [SELECT id FROM OrgWideEmailAddress WHERE DisplayName = :displayName LIMIT 1];
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();

        String[] bccAddress = System.Label.Developer_Email_Id.split(',');
        email.setBccAddresses(bccAddress);
        System.debug('bccAddress '+bccAddress);

        String[] toAddress = new String[]{System.Label.EmailAddressForSPPurchase};
        email.setToAddresses(toAddress);

        String[] ccAddress = new String[]{lstSPCR[0].RO_Email__c,lstSPCR[0].Email__c};
        email.setCcAddresses(ccAddress);

        email.setSubject('New Community License Application - '+lstSPCR[0].Service_Provider__r.Name);
        email.setOrgWideEmailAddressId(owe.id);
        try{
            email.setHtmlBody(gethtmlBodyContent(lstSPCR[0], merchantTrackId));
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
            result = true;
        }catch(exception e){
            result = false;
            System.debug('error occured '+e.getMessage());
        }
        return result;
    }

    private static String gethtmlBodyContent(Service_Provider_Change_Request__c spServiceRequest, String merchantTrackId) {
        String receiptLink = System.Label.Site_Url + 'PaymentAcknowledgement?merchantTrackId='+merchantTrackId;
        List<Contact> listOfContacts = createContact(spServiceRequest);
        // set a table for user list 
        String userListhtmlBody = '';

        userListhtmlBody = '<table cellpadding = "2" cellspacing = "2" style="border: 1px solid;"><tr><th style="border: 1px solid;">Counsellor Name</th><th style="border: 1px solid;">Role</th></tr>';
        if(listOfContacts == null || listOfContacts.isEmpty()) {
            userListhtmlBody += '<tr><td colspan="2" align="center" style="border: 1px solid;">No Contacts Found</td></tr>';
        } else {
            for(Contact con : listOfContacts){
                String userName = con.FirstName+' '+con.LastName; if(con.FirstName == null || con.LastName == null){userName = '[Not Provided]';}
                String userRole = con.User_Role__c; if(con.User_Role__c == null){userRole = '[Not Provided]';}
                userListhtmlBody += '<tr><td align="center" style="border: 1px solid;">' + userName + '</td><td align="center" style="border: 1px solid;">' + userRole + '</td></tr>';
            }
        }
        userListhtmlBody += '</table>';

        String message = '<!doctype html>'+
        '<html>'+
        '<body style="font-family: Arial, sans-serif; font-size: 14px; color: #000;">'+
        '  <p>Dear Team,</p>'+

        '<p>Greetings from <b>Emeritus!</b></p>'+

        '<p>'+
            '<b>'+spServiceRequest.Service_Provider__r.Name+'</b> has requested for '+
            '<b>'+spServiceRequest.Number_of_Licenses_Requested__c+'</b> new community licenses to be issued for their team members:'+
        '</p>'+
        userListhtmlBody+
        '<p>'+
            'The SP has paid via <b>'+spServiceRequest.Mode_of_Payment__c+'</b> an amount of <b>Rs. '+spServiceRequest.Applicable_Charges__c+'</b> for the licenses for a period of <b>'+spServiceRequest.License_Duration__c+' months</b> starting from <b>'+spServiceRequest.License_Billing_Start_Date__c.format()+'</b>. Kindly purchase and allot the new licenses at the earliest. '+
        '</p>'+

        '<p>'+
            '<a href="'+receiptLink+'" target="_blank">Click here</a> to refer payment receipt.'+
        '</p>'+

        '<p>Thanks and Regards,<br>'+
        'Emeritus</p>'+

        '<hr>'+

        '<p style="font-size: 12px; color: #555;">'+
            'You are receiving this email because you had signed up to receive emails from Emeritus.<br>'+
            'Please do not reply to this email, as this inbox is not monitored.'+
        '</p>'+
        '</body>'+
        '</html>';
        return message;

    }

    private static List<Contact> createContact(Service_Provider_Change_Request__c spServiceRequest) {
        if(String.isBlank(spServiceRequest.Payload_Data__c)) {
            System.debug('Payload Data is empty');
            return null;
        }
        Map<String,Object> mapOfSPUIDVsUserType = (Map<String, Object>)JSON.deserializeUntyped(spServiceRequest.Payload_Data__c);
        if(mapOfSPUIDVsUserType.isEmpty()) {
            System.debug('Payload Data is not in expected format');
            return null;
        }

        try {
            List<Service_Provider_Counsellor__c> listOfCounsellors = [
                SELECT Id,First_Name__c,Last_Name__c,Email__c,Mobile_Number__c,Service_Provider__r.Business_Account__c,OwnerId
                FROM Service_Provider_Counsellor__c
                WHERE Id IN :mapOfSPUIDVsUserType.keySet()
            ];

            List<Contact> contactsToInsert = new List<Contact>();

            for(Service_Provider_Counsellor__c counsellor : listOfCounsellors) {
                Contact newContact = new Contact(
                    FirstName = counsellor.First_Name__c,
                    LastName = counsellor.Last_Name__c,
                    Email = counsellor.Email__c,
                    Phone = counsellor.Mobile_Number__c,
                    AccountId = counsellor.Service_Provider__r.Business_Account__c,
                    User_Role__c = (String)mapOfSPUIDVsUserType.get(counsellor.Id),
                    Service_Provider_Counsellor__c = counsellor.Id,
                    OwnerId = counsellor.OwnerId
                );
                contactsToInsert.add(newContact);
            }

            if(!contactsToInsert.isEmpty()) {
                insert contactsToInsert;
            }

            spServiceRequest.Status__c = 'Completed';
            update spServiceRequest;
            return contactsToInsert;
        } catch (Exception e) {
            System.debug('Error occurred while creating contacts: ' + e.getMessage());
        }
        return null;
    }
}