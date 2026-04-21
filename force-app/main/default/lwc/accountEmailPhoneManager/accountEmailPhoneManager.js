import { LightningElement, api, track, wire } from 'lwc';
import getAccountEmailPhoneDetails from '@salesforce/apex/AccountEmailPhoneManagerHandler.getAccountEmailPhoneDetails';
import updateAccountEmailPhoneDetails from '@salesforce/apex/AccountEmailPhoneManagerHandler.updateAccountEmailPhoneDetails';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AccountEmailPhoneManager extends LightningElement {

    @api recordId;    
    @track records = [];
    @track showSaveButton = false;
    @track isEditing = false;
    @track showSaveButton = false;
    @track showViewButton = true;
    @track hiddenMobile;
    @track hiddenEmail;
    @track hiddenSchoolEmail;
    originalSchoolEmail;
    originalEmail;
    originalMobile;

    @wire(getAccountEmailPhoneDetails, { recordId: '$recordId' })
        wiredLead({data,error}){
            if(data){
                    this.records = data;
                    this.originalEmail = data.email;
                    this.originalMobile = data.mobilePhone;
                    this.originalSchoolEmail = data.schoolEmailId;
                    this.hiddenEmail = this.getMaskedEmail(data.email);
                    this.hiddenMobile = this.getMaskedMobile(data.mobilePhone);
                    this.hiddenSchoolEmail = this.getMaskedEmail(data.schoolEmailId);
                    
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

    get isDisabled() {
        return !this.isEditing;
    }

    getMaskedEmail(email) {
        return email == '' || email == null || email == undefined ? '' : email.replace(/(^.).*(@.*$)/, '$1****$2');;
    }
    
    getMaskedMobile(mobile) {
        return mobile.replace(/\d(?=\d{2})/g, '*');
    }

    handleView(){
        this.showViewButton = false;
        this.hiddenEmail = this.originalEmail;
        this.hiddenMobile = this.originalMobile;
        this.hiddenSchoolEmail = this.originalSchoolEmail;
    }

    handleHide(){
        this.showViewButton = true;
        this.hiddenEmail = this.getMaskedEmail(this.originalEmail);
        this.hiddenMobile = this.getMaskedMobile(this.originalMobile);
        this.hiddenSchoolEmail = this.getMaskedEmail(this.originalSchoolEmail);
    }

}