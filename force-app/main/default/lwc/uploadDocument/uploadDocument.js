import { LightningElement, track, api } from 'lwc';
import getDocumentList from "@salesforce/apex/UploadDocument.getDocumentList";
import uploadFiles from "@salesforce/apex/UploadDocument.uploadFiles";
import getServiceProviderOnboaring from "@salesforce/apex/UploadDocument.getServiceProviderOnboaring";
import updateServiceProviderOnboaring from "@salesforce/apex/UploadDocument.updateStatus";

export default class UploadDocument extends LightningElement {

    @track showPopup = { title: '', message: '', variant: '' };

    @track recordId;
    @track serviceProviderOnboadingRecord;
    @track objectName;
    documentList;
    fileDataVsId;
    @track filesUploaded = {};
    @track content = {};
    @track showPreviewModal = false;
    @track documentToShow = {file: null, isPdf: false};
    isDocumentPending = false;
    isStatusNotApplicable = false;
    

    get acceptedFormats() {
        return ['.pdf', '.png','.jpg','.jpeg'];
    }

    // get showSubmitBtn() {
    //     if(this.isDocumentPending || this.isStatusNotApplicable) {
    //         return false;
    //     }
    //     return true;
    // }

    connectedCallback() {
        const queryString = window.location.search.substring(1);
        const params = new URLSearchParams(queryString);
        this.recordId = params.get('recordId');
        this.objectName = params.get('objectName');
       //console.log(this.recordId, this.objectName, 'connectedCallback');
        if (this.recordId && this.objectName) {
            this.getRecordsDetails()
        } else {
            this.showHtmlMessage('Invalid url parameter', 'Invalid url parameter', 'error');
        }
    }

    getRecordsDetails() {
       //console.log(this.recordId, this.objectName, 'OnBoarding');
        this.getSOPDetails();
        getDocumentList({ recordId: this.recordId, objectName: this.objectName })
            .then(res => {
               // console.log(JSON.stringify(res), 'res');
                if (res) {
                    this.documentList = res;
                    this.documentList.forEach(element => {
                        console.log('isUploadDocumentAvailable-->'+element.isUploadDocumentAvailable);
                        if(element.isUploadDocumentAvailable){
                            this.isDocumentPending = true;
                        }
                    });
                } else {
                    this.isDocumentPending = true;
                }
            })
            .catch(error => {
                console.log(JSON.stringify(error), 'error')
            })

    }

    onUploadDocument(event) {
        this.filesUploaded = null;
        this.documentToShow = {file:null, isPdf: false};
        let dataId = event.currentTarget.dataset.id;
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
                            this.showHtmlMessage('Error', 'Select file with valid extension i.e.: pdf, png, jpg, jpeg ', 'error');
                        } else {
                            this.showPreviewModal= true;
                            this.filesUploaded = { PathOnClient: file.name, Title: file.name, VersionData: fileContents, recordId: dataId };
                            this.documentToShow = {file:reader.result, isPdf: extension[1].toLowerCase() == 'pdf' ? true : false};
                        }
                    };
                    reader.readAsDataURL(file);
                }
            }
        }
    }

    onPreviewDocument(event) {
        const index = event.currentTarget.dataset.index;
        window.open( this.documentList[index].DocumentUrl, '_blank');
    }

    getSOPDetails() {
        //console.log('getSOPDetails');
        let lstStatus = ['Approved','Submitted'];
        getServiceProviderOnboaring({ serviceProviderOnboardingId: this.recordId })
            .then(res => {
                if (res) {
                    this.serviceProviderOnboadingRecord = { ...res };
                    if(this.serviceProviderOnboadingRecord.Document_Status__c 
                    && lstStatus.includes(this.serviceProviderOnboadingRecord.Document_Status__c)) {                       
                        this.isStatusNotApplicable = true;
                    } 
                } else {
                    this.isStatusNotApplicable = true;
                }
                console.log(res)
            })
            .catch(error => {
                console.log(error)
            })

    }

    // onHandleUploadFile(event) {
    //     console.log(JSON.stringify(this.filesUploaded));
    //     uploadFiles({filesUploaded: this.filesUploaded})
    //     .then(res => {
    //         if (res == 'true') {
    //             // window.location.reload();
    //         }
    //         console.log(res)
    //     }).catch(err => {
    //         console.log(err)
    //     })
    // }

    closePreviewDocument() {
        this.showPreviewModal = false;
    }

    savePreviewDocument() {
        console.log(JSON.stringify(this.filesUploaded));
        // console.log(JSON.stringify(this.content));
        // uploadFiles({filesUploaded:JSON.stringify(this.content)})
        uploadFiles({filesUploaded: this.filesUploaded})
        // uploadFiles({filesUploaded: this.filesUploaded.VersionData})
        .then(res => {
            console.log('res --.', res)
            if (res == 'true') {
                window.location.assign('/apex/uploadDocument?recordId='+this.recordId+'&objectName=OnBoarding');
            }
            //console.log(res)
        }).catch(err => {
            console.log(err)
        })
    }

    callpdf() {
        let U=URL.createObjectURL( this.dataURItoBlob( this.documentToShow.file) ); 
        window.open(U, '_blank');
    }

    showHtmlMessage(title, message, variant) {
        this.showPopup.title = title;
        this.showPopup.message = message;
        this.showPopup.variant = variant;
        this.template.querySelector('c-lwc-custom-toast').showCustomNotice();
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

    handleClick() {
        console.log('isDocumentPending-->'+this.isDocumentPending);
        console.log('isStatusNotApplicable-->'+this.isStatusNotApplicable);

        if(this.isDocumentPending || this.isStatusNotApplicable) {
          this.showHtmlMessage('Error', 'Kindly Upload all the Documents', 'warning');
            return false;
        }

        let status = this.serviceProviderOnboadingRecord.Document_Status__c == 'Rejected' || this.serviceProviderOnboadingRecord.Document_Status__c == 'Partially Approved' ? 'Re-submitted' : 'Submitted';
        //console.log(status, 'status');
        updateServiceProviderOnboaring({
            recordId: this.recordId,
            documentStatus: status
        })
        .then(res => {
            console.log(res)
            if(res) {
                this.showHtmlMessage('Success', 'Document Uploaded Successfully', 'success');
                this.isStatusNotApplicable = true;
                // window.location.assign('/apex/uploadDocument?recordId='+this.recordId+'&objectName=OnBoarding');
            } else {
                this.showHtmlMessage('Error', 'Error while document status', 'error');
            }
        })
        .catch(error => {
            console.log(error)
        })

    }
}