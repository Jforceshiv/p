import { LightningElement, track, wire, api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import ProfileName from '@salesforce/schema/User.Profile.Name';
import uploadDigitalAssetDocument from '@salesforce/apex/UploadDigitalAssetDocumentController.uploadDigitalAssetDocument';
import isDocumentUploadAllowed from '@salesforce/apex/UploadDigitalAssetDocumentController.isDocumentUploadAllowed';

export default class UploadDigitalAssetDocument extends LightningElement {

    @api recordId;
    @track showPopup = { title: '', message: '', variant: '' };
    @track showPreviewModal = false;
    @track uploadedFile = [];
    @track isServiceProvider = false;
    @track documentToShow = {file: null, isPdf: false};

    get acceptedFormats() {
        return ['.pdf', '.png','.jpg','.jpeg'];
    }

    // @wire(getRecord, { fields: [ProfileName] })
    // userDetails({ error, data }) {
    //     if (data) {
    //         console.log('User Data-->',data);
    //         console.log('User Profile Name-->',data.fields.Profile.Name.value);
            
    //         if(data.Profile.Name != null && data.Profile.Name == 'Service Provider Community User'){
    //             this.isServiceProvider = true;
    //         }            
    //     } else if (error) {
    //         this.error = error;
    //     }
    // }

    @wire(isDocumentUploadAllowed, { recordId: '$recordId' })
        isDocumentUploadAllow({ error, data }) {
            console.log('data from isDocumentUploadAllow-->',data);
            if (data) {
                if(data != 'allow'){
                    this.showToast('Error', 'You are not allowed to upload document', 'error');
                    this.closeAction();
                }
            } else if (error) {
                this.showToast('Error', error.body.message, 'error');
            }
        }

    handleFileChange(event) {
        // console.log('Event-->',event);
        
        this.uploadedFile = null;
        this.documentToShow = {file:null, isPdf: false};
        if (event.target.files.length > 0) {
            let files = [];
            const MAX_FILE_SIZE = (2 * 1024 * 1024);
            for (var i = 0; i < event.target.files.length; i++) {
                let file = event.target.files[i];
                // console.log('file-->',file);
                
                if (file.size > MAX_FILE_SIZE) {
                    // this.error = 'File size exceeds the limit';
                    this.showHtmlMessage('Error', 'File size exceeds the limit', 'error');
                } else {
                    let reader = new FileReader();
                    reader.onload = e => {
                        // console.log(reader, 'reader.result;')
                        let base64 = 'base64,';
                        let content = reader.result.indexOf(base64) + base64.length;
                        let fileContents = reader.result.substring(content);
                        var extension = file.name.split('.');
                        var lengthOfExtension = extension.length;
                        if (!this.acceptedFormats.includes('.' + extension[lengthOfExtension-1].toLowerCase())) {
                            // this.error = 'Select file with valid extension';
                            this.showHtmlMessage('Error', 'Select file with valid extension i.e.: pdf, png, jpg, jpeg ', 'error');
                        } else {
                            console.log('extension-->',extension[1].toLowerCase());
                            this.showPreviewModal= true;
                            this.uploadedFile = { PathOnClient: file.name, Title: file.name, VersionData: fileContents, recordId: this.recordId };
                            this.documentToShow = {file:reader.result, isPdf: extension[1].toLowerCase() == 'pdf' ? true : false};
                        }
                    };                    
                    reader.readAsDataURL(file);             
                }
            }
        }
    }

    openPDF() {
        let url=URL.createObjectURL(this.dataURItoBlob( this.documentToShow.file) );
        window.open(url, '_blank');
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

    closePreviewDocument() {
        this.showPreviewModal = false;
    }

    async savePreviewDocument(){
        console.log(JSON.stringify(this.uploadedFile));
        uploadDigitalAssetDocument({ filesUploaded: JSON.stringify(this.uploadedFile)})
        .then(result => {
            console.log('result-->'+result);
            this.showToast('Success',result, 'success');
        }).catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
        this.showPreviewModal = false;
        this.closeAction();
        setTimeout(() => {
            this.refreshRecordPage();
        }, 2000);
        // this.refreshRecordPage();
    }

    closeAction() {
        setTimeout(() => {
            this.dispatchEvent(new CloseActionScreenEvent());
        }, 1000); 
        // this.dispatchEvent(new CloseActionScreenEvent());
        
    }

    refreshRecordPage() {
        const currentUrl = window.location.href;
        window.location.href = currentUrl;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }
}