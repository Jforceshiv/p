import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getMerchantId from '@salesforce/apex/GeneratePaymentAcknowledgeHandler.getMerchantId';
import LightningPageUrl from '@salesforce/label/c.Lightning_Page_Url';

export default class GeneratePaymentAcknowledge extends LightningElement {
    @api recordId;
    merchantTrackId ;
    pageUrl = LightningPageUrl;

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
        }
        //console.log('recordId -->'+this.recordId);
        getMerchantId({ recordId : this.recordId })
       .then(result => {
        this.merchantTrackId = result;
        //console.log('merchantTrackId -->'+this.merchantTrackId);
        this.openAcknowledgePage();
        })
        .catch(error => {
            console.log(error);
        }); 
    } 
    
    openAcknowledgePage(){
        this.pageUrl = this.pageUrl + "apex/PaymentAcknowledgement?merchantTrackId="+ this.merchantTrackId; 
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