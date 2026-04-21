/**
 * @description       : Controller for VIT MBA ReferralPage 
 * @author            : HrithikGupta
 * @group             : 
 * @last modified on  : 07-26-2024
 * @last modified by  : HrithikGupta
**/
public without sharing class VIT_MBAReferralPageController {

    public String name {get; set;}
    public String email {get; set;}
    public String phone {get; set;}
    public Lead objLead {get; set;}
    public String copyUrl{get; set;}

    public VIT_MBAReferralPageController() {
        name='';
        email='';
        copyUrl='';
        phone = '';
        objLead=new Lead();

        if(ApexPages.currentPage().getParameters().get('advocate_email') !=null && ApexPages.currentPage().getParameters().get('advocate_email') !=''){
            email = ApexPages.currentPage().getParameters().get('advocate_email');
            name = ApexPages.currentPage().getParameters().get('name');
            copyUrl='advocate_email='+email+'name'+name;
        }
    }

    /**
    * @description Genegrate Url and redirect to same page with new url
    * @author HrithikGupta | 07-26-2024 
    * @return PageReference 
    **/
    public PageReference startSharing(){
        System.debug('Genegrate Url');
        name=name.replace(' ','+');
        email=email.replace('@','%40');
        String url='name='+name+'&advocate_email='+email+'&rphone='+phone+'&country='+objLead.Countrycode+'&source=';
        PageReference pageRef = new PageReference('/VIT_MBA_ReferralPage?'+url);
        pageRef.setRedirect(true);
        return pageRef;
    }
}