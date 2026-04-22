import { LightningElement, track } from 'lwc';
import getSchoolList from '@salesforce/apex/CreateInvoiceButtonFinanceHandler.getSchoolList';
import getSpSharesData from '@salesforce/apex/CreateInvoiceButtonFinanceHandler.getSpSharesData';
import createSpInvoice from '@salesforce/apex/CreateInvoiceButtonFinanceHandler.createSpInvoice';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CreateInvoiceButtonFinanceTeam extends LightningElement {

    @track schoolOption = [];
    @track searchFilter = { monthYear: '', schoolId:'',month:'',year:''};
    @track createInvoiceButton = false;
    @track spShareData ;
    @track selectedSharesIds = [] ;
    @track spShareDataColumns = [
        { label: 'Service Provider Name', fieldName: 'serviceProvider'},
        { label: 'University', fieldName: 'school' },
        { label: 'Month', fieldName: 'month'},
        { label: 'Year', fieldName: 'year'},
        { label: 'Credit', fieldName: 'credit'},
        { label: 'Debit', fieldName: 'debit'},
        { label: 'Net Amount', fieldName: 'netAmount'},
    ];

    connectedCallback(){
        this.getSchoolList();
    }


    getSchoolList() {
        console.log('Loading Schools....');
        
        getSchoolList().then(result => {
            this.schoolOption = result;
            console.log('School Loaded -->'+JSON.stringify(this.schoolOption)); 
        })
        .catch(error => {
            console.log(error);
        });
    }

    handleSearchChange(event) {
        let field = event.target.dataset.name;  
        // console.log('field-->'+field);
        if(field === 'monthYear'){
            this.getMonthYear(event.detail.value);
        }
                  
		if ({}.hasOwnProperty.call(this.searchFilter, field)) {
           	this.searchFilter[field] = event.detail.value;
            // console.log('Selected Value-->'+event.detail.value);
		}
    }

    getMonthYear(monthYear){
        const [year, month] = monthYear.split("-");
        const monthName = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];

        this.searchFilter.month = monthName[parseInt(month, 10) - 1];
        this.searchFilter.year = year;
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

    handleSearch(){
        if (!this.formValidate()) {
			return;
        }

        console.log('Searching....');
        console.log('Search Filter are -->'+JSON.stringify(this.searchFilter));
        getSpSharesData({ month : this.searchFilter.month, year : this.searchFilter.year, schoolId : this.searchFilter.schoolId })
        .then(result => {
            this.spShareData = result;
            console.log('SP Share Data  --> '+JSON.stringify(this.spShareData));
        })
        .catch(error => {
            console.log(error);
        });
    }

    getSelectedIds(event){
        const selectedRows = event.detail.selectedRows;
        console.log('selectedRows-->'+JSON.stringify(selectedRows));
        this.selectedSharesIds = selectedRows.map(row => row.key);
        console.log('selectedSharesIds-->'+this.selectedSharesIds);
        this.createInvoiceButton = true; 
    }

    handleCreateInvoice(){
        console.log('Confirmation for Create Invoice');
        if (confirm("Kindly confirm if you want to proceed for invoice generation for the selected service provider(s) for the given month/year.") == true) {
            console.log('Confirmed');
            this.createSpInvoice();
        } else {
            console.log('Not Confirmed..');
        }       
    }

    createSpInvoice(){
        console.log('Creating Invoice for this Ids...'+this.selectedSharesIds);
        
        createSpInvoice({spShareIDs : this.selectedSharesIds})
        .then(result => {
            if (result === 'success') {
                this.showMessage('Success','Invoice Created','success');
                window.location.reload();
            }
        })
        .catch(error => {
            console.log(error);
            this.showMessage('Error',error,'error');
        })
    }


    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,   
            message: message,
            variant: variant
        }));
    }
}