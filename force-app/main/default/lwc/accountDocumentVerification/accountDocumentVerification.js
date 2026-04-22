import { LightningElement,api,track,wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import { getObjectInfo,getPicklistValues } from 'lightning/uiObjectInfoApi';
import Counsellor from '@salesforce/schema/Account.Admission_Counsellor__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import USERPROFILE_ID from '@salesforce/schema/User.ProfileId';
import UserNameFIELD from '@salesforce/schema/User.Name';
import ProfileName from '@salesforce/schema/User.Profile.Name';

export default class AccountDocumentVerification extends LightningElement {
    @api recordId;
    @track options;
    @track admissionCounsellor;
    @track isAdmissionCounsellorEmpty;
    @track currentUserProfileId;
    @track userProfileName;
    @track currentUserName;
    // @track currentPageReference;
       
    connectedCallback(){     
      if (this.recordId == '' || this.recordId == undefined || this.recordId == null) {
        var sPageURL = window.location.search.substring(1);
        var sURLVariables = sPageURL.split('&');
        for (var i = 0; i < sURLVariables.length; i++) {
          var sParameterName = sURLVariables[i].split('=');
          if (sParameterName[0] == 'recordId') {
            this.recordId = sParameterName[1];
          }
        }
      }
      if(this.recordId == '' || this.recordId == undefined || this.recordId == null){
        this.recordId = this.currentPageReference.state.c__recordId;
      }
      // console.log('recordId-->'+this.recordId);
    }

    @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
      // console.log('currentPageReference');
      
        this.currentPageReference = currentPageReference;
    }
    setCurrentPageReference(currentPageReference) {
      this.currentPageReference = currentPageReference;
    }

    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA' , fieldApiName: Counsellor })
    getBoardNameList({ error, data }) {
        if (data) {
            // console.log("options-->"+data.values);
            
            this.options = data.values;
        } else if (error) {
            console.error(error);
        }
      //  console.log('option'+this.options);
    }

    @wire(getRecord, { recordId: USER_ID, fields: [USERPROFILE_ID,UserNameFIELD,ProfileName]}) 
    userDetails({error, data}) {
        if (data) {
            this.currentUserProfileId = data.fields.ProfileId.value;
            this.currentUserName  = data.fields.Name.value;
            this.userProfileName = data.fields.Profile.value.fields.Name.value;
            // console.log('currentUserEmail-->'+this.currentUserName);
            // console.log('userProfileName-->'+this.userProfileName);
            // console.log('currentUserProfileId-->'+this.currentUserProfileId);
            
            if (this.userProfileName == 'Emeritus Admission') {
              this.isAdmissionCounsellorEmpty = true;
            }
        } else if (error) {
            this.error = error ;
        }
    }

    handleChange(event){
      // console.log("event==>"+event);
      this.value = event.detail.value; 
       console.log('handleChange field ==>'+this.value);
    }

    onsubmit(){
      console.log('value-->'+this.value);
                 
      if (this.value == '' || this.value == 'None' || this.value == undefined) {
        this.showMessage('Error','Please Selected a Counsellor','error');
      }else{
        this.admissionCounsellor = this.value;
        this.isAdmissionCounsellorEmpty = false;
        console.log('admissionCounsellor-->'+this.admissionCounsellor);
        this.showMessage('Saved','Counsellor name has been saved','success');
      }
    }
      

    showMessage(title,message,variant) {
      this.dispatchEvent(new ShowToastEvent({
          title: title,
          message: message,
          variant: variant
      }));
  }
}