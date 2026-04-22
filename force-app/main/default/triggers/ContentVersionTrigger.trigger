/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger ContentVersionTrigger on ContentVersion (after insert) {

    if (Boolean.valueOf(Label.Is_Trigger_Active)) {
        List<Profile> profiles = [SELECT Id FROM Profile WHERE Name IN ('Portal Access API User') LIMIT 1];
        if(profiles.isEmpty() || UserInfo.getProfileId() != profiles[0].Id){ 
            return; // Skip processing if not from expected profiles
        }
    
        List<ContentDistribution> cdList = new List<ContentDistribution>();
        Set<Id> contentDocumentIds = new Set<Id>();
    
        for(ContentVersion cv : Trigger.New){
            // Only for latest version and files (skip chatter posts etc.)
            if(cv.IsLatest && cv.ContentDocumentId != null){
                // For ContentDistribution
                ContentDistribution cd = new ContentDistribution();
                cd.Name = cv.Title;
                cd.ContentVersionId = cv.Id;
                cd.PreferencesAllowOriginalDownload = true;
                cd.PreferencesAllowViewInBrowser = true;
                cd.PreferencesNotifyOnVisit = false;
                cdList.add(cd);
    
                // Collect ContentDocumentIds for visibility update
                contentDocumentIds.add(cv.ContentDocumentId);
            }
        }
    
        // Insert ContentDistributions
        if(!cdList.isEmpty()){
            try{
                insert cdList;
            } catch(Exception e){
                System.debug('Error inserting ContentDistribution: ' + e.getMessage());
            }
        }
    
        // ✅ Update ContentDocumentLink visibility to 'AllUsers'
        if (!contentDocumentIds.isEmpty()) {
            try {
                List<ContentDocumentLink> linksToUpdate = new List<ContentDocumentLink>();
                for (ContentDocumentLink cdl : [
                    SELECT Id, Visibility, LinkedEntityId, ContentDocumentId
                    FROM ContentDocumentLink
                    WHERE ContentDocumentId IN :contentDocumentIds
                ]) {
                    if (cdl.Visibility != 'AllUsers') {
                        cdl.Visibility = 'AllUsers';
                        linksToUpdate.add(cdl);
                    }
                }
    
                if (!linksToUpdate.isEmpty()) {
                    update linksToUpdate;
                }
            } catch (Exception e) {
                System.debug('Error updating ContentDocumentLink visibility: ' + e.getMessage());
            }
        }

    }

}