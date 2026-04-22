import { LightningElement, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/user/Id';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import Contact_OBJECT from '@salesforce/schema/Contact';
import ContactRole from '@salesforce/schema/Contact.User_Role__c';
import getSPDetails from '@salesforce/apex/SPLicensePurchaseController.getServiceProviderDetails';
import getActiveLicenseCycle from '@salesforce/apex/SPLicensePurchaseController.getActiveLicenseCycle';
import DebitShareEntry from '@salesforce/apex/SPLicensePurchaseController.createDebitShareEntry';
import rollbackDebitShareEntry from '@salesforce/apex/SPLicensePurchaseController.rollbackDebitShareEntry';
import saveCentersDetailsForOnline from '@salesforce/apex/SPLicensePurchaseController.saveCentersDetailsForOnline';
import validatePassword from '@salesforce/apex/SPLicensePurchaseController.validatePassword';
import COSTPERLICENSE from '@salesforce/label/c.License_Unit_Cost';
import SITE_URL from '@salesforce/label/c.Site_Url';

export default class PurchaseAdditionalLicense extends LightningElement {

    wireRecordId;
    isVerified = false;
    password;
    spDetails = {};
    @track spCounselors = [];
    @track calculation = {
        monthsBetween : 0,
        perMonth      : parseFloat(COSTPERLICENSE),
        noOfProfiles  : 0,
        amount        : 0,
        show          : false,
        cycleLabel    : '',
        allocationDate: '',
        validityEnd   : '',
        renewalDeadline: ''
    };
    roleOptions;
    allowProceed = false;
    // Auth state
    authError = false;
    isAuthLoading = false;

    // ─── Wire: Active Cycle from Custom Metadata ──────────────────────────────

    @wire(getActiveLicenseCycle)
    wiredCycle({ error, data }) {
        if (data) {
            this.resolveCycleDates(data);
        } else if (error) {
            console.error('Cycle config error:', error);
            this.showMessage('Error', 'Failed to load license cycle configuration', 'error');
        }
    }

    /**
     * Receives the single matched metadata record from Apex.
     * Builds JS Date objects using year offsets, then populates calculation.
     *
     * Year offset rules (from your metadata):
     *   0 = current year
     *   1 = current year + 1
     */
    resolveCycleDates(config) {
        const today    = new Date();
        const thisYear = today.getFullYear();

        // Apex month fields are 1-based; JS Date months are 0-based
        const allocationDate = new Date(
            thisYear + config.Allocation_Year_Offset__c,
            config.Allocation_Month__c - 1,
            config.Allocation_Day__c
        );

        const validityEnd = new Date(
            thisYear + config.Validity_Year_Offset__c,
            config.Validity_End_Month__c - 1,
            config.Validity_End_Day__c
        );

        const renewalDeadline = new Date(
            thisYear + config.Renewal_Year_Offset__c,
            config.Renewal_Deadline_Month__c - 1,
            config.Renewal_Deadline_Day__c
        );

        // Months from allocation start to validity end (inclusive)
        const monthsBetween = this.monthDiff(allocationDate, validityEnd);

        this.calculation = {
            ...this.calculation,
            monthsBetween,
            cycleLabel      : config.Cycle_Label__c,
            allocationDate  : this.formatDate(allocationDate),
            validityEnd     : this.formatDate(validityEnd),
            renewalDeadline : this.formatDate(renewalDeadline)
        };
    }

    // Inclusive month count between two dates
    monthDiff(start, end) {
        return (
            (end.getFullYear() - start.getFullYear()) * 12 +
            (end.getMonth() - start.getMonth()) + 1
        );
    }

    formatDate(date) {
        return date.toLocaleDateString('en-IN', {
            day  : '2-digit',
            month: 'short',
            year : 'numeric'
        });
    }

    // ─── Wire: Picklist ───────────────────────────────────────────────────────

    @wire(getObjectInfo, { objectApiName: Contact_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: ContactRole
    })
    getRoleList({ error, data }) {
        if (data) {
            this.roleOptions = [
                { label: '--None--', value: '' },   // 👈 Add this line
                ...data.values
            ];
        } else if (error) {
            console.error(error);
        }
    }

    // ─── Wire: SP Details ─────────────────────────────────────────────────────

    @wire(getSPDetails, { userId: USER_ID })
    serviceProviders({ error, data }) {
        if (data) {
            this.spDetails = data;
            this.spCounselors = data.counselors.map(el => ({
                key      : el.Id,
                name     : el.Full_Name__c,
                email    : el.Email__c,
                code     : el.Name,
                selected : false,
                role     : '',
                initials : this.getInitials(el.Full_Name__c),
                cardClass: 'cp-tile'
            }));
        } else if (error) {
            console.dir(error);
        }
    }

    // Helper: build initials from full name
    getInitials(name) {
        if (!name) return '?';
        const parts = name.trim().split(' ');
        return parts.length >= 2
            ? (parts[0][0] + parts[parts.length - 1][0]).toUpperCase()
            : parts[0].substring(0, 2).toUpperCase();
    }

    // ─── Handlers ─────────────────────────────────────────────────────────────

    handleCodeChange = (event) => {
        this.password = event.detail.value;
    }

   // Updated handleClick — toggles cardClass reactively
    handleClick(event) {
        const value = event.currentTarget.dataset.value;
        let profileCount = this.calculation.noOfProfiles;

        this.spCounselors = this.spCounselors.map(cp => {
            if (cp.key === value) {
                const selected = !cp.selected;
                profileCount = selected ? profileCount + 1 : profileCount - 1;
                return { ...cp, selected, cardClass: selected ? 'cp-tile cp-tile--selected' : 'cp-tile' };
            }
            return cp;
        });

        this.calculation = { ...this.calculation, noOfProfiles: profileCount };
        this.calculateTotalAmount();
    }

    handleChange(event) {
        if (event.target.name === 'undertakingForLicense') {
            this.allowProceed = event.target.checked;
        } else if (event.target.name === 'role') {
            const key = event.currentTarget.dataset.key;
            this.spCounselors = this.spCounselors.map(cp =>
                cp.key === key ? { ...cp, role: event.target.value } : cp
            );
        }
    }

    // ─── Calculation ──────────────────────────────────────────────────────────

    calculateTotalAmount() {
        const { noOfProfiles, perMonth, monthsBetween } = this.calculation;
        const amount = parseFloat(
            (noOfProfiles * perMonth * monthsBetween * 1.18).toFixed(2)
        );
        this.calculation = {
            ...this.calculation,
            amount,
            show: amount > 0
        };
    }

    // ─── Save / Payment ───────────────────────────────────────────────────────

    saveCenterDetailsOnlineMethod() {
        const cpusers = {};

        for (const cp of this.spCounselors) {
            if (cp.selected) {
                if (!cp.role) {
                    this.showMessage('Error', 'Please select role for all selected counsellors', 'error');
                    return;
                }
                cpusers[cp.key] = cp.role;
            }
        }

        const payload = {
            numberOflicense: this.calculation.noOfProfiles,
            amount         : this.calculation.amount,
            cpusers        : JSON.stringify(cpusers),
            centerId       : this.spDetails.Id,
            licenseRequestQuarter : this.calculation.cycleLabel,
            allocationDate  : this.formatToSalesforceDate(this.calculation.allocationDate),
            validityEndDate : this.formatToSalesforceDate(this.calculation.validityEnd),
            renewalDeadline : this.formatToSalesforceDate(this.calculation.renewalDeadline)
        };

        // console.log('Payload for saving center details:', JSON.stringify(payload));

        saveCentersDetailsForOnline({ payload: payload })
        .then(result => {
            if (result != null) {
                this.showMessage('Record updated successfully!', this.calculation.noOfProfiles, 'success');
                window.open(`${SITE_URL}AdditionalPaymentPage?id=${result}`, '_self');
            }
        })
        .catch(error => {
            const message = error?.body?.message || error?.message || JSON.stringify(error);
            centerId       : this.spDetails.Id
        })
        .then(result => {
            if (result != null) {
                this.showMessage('Record updated successfully!', this.calculation.noOfProfiles, 'success');
                window.open(`${SITE_URL}AdditionalPaymentPage?id=${result}`, '_self');
            }
        })
        .catch(error => {
            const message = error?.body?.message || error?.message || JSON.stringify(error);
            this.showMessage('Error while updating the record!', message, 'error');
            console.error('Error in Apex call:', message);
        });
    }

    rollbackChangesForIcpayment() {
        rollbackDebitShareEntry({ centerId: this.spDetails.Id })
        .then(result => {
            if (result != null) {
                this.showMessage('Rollback Changes done!', result, 'warning');
            }
        })
        .catch(error => {
            this.showMessage('Error', 'Error while deleting the record!', 'error');
            console.log(error);
        });
    }

    formatToSalesforceDate(inputDate) {
        const months = {
            Jan: '01', Feb: '02', Mar: '03', Apr: '04',
            May: '05', Jun: '06', Jul: '07', Aug: '08',
            Sep: '09', Oct: '10', Nov: '11', Dec: '12'
        };

        const [day, monthStr, year] = inputDate.split(' ');

        const month = months[monthStr];

        return `${year}-${month}-${day.padStart(2, '0')}`;
    }

    createIcdebitShare() {
        DebitShareEntry({ AEPId: this.spDetails.Id, licensesFee: this.calculation.amount })
        .then(result => {
            if (result != null) {
                const parts = result.split(' ');
                this.ichareId = parts[1];
                if (result.indexOf('success') > -1) {
                    this.showMessage('Record saved successfully!', result, 'success');
                } else if (result === 'No Credit Found to Debit Licenses Fee') {
                    this.showMessage('Please choose online payment method to pay', result, 'error');
                } else {
                    this.showMessage('Something went wrong.', result, 'error');
                }
            }
        })
        .catch(error => {
            this.showMessage('Error while updating the record!', 'error in createIcdebitShare', 'error');
            this.rollbackChangesForIcpayment();
            console.log(error);
        });
    }

    validatePassword() {
        this.isAuthLoading = true;
        this.authError = false;
        validatePassword({ spId: this.spDetails.Id, password: this.password })
            .then(result => {
                if (result) {
                    this.isVerified = true;
                    this.authError = false;
                } else {
                    this.authError = true;
                }
            })
            .catch(() => {
                this.authError = true;
            })
            .finally(() => {
                this.isAuthLoading = false;
            });
    }

    // Try Again — clears password and error, stays on auth screen
    handleTryAgain() {
        this.password = '';
        this.authError = false;
        // Clear the input field value via template ref
        const pwdInput = this.template.querySelector('lightning-input[name="password"]');
        if (pwdInput) pwdInput.value = '';
    }

    // Enter key support on password field
    handlePasswordKeydown(event) {
        if (event.key === 'Enter') {
            this.validatePassword();
        }
    }

    showMessage(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}