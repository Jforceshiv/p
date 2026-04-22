/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
public class CaseAttachmentHelper {

    public static List<AttachmentData> getCaseAttachments(Id recordId) {
        List<AttachmentData> lstData = new List<AttachmentData>();
        try {
            Set<Id> docIdSet = new Set<Id>();
            Map<Id,ContentDocumentLink> mapOfIdVsfile = new Map<Id,ContentDocumentLink>();
            String domainUrl = '';

            List<Case> caseList = [
                SELECT Id, CaseNumber, Lead__r.School__r.Domain_Url__c, Account.School__r.Domain_Url__c
                FROM Case 
                WHERE Id =:recordId
            ];

            if(!caseList.isEmpty()) {
                if(caseList[0].Lead__r.School__r.Domain_Url__c != null) {
                    domainUrl = caseList[0].Lead__r.School__r.Domain_Url__c;
                } else if(caseList[0].Account.School__r.Domain_Url__c != null) {
                    domainUrl = caseList[0].Account.School__r.Domain_Url__c;
                }
            }

            for(ContentDocumentLink doc : [
                SELECT ContentDocumentId, ContentDocument.Title, ContentDocument.LatestPublishedVersionId
                FROM ContentDocumentLink
                WHERE LinkedEntityId =:recordId
            ]) {
                docIdSet.add(doc.ContentDocumentId);
                mapOfIdVsfile.put(doc.ContentDocumentId, doc);
            }

            if(!docIdSet.isEmpty()) {
                List<ContentDistribution> lstpublicUrl = [
                    SELECT Id, DistributionPublicUrl, ContentDocumentId, Name, ContentVersionId, CreatedDate
                    FROM ContentDistribution
                    WHERE ContentDocumentId IN :docIdSet
                ];
                for (ContentDistribution objCD : lstpublicUrl) {
                    AttachmentData objData = new AttachmentData();
                    objData.name = objCD.Name;
                    objData.fileURL = 'https://' + domainUrl + '/services/apexrest/download/' + objCD.ContentVersionId;
                    objData.recordId = objCD.Id;
                    objData.createdDate = objCD.CreatedDate.addHours(5).addMinutes(30); // Adjusting to IST
                    lstData.add(objData);
                }
            }
        } catch (Exception e) {
            System.debug('Error ==> ' + e.getMessage());
            System.debug('Error Line ==> ' + e.getLineNumber());
        }
        return lstData;
    }
}