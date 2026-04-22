import { LightningElement, api, wire, track } from 'lwc';
import Toast from 'lightning/toast';
import getAccountDetails from '@salesforce/apex/AccountDetailsDocumentVerficationHandler.getAccountDetails';
import getWorkExperienceDetails from '@salesforce/apex/AccountDetailsDocumentVerficationHandler.getWorkExperienceDetails';
import saveWorkExperience from '@salesforce/apex/AccountDetailsDocumentVerficationHandler.saveWorkExperience';
import saveGraduate from '@salesforce/apex/AccountDetailsDocumentVerficationHandler.saveGraduate';
export default class AccountDetailsDocumentVerification extends LightningElement {

    @api recordId;
    @api userprofilename;
    @api admissionCounsellor;
    isUserAccess = false;
    graduationMarks;
    isEditGraduateMarks = false;
    isEditPostGraduateMarks = false;
    @track isVITOrBUSchool = false;
    @track isBUSchool = false;
    @track accData;
    lstWorkExperience;
    @track isVITSchool;
    activeSections = ['Personal Details', 'Academic Details', 'Work Experience'];
    activeSectionsMessage = '';
    editXP = {
        id: '',
        newValue: ''
    }

    @wire(getAccountDetails, { recordId: '$recordId' })
    accData({ data, error }) {
        if (data) {
            //this.accData=data
            this.accData = JSON.parse(JSON.stringify(data));
            if (this.userprofilename == 'Emeritus Admission' || this.userprofilename == 'System Administrator') {
                this.isUserAccess = true;
            }
            // console.log('account data-->' + JSON.stringify(this.accData));
            if (this.accData.schoolName == 'VIT'  || this.accData.schoolName == 'BU') {
                this.isVITOrBUSchool = true;
            }else if(this.accData.schoolName == 'BU'){
                this.isBUSchool = true;
            } else {
                this.isVITOrBUSchool = false;
            }

        } else if (error) {
            console.log(error);
            console.log(error.message);
        }
    }

    @wire(getWorkExperienceDetails, { recordId: '$recordId' })
    lstWorkExperience({ data, error }) {
        if (data) {
            this.lstWorkExperience = data;

            // console.log('lstWorkExperience-->' + this.lstWorkExperience);
        } else if (error) {

        }
    }

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;

        if (openSections.length === 0) {
            this.activeSectionsMessage = 'All sections are closed';
        } else {
            this.activeSectionsMessage =
                'Open sections: ' + openSections.join(',');
        }
    }


    //<-------------------------------------------------------------------------------------->

handleShowToast(labelValue, setMessage, variantValue) {
        console.log('toast');
        Toast.show({
            label: labelValue,
            message: setMessage,
            mode: 'dismissible',
            variant: variantValue,
           
        });
    }
  
    //Create Graduate Marks Editable

    editGraduateMarks(e) {
        this.isEditGraduateMarks = true;
    }
    cancelGraduateMarks() {
        this.isEditGraduateMarks = false;
        
        
    }

    graduateMarksChange(e) {
        // console.log('this.graduationMarks--->', this.graduationMarks)
        this.graduationMarks = e.target.value;
        // console.log('this.graduationMarks--->', this.graduationMarks)

    }
    saveGraduateMarks() {
        // console.log('this.graduationMarks--->', this.graduationMarks)
         if (this.isVITOrBUSchool) {
            if ((!(this.graduationMarks >= 1 && this.graduationMarks <= 100))|| this.graduationMarks == null || this.graduationMarks == undefined|| this.graduationMarks == '') {
                this.handleShowToast('Warning', 'Please enter valid graduation marks', 'Warning');
                return;
            }    
        }else{
            if ((!(this.graduationMarks >= 11 && this.graduationMarks <= 100))|| this.graduationMarks == null || this.graduationMarks == undefined|| this.graduationMarks == '') {
                this.handleShowToast('Warning', 'Please enter valid graduation marks', 'Warning');
                return;
            }
        }
        saveGraduate({ recordId: this.recordId, graduationMarks: this.graduationMarks, counsellorName: this.admissionCounsellor })
            .then(() => {
                this.accData.graduationMarks = this.graduationMarks;
                this.handleShowToast('Success', 'Data saved successfully!', 'success');
                this.isEditGraduateMarks = false;

            })
            .catch((err) => {
                console.error(err)
                this.handleShowToast('Error', 'something went wrong', 'Error');
            });
    }




    //Create Work Experience Editable.
    workExperienceFieldChange(e) {
        this.editXP.id = e.target.dataset.id;
        this.editXP.newValue = e.target.value;

    }

    editWorkExperience(event) {
        const id = event.currentTarget.dataset.id;
        console.log(typeof id);


        this.lstWorkExperience = this.lstWorkExperience.map(exp => {

            return { ...exp, isEditMode: exp.workExperienceId == id };
        });

    }

    cancelWorkExperienceForm(event) {
        const id = event.currentTarget.dataset.id;
        this.lstWorkExperience = this.lstWorkExperience.map(exp => {
            if (exp.workExperienceId == id) {
                return { ...exp, isEditMode: false };
            }
            return exp;
        });
    }

    saveFormWorkExperience(event) {
        const id = event?.currentTarget?.dataset?.id;
        console.log('this.editXP.newValue',this.editXP.newValue)
          if (!(this.editXP.newValue >= 1 || this.editXP == null || this.editXP == undefined|| this.newValue == '')) {
            console.log('this.editXP.newValue--->', this.editXP.newValue)
            this.handleShowToast('Warning', 'Please enter valid Months of Experience ', 'Warning');
            return;
        }
        
        saveWorkExperience({ recordId: this.recordId, wxId: this.editXP.id, monthVal: this.editXP.newValue, counsellorName: this.admissionCounsellor })
            .then(() => {
                this.handleShowToast('Success', 'Data saved successfully!', 'success');
                this.lstWorkExperience = this.lstWorkExperience.map(element => {
                    if (element.workExperienceId === this.editXP.id) {
                        return { ...element, monthOfExperience: this.editXP.newValue };
                    }
                    return element;
                });
            })
            .catch(() => {
                this.handleShowToast('Error', 'something went wrong', 'Error');

            });

        this.lstWorkExperience = this?.lstWorkExperience?.map(exp => {
            if (exp?.workExperienceId == id) {
                return { ...exp, isEditMode: false }
            }
            return exp;
        });

    }


}