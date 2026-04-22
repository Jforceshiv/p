import { LightningElement, api, track, wire } from 'lwc';
import getLeadEmailPhoneDetails from '@salesforce/apex/LeadEmailPhoneManagerHandler.getLeadEmailPhoneDetails';
import updateLeadEmailPhoneDetails from '@salesforce/apex/LeadEmailPhoneManagerHandler.updateLeadEmailPhoneDetails';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import USERPROFILE_ID from '@salesforce/schema/User.ProfileId';
import UserNameFIELD from '@salesforce/schema/User.Name';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import updateFirstVisitIfEmpty from '@salesforce/apex/LeadEmailPhoneManagerHandler.updateFirstVisitIfEmpty';

export default class LeadEmailPhoneManager extends LightningElement {
    @api recordId;    
    @track records = [];
    @track showSaveButton = false;
    @track isEditing = false;
    @track showSaveButton = false;
    @track showEditButton = false;
    @track showViewButton = true;
    @track hiddenEmail;
    @track hiddenMobile;
    originalEmail;
    originalMobile;
    editedEmail;
    editedMobile;
    

    @wire(getLeadEmailPhoneDetails, { recordId: '$recordId' })
        wiredLead({data,error}){
            if(data){
                    this.records = data;
                    this.originalEmail = data.email;
                    this.originalMobile = data.mobilePhone;
                    this.editedEmail = data.email;
                    this.editedMobile = data.mobilePhone;
                    this.hiddenEmail = this.getMaskedEmail(data.email);
                    this.hiddenMobile = this.getMaskedMobile(data.mobilePhone);
                    // console.log('hiddenEmail-->'+this.hiddenEmail);
                    // console.log('hiddenMobile-->'+this.hiddenMobile);
                    // console.log('showViewButton-->'+this.showViewButton);
                    // console.log('showEditButton-->'+this.showEditButton);                                      
                    
                    // console.log('originalEmail-->'+this.originalEmail);
                    // console.log('originalMobile-->'+this.originalMobile);  
                    // console.log('editedEmail-->'+this.editedEmail);
                    // console.log('editedMobile-->'+this.editedMobile);    
                    // console.log('records-->'+JSON.stringify(this.records));
            }else if(error){
                console.log(error);
                console.log(error.message);
            }
        }

        @wire(getRecord, { recordId: USER_ID, fields: [USERPROFILE_ID,UserNameFIELD,ProfileName]}) 
            userDetails({error, data}) {
                if (data) {
                    this.currentUserProfileId = data.fields.ProfileId.value;
                    this.currentUserName  = data.fields.Name.value;
                    this.userProfileName = data.fields.Profile.value.fields.Name.value;
                    if (this.recordId && this.userProfileName == 'Service Provider Community User') {
                    updateFirstVisitIfEmpty({ leadId: this.recordId })
                        .then(() => {
                            console.log('Visit date updated if applicable.');
                        })
                        .catch(error => {
                            console.error('Error auto-updating visit field:', error);
                        });
                } 
            }    
        }
    
    get isDisabled() {
        return !this.isEditing;
    }
            
    handleEdit() {
        this.isEditing = true;
        this.showSaveButton = true;
    }

    handleView(){
        this.showEditButton = true;
        this.showViewButton = false;
        this.hiddenEmail = this.originalEmail;
        this.hiddenMobile = this.originalMobile;
    }

    handleEmailChange(event) {
        this.editedEmail = event.target.value;
        const emailMatch = this.editedEmail.match(/^[A-Za-z0-9._-]+@[a-z0-9-]+\.[a-zA-Z]{2,6}$/);
        (!emailMatch) ? this.showSaveButton = false : this.showSaveButton = true;
    }

    handleMobileChange(event) {
        this.editedMobile = event.target.value;
        const phNumberMatch = this.editedMobile.match(/^(\d{3})(\d{3})(\d{4})$/);
        (!phNumberMatch) ? this.showSaveButton = false : this.showSaveButton = true;
    }

    handleSave() {
        updateLeadEmailPhoneDetails({ leadId: this.recordId, email: this.editedEmail, mobilePhone : this.editedMobile })
            .then(() => {
                // console.log("editedEmail--> "+this.editedEmail);
                // console.log("editedMobile--> "+this.editedMobile);                
                this.originalEmail = this.editedEmail;
                this.originalMobile = this.editedMobile;
                this.isEditing = false;
                this.showSaveButton = false;
                this.showEditButton = false;
                this.showViewButton = true;
                this.hiddenEmail = this.getMaskedEmail(this.originalEmail);
                this.hiddenMobile = this.getMaskedMobile(this.originalMobile);
                this.showMessage('Success','Email and Phone has been updated','success');
            })
            .catch(error => {
                this.showMessage('Error','Error in updating Email and Phone','error');
                console.log(error);
                console.log(error.message);
            });
    }

    getMaskedEmail(email) {
        return email != null && email != '' ?email.replace(/(^.).*(@.*$)/, '$1****$2') : '';
    }
    
    getMaskedMobile(mobile) {
        return mobile.replace(/\d(?=\d{2})/g, '*');
    }

    handleCancel() {
        this.editedEmail = this.originalEmail;
        this.editedMobile = this.originalMobile;
        this.isEditing = false;
        this.showSaveButton = false;
        this.showEditButton = false;
        this.showViewButton = true;
        this.hiddenEmail = this.getMaskedEmail(this.originalEmail);
        this.hiddenMobile = this.getMaskedMobile(this.originalMobile);
    }

    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }

}