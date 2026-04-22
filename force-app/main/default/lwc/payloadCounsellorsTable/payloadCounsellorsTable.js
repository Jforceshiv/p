import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getCounsellorsFromPayload from '@salesforce/apex/SPLicensePurchaseController.getCounsellorsFromPayload';
import { NavigationMixin } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import PAYLOAD_FIELD from '@salesforce/schema/Service_Provider_Change_Request__c.Payload_Data__c';

const COLUMNS = [
    {
        label: 'Name',
        fieldName: 'recordUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'name' },
            target: '_self'
        },
        sortable: true
    },
    {
        label: 'Full Name',
        fieldName: 'fullName',
        type: 'text',
        sortable: true
    },
    {
        label: 'Service Provider',
        fieldName: 'serviceProviderName',
        type: 'text',
        sortable: true
    },
    {
        label: 'Role',
        fieldName: 'role',
        type: 'text',
        sortable: true
    }
];

export default class PayloadCounsellorsTable extends NavigationMixin(LightningElement) {
    @api recordId;

    columns = COLUMNS;

    @track sortedBy;
    @track sortedDirection = 'asc';
    @track data = [];

    isLoading = true;
    error;

    // Holds the wire result so refreshApex can target it
    _wiredCounsellorsResult;

    // Step 1: Wire the parent record field — when Payload_Data__c
    // changes (including cleared), this fires and triggers refreshApex
    @wire(getRecord, { recordId: '$recordId', fields: [PAYLOAD_FIELD] })
    wiredRecord({ data, error }) {
        if (data || error) {
            // Field value changed on the record — refresh the Apex wire
            refreshApex(this._wiredCounsellorsResult);
        }
    }

    // Step 2: Wire Apex — stored in _wiredCounsellorsResult so
    // refreshApex above can re-invoke it reactively
    @wire(getCounsellorsFromPayload, { recordId: '$recordId' })
    wiredCounsellors(result) {
        this._wiredCounsellorsResult = result;
        this.isLoading = false;

        if (result.data) {
            this.data  = result.data;
            this.error = undefined;
        } else if (result.error) {
            this.error = result.data?.body?.message || 'An error occurred while fetching records.';
            this.data  = [];
        }
    }

    get hasData() {
        return this.data && this.data.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && (!this.data || this.data.length === 0) && !this.error;
    }

    handleSort(event) {
        const { fieldName, sortDirection } = event.detail;
        this.sortedBy        = fieldName;
        this.sortedDirection = sortDirection;

        const sorted = [...this.data].sort((a, b) => {
            const valA = (a[fieldName] || '').toString().toLowerCase();
            const valB = (b[fieldName] || '').toString().toLowerCase();
            return sortDirection === 'asc'
                ? valA.localeCompare(valB)
                : valB.localeCompare(valA);
        });
        this.data = sorted;
    }
}