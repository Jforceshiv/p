import { LightningElement, track } from 'lwc';
import getStudentData from '@salesforce/apex/ReconciliationReportHandler.getReconciliationReport';
import getSchoolList from '@salesforce/apex/SPTransactionDashboardHandler.getSchoolList';
import getProgramList from '@salesforce/apex/SPTransactionDashboardHandler.getProgramList';

const columns = [
    { label: 'Reference Number', fieldName: 'referenceNo', wrapText: true, initialWidth: 150 },
    { label: 'Application Confirmation Number', fieldName: 'applicationConfirmationNumber', wrapText: true, initialWidth: 150 },
    { label: 'Student Name', fieldName: 'name', wrapText: true, initialWidth: 150 },
    { label: 'Email Id', fieldName: 'email', wrapText: true, initialWidth: 150 },
    { label: 'State', fieldName: 'state', wrapText: true, initialWidth: 150 },
    { label: 'Country', fieldName: 'country', wrapText: true, initialWidth: 150 },
    { label: 'SPO Number', fieldName: 'spoNumber', wrapText: true, initialWidth: 150 },
    { label: 'SP Name', fieldName: 'serviceProvider', wrapText: true, initialWidth: 150 },
    { label: 'SP GST Type', fieldName: 'spGSTType', wrapText: true, initialWidth: 150 },
    { label: 'School', fieldName: 'school', wrapText: true, initialWidth: 150 },
    { label: 'Program', fieldName: 'program', wrapText: true, initialWidth: 150 },
    { label: 'Batch Name', fieldName: 'batchId', wrapText: true, initialWidth: 150 },
    { label: 'Batch Start Date', fieldName: 'startDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Batch End Date', fieldName: 'endDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Created Date', fieldName: 'createdDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Account Created Date', fieldName: 'accCreatedDate', wrapText: true, initialWidth: 150 },
    { label: 'Admission Granted Date', fieldName: 'admissionConfirmationDate', type: 'date', wrapText: true, initialWidth: 150 },
    { label: 'Admission Fees', fieldName: 'admissionFees', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'List Fees', fieldName: 'listPrice', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Manual adjustments', fieldName: 'manualAdjustments', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Discount Type', fieldName: 'discountCode', wrapText: true, initialWidth: 150 },
    { label: 'Discount Amount', fieldName: 'discountAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Payable', fieldName: 'netPayable', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'GST', fieldName: 'gst', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Gross Payable', fieldName: 'grossPayable', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Admission Granted', fieldName: 'admissionStatus', wrapText: true, initialWidth: 150 },
    { label: 'Bank Receipts', fieldName: 'bankReceiptsCollection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'VTOP', fieldName: 'vtopCollection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Razorpay', fieldName: 'razorpayCollection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Loan', fieldName: 'loanCollection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Other mode of collection', fieldName: 'otherCollection', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Refund Percentage', fieldName: 'refundPercentage', wrapText: true, initialWidth: 150, cellAttributes:{alignment: 'right'} },
    { label: 'Refund Amount', fieldName: 'refundAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Subvention Amout', fieldName: 'netSubventionAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Gross Subvention Amout', fieldName: 'grossSubventionAmount', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Gross Collections', fieldName: 'grossCollections', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'PG Fee Charges', fieldName: 'feeChange', type: 'currency', wrapText: true, initialWidth: 100, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Tax on PG Fee Charges', fieldName: 'tax', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Balance', fieldName: 'balance', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net Collections', fieldName: 'netCollections', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'SP share on New Collection', fieldName: 'spShareProcessed', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Net SP Share', fieldName: 'spSharePending', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'SP Share Disbursed', fieldName: 'spShareDisbursed', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'ESPL Revenue', fieldName: 'esplRevenue', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'ESPL Cost', fieldName: 'esplCost', type: 'currency', wrapText: true, initialWidth: 150, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0 } },
    { label: 'Total Collections In USD', fieldName: 'netCollectionInUSD', type: 'currency', wrapText: true, initialWidth: 150, cellAttributes:{ alignment: 'left' }, typeAttributes: { minimumFractionDigits: 0, maximumFractionDigits: 0, currencyCode: 'USD', step: '0.001' } }

];

export default class ReconciliationReport extends LightningElement {
    hasData = false;
    data = [];
    schoolOptions = [];
    programOptions = [];
    columns = columns;
    showFilter = true;
    isLoading = false;
    @track searchFilter = { 
        fromMonthYear: '', 
        toMonthYear: '', 
        isCreatedDate: false,
        schoolId: '', 
        programId: '' 
    };

    @track summary = {
        totalRecords: 0,
        grossCollections: 0,
        spShareProcessed: 0,
        spSharePending: 0,
        netPayable: 0,
        balance: 0
    };

    connectedCallback() {
        this.getSchoolList();
    }

    getSchoolList(){
        getSchoolList()
        .then(result => {
            result.forEach(e => {
                if(e.label === 'VIT' || e.label === 'UMASS') {
                    const option ={
                        label: e.label,
                        value: e.value
                    }
                    this.schoolOptions = [...this.schoolOptions,option];
                }
                
            });   
        })
        .catch(error => {
            console.log(error);
        });
    }

    getProgramList(value){
        this.programOptions = [];
        getProgramList({schoolId : value})
        .then(result => {
            result.forEach(e => {
                const option ={
                    label: e.label,
                    value: e.value
                }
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
        this.resetDataFields();

        // Create the wrapper object and pass the data to the Apex method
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
    
                // Use reduce to accumulate summary data in one go
                if (this.data.length > 0) {
                    this.hasData = true;
                    this.summary = result.reduce((acc, e) => {
                        acc.grossCollections += e.grossCollections || 0;
                        acc.spShareProcessed += e.spShareProcessed || 0;
                        acc.spSharePending += e.spSharePending || 0;
                        acc.netPayable += e.netPayable || 0;
                        acc.balance += e.balance || 0;
                        return acc;
                    }, { ...this.summary }); // Preserve existing summary structure
    
                    // Format summary values
                    this.summary.grossCollections = `₹${(parseFloat(this.summary.grossCollections)).toFixed(2)}`;
                    this.summary.spShareProcessed = `₹${(parseFloat(this.summary.spShareProcessed)).toFixed(2)}`;
                    this.summary.spSharePending = `₹${(parseFloat(this.summary.spSharePending)).toFixed(2)}`;
                    this.summary.netPayable = `₹${(parseFloat(this.summary.netPayable)).toFixed(2)}`;
                    this.summary.balance = `₹${(parseFloat(this.summary.balance)).toFixed(2)}`;
                    this.summary.totalRecords = this.data.length;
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
            // this.showFilter = !this.showFilter;
            location.reload()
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

    resetDataFields() {
        this.data = [];
        this.searchFilter 
        this.hasData = false;
        this.summary = {
            totalRecords: 0,
            grossCollections: 0,
            spShareProcessed: 0,
            spSharePending: 0,
            netPayable: 0,
            balance: 0
        };
    }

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