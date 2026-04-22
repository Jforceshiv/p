import { LightningElement, api, track, wire } from 'lwc';
import USER_ID from '@salesforce/user/Id';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import { getRecord } from 'lightning/uiRecordApi';
import validatePassword from '@salesforce/apex/SPTransactionDashboardHandler.validatePassword';
import getServiceProviderDeatils from '@salesforce/apex/SPTransactionDashboardHandler.getServiceProviderDeatils';
import getSchoolList from '@salesforce/apex/SPTransactionDashboardHandler.getSchoolList';
import getProgramList from '@salesforce/apex/SPTransactionDashboardHandler.getProgramList';
import getPaymentDetails from '@salesforce/apex/SPTransactionDashboardHandler.getPaymentDetails';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { formatDate } from 'lightning/utils';

const excelHeader = {"Record ID":"key",
    "Service Provider" :"sPName",
    "Vendor Name" : "companyName",
    "Service Provider Onboarding" : "sPO",
    "Date":"date",
    "Month":"month",
    "Year":"year",
    "Narration":"narration",
    "Reference Number":"referenceNumber",
    "Application Confirmation Number":"applicationConfirmationNumber",
    "Application Confirmation Date":"applicationConfirmationDate",
    "School":"school",
    "Program":"program",
    "Transaction Type":"transactionType",
    "Actual Amount":"actualAmount",
    "Product Amount":"productAmount",
    "Commission":"commission",
    "Credit Amount":"credit",
    "Debit Amount":"debit",
    "Closing Balance":"balance",
 }

export default class SPTransactionDashboard extends LightningElement {

    @track userProfileName;
    @track sPOptions = [];
    @track schoolOptions =[];
    @track programOptions =[];
    @track searchFilter = { fromMonthYear: '', toMonthYear: '', serviceProviderId: '', schoolId:'', programId:'' };
    @track paymentRecords = [];
    @track totalCredit = 0 ;
    @track totalDebit = 0 ;
    @track hasData = false;
    @track password =''
    totalDebit = 0;
    totalCredit = 0;
    @track isServiceProvider = false;
    excelHeader = excelHeader;
    @track isCSVVisble = false;

    
   
    @wire(getRecord, { recordId: USER_ID, fields: [ProfileName]}) 
    userDetails({error, data}) {
        if (data) {
            this.userProfileName = data.fields.Profile.value.fields.Name.value; 
            // console.log('userProfileName-->' + this.userProfileName);
                
            if(this.userProfileName == 'Regional Office' || this.userProfileName == 'Service Provider Community User'){
                this.isServiceProvider = true;
            }else{
                this.isCSVVisble = true;
                this.getServiceProviderDeatils();
                this.getSchoolList();
            }                     
            
        } else if (error) {
            console.log(error); 
        }
    }

    handleCodeChange = (event) => {
        this.password = event.detail.value;
        // console.log('password-->'+this.password);
        
    } 

    validatePassword(){
        validatePassword({userId: USER_ID,password: this.password})
        .then(result => {
            // console.log('result-->'+result);
            if(result == true){
                this.isServiceProvider = false;
                this.getServiceProviderDeatils();
                this.getSchoolList();
            }else{
                this.showMessage('Error', 'Invalid Password', 'error');
            }
            
        })
        .catch(error => {
            console.log(error);
        });
    }

    getServiceProviderDeatils(){
        getServiceProviderDeatils({userId: USER_ID,profileName :this.userProfileName })
        .then(result => {
            // console.log('SP result-->'+result.length);
            result.forEach(e => {
                const option ={
                    label: e.label,
                    value: e.value
                }
                // console.log('e.label-->'+e.label+'-- e.value-->'+ e.value);
                
                
                this.sPOptions = [...this.sPOptions,option];
                // console.log('sPOptions-->'+this.sPOptions.length);            
            });      
        })
        .catch(error => {
            console.log(error);
        });
    }

    getSchoolList(){
        getSchoolList()
        .then(result => {
            // console.log('School result-->'+result.length);
            result.forEach(e => {
                const option ={
                    label: e.label,
                    value: e.value
                }
                this.schoolOptions = [...this.schoolOptions,option];
                // console.log('schoolOptions-->'+this.schoolOptions.length);            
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
            // console.log('Program result-->'+result.length);
            result.forEach(e => {
                const option ={
                    label: e.label,
                    value: e.value
                }
                this.programOptions = [...this.programOptions,option];
                // console.log('schoolOptions-->'+this.schoolOptions.length);            
            });   
        })
        .catch(error => {
            console.log(error);
        });
    }

    handleChange(event) {
        let field = event.target.dataset.name;  
        // console.log('field-->'+field);
                  
		if ({}.hasOwnProperty.call(this.searchFilter, field)) {
           	this.searchFilter[field] = event.detail.value;
            // console.log('Selected Value-->'+event.detail.value);
		}
        if (field === 'schoolId') {
            this.getProgramList(event.detail.value);
        }
    }

   formattedDate(date) {
        // Formatting the date
        return new Intl.DateTimeFormat('en-US', {
            month: 'long',
            day: '2-digit',
            year: 'numeric'
        }).format(new Date(date));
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

    

    handleClick(){
        // console.log("Handle CLick is called");
        
        if (!this.formValidate()) {
			return;
        } 
        
        // console.log('SearchFilter-->'+JSON.stringify(this.searchFilter));

        getPaymentDetails({strWrapper : JSON.stringify(this.searchFilter)})
        .then(result => {
            // console.log('result-->'+result.length);
            this.paymentRecords = new Array(); 
                // console.log('result-->'+JSON.stringify(result));
                let closingBalance = 0;
                this.totalCredit = 0;
                this.totalDebit = 0;
                result.forEach(element => {  
                    
                    let type = element.Transaction_Type__c;
                    let credit,debit,date,dtVal;
                    
                    date = this.formattedDate(element.Date__c);
                    // console.log('date-->'+date);
                    
                    if(type && type.includes('Credit')) {
                        closingBalance = closingBalance + element.Amount__c;
                        credit = parseFloat(element.Amount__c).toFixed(2);
                        this.totalCredit = this.totalCredit + element.Amount__c;
                        
                    } else if(type && type.includes('Debit')) {
                        closingBalance = closingBalance - element.Amount__c;
                        debit = parseFloat(element.Amount__c).toFixed(2);
                        this.totalDebit = this.totalDebit + element.Amount__c;
                        
                    }
                    // console.log('element-->',JSON.stringify(element));

                    const paymentRecord ={
                        value: element, 
                        key: element.Id,
                        url: "/"+element.Id,
                        credit: credit, 
                        debit: debit,
                        date: date, 
                        sPName : element.SP_Payment_Share__r.Service_Provider__r.Name,
                        month : element.SP_Payment_Share__r.Payment_Month__c,
                        year : element.SP_Payment_Share__r.Payment_Year__c,
                        narration : element.Narration__c,
                        applicationConfirmationNumber : element.Account__r.Application_Confirmation_Number__c,
                        school : element.Account__r.School__r.Name,
                        program : element.Account__r.Program__r.Name,
                        transactionType : element.Transaction_Type__c,
                        actualAmount : element.Actual_Amount__c,
                        productAmount : element.Product_Amount__c,
                        commission : element.Commission_Percentage__c,
                        companyName : element.SP_Payment_Share__r.Service_Provider__r.Company_Name__c,
                        sPO : element.SP_Payment_Share__r.Service_Provider__r.Service_Provider_Onboarding__r.Name,
                        referenceNumber : element.Account__r.Reference_Number__c,
                        applicationConfirmationDate : element.Account__r.Admission_Confirmation_Date__c,
                        balance: parseFloat(closingBalance).toFixed(2),
                    } 
                    // console.log('element-->',JSON.stringify(paymentRecord));
                    this.paymentRecords = [...this.paymentRecords, paymentRecord];   
                    // console.log(' this.paymentRecords-->', this.paymentRecords);                      
                })
                this.hasData = true;
                this.totalCredit = this.totalCredit.toFixed(2);
                this.totalDebit = this.totalDebit.toFixed(2);
        })
        .catch(error => {
            console.log(error);
            console.log('error' + JSON.stringify(error));
        });
        console.log('paymentRecords-->',paymentRecords.length());
    }

    generateReport(){       
        let Uri = window.location.origin + '/apex/';
        let url = `${Uri}SPPaymentReport?Info=${this.searchFilter.serviceProviderId}&sId=${this.searchFilter.schoolId}&prgId=${this.searchFilter.programId}&from=${this.searchFilter.fromMonthYear}&to=${this.searchFilter.toMonthYear}`;
        // console.log(url);
        window.open(url);
    }

    handleExport() {
        console.log("Loading");
        
        this.exportCSVFile(this.excelHeader, this.paymentRecords, new Date().toJSON().slice(0,10).replace(/-/g,'/'))
    }

    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }

    exportCSVFile(headers, totalData, fileTitle){
        // console.log('headers--->'+JSON.stringify(headers));
        // console.log('fileTitle--->'+fileTitle);
        // console.log('totalData--->'+JSON.stringify(totalData));
    
        if(!totalData || !totalData.length){
            return null
        }
        
        const jsonObject = JSON.stringify(totalData)
        const result = this.convertToCSV(jsonObject, headers)
        // console.log('result--->'+result);
        
        if(result === null) return
        // const blob = new Blob([result])
        const exportedFilename = fileTitle ? fileTitle+'.csv' :'export.csv'
        const link = window.document.createElement('a')
        link.href='data:text/csv;charset=utf-8,' + encodeURI(result);
        link.target="_blank"
        link.download=exportedFilename
        link.click()
        // console.log('link--->'+link);
        // console.log('link--->'+JSON.stringify(link));
    }

    convertToCSV(objArray, headers){
        // console.log('objArray-->'+JSON.stringify(objArray));
        // console.log('headers-->'+JSON.stringify(headers));
        
        
        const columnDelimiter = ','
        const lineDelimiter = '\r\n'
        const actualHeaderKey = Object.values(headers)
        const headerToShow = Object.keys(headers) 
        let str = ''
        str+=headerToShow.join(columnDelimiter) 
        str+=lineDelimiter
        const data = typeof objArray !=='object' ? JSON.parse(objArray):objArray
        // console.log('data-->',data);
        
    
        data.forEach(obj=>{
            let line = ''
            actualHeaderKey.forEach(key=>{
                if(line !=''){
                    line+=columnDelimiter
                }
                let strItem = obj[key]+''
                strItem = strItem == 'undefined' ? 'NA' : strItem;
                line+=strItem? strItem.replace(/,/g, ''):strItem
            })
            str+=line+lineDelimiter
        })
        // console.log("str", str)
        return str
    }

    
    
}