import { LightningElement,track,api,wire } from 'lwc';
import getServiceProviderCreditNote from '@salesforce/apex/ServiceProviderInvoiceDetail.getServiceProviderCreditNote';
import validatePassword from '@salesforce/apex/SPTransactionDashboardHandler.validatePassword';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import { getRecord } from 'lightning/uiRecordApi';

export default class ServiceProviderCreditNotePDF extends LightningElement {
    @api recordId;
    @track password =''
    @track 
    wireRecordId; 
    serviceProviderInvoice;
    password;
    isServiceProvider = false;
    @track invoiceDetails = true;
      

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.wireRecordId = currentPageReference.state.recordId;
        }
    }

    @wire(getRecord, { recordId: USER_ID, fields: [ProfileName]}) 
    userDetails({error, data}) {
        if (data) {
            this.userProfileName = data.fields.Profile.value.fields.Name.value; 
            console.log('userProfileName-->' + this.userProfileName);
                
            if(this.userProfileName == 'Regional Office' || this.userProfileName == 'Service Provider Community User'){
                this.isServiceProvider = true;
            }                  
            this.getServiceProviderCreditNote();
        } else if (error) {
            console.log(error); 
        }
    }

    handleCodeChange = (event) => {
        this.password = event.detail.value;
        // console.log('password-->'+this.password);
        
    } 

    validatePassword(){
        validatePassword({userId: USER_ID,password: this.password})
        .then((result) => {
            if(result){
                this.isServiceProvider = false;
                this.openPDF();
            }else{
                this.isServiceProvider = false;
                this.showMessage('Error','Invalid Password','error');
                
            }
        })
    }

    getServiceProviderCreditNote(){
        if (this.recordId == '' || this.recordId == undefined || this.recordId == null){
            this.recordId = this.wireRecordId;
            console.log('recordId-->'+this.recordId);
        }
        getServiceProviderCreditNote({recordId: this.recordId})
        .then((result) => {
            this.serviceProviderInvoice = result;    
            console.log('serviceProviderInvoice-->'+JSON.stringify(this.serviceProviderInvoice));
            // console.log('serviceProviderInvoice-->this.serviceProviderInvoice);
                    
            if(this.serviceProviderInvoice.Credit_Note_Number__c == '' || this.serviceProviderInvoice.Credit_Note_Number__c == undefined || this.serviceProviderInvoice.Credit_Note_Number__c == null){
                this.showMessage('Error','Credit Note Number is not present in the record.','error');
                this.invoiceDetails = false;
            }else if(this.serviceProviderInvoice.Credit_Note_Date__c == '' || this.serviceProviderInvoice.Credit_Note_Date__c == undefined || this.serviceProviderInvoice.Credit_Note_Date__c == null){
                this.showMessage('Error','Credit Note Date is not present in the record.','error');
                this.invoiceDetails = false;
            }else if(!(this.isServiceProvider)){
                this.openPDF();
            }
            
        })
        .catch((error) => {
            console.log(error);
        });  
    }

    openPDF(){
        console.log('invoiceDetails-->'+this.invoiceDetails);
        
        if (this.invoiceDetails) {
            let Uri = window.location.origin + '/apex/';
            let url = `${Uri}serviceProviderCreditNote?id=`+this.recordId;
             // console.log(url);
             window.open(url);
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