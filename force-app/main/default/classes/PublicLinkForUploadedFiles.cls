/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-06-2025
 * @last modified by  : SHIV GUPTA
**/
public class PublicLinkForUploadedFiles {
    @InvocableMethod(label='Create Public link' description='Public Link for uploaded Files' category='Case')
    public static void convertPrivateToPublic(List<FlowInputs> request) {
        if (!System.isFuture()) {
            CallWebService(request[0].recordId);
        }
    }

    @future(callout=true)
    public static void callWebService(String recordId) {
        List<ContentVersion> lstcv = new List<ContentVersion>();
        List<ContentDistribution> lstcd = new List<ContentDistribution>();
        List<ContentDocumentLink> lstDocumentLinks = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recordId];
       
        System.debug('lstDocumentLinks --->' + JSON.serialize(lstDocumentLinks));

        Set<Id> contentDocumentIds = new Set<Id>();
        if(lstDocumentLinks.size() > 0) {
            for (ContentDocumentLink documentLink : lstDocumentLinks) {
                contentDocumentIds.add(documentLink.ContentDocumentId);

            }
        }
        //Get all content version of case whose ContentDistribution is not Created.
        lstcv = [SELECT Id, Title, VersionData,ContentSize FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds AND Id NOT IN (SELECT ContentVersionId FROM ContentDistribution)];
        if(lstcv.size() > 0) {
            for(ContentVersion objcv : lstcv) {
                ContentDistribution objcd = new ContentDistribution();
                objcd.ContentVersionId = objcv.Id;
                objcd.PreferencesAllowViewInBrowser = true;
                objcd.PreferencesNotifyOnVisit = false;
                if (objcv.Title.length() > 100) {
                    // Truncate the name if it exceeds 100 characters
                    objcd.name = objcv.Title.substring(0, 100);
                    System.debug('objcd.name->'+objcd.name);
                }
                else {
                    objcd.name = objcv.Title;
                    System.debug('objcd.name->'+objcd.name);
                }
            
                //to check file size less than 25MB in bytes
                System.debug('objcv.ContentSize---->' + objcv.ContentSize);
                if (objcv.ContentSize < 26214400) {
                    lstcd.add(objcd);
                }
            }
        }
        //System.debug('sObjectType-->' + sObjectType);
        
        
     
        if(lstcd.size() > 0) {
            insert lstcd;
        }
        String sObjectType = getSObjectTypeFromId(recordId);
        if(sObjectType == 'Account'){
            System.debug('sObjectType-->' + sObjectType);
                updateLoanCancelLetterUrl(recordId,contentDocumentIds);
        } 
        
    }
   
    public static void updateLoanCancelLetterUrl(Id recordId, Set<Id> contentDocumentIds) {
    // Step 1: Query the Loan_Details__c record(s) for this Account
    
List<Loan_Details__c> listOfLoan = [
    SELECT Id, Loan_Cancel_Letter_URL__c, Loan_Application_Cancelled__c
    FROM Loan_Details__c
    WHERE Account__c = :recordId AND Loan_Cancel_Letter_URL__c = NULL
];

    if (listOfLoan.isEmpty() || contentDocumentIds.isEmpty()) {
        return;
    }

    // Step 2: Get the most recent ContentDistribution URL by CreatedDate
    List<ContentDistribution> lstpublicUrl = [
        SELECT Id, DistributionPublicUrl, ContentDocumentId, Name, ContentVersionId, CreatedDate 
        FROM ContentDistribution 
        WHERE ContentDocumentId IN :contentDocumentIds
        ORDER BY CreatedDate DESC
        LIMIT 1
    ];

    System.debug('Latest Public URL:' + lstpublicUrl);

    if (!lstpublicUrl.isEmpty()) {
        String latestUrl = lstpublicUrl[0].DistributionPublicUrl;

        for (Loan_Details__c loan : listOfLoan) {
            if(!String.isEmpty(latestUrl)){
            loan.Loan_Cancel_Letter_URL__c = latestUrl;
             
            }
            System.debug('Updating Loan with URL: ' + latestUrl);
        }

        update listOfLoan;
    }
}

    


          

    public static String getSObjectTypeFromId(Id recordId) {
    if (recordId == null) return 'Unknown';

    try {
        Schema.SObjectType sObjectType = recordId.getSObjectType();
        return sObjectType.getDescribe().getName();  // e.g., "Account", "Lead", "Contact"
    } catch (Exception e) {
        return 'Unknown';
    }
  }
    public class FlowInputs {
        @InvocableVariable(required=true)
        public String recordId;
    }
}