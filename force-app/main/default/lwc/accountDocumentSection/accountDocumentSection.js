import { LightningElement, wire, api, track } from 'lwc';
import getDocuments from '@salesforce/apex/GetAccountDocumentforVerficationHandler.getDocuments';
//import getDocumentRecord from '@salesforce/apex/GetAccountDocumentforVerficationHandler.getDocumentRecord';
//import updateDocumentDetails from '@salesforce/apex/GetAccountDocumentforVerficationHandler.updateDocumentDetails';
import updateDocumentsDetails from '@salesforce/apex/GetAccountDocumentforVerficationHandler.updateDocumentsDetails';
import getDEBDetails from '@salesforce/apex/GetAccountDocumentforVerficationHandler.getDEBDetails';
import updateDEB from '@salesforce/apex/GetAccountDocumentforVerficationHandler.updateDEB';
import photoMatchingPercentage from '@salesforce/apex/CheckPhotoMatchingPercentage.photoMatchingPercentage';
import calculateUGPercentage from '@salesforce/apex/UGMarksOCRProcessor.calculateUGPercentage';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import DOCUMENT from "@salesforce/schema/Document__c"; 
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import UserNameFIELD from '@salesforce/schema/User.Name';
import ProfileName from '@salesforce/schema/User.Profile.Name';

export default class AccountDocumentSection extends LightningElement {

    @api recordId;
    @api admissioncounsellor;
    @api userprofilename;
    @api internalRecordTypeId;
    @track lstDocument = [];
    @track documentId;
    @track document;
    @track options = [];
    @track isBUCommunityUser = false;
    @track isUMassCommunityUser = false;
    @track debDetails;
    @track dEBRejectionReason;
    @track showActivityLog;
    @track debStatus;
    @track chatMessages = [];
    @track dEBOptions = [
        { label: '---None---', value: '' },
        { label: 'DEB Verified', value: 'DEB Verified' },
        { label: 'DEB Rejected', value: 'DEB Rejected' }
    ]
    showGPAPopUp = false;
    profileName = '';
    recordTypeId;
    finalMarksLabel = 'Get Final UG Percentage';
    mapOfDocumentWithType = new Map();
    setOfMandatoryDocument = new Set();
    setOfDocumentsUpdated = new Set();
    @api frameHeight = '500px';
    zoomLevel = 1;
    zoomStep = 0.1;
    minZoom = 0.6;
    maxZoom = 2;
    currentUserName = '';

    connectedCallback(){
        // console.log('admissionCounsellor-->'+this.admissioncounsellor);
        // console.log("Current Running User Profile Name from Parent: "+this.userprofilename);
        if(!this.userprofilename || this.userprofilename != ''){
            this.profileName = this.userprofilename;
        }
        this.getDocumentData();
    }

    @wire(getRecord, { recordId: USER_ID, fields: [UserNameFIELD,ProfileName] })
    userDetails({ error, data }) {
        if (data) {
            this.currentUserName  = data.fields.Name.value;
            const currentUserProfileName = data.fields.Profile.value.fields.Name.value; // Accessing nested field
            // console.log("Current Running User Profile Name: "+currentUserProfileName);
            
            if(!this.profileName || this.profileName == ''){
                this.profileName = currentUserProfileName;
            }
            if(this.profileName == 'BU University Community User'){
                this.isBUCommunityUser = true;
            }
            // console.log('Profile Name:'+this.profileName);
            // console.log("Current Running User Profile Name: "+this.profileName);
            
        } else if (error) {
            this.error = error;
        }
    }

    getDocumentData(documentId = null){
        this.lstDocument=[];
        getDocuments({ recordId: this.recordId })
        .then(result=>{
            let count=0;
            //console.log('result.length-->'+result.length);
            
            result.forEach(document => { 
                
                let isChange = documentId === document.documentId ? true : (count === 0 && !documentId ? true : false);
                const element = { 
                    'record': document, 
                    'eIcon': document.documentUrl ? this.getEIcon(document.documentStatus) : 'utility:error',
                    'eVariant': document.documentUrl ? this.getEVariant(document.documentStatus,'saved') : 'info',
                    'uIcon': document.documentUrl ? this.getUIcon(document.documentStatus) : 'utility:error',
                    'uVariant': document.documentUrl ? this.getUVariant(document.documentStatus,'saved') : 'info',
                    'class': isChange ? 'slds-nav-vertical__item slds-is-active' : 'slds-nav-vertical__item',
                    'guideline': this.setGuidelines(document.documentName, document.school)
                    };
                    if(isChange && !documentId){
                        this.documentId=document.documentId;
                    }
                this.lstDocument.push(element);
                count++;
                // this.mapOfDocumentWithType.set(document.documentId, document.documentName);
                if(document.isMandatory){
                    this.setOfMandatoryDocument.add(document.documentName);
                }
                if(document.documentStatus == 'Document Approved' || (this.profileName === 'Emeritus Admission' && document.documentStatus == 'Document Initial Approval Granted')){
                    this.setOfDocumentsUpdated.add(document.documentName);
                }
                //console.log(isChange +'==>'+element.icon);
                
            });
        //   console.log('lstDocument-->'+JSON.stringify(this.lstDocument));
          if(this.profileName && this.profileName != ''){
            this.setOptions();
          }
          this.getDocumentRecord(this.documentId);
        //   console.log(this.lstDocument[0].record.school);
        //   console.log(this.lstDocument[0].record.gPA);
        //   console.log('IsDEBVerified-->'+this.lstDocument[0].record.IsDEBVerified);
            // console.log('Size Of Mandatory Document-->'+this.setOfMandatoryDocument.size);
          
          
          if (this.lstDocument.length > 0 && this.lstDocument[0].record.school === 'UMASS' && this.lstDocument[0].record.gPA < 2.75) {
              this.showGPAPopUp = true;
          }
          
          if(this.lstDocument[0].record.school === 'VIT' && this.lstDocument[0].record.isDEBVerified == false){
            // console.log('DEB Verfication Added');
            this.getDEBDetail();
            }

        //    console.log('lstDocument-->'+JSON.stringify(this.lstDocument));

            
          
          
        })
        .catch(error=>{
            console.log(error);
            console.log(error.message);
        });
    }

    setGuidelines(documentName,school){
        // console.log('documentName,school-->'+documentName+'---'+school);
        
        switch (true) {
            case documentName.includes('12th Marksheet') && school.includes('VIT'):
                return 'Confirm the student has passed using the scanned copy of the original 12th marksheet / certificate';
            case documentName.includes('Community Certificate') && school.includes('VIT'):
                return 'Verify if the candidate belongs to the SC/ST category for eligibility when UG marks are between 45-50%';
            case documentName.includes('Colored Passport Size Photo') && school.includes('VIT'):
                return 'Ensure the photo matches the provided photo ID proof';
            case documentName.includes('Photo ID Proof') && school.includes('VIT'):
                return 'Verify that the name and photo in the ID proof match as submitted by the candidate';
            case documentName.includes('Digital Signature') && school.includes('VIT'):
                return 'Confirm the signature is clear and adheres to the required format';
            case documentName.includes('Work Experience') && school.includes('VIT'):
                return 'If required, verify work experience (in years / months) against details in the application form';
            case documentName.includes('UG Marks Statement') && school.includes('VIT'):
                return `<ul>
                <li><strong>General Criteria</strong>: Minimum 50% aggregate marks in UG (45% for SC/ST) in the required discipline.</li>
                <li><strong>Program-Specific Eligibility</strong>: -<ul>
                <li><strong>MBA:</strong> UG degree in any discipline.</li>
                <li><strong>MCA:&nbsp;</strong><span data-teams="true">BCA/B.Sc (CS/IT) or equivalent, or any 3-year Bachelor&rsquo;s degree (e.g., B.E., B.Tech., B.Sc., B.Com., B.A., B.Voc., etc.) with Mathematics at 10+2 or graduation level.</span></li>
                <li><strong>MSDC:</strong> Bachelor&rsquo;s degree in Statistics, Mathematics, CS, Engineering, or Technology (minimum 2 years of Mathematics/Statistics).</li>
                </ul></li></ul>`;
            case documentName.includes('Age') && school.includes('VIT'):
                return 'Verify that the name and date of birth on the submitted document match the application form details';
            case documentName.includes('UG Degree Certificate') && school.includes('VIT'):
                return 'Confirm the student has passed using the scanned copy of the original UG degree certificate';
            default:
                return null;
        }
    }

    getDocumentRecord(documentId){
        // console.log('Document Id for method-->'+this.recordId);
        this.handleResetZoom();
        let foundRecord = this.lstDocument.find(document => document.record.documentId === documentId);
        // console.log('foundRecord-->'+JSON.stringify(foundRecord));
        if(foundRecord){
            this.document = foundRecord.record;
        }else{
            // getDocumentRecord({recordId : documentId , documentType : this.mapOfDocumentWithType.get(documentId) })
            // .then(result=>{
            
            //     this.document = result;                
            // })
            // .catch(error=>{
            //     console.log(error);
            //     console.log(error.message);
            // });
            this.showMessage('Error','Unable to find the document.','error');
            return;
        }
            this.showActivityLog = this.document?.discussionLog ? true : false;
            if (this.showActivityLog) {
                this.runActivityLogMethod();
            }
            // isNotQuery();
            // console.log('document-->'+JSON.stringify(this.document));
            // console.log(this.document.typeofDocument); 
            // console.log('documentStatus ---> '+this.document.documentStatus);
            if(this.document.documentName === 'UG Marks Statement' && this.document.documentStatus != 'Document Initial Approval Granted' && this.document.documentStatus != 'Document Approved'  && this.showGPAPopUp){
                // console.log('show POP-UP');
                
                alert('Kindly note that the actual CGPA of the candidate is <2.75 and hence, if the documents are approved, it will go to UMass as a special case of 9.99 CGPA for final approval.');
            }
            if(this.document?.documentName === 'Colored Passport Size Photo' && ['Product', 'System'].some(role => this.profileName?.includes(role))){
                this.isPhoto = true;
            }else{
                this.isPhoto = false;
            }
            /* UG Marks Student */
            if(this.document?.documentName === 'UG Marks Statement' && ['Product', 'System','Emeritus Admission'].some(role => this.profileName?.includes(role))){
                this.isUGFinalMarks = true;
            }else{
                this.isUGFinalMarks = false;
            }
            // this.document.query = '';
            // this.document.documentStatus = 'Submitted';
            // this.document.reason = '';
            // this.document.discussionLog = '';
    }

    handleChange(event){
        let value = event.currentTarget.dataset.field;
        //    console.log('handleChange field ==>'+value);
       if(value) {
        this.document[value] = event.target.value;
       }
    }

    onsubmit(){
        // console.log('document on submit -->'+JSON.stringify(this.document));
        // console.log('Status:'+ this.document.documentStatus +' & reason is ' + this.document.reason);


        if(this.document.documentId == null || this.document.documentUrl == null || this.document.documentUrl == ''){
            this.showMessage('Error','Document is not uploaded.','error');
            return;
        }else if( this.document.documentStatus && ['Rejected', 'Not Eligible','On Hold'].some(status => this.document.documentStatus.includes(status)) && (!this.document.reason || this.document.reason.trim() === '')) {
            this.showMessage('Error', 'Please provide a reason for rejection', 'error');
            return;
        }else if(this.document.documentStatus && this.document.documentStatus.includes('Query') && (!this.document.query || this.document.query.trim() === '')){
            this.showMessage('Error','Please provide a Query/Response','error');
            return;
        }else if(!this.document.documentStatus || this.document.documentStatus == 'Submitted'){
            this.showMessage('Error','Please select the status','error');
            return;
        }
        if(this.document.documentStatus === 'Query Response to L2' && (this.document.discussionLog == null || this.document.discussionLog == undefined || this.document.discussionLog.trim() === '')){
            this.showMessage('Error','There is no Query for Response','error');
            return;
        }
        this.setOfDocumentsUpdated.add(this.document.documentName);
        // console.log('Size Of Mandatory Documents Updated :'+this.setOfDocumentsUpdated.size);
        // console.log('Mandatory Documents are Update-->'+JSON.stringify([...this.setOfDocumentsUpdated]));
        this.lstDocument.forEach(document => {            
            if(document.record.documentId === this.document.documentId){
                // console.log('Document is Updated: '+ this.document.documentName);
                // console.log('Document Status:'+ this.document.documentStatus);
                document.record.documentStatus = this.document.documentStatus;
                if(this.document.reason && this.document.reason.trim() != ''){
                    document.record.reason = this.document.reason;
                }
                if(this.document.documentStatus.includes('Query')){
                    document.record.discussionLog = this.buildDiscussionLog(this.document.query,document.record.discussionLog);
                }
                // document.record.reason = this.document.reason;
                // document.record.discussionLog = this.document.discussionLog;
                document.eIcon = this.document.documentUrl ? this.getEIcon(this.document.documentStatus) : 'utility:error';
                document.eVariant = this.document.documentUrl ? this.getEVariant(this.document.documentStatus,'changed') : 'info';
                document.uIcon = this.document.documentUrl ? this.getUIcon(this.document.documentStatus) : 'utility:error';
                document.uVariant = this.document.documentUrl ? this.getUVariant(this.document.documentStatus,'changed') : 'info';
            }
        });
        this.getDocumentRecord(this.document.documentId);
        this.showMessage('Success','Document Status Updated Successfully','success');
        
        //console.log('discussionLog-->'+this.document.discussionLog);
        //this.updateDocumentDetails(); 
    }

    verificationCompleted(){
        // console.log('Mandatory Documents while checking :'+[...this.setOfMandatoryDocument]);
        // console.log('Mandatory Documents Updated while checking :'+[...this.setOfDocumentsUpdated]);
        const missingDocuments = [...this.setOfMandatoryDocument].filter(documentName => !this.setOfDocumentsUpdated.has(documentName));
        // console.log('allMandatoryDocumentsUpdated-->'+allMandatoryDocumentsUpdated);
        
        if(missingDocuments.length > 0){
            this.showMessage('Error','Please verify all the mandatory documents('+missingDocuments.join(', ') +')','error');
        }else{
            this.document = null;
            this.debDetails = null;
            this.updateDocumentsDetails();
        }
    }

    updateDocumentsDetails(){
        const documentsToUpdated = [];
        this.lstDocument.forEach(document =>{
            if(document.record.documentStatus != 'Submitted' && document.record.documentStatus != ''){
                if(!this.admissioncounsellor){
        const documentDetail = {
                        documentId : document.record.documentId,
                        documentStatus :  document.record.documentStatus,
                        reason : document.record.reason,
                        documentType : document.record.documentType,
                        discussionLog : document.record.discussionLog
                    };
                    documentsToUpdated.push(documentDetail);
                }else{
                    const documentDetail = {
                        documentId : document.record.documentId,
                        documentStatus : document.record.documentStatus,
                        reason : document.record.reason,
                        documentType : document.record.documentType,
                        admissionCounsellor : this.admissioncounsellor,
                        discussionLog : document.record.discussionLog
        };
                    documentsToUpdated.push(documentDetail);
                }
            }
        });

        // console.log('Documents To Updated:'+ JSON.stringify(documentsToUpdated));
        

        if(documentsToUpdated.length > 0){
            updateDocumentsDetails({lstDocumentsDetails : documentsToUpdated})
            .then(result => {
                if(result == 'Document updates processed successfully'){
                    this.showMessage('Verification Completed','','success');
                    this.getDocumentData();
             }else{
                 this.showMessage('Error',result,'error');
             }
            })
            .catch(error => {
                console.log(error);
            })
        }else{
                this.showMessage('Error','No documents to update','error');
            }
    }

    // updateDocumentDetails(){
    //     const documentDetail = {
    //         documentId : this.document.documentId,
    //         documentStatus : this.document.documentStatus,
    //         reason : this.document.reason,
    //         documentType : this.mapOfDocumentWithType.get(this.document.documentId),
    //         admissionCounsellor : this.admissioncounsellor,
    //         discussionLog : this.document.discussionLog
    //     };
    //     //console.log('documentDetail-->'+JSON.stringify(documentDetail));
        
    //     updateDocumentDetails({ documentDetail : documentDetail})
    //      .then(result => {
    //          if(result == 'Document Status updated successfully'){
    //          this.showMessage('Success',result,'success');
    //          this.getDocumentData(this.documentId);
    //          }else{
    //              this.showMessage('Error',result,'error');
    //          }
    //         })
    //         .catch(error => {
    //          console.log(error);
    //          this.showMessage('Error','Error in updating Document Status','error');
    //         });
    // }



    showDocument(event) {
        this.document = null;
        let listOfLI = event.currentTarget.parentElement.querySelectorAll('.slds-nav-vertical__item');
        listOfLI.forEach(e => {
            if(e.classList.contains('slds-nav-vertical__item')){
                e.classList.remove('slds-is-active');
            }
        });
        let classlist=event.currentTarget.classList;
        classlist.add("slds-is-active");
        let targetId = event.currentTarget;
        let recordIdByElement=targetId.getAttribute("id");
        if(recordIdByElement == null){
            this.document = null;
            // this.getDEBDetail();
        }else{
            // console.log('recordIdByElement-->'+recordIdByElement);
            recordIdByElement=recordIdByElement.split('-');
            this.documentId=recordIdByElement[0];
            // console.log('DOCUMENT-record-id-->'+this.documentId);
            this.getDocumentRecord(this.documentId);
        }
    }

    getDEBDetail(){
        // console.log('recordId-->'+this.recordId);
        
        getDEBDetails({ recordId : this.recordId })
        .then(result=>{
            // console.log(JSON.stringify(result));
            // console.log('check condition-->'+(result.studentName != undefined && result.studentName != result.accountName));
            
            if(result.studentName != undefined){
                this.debDetails = result;
                const element = { 
                    'record': {"documentName":"DEB Verfication"}, 
                    'eIcon': 'utility:info',
                    'eVariant': 'info',
                    'uIcon': 'utility:info',
                    'uVariant': 'info',
                    'class': 'slds-nav-vertical__item',
                    'guideline': ''
                    };
                    this.lstDocument.push(element);
            }
            // this.debDetails = result;
        })
        .catch(error=>{
            console.log(error);
        })
    }

    @wire(getObjectInfo, { objectApiName: DOCUMENT })
    wiredObjectInfo({ error, data }) {
        if (data) {
            let objArray = data.recordTypeInfos;
            for (let i in objArray) {
                if (objArray[i].name === "Student Document")
                    // eslint-disable-next-line @lwc/lwc/no-api-reassignments
                    this.internalRecordTypeId = objArray[i].recordTypeId;
            }
            //console.log("recordtypeId " + this.internalRecordTypeId);
        } else if (error) {
            console.log(JSON.stringify(error))
        }
    }
    
    setOptions() {
        const verification = this.lstDocument?.[0]?.record?.levelOfVerification || '';
    
    
        if (this.profileName === 'UMASS Global Community User') {
            this.isUMassCommunityUser = true;
            // console.log('No Option is there as this is UMass Community.');
            return;
        }
        
        if (this.profileName === 'Emeritus Admission') {
            if (verification === 'One') {
                this.options = [
                    { label: 'Document Approved', value: 'Document Approved' },
                    { label: 'Document Rejected', value: 'Document Rejected by L1' },
                    { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                    { label: 'On Hold', value: 'On Hold' }
                ];
            } else if (verification === 'Two') {
                this.options = [
                    { label: 'Document Initial Approval Granted', value: 'Document Initial Approval Granted' },
                    { label: 'Document Rejected', value: 'Document Rejected by L1' },
                    { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                    { label: 'On Hold', value: 'On Hold' },
                    // {label:'Query Response to L2', value: 'Query Response to L2'}
                ];
            } else {
                this.options = [
                    { label: 'Document Initial Approval Granted', value: 'Document Initial Approval Granted' },
                    { label: 'Document Approved', value: 'Document Approved' },
                    { label: 'Document Rejected', value: 'Document Rejected by L1' },
                    { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                    { label: 'On Hold', value: 'On Hold' },
                    // {label:'Query Response to L2', value: 'Query Response to L2'}
                ];
            }
        }
        else if (this.profileName.includes('Community User')) {
            this.options = [
                { label: 'Document Approved', value: 'Document Approved' },
                { label: 'Document Rejected', value: 'Document Rejected by L2' },
                { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                // {label: 'Raise Query to L1', value: 'Raise Query to L1'}
            ];
        }
        else if (verification === 'One') {
            this.options = [
                { label: 'Document Approved', value: 'Document Approved' },
                { label: 'Document Rejected', value: 'Document Rejected by L1' },
                { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                { label: 'On Hold', value: 'On Hold' }
            ];
        }
        else {
            this.options = [
                { label: 'Document Initial Approval Granted', value: 'Document Initial Approval Granted' },
                { label: 'Document Approved', value: 'Document Approved' },
                { label: 'Document Rejected by L1', value: 'Document Rejected by L1' },
                { label: 'Document Rejected by L2', value: 'Document Rejected by L2' },
                { label: 'Document Not Eligible', value: 'Document Not Eligible' },
                { label: 'On Hold', value: 'On Hold' },
                // {label: 'Raise Query to L1', value: 'Raise Query to L1'},
                // {label:'Query Response to L2', value: 'Query Response to L2'}
                
            ];
        }
        // console.log('Options are set for '+this.profileName+' where Verification Stage is '+verification+'-->'+JSON.stringify(this.options));  
        // console.log('Options are set for '+this.profileName+' where Verification Stage is '+verification +'.');
              
    }

    handleChangeDEB(event){
        // console.log('Data Field-->'+event.target.dataset.field);
        let field = event.target.dataset.field;
        if(field === 'dEBRejectionReason'){
            this.dEBRejectionReason = event.target.value;
        }else if(field === 'debStatus'){
            this.debStatus = event.target.value;
        }
        
    }

    updateDEB(){
        // console.log('dEBRejectionReason-->'+this.dEBRejectionReason);
        // console.log('debStatus-->'+this.debStatus);
        if(this.debStatus  == '' || this.debStatus  == undefined){
            this.showMessage('Error','Please select the status','error');
        }else if(this.debStatus === 'DEB Rejected' && (this.dEBRejectionReason === '' || this.dEBRejectionReason === undefined || this.dEBRejectionReason === null )){
            this.showMessage('Error','Please provide a reason for rejection','error');
        }else{
            updateDEB({ recordId : this.recordId, status  :this.debStatus, reason : this.dEBRejectionReason})
            .then(data => {
                if(data === true){
                    this.showMessage('Success','DEB Status Updated Successfully','success');
                }else{
                    this.showMessage('Error','Error in updating DEB Status','error');
                }
            }).catch(error => {
                console.log(error);
                this.showMessage('Error','Error in updating DEB Status','error');
            });
        }
    }

    getMatchingPercentage(event){
        event.target.textContent  = 'Loading...';
        photoMatchingPercentage({ recordId: this.recordId })
        .then(percentage =>{
            if(percentage != null){
                 console.log('machingPercentage ==>'+percentage);
                event.target.textContent  = 'Success';
                this.document.photoMatchingPercentages = percentage ;
            }else{
                this.showMessage('Error','Error in getting matching percentage','error');
            }
            
        })
        .catch(error => {
            event.target.textContent  = 'Something went wrong while processing the document.';
            console.log(error);
            this.showMessage('Error','Error in getting matching percentage','error');
        });
    }
    getFinalMarksPercentage(event) {
    this.finalMarksLabel = 'Loading...';

    calculateUGPercentage({ accountId: this.recordId })
        .then(marksPercentage => {
            if (marksPercentage != null) {

                console.log('marksPercentage ==>' + marksPercentage);

                this.finalMarksLabel = 'Success'; 
                this.document.finalUGMarks = marksPercentage ;

            } else {
                this.finalMarksLabel = 'Marks not found in document';
                this.showMessage('Error', 'Error in getting percentage', 'error');
            }
        })
        .catch(error => {
            this.finalMarksLabel = 'Something went wrong while processing the document.';
            console.error(error);
            this.showMessage('Error', 'Error in getting percentage', 'error');
        });
}


    get isNotQuery() {
        return !(this.document?.documentStatus?.includes('Query'));
    }

    get documentSource() {
        return this.document && this.document.documentSource ? this.document.documentSource : 'Student';
    }

    get provisionalDocument() {
        if (!this.document) return 'Document';
        
        return this.document.provisionalDocumentStatus === 'Provisional Document Uploaded' 
            ? 'Provisional Document' 
            : 'Original Document';
    }

    runActivityLogMethod() {
        let parts = this.document.discussionLog.split('|').map(p => p.trim());
        this.chatMessages = [];

        for (let i = 0; i < parts.length; i += 3) {
            this.chatMessages.push({
                message: parts[i],
                dateTime: parts[i + 1],
                user: parts[i + 2]
            });
        }
    }


    showMessage(title,message,variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }

    getEIcon(status){
        if(status === 'Document Rejected by L1' || status === 'Document Rejected by L2' || status === 'Document Not Eligible'){
            return 'utility:close';
        }else if(status === 'Document Approved' || status === 'Document Initial Approval Granted'){
            return 'utility:check';
        }else if(status === 'Query Response to L2'){
            return 'utility:comments';
        }else if(status === 'Raise Query to L1'){
            return 'utility:anywhere_chat';
        }else if(status === 'On Hold'){
            return 'utility:bookmark';
        }else{
            return 'utility:info';
        }
    }

    getUIcon(status){
        if(status === 'Document Rejected by L1' || status === 'Document Rejected by L2' || status === 'Document Not Eligible'){
            return 'utility:close';
        }else if(status === 'Document Approved'){
            return 'utility:check';
        }else if(status === 'Query Response to L2'){
            return 'utility:comments';
        }else if(status === 'Raise Query to L1'){
            return 'utility:anywhere_chat';
        }else if(status === 'On Hold'){
            return 'utility:bookmark';
        }else{
            return 'utility:info';
        }
    }

    getEVariant(status,type){
        if(type === 'changed'){
            return 'warning';
        }else if(status === 'Document Rejected by L1' || status === 'Document Rejected by L2' || status === 'Document Not Eligible'){
            return 'error';
        }else if(status === 'Document Approved' || status === 'Document Initial Approval Granted'){
            return 'success';
        }else{
            'info';
        }
    }

    getUVariant(status,type){
        if(type === 'changed'){
            return 'warning';
        }else if(status === 'Document Rejected by L1' || status === 'Document Rejected by L2' || status === 'Document Not Eligible'){
            return 'error';
        }else if(status === 'Document Approved'){
            return 'success';
        }else{
            'info';
        }
    }

    get isThisPDF() {
        const path = new URL(this.document.documentUrl).pathname;
        // console.log('path-->'+path);
        const extension = path.split('.').pop().toLowerCase();
        // console.log('extension-->'+extension);
        return extension === 'pdf' ? true : false;
    }

    get isThisDebDocPDF() {
        const path = this.debDetails && this.debDetails.documentUrl ? new URL(this.debDetails.documentUrl).pathname : '';
        // console.log('path-->'+path);
        const extension = path ? path.split('.').pop().toLowerCase() : '';
        // console.log('extension-->'+extension);
        return extension === 'pdf' ? true : false;
    }

    

    get zoomPercentage() {
        return Math.round(this.zoomLevel * 100);
    }

    get isMinZoom() {
        return this.zoomLevel <= this.minZoom;
    }

    get isMaxZoom() {
        return this.zoomLevel >= this.maxZoom;
    }

    get containerStyle() {
        return `transform: scale(${this.zoomLevel}); transform-origin: 0 0;`;
    }

    get iframeStyle() {
        return `width: 100%; height: ${this.frameHeight}; border: none;`;
    }

    handleZoomIn() {
        if (!this.isMaxZoom) {
            this.zoomLevel += this.zoomStep;
        }
    }

    handleZoomOut() {
        if (!this.isMinZoom) {
            this.zoomLevel -= this.zoomStep;
        }
    }

    handleResetZoom() {
        this.zoomLevel = 1;
    }


    buildDiscussionLog(reason, existingLog) {
        // console.log('reason-->'+reason);
        // console.log('existingLog-->'+existingLog);
        
        const formattedDate = new Date().toLocaleString('en-GB', {
            day: 'numeric',
            month: 'short',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true
        }).replace(',', '');
        

        let base = (reason == null ? '' : reason.trim()) + ' | ' + formattedDate + ' | ' + this.currentUserName;
      
        if (existingLog && existingLog.trim() !== '') {
            base += ' |  \n' + existingLog;
        }        
        return base;
    }
}