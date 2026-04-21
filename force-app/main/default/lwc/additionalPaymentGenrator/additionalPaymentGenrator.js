import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AdditionalPaymentGenrator extends LightningElement {
    @api recordId; // gets current record Id
     @api comments = '';
    saveMessage = '';

    handleCommentsChange(event) {
        this.comments = event.target.value;
    }

    handleSave() {
        console.log('Record Id:', this.recordId);
        console.log('Comments:', this.comments);

        const message = this.comments ? 'Comments saved.' : 'No comments entered.';
        this.saveMessage = message;

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Saved',
                message,
                variant: 'success',
            })
        );
    }
}