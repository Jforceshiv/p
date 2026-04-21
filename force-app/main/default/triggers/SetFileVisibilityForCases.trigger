/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : Suyog Deshmukh
**/
trigger SetFileVisibilityForCases on ContentDocumentLink (before insert) {

     if (Boolean.valueOf(Label.Is_Trigger_Active)) {
          for (ContentDocumentLink cdl : Trigger.new) {
               System.debug('========================================================================>');
               System.debug('RecordId ==>'+cdl.Id);
               System.debug('LinkedEntityId ==>'+cdl.LinkedEntityId);
               System.debug('Before visibility ==>'+cdl.visibility);
               if (cdl.LinkedEntityId.getSObjectType().getDescribe().getName() == 'Case') {
                    cdl.visibility = 'AllUsers';
                    System.debug('Entered If Condition');
               }
               System.debug('After visibility ==>'+cdl.visibility);
          }
     }
}