import { LightningElement,track,api,wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getInvoiceLink from '@salesforce/apex/DownloadSPInvoiceHandler.getInvoiceLink';
import getCreditNoteLink from '@salesforce/apex/DownloadSPInvoiceHandler.getCreditNoteLink';
import validatePassword from '@salesforce/apex/SPTransactionDashboardHandler.validatePassword';
import getServiceProviderInvoice from '@salesforce/apex/ServiceProviderInvoiceDetail.getServiceProviderInvoice';
import getServiceProviderCreditNote from '@salesforce/apex/ServiceProviderInvoiceDetail.getServiceProviderCreditNote';
import checkCreditNoteApplicable from '@salesforce/apex/ServiceProviderInvoiceDetail.checkCreditNoteApplicable';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import { getRecord } from 'lightning/uiRecordApi';

export default class SitePageServiceProviderInvoiceButtons extends LightningElement {

    @api recordId;
    @track checkpassword=false;
    @track activeUploadInvoice = false;
    @track isCreditNoteApplicable = false;
    request ; 
    wireRecordId;
    password ;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.wireRecordId = currentPageReference.attributes.recordId;
            // console.log('currentPageReference-->'+JSON.stringify(currentPageReference));
            // console.log('this.wireRecordId-->'+this.wireRecordId); 
            if (this.recordId == null) {
                this.recordId = this.wireRecordId;
            }          
            this.checkCreditNoteApplicable();
            
        }
    }
   
    handleCodeChange = (event) => {
        this.password = event.detail.value;
        // console.log('password-->'+this.password);
        
    }
    
    getInvoicePDF(){
        // console.log('checkpassword-->'+this.checkpassword);
        this.checkpassword = true;
        this.activeUploadInvoice = false;
        this.request = 'getInvoicePDF';
    }

    getCreditNotePDF(){
        this.checkpassword = true;
        this.activeUploadInvoice = false;
        this.request = 'getCreditNotePDF';
    }

    downloadInvoice(){
        this.checkpassword = true;
        this.activeUploadInvoice = false;
        this.request = 'downloadInvoice';
    }
    
    downloadCreditNote(){
        this.checkpassword = true;
        this.activeUploadInvoice = false;
        this.request = 'downloadCreditNote';
    }

    openUploadInvoiceModal(){
        this.activeUploadInvoice = true;
    }

    validatePassword(){
        // console.log('userid-->'+USER_ID);
        // console.log('password-->'+this.password);
        validatePassword({userId: USER_ID,password: this.password})
        .then((result) => {
            // console.log('result-->'+result);
            // console.log('request-->'+this.request);
            this.password = '';
            if(result){
                this.checkpassword = false;
                if(this.request == 'getInvoicePDF'){
                    this.getServiceProviderInvoice();
                }else if(this.request == 'downloadInvoice'){
                    this.getInvoiceLink();
                }else if(this.request == 'getCreditNotePDF'){
                    this.getServiceProviderCreditNote();
                }else if(this.request == 'downloadCreditNote'){
                    this.getCreditNoteLink();
                }
            }else{
                this.checkpassword  = false;
                this.showMessage('Error','Invalid Password','error');
                
            }
        })
    }


    getInvoiceLink(){        
        getInvoiceLink({recordId:this.recordId})
        .then(data => {    
            // console.log('data-->'+data);
            if(data != null){
                this.openInvoice(data);
            }else{
                this.showMessage('Error','Invoice is not uploaded','error');
            }    
            
        })
        .catch(error => {
            console.log(error);
        });
    }

    getCreditNoteLink(){        
        getCreditNoteLink({recordId:this.recordId})
        .then(data => {    
            // console.log('data-->'+data);
            if(data != null){
                this.openInvoice(data);
            }else{
                this.showMessage('Error','Credit Note is not uploaded','error');
            }    
            
        })
        .catch(error => {
            console.log(error);
        });
    }



    openInvoice(url){
        window.open(url, "_blank");
    }

    getServiceProviderInvoice(){
        getServiceProviderInvoice({recordId: this.recordId})
        .then((result) => {
            if(result.Invoice_Number__c == '' || result.Invoice_Number__c == undefined || result.Invoice_Number__c == null){
                this.showMessage('Error','Invoice Number is not present in the record.','error');
            }else if(result.Invoice_Date__c == '' || result.Invoice_Date__c == undefined || result.Invoice_Date__c == null){
                this.showMessage('Error','Invoice Date is not present in the record.','error');
            }else{
                this.openInvoice();
            }
        })
        .catch((error) => {
            console.log(error);
        });
    }

    getServiceProviderCreditNote(){
        getServiceProviderCreditNote({recordId: this.recordId})
        .then((result) => {
            if(result.Credit_Note_Number__c == '' || result.Credit_Note_Number__c == undefined || result.Credit_Note_Number__c == null){
                this.showMessage('Error','Credit Note Number is not present in the record.','error');
            }else if(result.Credit_Note_Date__c == '' || result.Credit_Note_Date__c == undefined || result.Credit_Note_Date__c == null){
                this.showMessage('Error','Credit Note Date is not present in the record.','error');
            }else{
                this.openCreditNote();
            }
        })
        .catch((error) => {
            console.log(error);
        });
    }

    checkCreditNoteApplicable(){
        checkCreditNoteApplicable({recordId: this.recordId})
        .then((result) => {
            // console.log('result-->'+result);
            if(result){     
                this.isCreditNoteApplicable = true;
                // console.log('this.isCreditNoteApplicable-->'+this.isCreditNoteApplicable);
            }else{
                this.isCreditNoteApplicable = false;
            }
        })
        .catch((error) => {
            console.log(error);
        });
        
        
    }
    
    openInvoice(){ 
            let Uri = window.location.origin + '/ServiceProvider/apex/';
            let url = `${Uri}serviceProviderInvoice?id=`+this.recordId;
            // console.log(url);
            window.open(url);
    }


    openCreditNote(){ 
            let Uri = window.location.origin + '/ServiceProvider/apex/';
            let url = `${Uri}serviceProviderCreditNote?id=`+this.recordId;
            // console.log(url);
            window.open(url);
    }

    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
    
}