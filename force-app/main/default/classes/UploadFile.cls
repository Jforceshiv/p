/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-29-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class UploadFile {
    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param filesUploadObject 
    * @return String 
    **/
    public String uploadFilesOnContentVersion(FilesUploadedObject filesUploadObject) {
        List<ContentVersion> relatedDocuments = new List<ContentVersion>();
        List<ContentDistribution> lstCDToInsert = new List<ContentDistribution>();
        List<ContentDistribution> lstCDToRetrieve = new List<ContentDistribution>();

        Map<Id, String> mapOfCvIdVsURL = new Map<Id, String>();
        Map<Id, Id> mapOfCvIdVsDocId = new Map<Id, Id>();

        set<Id> setOfCVId = new Set<Id>();
        set<Id> setOfCDId = new Set<Id>();

        ContentVersion contentVersionFile = new ContentVersion();
        contentVersionFile.PathOnClient = filesUploadObject.PathOnClient;
        contentVersionFile.Title = filesUploadObject.Title;
        contentVersionFile.VersionData = filesUploadObject.VersionData;
        contentVersionFile.FirstPublishLocationId = filesUploadObject.recordId;
        insert contentVersionFile;

        ContentDistribution cd= generatePublicLink(contentVersionFile);
        insert cd;

        ContentDistribution objCd = [SELECT Id, Name, ContentDownloadUrl, DistributionPublicUrl, ContentVersionId FROM ContentDistribution WHERE Id = :cd.Id limit 1];

        return objCd.DistributionPublicUrl;
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 07-29-2024 
    * @param cv 
    * @return ContentDistribution 
    **/
    public static ContentDistribution generatePublicLink(ContentVersion cv){
        /* Creating ContentDistribution record */
        ContentDistribution conDis = new ContentDistribution();
        conDis.Name = cv.Title;
        conDis.ContentVersionId = cv.Id;
        conDis.PreferencesAllowViewInBrowser= true;
        return conDis;
    }
}