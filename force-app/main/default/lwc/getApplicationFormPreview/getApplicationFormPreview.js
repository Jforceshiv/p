import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import siteURL from '@salesforce/label/c.Site_Url';
import getAccountDetails from '@salesforce/apex/AccountButtonActionHandler.getAccountDetails';

export default class GetApplicationFormPreview extends LightningElement {
    @api recordId;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            //console.log('currentPageReference ', currentPageReference);
            this.wireRecordId = currentPageReference.state.recordId;
        }
    }

    connectedCallback() {
        if (this.recordId == '' || this.recordId == undefined || this.recordId == null){
            this.recordId = this.wireRecordId;
            this.getAccountDetails();
        } 
    } 

    getAccountDetails(){
        getAccountDetails({ recordId: this.recordId })
        .then(result => {
            // console.log('SchholNAme-->'+result.schoolName);
            if(result.schoolName === 'VIT'){
                this.openAcknowledgePage('ApplicationFormPreview');
            }else if(result.schoolName === 'UMASS'){
                this.openAcknowledgePage('ApplicationFormUMassPreview');
            }else if(result.schoolName === 'BU'){
                this.openAcknowledgePage('ApplicationFormBUPreview');
            }else{
                this.closeQuickAction();
            }
        })
        .catch(error => {
            console.log(error);
        })
    }
    
    openAcknowledgePage(pageNAme){
        this.pageUrl = siteURL + pageNAme +"?id="+ this.recordId; 
        //console.log(this.pageUrl);
        window.open(this.pageUrl, "_blank");
        this.closeQuickAction();
    }
    
    closeQuickAction() {
        //console.log('Closing the action event');
        this.dispatchEvent(new CustomEvent('close'));
        //console.log('Closed the action event');
        
      
    }
}