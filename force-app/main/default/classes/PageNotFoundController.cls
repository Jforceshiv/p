/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-24-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class PageNotFoundController {
    public School__c objSchool {get;set;}

    public PageNotFoundController() {
        objSchool = getSchoolDetails();
        // if (objSchool == null) {
        //     redirect();
        // }
    }

    public School__c getSchoolDetails() {
        system.debug(ApexPages.currentPage().getHeaders().get('Host')) ;
        String schoolId = ApexPages.currentPage().getParameters().get('sId');
        List<School__c> lstSchool = [ SELECT Id, Brand_Color__c, Logo__c, School_Name__c FROM School__c WHERE Is_Active__c = true AND Id = :schoolId LIMIT 1];
        // List<School__c> lstSchool = [ SELECT Id, Brand_Color__c, Logo__c, School_Name__c, Domain_Url__c FROM School__c WHERE Is_Active__c = true AND Domain_Url__c = :label.School_Url_Temp WITH SECURITY_ENFORCED LIMIT 1];
        return lstSchool.size() > 0 ? lstSchool[0] : null;
    }

    public PageReference redirect() {
        if (objSchool != null) {
            PageReference pgURL = new PageReference('/apply');
            pgURL.setRedirect(true);
            return pgURL;
        } else {
            PageReference pgURL = new PageReference(Label.Site_Url + 'PageNotFound');
            pgURL.setRedirect(true);
            return pgURL;
        }
    }
}