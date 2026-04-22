import { LightningElement, track, wire } from 'lwc';
import CASE_OBJECT from '@salesforce/schema/Case';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import CATEGORY_NAME from '@salesforce/schema/Case.Internal_Category__c';
import CASE_TYPE from '@salesforce/schema/Case.Type';
import LightningAlert from "lightning/alert";
import { NavigationMixin } from 'lightning/navigation';
import createCase from '@salesforce/apex/InternalTicketHandler.createCase';
import uploadFiles from '@salesforce/apex/InternalTicketHandler.uploadFiles';
import fetchCaseOwner from '@salesforce/apex/InternalTicketHandler.fetchQueues';
import addCaseTeamEditor from '@salesforce/apex/InternalTicketHandler.addCaseTeam';
import fetchROName from '@salesforce/apex/InternalTicketHandler.fetchROName';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import USERPROFILE_NAME from '@salesforce/schema/User.Profile.Name';
import NAME_FIELD from '@salesforce/schema/User.Name';

export default class RaiseInternalTicket extends NavigationMixin(LightningElement) {

    showSpinner = true;
    isValidCCEmail = true;
    internalRecordTypeId = '';
    isUploadFile = false;
    categories;
    types;
    recordId;
    mapOfQueues = {};
    isSPPRofile = false;
    subSubCategoryOptions = [{ label: 'None', value: '' }];
    currentUserName;
    ccEmailPlaceholder = 'Enter email ids separated by commas';
    isCategoryRO = false;

    @track objCase = {
        Type: '',
        Internal_Category__c: '',
        Internal_Sub_Category__c: '',
        CC_Emails__c : '',
        Description: '',
        AccountId: '',
        RecordTypeId: ''
    };

    @track filesUploaded = [];
    @track emailList = [];

    subCategoryOptions = [
            { label: 'None', value: '' },
            { label: 'Account & Identity Issues', value: 'Account & Identity Issues' },
            { label: 'Contact & Verification', value: 'Contact & Verification' },
            { label: 'Academic & Program Changes', value: 'Academic & Program Changes' },
            { label: 'Payments & Registration', value: 'Payments & Registration' },
            { label: 'Support & Admin', value: 'Support & Admin' }
        ];

    subSubCategoryOptionsMap = {
        'Account & Identity Issues' : [ 
                { label: 'None', value: '' },
                { label: 'DEB ID Issues/Verification', value: 'DEB ID Issues/Verification' },
                { label: 'ABC ID Issues', value: 'ABC ID Issues' },
                { label: 'Name Change', value: 'Name Change' },
                { label: 'DOB Change', value: 'DOB Change' },
                { label: 'Personal Details Update', value: 'Personal Details Update' }
            ],
        'Contact & Verification' : [ 
                { label: 'None', value: '' },
                { label: 'Email / Mobile Update', value: 'Email / Mobile Update' },
                { label: 'Send Email Verification Link', value: 'Send Email Verification Link' },
                { label: 'Video Verification', value: 'Video Verification' },
                { label: 'Mail Communication', value: 'Mail Communication' }
            ],
        'Academic & Program Changes' : [ 
                { label: 'None', value: '' },
                { label: 'Specialization Change', value: 'Specialization Change' },
                { label: 'Batch Change', value: 'Batch Change' },
                { label: 'Eligibility Criteria Change', value: 'Eligibility Criteria Change' },
                { label: 'Program Change', value: 'Program Change' },
                { label: 'Next Semester Registration', value: 'Next Semester Registration' }
            ],
        'Payments & Registration' : [ 
                { label: 'None', value: '' },
                { label: 'Payment Related', value: 'Payment Related' },
                { label: 'Loan Query', value: 'Loan Query' },
                { label: 'Loan Cancellation', value: 'Loan Cancellation' },
                { label: 'Scholarship', value: 'Scholarship' },
                { label: 'Registration Cancel', value: 'Registration Cancel' }
            ],
        'Support & Admin' : [ 
                { label: 'None', value: '' },
                { label: 'Document Query', value: 'Document Query' },
                { label: 'Lead Status Update', value: 'Lead Status Update' }
            ]
    };

    get acceptedFormats() {
		return ['.pdf', '.png', '.jpg', '.jpeg', '.doc', '.docx', '.ppt', '.pptx', '.xls', '.xlsx'];
	}

    get isCCEmailDisabled() {
        let ismaxLimitReached = this.emailList.length >= 5;
        this.ccEmailPlaceholder = 'Enter email ids separated by commas';
        if(ismaxLimitReached) {
            this.ccEmailPlaceholder = 'Maximum 5 email addresses allowed';
        } 
        return ismaxLimitReached;
    }

    connectedCallback() {
        this.resetForm();
    }

    @wire(getRecord, { recordId: USER_ID, fields: [USERPROFILE_NAME, NAME_FIELD]}) 
    userDetails({error, data}) {
        if (data) {
            this.currentUserName = data.fields.Name.value;
            if(data.fields.Profile.value.fields.Name.value === 'Service Provider Community User') {
                this.isSPPRofile = true;
                this.isCategoryRO = true;
                if(this.isSPPRofile) {
                    this.fetchROLabel();
                }
            }
        } else if (error) {
            console.log('Error fetching user profile: ', error);
        }
    }

    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    wiredObjectInfo({ error, data }) {
        if (data) {
            let objArray = data.recordTypeInfos;
            for (let i in objArray) {
                if (objArray[i].name === "Internal Ticket")
                    //eslint-disable-next-line @lwc/lwc/no-api-reassignments
                    this.internalRecordTypeId = objArray[i].recordTypeId;
            }
        } else if (error) {
            console.log(JSON.stringify(error))
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$internalRecordTypeId', fieldApiName: CATEGORY_NAME })
    async picklistCategoryResults({ error, data }) {
        if (data) {
            this.categories = [{ label: 'None', value: '' }];
            data.values.forEach(category => {
                const options = { 'label': category.label, 'value': category.value };
                this.categories = [ ...this.categories, options ];
            });
            this.showSpinner = false;
        } else if (error) {
            console.log(JSON.stringify(error));
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$internalRecordTypeId', fieldApiName: CASE_TYPE })
    async picklistTypeResults({ error, data }) {
        if (data) {
            this.types = [{ label: 'None', value: '' }];
            data.values.forEach(type => {
                const options = { 'label': type.label, 'value': type.value };
                this.types = [ ...this.types, options ];
            });
            this.showSpinner = false;
        } else if (error) {
            console.log(JSON.stringify(error));
        }
    }

    @wire(fetchCaseOwner)
    wiredFetchCaseOwner({ error, data }) {
        if (data) {
            this.mapOfQueues = data;
        } else if (error) {
            console.log('Error fetching Case Owner (Queue) Id: ', error);
        }
    }

    resetForm() {
        this.objCase.Type = '';
        this.objCase.Internal_Category__c = '';
        this.objCase.Internal_Sub_Category__c = '';
        this.objCase.CC_Emails__c = '';
        this.objCase.Description = '';
        this.emailList = [];
        this.filesUploaded = [];
        this.isUploadFile = false;
    }

    fetchROLabel() {
        fetchROName({ userId: USER_ID })
            .then(result => {
                let map = new Map([['West - Regional Sales', 'RO Mumbai'], ['North - Regional Sales', 'RO Delhi'], ['South - Regional Sales', 'RO Bengaluru'], ['East - Regional Sales', 'RO Kolkata']]);
                if(result !== null && map.has(result)) {
                    this.objCase.Internal_Category__c = map.get(result);
                }
            })
            .catch(error => {
                console.log('Error fetching RO Name: ', error);
            });  
    }

    handleChange(event) {
        this.objCase[event.target.dataset.field] = event.target.value;
        const roNames = ['RO Mumbai', 'RO Delhi', 'RO Bengaluru', 'RO Kolkata'];
        if(event.target.dataset.field === 'Internal_Category__c') {
            if(roNames.includes(event.target.value)) {
                this.isCategoryRO = true;
            } else {
                this.isCategoryRO = false;
            }
        }

        if(this.isCategoryRO && event.target.dataset.field === 'Internal_Sub_Category__c') {
            this.subSubCategoryOptions = this.subSubCategoryOptionsMap[event.target.value] || [];
            this.objCase.Internal_Category_Other_Reason__c = '';
        }
    }

    // Handle changes in the email input field
    handleCCEmail(event) {
        this.objCase.CC_Emails__c = event.target.value; // Keep updating the field value
    
        // Check if the input contains a comma and if the last character is a comma
        if (event.target.value.includes(',') || event.target.value.endsWith(',')) {
            this.processEmails(event.target.value);
        }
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
        const inputCmp = this.template.querySelector('.ccEmailField');
        const emails = emailInput.split(',').map(e => e.trim()).filter(e => e);

        const emailPattern = /^[a-zA-Z0-9._%+-]+@emeritus\.org$/;

        inputCmp.setCustomValidity('');

        const newEmailList = [];

        // 1️⃣ Validate format & duplicates
        for (const email of emails) {
            if (!emailPattern.test(email)) {
                inputCmp.setCustomValidity('Only @emeritus.org email addresses are allowed.');
                inputCmp.reportValidity();
                return;
            }

            if (!this.emailList.includes(email)) {
                newEmailList.push(email);
            }
        }

        // 2️⃣ Enforce MAX LIMIT (HIGHEST PRIORITY)
        if (this.emailList.length + newEmailList.length > 5) {
            inputCmp.setCustomValidity('Maximum 5 email addresses allowed.');
            inputCmp.reportValidity();
            return;
        }

        // 3️⃣ Update state
        if (newEmailList.length > 0) {
            this.emailList = [...this.emailList, ...newEmailList];
            this.objCase.CC_Emails__c = this.emailList.join(', ');
        }

        inputCmp.value = '';
        inputCmp.reportValidity();
    }



    // Handle removal of emails from the pill
    handleRemoveEmail(event) {
        const emailToRemove = event.target.dataset.eid;

        // Remove email from the emailList and update objCase.CC_Emails__c
        this.emailList = this.emailList.filter(email => email !== emailToRemove);
        this.objCase.CC_Emails__c = this.emailList.join(', '); // Update objCase with the updated list
    }

    handleCheckChange(event) {
		this.isUploadFile = event.target.checked;
        if(!this.isUploadFile && this.filesUploaded.length > 0) {
			this.filesUploaded = [];
		}
	}

    handleFileUploaded(event) {
		this.fileUploadError = '';
        var inputCmp = this.template.querySelector('.fileUpload');
        inputCmp.setCustomValidity('');
		if (event.target.files.length > 0) {
			const MAX_FILE_SIZE = (3 * 1024 * 1024);
			for (let i = 0; i < event.target.files.length; i++) {
				let file = event.target.files[i];
				if (file.size > MAX_FILE_SIZE) {
					// this.fileUploadError = 'File size exceeds the limit';
                    inputCmp.setCustomValidity('File size exceeds the limit');
				} else {
					let reader = new FileReader();
					reader.onload = () => {
						let base64 = 'base64,';
						let content = reader.result.indexOf(base64) + base64.length;
						let fileContents = reader.result.substring(content);
						var extension = file.name.split('.');
						if (!this.acceptedFormats.includes('.' + extension[extension.length - 1])) {
							// this.fileUploadError = 'Select file with valid extension';
                            inputCmp.setCustomValidity('Select file with valid extension');
						} else {
							this.filesUploaded.push({ pathOnClient: file.name, title: file.name, versionData: fileContents });
						}
					};
					reader.readAsDataURL(file);
				}
			}
		}
        inputCmp.reportValidity();
	}

    handleRemove(event) {
		let title = event.target.dataset.fid;
		let index = this.filesUploaded.findIndex(obj => obj.Title === title);
		this.filesUploaded.splice(index, 1);
	}

    handleSubmit() {
        this.validateForm()
            .then(() => this.prepareCaseData())
            .then(() => this.insertCase())  // Insert the case and get the record ID
            .then(recordId => this.handleInsertCaseSuccess(recordId))
            .catch(error => this.handleError(error));
    }
    
    // Validate the form fields
    validateForm() {
        return new Promise((resolve, reject) => {
            if (!this.isValidCCEmail) {
                this.showMessage('Please enter valid email addresses.', 'warning', 'Validation Failed!');
                return reject('Invalid email addresses.');
            }
    
            const allFields = this.template.querySelectorAll('.required-field');
            let isValid = true;
    
            allFields.forEach(field => {
                if (!field.reportValidity()) {
                    isValid = false;
                }
            });
    
            if (!isValid) {
                this.showMessage('Fill all the mandatory details', 'error', 'Fields Incomplete!');
                return reject('Required fields are incomplete');
            }
    
            resolve();
        });
    }
    
    // Prepare the case data
    prepareCaseData() {
        this.objCase.Subject = this.objCase.Internal_Sub_Category__c;
        if (this.isSPPRofile) {
            this.objCase.Subject = `${this.objCase.Internal_Sub_Category__c} - ${this.objCase.Internal_Category_Other_Reason__c}`;
        }
        this.objCase.RecordTypeId = this.internalRecordTypeId;
        this.objCase.OwnerId = this.mapOfQueues[this.objCase.Internal_Category__c] || '';
        this.objCase.Case_Initiated_By__c = USER_ID;
        this.objCase.Expected_Close_Date__c = this.getExpectedCloseDate();
        this.objCase.SuppliedName = this.currentUserName;
        this.objCase.Origin = 'Web';
        this.showSpinner = true;
    }

    getExpectedCloseDate() {
        let date = new Date();
        let businessDaysToAdd = 2;

        while (businessDaysToAdd > 0) {
            date.setDate(date.getDate() + 1);
            const day = date.getDay(); // 0 = Sun, 6 = Sat

            if (day !== 0 && day !== 6) {
                businessDaysToAdd--;
            }
        }

        return date.toISOString().split('T')[0];
    }
    
    // Insert the case and return the record ID
    insertCase() {
        return createCase({ objCase: this.objCase })
            .then(result => {
                return result;  // Return the RecordId
            })
            .catch(error => {
                console.log(error);
                this.errorMsg = this.handleErrorResponse(error);
                return Promise.reject(this.errorMsg); // Return a rejected promise with the error message
            });
    }
    
    // Handle the case insert success
    handleInsertCaseSuccess(recordId) {
        if (this.isEmpty(recordId)) {
            return this.handleError('Error in inserting case');
        }
        this.recordId = recordId;
        return this.handleSuccess(); // Proceed to the success flow
    }
    
    // Handle success after case is inserted
    handleSuccess() {
    
        // Attach files if necessary
        if (this.isUploadFile) {
            return this.attachFiles()
                .then(() => this.updateCaseOwner())
                .then(isSuccess => this.finalizeSuccess(isSuccess))
                .catch(error => this.showError(error));
        }
    
        // If no files to upload, directly update the case owner
        return this.updateCaseOwner()
            .then(isSuccess => this.finalizeSuccess(isSuccess))
            .catch(error => this.showError(error));
    }
    
    // Finalize success after owner update and file attachment (if any)
    finalizeSuccess(isSuccess) {
        this.showSpinner = false;
        let msg = '';
    
        if (this.objCase.Type === 'Feedback') {
            msg = `Thank you for your feedback for ${this.objCase.Subject}. We have taken note of it and forwarded it to the relevant teams.`;
            this.showMessage(msg, 'success', 'Success!');
        } else {
            this.showMessage('Your ticket has been raised successfully.', 'success', 'Success!');
        }
    
        if (!isSuccess) {
            this.showMessage(`Case didn't transfer to the function, Kindly raise it to System Admin.`, 'warning', 'Error!');
        } else {
            this.handleLightningNavigation('success');
        }
    }
    
    // Show an error message
    showError(error) {
        this.showSpinner = false;
        this.showMessage(error, 'error', 'Error!');
    }
    
    // Attach files and handle file upload
    attachFiles() {
        return uploadFiles({ files: this.filesUploaded, caseId: this.recordId })
            .then(result => {
                if (result === true) {
                    this.showUpload = false;
                }
            })
            .catch(error => {
                console.error('Error uploading files:', error);
                throw error;  // Rethrow the error for the calling function to catch
            });
    }
    
    // insert Case Team Viewer
    updateCaseOwner() {
        return addCaseTeamEditor({ caseId: this.recordId, userId: USER_ID })
            .then(result => {
                return result === 'Success'; // Return true/false depending on the result
            })
            .catch(error => {
                console.error('Error transferring case:', error);
                return false; // In case of error, return false
            });
    }
    
    // Handle errors and display messages
    handleError(error) {
        this.showSpinner = false;
        this.showMessage(error, 'error', 'Error!');
    }
    
    // Handle the error response from insertCase
    handleErrorResponse(error) {
        let errorMessage = 'An unexpected error occurred.';
        if (error.body && error.body.message) {
            errorMessage = error.body.message;
        }
        return errorMessage;
    }

    handleCancel() {
        this.handleLightningNavigation('cancel');
    }

    handleLightningNavigation(msg) {
        this.resetForm();
        if(msg === 'success') {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.recordId,
                    objectApiName: 'Case',
                    actionName: 'view'
                }
            });
        } else {
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes: {
                    objectApiName: 'Case',
                    actionName: 'list'
                },
                state: {
                    filterName: 'Recent' 
                }
            });
        }
	}

    showMessage(msg, theme, label) {
        LightningAlert.open({
            message: msg,
            theme: theme,
            label: label,
            variant: 'header',
        });
    }

    isEmpty(str) {
        return (!str || str.length === 0 );
    }
}