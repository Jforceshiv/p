import { LightningElement,api,wire } from 'lwc';
import getCreditNoteLink from '@salesforce/apex/DownloadSPInvoiceHandler.getCreditNoteLink';
import { CurrentPageReference } from 'lightning/navigation';
import validatePassword from '@salesforce/apex/SPTransactionDashboardHandler.validatePassword';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import { getRecord } from 'lightning/uiRecordApi';


export default class DownloadSPCreditNote extends LightningElement {
    @api recordId;
    wireRecordId;
    isServiceProvider = false;
    password ;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.wireRecordId = currentPageReference.attributes.recordId;
            if (this.wireRecordId  != null && this.wireRecordId != undefined && this.wireRecordId != '') {
                // console.log('state');
                
                this.wireRecordId = currentPageReference.state.recordId;
            }
            if(this.recordId != null && this.recordId != undefined && this.recordId != ''){
                // console.log('set record id');
                
                this.recordId = this.wireRecordId ;
            }
            console.log('currentPageReference-->'+JSON.stringify(currentPageReference) );
            
        }
    }
    @wire(getRecord, { recordId: USER_ID, fields: [ProfileName]}) 
    userDetails({error, data}) {
        if (data) {
            this.userProfileName = data.fields.Profile.value.fields.Name.value; 
            // console.log('userProfileName-->' + this.userProfileName);
                
            if(this.userProfileName == 'Regional Office' || this.userProfileName == 'Service Provider Community User'){
                this.isServiceProvider = true;
            }else{
                this.getCreditNoteLink();
            }                  
            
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
                this.getCreditNoteLink();
            }else{
                this.isServiceProvider = false;
                this.showMessage('Error','Invalid Password','error');
                
            }
        })
    }


    getCreditNoteLink(){ 
        console.log('recordId-->'+this.recordId);

               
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

    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }
}