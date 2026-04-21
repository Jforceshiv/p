import { LightningElement, track } from 'lwc';
import getStudentData from '@salesforce/apex/ReconciliationReportHandler.getReconciliationReport';
import getSchoolList from '@salesforce/apex/SPTransactionDashboardHandler.getSchoolList';
import getProgramList from '@salesforce/apex/SPTransactionDashboardHandler.getProgramList';

const columns = [
    { label: 'Reference Number', fieldName: 'referenceNo', wrapText: true, initialWidth: 150 },
    { label: 'Application Confirmation Number', fieldName: 'applicationConfirmationNumber', wrapText: true, initialWidth: 150 },
    { label: 'Applicant Name', fieldName: 'name', wrapText: true, initialWidth: 150 },
    { label: 'Email Id', fieldName: 'email', wrapText: true, initialWidth: 150 },
    { label: 'Program', fieldName: 'program', wrapText: true, initialWidth: 150 },
    { label: 'Batch Id', fieldName: 'batchId', wrapText: true, initialWidth: 150 },
    { label: 'Batch Name', fieldName: 'batchName', wrapText: true, initialWidth: 150 },
    { label: 'Batch Start Date', fieldName: 'startDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Batch End Date', fieldName: 'endDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'State', fieldName: 'state', wrapText: true, initialWidth: 150 },
    { label: 'Country', fieldName: 'country', wrapText: true, initialWidth: 150 },
    { label: 'Account Created Date', fieldName: 'accCreatedDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Admissions Stage', fieldName: 'admissionStatus', wrapText: true, initialWidth: 150 },
    { label: 'Admission Confirmation Date', fieldName: 'admissionConfirmationDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Admission Fees', fieldName: 'admissionFees', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'List Fees', fieldName: 'listPrice', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Discount Type', fieldName: 'discountCode', wrapText: true, initialWidth: 150 },
    { label: 'Discount Amount', fieldName: 'discountAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Payable', fieldName: 'netPayable', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Collections', fieldName: 'netCollections', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Subvention Amount', fieldName: 'netSubventionAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Gross Subvention Amount', fieldName: 'grossSubventionAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net 1st Installment Collection', fieldName: 'sem1Collection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: '1st Installment Collection Date', fieldName: 'sem1PaymentDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Net 2nd Installment Collection', fieldName: 'sem2Collection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: '2nd Installment Collection Date', fieldName: 'sem2PaymentDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Net 3rd Installment Collection', fieldName: 'sem3Collection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: '3rd Installment Collection Date', fieldName: 'sem3PaymentDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Net 4th Installment Collection', fieldName: 'sem4Collection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: '4th Installment Collection Date', fieldName: 'sem4PaymentDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'PG Fee Charges', fieldName: 'feeChange', type: 'currency', wrapText: true, initialWidth: 100, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Tax on PG Fee Charges', fieldName: 'tax', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Balance', fieldName: 'balance', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Refund Percentage', fieldName: 'refundPercentage', wrapText: true, initialWidth: 150,cellAttributes:{alignment: 'right'} },
    { label: 'Refund Amount', fieldName: 'refundAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } }
];

export default class UmassBillingReport extends LightningElement {
    hasData = false;
        data = [];
        schoolId = '';
        schoolOptions = [];
        programOptions = [];
        columns = columns;
        showFilter = true;
        isLoading = false;
        isProgram = false;
        @track searchFilter = { 
            fromMonthYear: '', 
            toMonthYear: '', 
            isCreatedDate: true,
            schoolId: '', 
            programId: '' 
        };
        
        // @track summary = {
        //     totalRecords: 0,
        //     grossCollections: 0,
        //     spShareProcessed: 0,
        //     spSharePending: 0,
        //     netPayable: 0,
        //     balance: 0
        // };
        
        connectedCallback() {
            this.getSchoolList();
        }
        
        getSchoolList(){
                getSchoolList()
                .then(result => {
                    result.forEach(e => {
                        if(e.label === 'UMASS' || e.label === 'UMass') {
                            const option ={
                                label: e.label,
                                value: e.value
                            }
                            this.searchFilter.schoolId = e.value;
                            
                            
                        }
                        console.log('schoolId is -->',this.searchFilter.schoolId);
                        if(this.searchFilter.schoolId != null && this.searchFilter.schoolId != undefined && this.searchFilter.schoolId !='' && !this.isProgram ) {
                            this.isProgram = true;                       
                            this.getProgramList(this.searchFilter.schoolId);
                        }
                    });   
                })
                .catch(error => {
                    console.log(error);
                });
            }
        
            getProgramList(value){
                this.programOptions = [];
                console.log('Program Method value-->',value);
                // console.log('this.searchFilter.schoolId-->',this.searchFilter.schoolId);
                
                getProgramList({schoolId : value})
                .then(result => {
                    result.forEach(e => {
                        const option ={
                            label: e.label,
                            value: e.value
                        }
                        // console.log('programOptions are -->',this.programOptions);
                        
                        
                        this.programOptions = [...this.programOptions,option];
                    });   
                })
                .catch(error => {
                    console.log(error);
                });
            }
        
        fetchData() {
            this.showFilter = false;
            this.isLoading = true;
            // this.resetDataFields();
        
            // Create the wrapper object and pass the data to the Apex method
            console.dir('searchFilter-->',JSON.stringify(this.searchFilter));           
            getStudentData({ searchFilter : JSON.stringify(this.searchFilter) })
                .then(result => {
                    console.log('Student result-->' + result.length);
                    this.resetSerchFilter();
            
                    // Reduce redundancy by dynamically constructing the student record
                    result.forEach(e => {
                        const studentRecord = { id: e.Id };
            
                        this.columns.forEach(column => {
                            const fieldName = column.fieldName;
                            if (e[fieldName] !== undefined) {
                                studentRecord[fieldName] = e[fieldName];
                            }
                        });
            
                        // Add student record to data array
                        this.data = [...this.data, studentRecord];
                    });
                    if(this.data.length > 0) {
                        this.hasData = true;
                    }
            
                    
                this.isLoading = false;
            })
            .catch(error => {
                console.log(error);
                this.isLoading = false;
            });
        }
        
        handleClick(e) {
            let event = e.target.dataset.event;
            if(event === 'filters') {
                location.reload();
            } else if(event === 'submit') {
                if (!this.formValidate()) {
                    return;
                } 
                    
                this.fetchData();
            }
        }
        
        handleChange(event) {
            let field = event.target.dataset.name;  
                          
            if ({}.hasOwnProperty.call(this.searchFilter, field)) {
                this.searchFilter[field] = event.detail.value;
            }
            if (field === 'schoolId') {
                this.getProgramList(event.detail.value);
            }
        }
        
        handleCheckChange(event) {
            let field = event.target.dataset.name;
            this.searchFilter[field] = event.target.checked;
        }
        
        // resetDataFields() {
        //     this.data = [];
        //     this.searchFilter 
        //     this.hasData = false;
        //     this.summary = {
        //         totalRecords: 0,
        //         grossCollections: 0,
        //         spShareProcessed: 0,
        //         spSharePending: 0,
        //         netPayable: 0,
        //         balance: 0
        //         };
        // }
        
        resetSerchFilter() {
                this.searchFilter = {
                    fromMonthYear: '',
                    toMonthYear: '',
                    isCreatedDate: false,
                    schoolId: '',
                    programId: ''
                };
        }
        
            // Export the data to CSV when the button is clicked
        handleExport() {
            if (this.data && this.columns) {
                const csvContent = this.convertToCSV(this.data, this.columns);
                this.downloadCSV(csvContent);
            }
        }
            
            // Convert data to CSV format
        convertToCSV(data, columns) {
            let csv = '';
            const headers = columns.map(col => col.label); // Get column labels for the header row
            csv += headers.join(',') + '\n'; // Add header row
        
            data.forEach(row => {
                let rowData = columns.map(col => `"${row[col.fieldName] || ''}"`); // Wrap the values in quotes to handle commas or special characters
                csv += rowData.join(',') + '\n'; // Add row data
            });
        
            return csv;
        }
        
            // Download the CSV file
        downloadCSV(csvContent) {
            if(csvContent === null) return;
            const exportedFilename = 'exported_data.csv';
            const link = window.document.createElement('a');
            link.href='data:text/csv;charset=utf-8,' + encodeURI(csvContent);
            link.target="_blank";
            link.download=exportedFilename;
            link.click();
        }
        
        formValidate() {
            const allValid = [
                ...this.template.querySelectorAll('lightning-input, lightning-combobox')
            ].reduce((validSoFar, inputCmp) => {
                inputCmp.reportValidity();
                return validSoFar && inputCmp.checkValidity();
            }, true);
            return allValid;
        }
}