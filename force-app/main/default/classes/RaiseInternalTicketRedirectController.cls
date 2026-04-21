/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-02-2026
 * @last modified by  : @BK
**/
public with sharing class RaiseInternalTicketRedirectController {

    private ApexPages.StandardSetController setController;

    // REQUIRED when recordSetVar is used
    public RaiseInternalTicketRedirectController(
        ApexPages.StandardSetController controller
    ) {
        this.setController = controller;
    }

    public PageReference redirect() {

        Boolean isCommunity = Site.getSiteId() != null || Test.isRunningTest();
        String relativeUrlBase = '';
        if(isCommunity) {
            relativeUrlBase = QuickSearchController.getRelativeUrlBase();
            if(String.isNotBlank(relativeUrlBase)) {
                relativeUrlBase = '/' + relativeUrlBase;
            }
        }
        String targetUrl = isCommunity
            ? relativeUrlBase + '/s/raise-internal-ticket'
            : '/lightning/n/Raise_Internal_Ticket';

        PageReference pr = new PageReference(targetUrl);
        pr.setRedirect(true);
        return pr;
    }

    
}