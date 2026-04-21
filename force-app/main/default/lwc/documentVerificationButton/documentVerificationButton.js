import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import LightningPageUrl from '@salesforce/label/c.Lightning_Page_Url';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class DocumentVerificationButton extends NavigationMixin(LightningElement) {
    @api recordId;
    wireRecordId;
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
        this.pageUrl = this.pageUrl + "lightning/n/Document_Verification?c__recordId="+ this.recordId ;         
        this.openNewPage();
    }

    openNewPage(){
      this.closeQuickAction();

        setTimeout(() => {
            window.open(this.pageUrl, "_blank");
        }, 300);
    }

    closeQuickAction() {
        console.log('Event is closed');
        
        this.dispatchEvent(new CloseActionScreenEvent());       
    }
}