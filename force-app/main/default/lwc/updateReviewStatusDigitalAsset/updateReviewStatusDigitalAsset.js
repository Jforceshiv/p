import { LightningElement,api,wire,track } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getDocumentUrl from '@salesforce/apex/UploadDigitalAssetDocumentController.getDocumentUrl';
import updateApprovalStatus from '@salesforce/apex/UploadDigitalAssetDocumentController.updateApprovalStatus';
import getPendingApprovalForRecord from '@salesforce/apex/UploadDigitalAssetDocumentController.getPendingApprovalForRecord';
import isReviewRequest from '@salesforce/apex/UploadDigitalAssetDocumentController.isReviewRequest';



export default class UpdateReviewStatusDigitalAsset extends LightningElement {
    @api recordId;
    @track showPreviewModal = false;
    @track uploadedFile = [];
    @track reviewDocument = '';
    @track askReviewDocument = false;
    @track documentToShow = {file: null, isPdf: false};
    @track selectedReviewStatus;
    @track comments;
    @track workItemId = '';
    @track isLoading = true;

    @wire(getPendingApprovalForRecord, { recordId: '$recordId' })
    wiredPendingApproval({ error, data }) {
        if (data) {
            console.log('Pending Approval Data-->',data);
            this.workItemId = data.Id;
            this.isLoading = false;
        } else if (error) {
            this.showToast('Error', 'Currently there is no review request for this record.', 'error');
            this.closeAction();
        }
        // console.log('data-->',data, 'error-->',error);
        
    }
    
    @wire(isReviewRequest, { recordId: '$recordId' })
    wiredIsReviewRequest({ error, data }) {
        console.log('isReviewRequest Data-->',data);
        if (data) {
            this.askReviewDocument = false ;
        } else if (!data) {
            this.askReviewDocument = true;
        }else if (error) {
            this.showToast('Error', error.body.message, 'error');
        }
    }

    reviewStatusOptions = [
        { label: 'Approve', value: 'Approve' },
        { label: 'Reject', value: 'Reject' }
    ];

    get acceptedFormats() {
        return ['.pdf', '.png','.jpg','.jpeg'];
    }

    handleReviewStatus(event){
        this.selectedReviewStatus = event.detail.value;
    }

    handleCommentChange(event){
        this.comments = event.target.value;
    }

    validateInput(){
        if(!this.selectedReviewStatus){
            this.showToast('Error', 'Please select review status', 'error');
        }else if(!this.askReviewDocument && this.selectedReviewStatus == 'Reject' && !this.comments){
            this.showToast('Error', 'Please enter rejection reason', 'error');
        }else if(this.askReviewDocument && !this.comments){
            this.showToast('Error', 'Please enter comments', 'error');
        }else if(this.askReviewDocument && !this.reviewDocument){
            this.showToast('Error', 'Please upload review document', 'error');
        }else{
            this.updateApprovalStatus();
            this.isLoading = true;
        }
    }

    updateApprovalStatus(){
        console.log('Updating approval status with values-->', this.recordId, this.workItemId, this.selectedReviewStatus, this.comments, this.reviewDocument);
        
        updateApprovalStatus({digitalAssetId: this.recordId,workItemId: this.workItemId, status: this.selectedReviewStatus, comment: this.comments, documentUrl: this.reviewDocument})
        .then(result => {
            console.log('result-->'+result);
            if(result){
                this.showToast('Success','Review Status Updated', 'success');
            }else{
                this.showToast('Error', 'Error while updating review status. Please try again.', 'error');
            }
            this.closeAction();
            setTimeout(() => {
                this.refreshRecordPage();
            }, 2000);
        }).catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }

    handleFileChange(event) {
            // console.log('Event-->',event);
            this.reviewDocument = '';
            this.isLoading = true;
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
                                this.isLoading = false;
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
            getDocumentUrl({ filesUploaded: JSON.stringify(this.uploadedFile) })
            .then(result => {
                console.log('result-->'+result);
                this.reviewDocument = result;
                this.showToast('Success','Document Uploaded', 'success');
            }).catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
            this.isLoading = false;
            this.showPreviewModal = false;
        }

    closeAction() {
        console.log('Close Event ');
        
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