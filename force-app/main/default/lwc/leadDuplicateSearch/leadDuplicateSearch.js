import { LightningElement, track, api, wire } from 'lwc';
import searchRecords from '@salesforce/apex/DuplicateSearchController.searchRecords';
import { CurrentPageReference } from 'lightning/navigation';

export default class LeadDuplicateSearch extends LightningElement {
    @api experience;
    @track searchKey = '';
    @track results;
    @track error;
    isFocus = false;
    isRecordFound = false;
    isInCommunity = false;
    isLoading = false;

    columns = [
        { label: 'RO Name', fieldName: 'ro_name', type: 'text' },
        { label: 'Lead Count', fieldName: 'lead_count', type: 'text' },
        { label: 'Account Count', fieldName: 'account_count', type: 'text' }
    ];

    @wire(CurrentPageReference)
    setPageReference(pageRef) {
        if (pageRef) {
            this.isInCommunity = pageRef?.type === 'comm__namedPage';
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

        this.searchKey = this.searchKey.trim();
        this.isLoading = true; // Show loading spinner
        searchRecords({ searchText: this.searchKey })
            .then(data => {
                if (data.length === 0) {
                    this.results = undefined;
                    this.isRecordFound = false;
                } else {
                    // Group by ro_name and count
                    const groupMap = {};
                    data.forEach(result => {
                        const objectType = result.objectType; //'Lead' 'Account'.
                        const record = result.record;
                        const roName = record.Regional_Sales__c || (record.Service_Provider__r?.RecordType?.Name === 'Regional Sales' ? record.Service_Provider__r?.Name : 'Unknown');
                        if (!groupMap[roName]) {
                            groupMap[roName] = { ro_name: roName, lead_count: 0, account_count: 0 };
                        }
                        if (objectType === 'Lead') {
                            groupMap[roName].lead_count++;
                        } else if (objectType === 'Account') {
                            groupMap[roName].account_count++;
                        }
                    });
                    // Convert to array for datatable
                    this.results = Object.keys(groupMap).map(roName => ({
                        ro_name: roName,
                        lead_count: groupMap[roName].lead_count,
                        account_count: groupMap[roName].account_count
                    }));
                    this.isRecordFound = true;
                    this.error = undefined;
                }
                this.isLoading = false; // Hide loading spinner
            })
            .catch(error => {
                this.results = undefined;
                this.error = `An error occurred while searching: ${error.body ? error.body.message : error.message}`;
                console.error('Error:', error);
                this.isLoading = false; // Hide loading spinner
            });
    }
}