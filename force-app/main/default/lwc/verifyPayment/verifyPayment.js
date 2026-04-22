import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import callPaymentCheckBatchClass from '@salesforce/apex/PaymentInitiatedButtonActionHandler.callPaymentCheckBatchClass';

export default class VerifyPayment extends LightningElement {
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
            this.callPaymentCheckBatchClass();
        } 
    } 
    
    callPaymentCheckBatchClass(){
        callPaymentCheckBatchClass({ payInitiatedId: this.recordId })
        .then(result => {
            console.log(result), 'result';
        })
        .catch(error => {
            console.log(error);
        })
    }
}