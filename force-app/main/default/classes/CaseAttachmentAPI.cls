/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-08-2025
 * @last modified by  : @BK
**/
@RestResource(urlMapping='/case/attachments/*')
global without sharing class CaseAttachmentAPI {
    
    @HttpGet
    global static List<AttachmentData> getAttachmentsForCase() {
        RestRequest req = RestContext.request;
        String recordId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);

        if (String.isBlank(recordId) || !recordId.startsWith('500')) {
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = 
                Blob.valueOf('Invalid or missing Case Id');
            return null;
        }

        return CaseAttachmentHelper.getCaseAttachments(recordId);
    }
}