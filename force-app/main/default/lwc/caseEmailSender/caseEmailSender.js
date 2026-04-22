import { LightningElement, api, track, wire } from 'lwc';
import getCaseDetail from '@salesforce/apex/CaseEmailSender.getCaseDetail';
import sendEmail from '@salesforce/apex/CaseEmailSender.sendEmail';
import SupportHeadEmail from '@salesforce/label/c.SupportHeadEmail';
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import userEmailFIELD from '@salesforce/schema/User.Email';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class CaseEmailSender extends LightningElement {
    isValidCCEmail = true;
    @api recordId; // Case Id
    @track emailList = [];
    @track body = '';
    @track ccEmails = '';
    @track objCase;
    @track currentUserEmail = '';
    @track closeDate = '';
    maxEmails = 10;
    isLoading = false;

    connectedCallback() {
        // Initialize ccEmails with Support Head Email
        this.ccEmails = SupportHeadEmail;
        this.emailList.push(SupportHeadEmail);
    }

    addEmailToList(email) {
        if (!email) return false;
        const trimmed = String(email).trim();
        if (!this.validateEmails(trimmed)) return false;
        if (this.emailList.includes(trimmed)) return false;
        if (this.emailList.length >= this.maxEmails) return false;
        this.emailList.push(trimmed);
        this.ccEmails = this.emailList.join(', ');
        return true;
    }

    @wire(getRecord, { recordId: Id, fields: [userEmailFIELD] })
    currentUserInfo({ error, data }) {
        if (data) {
            try {
                const email = data?.fields?.Email?.value;
                if (email) {
                    this.addEmailToList(email);
                }
            } catch (e) {
                console.error('Error processing current user info:', e);
            }
        } else if (error) {
            console.error('Error fetching current user info:', error);
        }
    }

    @wire(getCaseDetail, { caseId: '$recordId' })
    wiredCase({ error, data }) {
        if (data) {
            this.objCase = data;
            try {
                this.closeDate = this.objCase?.Expected_Close_Date__c || '';
                const ownerEmail = this.objCase?.Owner?.Email;
                const originalOwnerEmail = this.objCase?.Original_Case_Owner__r?.Email;

                if (ownerEmail) {
                    this.addEmailToList(ownerEmail);
                }
                if (originalOwnerEmail) {
                    this.addEmailToList(originalOwnerEmail);
                }
            } catch (e) {
                console.error('Error processing case details:', e);
            }
        } else if (error) {
            console.error('Error fetching case details:', error);
        }
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        // if(field === 'body') {
        //     this.body = event.target.value;
        // }
        this[field] = event.target.value;
    }

    handleCCEmail(event) {
        const value = event.target.value;
        this.ccEmails = value; // Keep updating the field value
        // Check if the input contains a comma and if the last character is a comma
        if (value.includes(',') || value.endsWith(',')) {
            this.processEmails(value);
        }
    }

    handleEmailBlur(event) {
        this.validateEmails(event.target.value);
        inputCmp.setCustomValidity('Please enter valid email addresses.');
    }

    // Trigger when the input loses focus or when Enter is pressed
    handleCCEmailBlur(event) {
        this.processEmails(event.target.value);
    }

    // Handle pressing Enter (to allow adding email immediately)
    handleCCEmailKeydown(event) {
        if (event.key === 'Enter') {
            this.processEmails(event.target.value);
        }
    }

    // Function to process the entered email(s)
    processEmails(emailInput) {
        try {
            const inputCmp = this.template.querySelector('.ccEmailField');
            const emails = emailInput.split(',').map(email => email.trim());

            // Reset flags and messages
            this.isValidCCEmail = true;
            inputCmp.setCustomValidity('');
            
            // Check if adding new emails would exceed the limit
            if (this.emailList.length >= this.maxEmails) {
                this.isValidCCEmail = false;
                inputCmp.setCustomValidity(`Maximum ${this.maxEmails} emails allowed.`);
                inputCmp.reportValidity();
                return;
            }

            // Temporarily store the valid emails
            const newEmailList = [];

            // Validate each email and add valid ones to the newEmailList
            emails.forEach(email => {
                if (email && this.emailList.length + newEmailList.length < this.maxEmails) {
                    if (this.validateEmails(email) && !this.emailList.includes(email)) {
                        newEmailList.push(email); // Add to the list if valid and not a duplicate
                    } else if (email && !this.emailList.includes(email)) {
                        this.isValidCCEmail = false; // Mark as invalid if not matching pattern
                    }
                }
            });

            // If there are valid emails, add them to the pills list and update ccEmails
            if (newEmailList.length > 0) {
                this.emailList = [...this.emailList, ...newEmailList];
                this.ccEmails = this.emailList.join(', '); // Update objCase value
            }

            // Display error if any email is invalid
            if (!this.isValidCCEmail) {
                inputCmp.setCustomValidity('Please enter valid email addresses.');
            }

            inputCmp.reportValidity();

            // Clear the input field only after adding valid emails
            if (this.isValidCCEmail) {
                inputCmp.value = ''; // Clear input for next email entry
            }

            console.log('Current Email List:', this.emailList);
        } catch (error) {
            console.error('Error processing emails:', error);
        }
    }

    validateEmails(email) {
        // Regular expression to validate email addresses
        const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
        return emailPattern.test(email);
    }

    // Handle removal of emails from the pill
    handleRemoveEmail(event) {
        const emailToRemove = event.target.dataset.eid;

        // Remove email from the emailList and update ccEmails
        this.emailList = this.emailList.filter(email => email !== emailToRemove);
        this.ccEmails = this.emailList.join(', '); // Update objCase with the updated list
    }

    clearFields() {
        this.body = '';
        this.ccEmails = '';
        this.emailList = [];
    }

    async sendEmail() {
        try {
            if (!this.body || this.body.trim() === '') {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Email body cannot be empty.',
                    variant: 'error'
                }));
                return;
            }

            if(this.emailList.length === 0) {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Please add at least one CC email address.',
                    variant: 'error'
                }));
                return;
            }

            if(this.closeDate === '' || this.closeDate == null) {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Please provide the Expected Close Date.',
                    variant: 'error'
                }));
                return;
            }

            this.isLoading = true;
            await sendEmail({ 
                caseId: this.recordId, 
                body: this.body,
                ccEmailAddress: this.ccEmails,
                closeDate: this.closeDate
            }).then(result =>{
                if(result) {
                    this.handleFinish();
                } else {
                    this.showToast('Error', 'Email not sent successfully.', 'error');
                    this.isLoading = false;
                }
            }).catch(error => {
                this.showToast('Error', error.body?.message || error.message, 'error');
                this.isLoading = false;
            });
        } catch (error) {
            this.showToast('Error', error.body?.message || error.message, 'error');
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
        setTimeout(() => {
            window.location.reload();
        }, 300);
    }

    handleFinish() {
        this.isLoading = false;

        this.showToast('Success', 'Email sent successfully!', 'success');

        // Close the quick action
        this.dispatchEvent(new CloseActionScreenEvent());

        // Soft refresh the record page without reloading entire browser
        setTimeout(() => {
            window.location.reload();
        }, 500);
    }
}