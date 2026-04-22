import { LightningElement, wire, track, api } from 'lwc';
import { getObjectInfo, getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import CASE_OBJECT from '@salesforce/schema/Case';
import { CloseActionScreenEvent } from 'lightning/actions';
import createCase from '@salesforce/apex/InternalTicketHandler.createCase';
import uploadFiles from '@salesforce/apex/InternalTicketHandler.uploadFiles';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import fetchRecordDetails from '@salesforce/apex/InternalTicketHandler.fetchRecordDetails';

export default class LeadStudentTicketRequest extends LightningElement {

    @api recordId;
    @api caseRecordTypeId;
    @track studentCategoryOptions = [];
    @track studentSubCategoryOptions = [];
    @track allStudentPicklistValues = {};
    @track studentDependentOptionsMap = {};
    @track leadCategoryOptions = [];
    @track leadSubCategoryOptions = [];
    @track allLeadPicklistValues = {};
    @track leadDependentOptionsMap = {};
    @track objCase = {};
    @track filesUploaded = [];
    @track studentDetails = {};

    showSpinner = false;
    isStudent = false;
    isUploadFile = false;
    showUpload = false;
    caseRecordId; 

    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
        objectInfo;

    @wire(getPicklistValuesByRecordType, {
            objectApiName: CASE_OBJECT,
            recordTypeId: '$caseRecordTypeId'
        })
        picklistValuesHandler({ data, error }) {
            if (data) {
                // Get controlling and dependent picklist data of student category
                const studentCategoryData = data.picklistFieldValues.Student_Category__c;
                const studentSubCategoryData = data.picklistFieldValues.Student_Sub_Category__c;
    
                this.studentCategoryOptions =  [{
                    label: 'Select Category',
                    value: ''}].concat(studentCategoryData.values);
                this.allStudentPicklistValues = studentSubCategoryData.controllerValues; // key mapping for controlling values
                this.studentDependentOptionsMap = studentSubCategoryData.values; // full dependent picklist values

                // Get controlling and dependent picklist data of lead category
                const leadCategoryData = data.picklistFieldValues.Lead_Category__c;
                const leadSubCategoryData = data.picklistFieldValues.Lead_Sub_Category__c;
    
                this.leadCategoryOptions =  [{
                    label: 'Select Category',
                    value: ''}].concat(leadCategoryData.values);
                this.allLeadPicklistValues = leadSubCategoryData.controllerValues;
                this.leadDependentOptionsMap = leadSubCategoryData.values;
            } else if (error) {
                console.error(error);
            }
        }

    @wire(fetchRecordDetails, { recordId: '$recordId' })
    wiredRecordDetails({ error, data }) {
        if (data) {
            console.log('Record Details: ', data);
            this.studentDetails = data;
            this.isStudent = data.isStudent;
            this.caseRecordTypeId = data.caseRecordTypeId;
        } else if (error) {
            console.error('Error fetching record details: ', error);
        }
    }

    get acceptedFormats() {
		return ['.pdf', '.png', '.jpg', '.jpeg', '.doc', '.docx', '.ppt', '.pptx', '.xls', '.xlsx'];
	}
    
    get isStudentSubCategoryVisible() {
        if(this.studentSubCategoryOptions.length > 0) {
            return true;
        }
        return false;
    }

    get isLeadSubCategoryVisible() {
        if(this.leadSubCategoryOptions.length > 0) {
            return true;
        }
        return false;
    }

    get isOtherCategory() {
        const isStudent = this.isStudent;
        const categoryValue = isStudent ? this.objCase.Student_Category__c : this.objCase.Lead_Category__c;
        const categoryOptions = isStudent ? this.studentSubCategoryOptions : this.leadSubCategoryOptions;
        return categoryValue === 'Others' && categoryOptions.length === 0;
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        const value = event.target.value;
        this.objCase[field] = value;

        const subjectHandlers = {
            'Student_Category__c': () => {
                this.objCase.Subject = value;
                this.objCase.Student_Sub_Category__c = '';
                this.objCase.Student_Category_Other_Reason__c = '';
                this.filterDependentValues(value);
            },
            'Student_Sub_Category__c': () => {
                this.objCase.Subject = `${this.objCase.Student_Category__c} - ${value}`;
            },
            'Lead_Category__c': () => {
                this.objCase.Subject = value;
                this.objCase.Lead_Sub_Category__c = '';
                this.objCase.Student_Category_Other_Reason__c = '';
                this.filterDependentValues(value);
            },
            'Lead_Sub_Category__c': () => {
                this.objCase.Subject = `${this.objCase.Lead_Category__c} - ${value}`;
            },
            'Student_Category_Other_Reason__c': () => {
                const category = this.isStudent ? this.objCase.Student_Category__c : this.objCase.Lead_Category__c;
                this.objCase.Subject = `${category} - ${value}`;
            }
        };

        subjectHandlers[field]?.();
    }

    handleCheckChange(event) {
		this.isUploadFile = event.target.checked;
        if(!this.isUploadFile && this.filesUploaded.length > 0) {
			this.filesUploaded = [];
		}
	}

    filterDependentValues(selectedCategory) {
        this.studentSubCategoryOptions = [];
        this.leadSubCategoryOptions = [];
        if (selectedCategory) {
            if(this.isStudent) {
                const key = this.allStudentPicklistValues[selectedCategory];
                this.studentSubCategoryOptions = [{
                    label: 'Select Sub Category',
                    value: ''}].concat(this.studentDependentOptionsMap
                    .filter(opt => opt.validFor.includes(key))
                    .map(opt => ({ label: opt.label, value: opt.value })));
                if(this.studentSubCategoryOptions.length === 1) {
                    this.studentSubCategoryOptions = [];
                }
            } else {
                const key = this.allLeadPicklistValues[selectedCategory];

                this.leadSubCategoryOptions = [{
                    label: 'Select Sub Category',
                    value: ''}].concat(this.leadDependentOptionsMap
                    .filter(opt => opt.validFor.includes(key))
                    .map(opt => ({ label: opt.label, value: opt.value })));
                if(this.leadSubCategoryOptions.length === 1) {
                    this.leadSubCategoryOptions = [];
                }
            }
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
    
    // Handle the error response from insertCase
    handleErrorResponse(error) {
        let errorMessage = 'An unexpected error occurred.';
        if (error.body && error.body.message) {
            errorMessage = error.body.message;
        }
        return errorMessage;
    }

    attachFiles() {
        return uploadFiles({ files: this.filesUploaded, caseId: this.caseRecordId })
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

    handleSubmit() {
        this.validateForm()
            .then(() => this.prepareCaseData())
            .then(() => this.insertCase())  // Insert the case and get the record ID
            .then(recordId => this.handleInsertCaseSuccess(recordId))
            .catch(error => this.showError(error));
    }

    validateForm() {
        return new Promise((resolve, reject) => {
    
            const allFields = this.template.querySelectorAll('.required-field');
            let isValid = true;
    
            allFields.forEach(field => {
                if (!field.reportValidity()) {
                    isValid = false;
                }
            });
    
            if (!isValid) {
                return reject('Required fields are incomplete');
            }
    
            resolve();
        });
    }

    // Prepare the case data
    prepareCaseData() {
        this.objCase.RecordTypeId = this.caseRecordTypeId;
        this.objCase.Origin = 'Web';
        this.objCase.Student_Status__c = 'Open';
        this.objCase.Expected_Close_Date__c = this.getExpectedCloseDate();
        this.objCase.Original_Expected_Close_Date__c = this.objCase.Expected_Close_Date__c;
        this.objCase.ContactId = this.studentDetails.contactId || null;
        this.objCase.Lead__c = this.studentDetails.leadId || null;
        this.objCase.AccountId = this.studentDetails.accountId || null;
        this.objCase.SuppliedEmail = this.studentDetails.email || null;
        this.objCase.SuppliedName = this.studentDetails.studentName || null;
        this.objCase.IsStudent__c = this.isStudent;
        this.showSpinner = true;
        if(this.studentDetails.ownerId) {
            this.objCase.OwnerId = this.studentDetails.ownerId;
        }
    }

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
            return this.showError('Error in inserting case');
        }
        this.caseRecordId = recordId;
        return this.handleSuccess(); // Proceed to the success flow
    }
    
    // Handle success after case is inserted
    async handleSuccess() {
        try {
            // Attach files if necessary
            if (this.isUploadFile) {
                await this.attachFiles();
            }
            // Proceed to finalization after files attached or if no files to upload
            this.finalizeSuccess(true);
        } catch (error) {
            this.showError(error);
        }
    }
    
    // Finalize success after owner update and file attachment (if any)
    finalizeSuccess(isSuccess) {
        this.showSpinner = false;
        if(!isSuccess) {
            this.showMessage('There was an issue processing your request.', 'warning', 'Error!');
        } else {
            this.showMessage('Your ticket has been raised successfully.', 'success', 'Success!');
        }
        this.closeQuickAction();
    }
    
    // Show an error message
    showError(error) {
        this.showSpinner = false;
        this.showMessage(error, 'error', 'Error!');
    }

    getExpectedCloseDate() {
        const today = new Date();
        let daysToAdd = 2; // Base rule: Expected close after 2 days
        
        for (let i = 1; i <= daysToAdd; i++) {
            const nextDay = new Date(today);
            nextDay.setDate(today.getDate() + i);
            
            // Get day of week (0 = Sunday, 6 = Saturday)
            const dayOfWeek = nextDay.getDay();
            
            // If it's a weekend day, add one more day to skip it
            if (dayOfWeek === 0 || dayOfWeek === 6) {
                daysToAdd++;
            }
        }
        
        const expectedCloseDate = new Date(today);
        expectedCloseDate.setDate(today.getDate() + daysToAdd);
        return expectedCloseDate;
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    isEmpty(str) {
        return (!str || str.length === 0 );
    }

    showMessage(msg, variant, title) {
        const evt = new ShowToastEvent({
            title: title,
            message: msg,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}