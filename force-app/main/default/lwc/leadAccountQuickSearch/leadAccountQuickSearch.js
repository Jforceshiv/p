import { LightningElement, track, api, wire } from 'lwc';
import searchRecords from '@salesforce/apex/QuickSearchController.searchRecords';
import RelativeUrl from '@salesforce/apex/QuickSearchController.getRelativeUrlBase';
import { CurrentPageReference } from 'lightning/navigation';

export default class LeadAccountQuickSearch extends LightningElement {
    @api experience;
    @track searchKey = '';
    @track results;
    @track error;
    isFocus = false;
    isRecordFound = false;
    isInCommunity = false;
    relativeUrl = '';

    columns = [
        { label: 'Name', fieldName: 'recordUrl', type: 'url', typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' } },
        { label: 'Email', fieldName: 'email', type: 'text' },
        { label: 'Mobile Phone', fieldName: 'mobilePhone', type: 'text' },
        { label: 'Reference Number', fieldName: 'referenceNumber' },
        { label: 'Program', fieldName: 'program' },
        { label: 'Object Type', fieldName: 'objectType' }
    ];

    @wire(CurrentPageReference)
    setPageReference(pageRef) {
        if (pageRef) {
            this.isInCommunity = pageRef?.type === 'comm__namedPage';
        }
    }

    @wire(RelativeUrl)
    getRelativeUrl({ error, data }) {
        if (data) {
            this.relativeUrl = data;
        } else if (error) {
            console.error('Error fetching relative URL:', error);
        }
    }

    get popoverClass() {
        return this.isFocus
            ? 'slds-popover slds-popover_tooltip slds-nubbin_top-left slds-is-absolute slds-m-top_x-small tooltip slds-rise-from-ground'
            : 'slds-popover slds-popover_tooltip slds-nubbin_top-left slds-is-absolute slds-m-top_x-small tooltip slds-fall-into-ground';
    }

    loadPopUp() {
        this.isFocus = true;
    }

    hidePopUp() {
        this.isFocus = false;
    }

    handleSearchKeyChange(event) {
        this.searchKey = event.target.value;
    }

    handleSearch() {
        if (!this.searchKey) {
            this.results = undefined;
            this.isRecordFound = false;
            return;
        }

        searchRecords({ searchText: this.searchKey })
            .then(data => {
                if (data.length === 0) {
                    this.results = undefined;
                    this.isRecordFound = false;
                } else {
                    this.isRecordFound = true;
                    this.results = data.map(result => this.formatRecord(result));
                    this.error = undefined;
                }
            })
            .catch(error => {
                this.results = undefined;
                this.error = `An error occurred while searching: ${JSON.stringify(error)}`;
                console.error('Error:', error);
            });
    }

    formatRecord(result) {
        const record = result.record;
        const objectType = ['Lead', 'Account'].includes(result.objectType) ? result.objectType : 'Instant Leads';
        const url = this.isInCommunity ? `${this.relativeUrl}/s/detail/${record.Id}` : `/lightning/r/${record.Id}/view`;
        const programName = record?.Program__r?.Name || record?.Batch__r?.Program__r?.Name;
        console.dir(record);
        
        return {
            recordId: record.Id,
            Name: record.Name || `${record.First_Name__c || ''} ${record.Last_Name__c || ''}`.trim(),
            referenceNumber: record.Reference_Number__c,
            email: record.Email__c || record.Email || record.PersonEmail,
            mobilePhone: record.MobilePhone || record.PersonMobilePhone || record.Mobile_Number__c,
            program: programName,
            objectType,
            recordUrl: url
        };
    }
}