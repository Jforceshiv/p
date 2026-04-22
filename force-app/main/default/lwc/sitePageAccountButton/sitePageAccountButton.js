import { LightningElement,api, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import USERPROFILE_ID from '@salesforce/schema/User.ProfileId';
import UserNameFIELD from '@salesforce/schema/User.Name';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import University_Site_Url from '@salesforce/label/c.University_Site_Url'; 
import Umass_University_Site_Url from '@salesforce/label/c.Umass_University_Site_Url'; 
import BU_University_Site_Url from '@salesforce/label/c.BU_University_Site_Url';

export default class SitePageAccountButton extends LightningElement {
    @api recordId;
    @track siteUrl ;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId  = currentPageReference.attributes.recordId;
        };
    }

    @wire(getRecord, { recordId: USER_ID, fields: [USERPROFILE_ID,UserNameFIELD,ProfileName]}) 
    userDetails({error, data}) {
        if (data) {
            let userProfileName = data.fields.Profile.value.fields.Name.value;
            // console.log(userProfileName);            
            if(userProfileName.includes('VIT')){
                this.siteUrl = University_Site_Url;
            }else if(userProfileName.includes('BU')){
                this.siteUrl = BU_University_Site_Url;
            }else{
                this.siteUrl = Umass_University_Site_Url;
            }
            // console.log('siteUrl-->'+this.siteUrl);
        } else if (error) {
            this.error = error ;
        }
    }


    openDocumentVerificationPage(){
        let redirectURL = this.siteUrl+"document-verification?recordId="+this.recordId;
        // console.log('redirectURL-->'+redirectURL);

        
        window.open(redirectURL, "_blank");
        
    }
}