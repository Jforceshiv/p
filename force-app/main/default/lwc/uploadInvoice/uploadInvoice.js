import { LightningElement, track, api, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getInvoiceDetails from '@salesforce/apex/UploadInvoiceController.getInvoiceDetails';
import uploadFile from '@salesforce/apex/UploadInvoiceController.uploadFile';
import updateInvoice from '@salesforce/apex/UploadInvoiceController.updateInvoice';

export default class UploadInvoice extends LightningElement {
    @track showPopup = { title: '', message: '', variant: '' };
    @api parameters;
    @api recordId;
    centerName = '';
    isAlreadyUploaded = false;
    checkData = false;
    type = 'IN';

    @track invoiceUpload = {};
    @track creditNoteUpload = {};
    @track content = {};
    @track showPreviewModal = false;
    @track documentToShow = {file: null, isPdf: false};
    @track isCreditPresent = false;
    @track isDisabledInvoice = false;
    @track isDisabledCreditNote = false;

    @track objSPInvoice = {};
    @track isLoaded = false;

    get acceptedFormats() {
        return ['.pdf'];
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        // console.log(currentPageReference, 'currentPageReference', JSON.stringify(currentPageReference));
        // console.log(currentPageReference.attributes.recordId, 'recor');
        if (currentPageReference) {
            if (currentPageReference.attributes.recordId) {
                this.wireRecordId = currentPageReference.attributes.recordId;
            } else if (currentPageReference.state.recordId) {
                this.wireRecordId = currentPageReference.state.recordId;
            }
            // console.log('inside --> ', this.wireRecordId)
        }
    }

    connectedCallback(){
        
        
        // console.log('UploadInvoice --> ');
        // to set the recordId
        // if (this.recordId == '' || this.recordId == undefined || this.recordId == null) {
        //     var sPageURL = window.location.search.substring(1);
        //     var sURLVariables = sPageURL.split('&');
        //     for (var i = 0; i < sURLVariables.length; i++) {
        //       var sParameterName = sURLVariables[i].split('=');
        //       if (sParameterName[0] == 'recordId') {
        //         this.recordId = sParameterName[1];
        //       }
        //     }
        //   }
        //   if(this.recordId == '' || this.recordId == undefined || this.recordId == null){
        //     this.recordId = this.currentPageReference.state.c__recordId;
        //   }
        // console.log('recordId-->'+this.wireRecordId);
          this.getInvoiceDetails();
    }

    get isInvoice() {
        return this.type === 'IN' ? true : false;
    }

    handleUploadCreditNote(event){
        this.creditNoteUpload = null;
        this.documentToShow = {file:null, isPdf: false};
        if (event.target.files.length > 0) {
            let files = [];
            const MAX_FILE_SIZE = (2 * 1024 * 1024);
            for (var i = 0; i < event.target.files.length; i++) {
                let file = event.target.files[i];
                if (file.size > MAX_FILE_SIZE) {
                    // this.error = 'File size exceeds the limit';
                    this.showHtmlMessage('Error', 'File size exceeds the limit', 'error');
                } else {
                    let reader = new FileReader();
                    reader.onload = e => {
                        //console.log(reader, 'reader.result;')
                        let base64 = 'base64,';
                        let content = reader.result.indexOf(base64) + base64.length;
                        let fileContents = reader.result.substring(content);
                        var extension = file.name.split('.');
                        var lengthOfExtension = extension.length;
                        if (!this.acceptedFormats.includes('.' + extension[lengthOfExtension-1].toLowerCase())) {
                            // this.error = 'Select file with valid extension';
                            this.showHtmlMessage('Error', 'Select file with valid extension i.e.: pdf', 'error');
                        } else {
                            this.showPreviewModal= true;
                            this.creditNoteUpload = { PathOnClient: file.name, Title: file.name, VersionData: fileContents, recordId: this.recordId };
                            this.documentToShow = {file:reader.result, isPdf: extension[1].toLowerCase() == 'pdf' ? true : false};
                        }
                    };
                    reader.readAsDataURL(file);
                }
            }
        }
    }

    handleUploadInvoice(event) {
        this.invoiceUpload = null;
        this.documentToShow = {file:null, isPdf: false};
        if (event.target.files.length > 0) {
            let files = [];
            const MAX_FILE_SIZE = (2 * 1024 * 1024);
            for (var i = 0; i < event.target.files.length; i++) {
                let file = event.target.files[i];
                if (file.size > MAX_FILE_SIZE) {
                    // this.error = 'File size exceeds the limit';
                    this.showHtmlMessage('Error', 'File size exceeds the limit', 'error');
                } else {
                    let reader = new FileReader();
                    reader.onload = e => {
                        //console.log(reader, 'reader.result;')
                        let base64 = 'base64,';
                        let content = reader.result.indexOf(base64) + base64.length;
                        let fileContents = reader.result.substring(content);
                        var extension = file.name.split('.');
                        var lengthOfExtension = extension.length;
                        if (!this.acceptedFormats.includes('.' + extension[lengthOfExtension-1].toLowerCase())) {
                            // this.error = 'Select file with valid extension';
                            this.showHtmlMessage('Error', 'Select file with valid extension i.e.: pdf', 'error');
                        } else {
                            this.showPreviewModal= true;
                            this.invoiceUpload = { PathOnClient: file.name, Title: file.name, VersionData: fileContents, recordId: this.recordId };
                            this.documentToShow = {file:reader.result, isPdf: extension[1].toLowerCase() == 'pdf' ? true : false};
                        }
                    };
                    reader.readAsDataURL(file);
                }
            }
        }
        
    }

    closePreviewDocument() {
        this.showPreviewModal = false;
    }

    savePreviewDocument() {
        // console.log(JSON.stringify(this.handleUploadInvoice));
        // console.log(this.handleUploadInvoice);
        // console.log('this.isDisabledCreditNote-->'+this.isDisabledCreditNote+'  this.isDisabledInvoice-->'+this.isDisabledInvoice);
        
    
        
        if(this.isDisabledCreditNote == false && this.isDisabledInvoice){
            uploadFile({filesUploaded: JSON.stringify(this.creditNoteUpload),type : 'creditNote'})
            .then(res => {
                // console.log('creditNoteUpload res --.', res)
                if (res == 'true') {
                    // window.location.reload();                   
                    this.showHtmlMessage('Success', 'Credit Note is successfully uploaded. Kindly proceed to upload the invoice.', 'success');
                    // this.isCreditPresent = false;
                    this.isDisabledInvoice = false;
                    this.isDisabledCreditNote = true;

                }
                //console.log(res)
            }).catch(err => {
                console.log(err)
            })
        }else{
            uploadFile({filesUploaded: JSON.stringify(this.invoiceUpload),type : 'invoiceLink'})
            .then(res => {
            // console.log('invoiceUpload res --.', res)
            if (res == 'true') {
                this.showHtmlMessage('Success', 'File has been Uploaded', 'success');
                window.location.reload();
            }
            //console.log(res)
            }).catch(err => {
            console.log(err)
            })
        }
        this.showPreviewModal = false;
    }

    // handleClick(){
    //     // if(this.creditNoteUpload )
    // }

    callpdf() {
        let U=URL.createObjectURL( this.dataURItoBlob( this.documentToShow.file) ); 
        window.open(U, '_blank');
    }

    dataURItoBlob(dataURI) {
        // convert base64 to raw binary data held in a string
        // doesn't handle URLEncoded DataURIs - see SO answer #6850276 for code that does this
        var byteString = atob(dataURI.split(',')[1]);
      
        // separate out the mime component
        var mimeString = dataURI.split(',')[0].split(':')[1].split(';')[0]
      
        // write the bytes of the string to an ArrayBuffer
        var ab = new ArrayBuffer(byteString.length);
      
        // create a view into the buffer
        var ia = new Uint8Array(ab);
      
        // set the bytes of the buffer to the correct values
        for (var i = 0; i < byteString.length; i++) {
            ia[i] = byteString.charCodeAt(i);
        }
      
        // write the ArrayBuffer to a blob, and you're done
        var blob = new Blob([ab], {type: mimeString});
        return blob;
      
    }

    getInvoiceDetails(){
        // console.log('recordId-->'+this.recordId);
        if (this.recordId == '' || this.recordId == undefined || this.recordId == null){
            this.recordId = this.wireRecordId;
            // console.log('recordId-->'+this.recordId);
        }
        getInvoiceDetails({ invoiceId: this.recordId})
        .then((data) => {
            // console.log(JSON.stringify(data));
            this.objSPInvoice = data[0];
            this.centerName = this.objSPInvoice.Service_Provider__r.Name;
            this.isCreditPresent = this.objSPInvoice.Is_Credit_Note_Applicable__c;
            this.isAlreadyUploaded = this.checkIfAlreadyUploaded();
            this.checkData = true;
            // console.log('isCreditPresent-->'+this.isCreditPresent);
            if(this.isCreditPresent ){ 
                this.isDisabledInvoice = this.isCreditPresent ? true : false;
                this.isDisabledCreditNote = this.isCreditPresent ? false : true;
            }
            // console.log('this.isDisabledCreditNote-->'+this.isDisabledCreditNote+'  this.isDisabledInvoice-->'+this.isDisabledInvoice);
        })
        .catch((error) => {
            console.error(error);
            this.showHtmlMessage('Something went wrong.', error, 'error');
            this.checkData = false;
        });
        
    }


    // @wire(getInvoiceDetails, { invoiceId: '$recordId'})
	// getInvoiceDetails({ error, data }) {
	// 	console.log('enter for get course details ' + this.recordId);
	// 	if (data) {
           
	// 	} else if (error) {
	// 		console.error(error);
    //         this.showHtmlMessage('Something went wrong.', error, 'error');
    //         this.checkData = false;
	// 	}
    // }

    checkIfAlreadyUploaded() {
        // console.log(this.objSPInvoice.Status__c.includes('Rejected'), 'status');
        if(this.isInvoice &&  this.objSPInvoice.Status__c && !this.objSPInvoice.Status__c.includes('Rejected')) {
            return true;
        }
        return false;
    }

    updateInvoiceLink(fileURL){
        // console.log(fileURL);
        updateInvoice({invoiceId : this.recordId, invoiceLink: fileURL, isInvoice: this.isInvoice })
            .then((response) => {
                if (response) {
                    this.isAlreadyUploaded = true;
                    let invoiceType = this.isInvoice === true ? 'Invoice' : 'Credit Note';
                    this.showHtmlMessage('Success!', `${invoiceType} Document updated successfully`, 'success');
                } else {
                    this.showHtmlMessage('Something went wrong!', 'Kindly check the attachment.', 'error');
                }
            })
            .catch((error) => {
                console.log(error);
                this.showHtmlMessage('Something went wrong.', error, 'error');
            });
    }

    getExt(filename) {
        let ext = filename.split('.').pop();
        if(ext === filename) return "";
        return ext;
    }

    showHtmlMessage(title, message, variant) {
		this.showPopup.title = title;
		this.showPopup.message = message;
		this.showPopup.variant = variant;
		this.template.querySelector('c-lwc-custom-toast').showCustomNotice();
    }
}