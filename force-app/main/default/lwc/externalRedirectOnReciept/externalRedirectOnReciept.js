import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import MERCHANT_TRACK_ID from '@salesforce/schema/Payment__c.Merchant_Track_Id__c';
import DOMAIN_URL from '@salesforce/schema/Payment__c.School_Domain_Url__c';
import SCHOOL_NAME from '@salesforce/schema/Payment__c.School_Name__c';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class ExternalRedirectOnReciept extends LightningElement {
    @api recordId;
    merchantId;

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [MERCHANT_TRACK_ID, SCHOOL_NAME, DOMAIN_URL]
    })
    recordHandler({ data, error }) {
        if (data) {
            this.merchantId = data.fields.Merchant_Track_Id__c.value;
            const schoolName = data.fields.School_Name__c.value;
            const domainUrl = data.fields.School_Domain_Url__c.value;

            if (domainUrl && this.merchantId) {
                this.redirectToUrl(domainUrl, schoolName);
            }
        } else if (error) {
            console.error('Failed to fetch record data', error);
            this.closeQuickAction();
        }
    }

    redirectToUrl(domainUrl, schoolName) {
        const pageName = (schoolName === 'VIT') ? 'PaymentReciept' : 'PaymentAcknowledgement';
    
        // Check if domain already starts with http:// or https://
        const hasProtocol = /^https?:\/\//i.test(domainUrl);
        const baseUrl = hasProtocol ? domainUrl : `https://${domainUrl}`;
    
        const url = `${baseUrl}/${pageName}?merchantTrackId=${this.merchantId}`;
        window.open(url, '_blank');
        this.closeQuickAction();
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}