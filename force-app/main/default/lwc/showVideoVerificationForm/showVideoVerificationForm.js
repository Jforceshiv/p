import { LightningElement,wire,api,track } from 'lwc';
import createStudentDataStore from "@salesforce/apex/VideoVerificationController.createStudentDataStore";
import getStudentQuestionByProgram from "@salesforce/apex/VideoVerificationController.getStudentQuestionByProgram";
import getAccountData from "@salesforce/apex/VideoVerificationController.getAccountData";
//import getAccount from "@salesforce/apex/VideoVerificationFormController.getAccount";
import Toast from 'lightning/toast';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
export default class ShowVideoVerificationForm extends LightningElement {
   @api accountId;
   //@api recordId;
    @api isNo;
    @api content;
    @api isFormFilled;
    @api taskId;
    @api ratingId;
    
 //Here All Value Available of comboBox 
 @track accountData;
 @track hasLoan = false;
 @track loanData;
 @track questions=[];
 @track duration
 @track appFee;
  refundPolicyLink ;
  @track batchOfEndDate
 @track dob;
 @track dobVal;
 @track enrolledProgram;
 @track programmeDuration
 @track programmeEndDate
 @track programmeExams
 @track UGCGuideLine
 @track passingCriteria
 @track failCriteria
 @track endTermExamination
@track refundPolicy 
@track placementPromises
@track loanInfo
@track batchOfApplicationEndDate
 userName;
   @track questionTrack = [{question1:true,value:'dob'}, {question2:'',value:'enrolledProgram'},
           {question3:'',value:'programmeDuration'}, {question4:'',value:'programmeEndDate'},
           {question5:'',value:'programmeExams'}, {question6:'',value:'UGCGuideLine'},
           {question7:'',value:'passingCriteria'}, {question8:'',value:'failCriteria'},
           {question9:'',value:'endTermExamination'}, {question10:'',value:'refundPolicy'},
           {question11:'',value:'placementPromises'},{question12:'',value:'loanInfo'}
       ];
   
    @wire(getStudentQuestionByProgram, {recordId:'$accountId'})
    wiredStudentQuestions ({ data, error}) {
        
        if (data) {

           this.questions=[...data]
           
          
           
        }
        else if (error) { 
            console.log('Something went wrong');
        }
    }
    @wire(getAccountData, {recordId:'$accountId'})
    wiredAccountData ({ data, error}) {
        
        if (data) {
           this.accountData=data.acc;
           this.loanData=data.loan;
           this.appFee=data.appPayment;
           //console.log('acc--->' + JSON.stringify(this.accountData));
           
           //console.log('acc--->' + JSON.stringify(this.loanData));
           //console.log('acc--->' + JSON.stringify(this.appFee));
           
           const dateOfBirth = new Date(this.accountData.Date_of_Birth__c);
           this.dobVal = ("0" + dateOfBirth.getDate()).slice(-2) + "-" + ("0"+(dateOfBirth.getMonth()+1)).slice(-2) + "-" + dateOfBirth.getFullYear();
           const batchEndDate=new Date(this.accountData.Batch__r.End_Date__c)
           const programName = this.accountData?.Program__r?.Program_Name__c ? (this.accountData.Program__r.Program_Name__c).split(' ')[0] : '';
           console.log('programName',programName)
           const validityInYears = programName !== 'Master' ? 3 : 2;
           this.batchOfEndDate= batchEndDate.toLocaleString('default', { month: 'long' }) + "/" + (batchEndDate.getFullYear()+validityInYears);
           const batchAppEndDate=new Date(this.accountData.Batch__r.Application_End_Date__c)
           this.batchOfApplicationEndDate=("0" + batchAppEndDate.getDate()).slice(-2) + "-" + ("0"+(batchAppEndDate.getMonth()+1)).slice(-2) + "-" + batchAppEndDate.getFullYear();
           const startDate=new Date(this.accountData.Batch__r.Start_Date__c)
           const endDate=new Date(this.accountData.Batch__r.End_Date__c)
           const months =(endDate.getFullYear() - startDate.getFullYear()) * 12 +
           (endDate.getMonth() - startDate.getMonth());
           this.duration=months;
           //console.log('accountData',endDate)
                  }
        else if (error) { 
            console.log('Something went wrong');
        }
        // console.log('this.loanData != null',this.loanData != null);
        // console.log('this.loanData.Loan_Type__c',this.loanData.Loan_Type__c!=null);
        // console.log('this.loanData.Loan_Type__c',this.loanData.Loan_Type__c!='');
        // console.log('this.loanData.Down_Payment_Made__c',this.loanData.Down_Payment_Made__c);
        
        if (this.loanData != null && this.loanData.Loan_Type__c != null && this.loanData.Loan_Type__c != '' && (this.loanData.Down_Payment_Made__c || this.loanData.Is_Applied_For_Financial_Support__c) && !this.loanData.Loan_Application_Cancelled__c && this.loanData.Applied_For_Loan__c ) {
          this.hasLoan = true;
         
      }
    }
 
    @wire(getRecord, { recordId: USER_ID, fields: [NAME_FIELD] })
userRecord({ error, data }) {
    if (data) {
        this.userName = data.fields.Name.value;
        
        
    } else if (error) {
        console.error('Error fetching user data', error);
    }
}

   
//renderedCallback() {
    
 //   if (this.template.querySelector('.refund-link')) {
       
  //    return;
  //  }
//    console.log('question Data',this.questions)

    
    // const refundPolicyLink = document.createElement('a');
    // refundPolicyLink.href = 'https://www.bing.com/';
    // refundPolicyLink.target='_blank';
    // refundPolicyLink.innerText = ' Refund Policy';
    // refundPolicyLink.classList.add('refund-link'); 
    // this.refundPolicyLink = refundPolicyLink;
    
  //  const labelContainer = this.template.querySelector('.refund-label');
  //   if (labelContainer) {
  //        labelContainer.appendChild(refundPolicyLink);
  //   }
//}
   
   handleChange(event) {
        this.dataValue = event.currentTarget.dataset.value;
         
  //  if (this.dataValue === 'Question2') {
        
  //             this.programmeBrochureAndPolicies = event.target.value;
  //            this.questionTrack[1].question2 = this.programmeBrochureAndPolicies==='YES: Proceed with the questionnaire.' ? true : false;
  //            this.questionTrack[1].question2 === false ? this.hideQuestion() : true;
             
  //   }
    if (this.dataValue === 'Question2') {
            
    this.dob = event.target.value;
    this.questionTrack[1].question2 = this.dob==='Yes, it is correct' ? true : false;
    this.questionTrack[1].question2 === false ? this.hideQuestion() : true;
             
    }

    if (this.dataValue === 'Question3') {
            
      this.enrolledProgram = event.target.value;
      this.questionTrack[2].question3 = this.enrolledProgram === 'Yes, correct'  ? true : false;
      this.questionTrack[2].question3 === false ? this.hideQuestion() : true;
             
      }

      if (this.dataValue === 'Question4') {
            
        this.programmeDuration = event.target.value;
        this.questionTrack[3].question4 = this.programmeDuration==='Yes, I am aware and would like to continue' || this.programmeDuration==='I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
        this.questionTrack[3].question4 === false ? this.hideQuestion() : true;
             
        }

        if (this.dataValue === 'Question5') {
             
          this.programmeEndDate = event.target.value;
          this.questionTrack[4].question5 = this.programmeEndDate==='Yes, I am aware' || this.programmeEndDate==='I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
          this.questionTrack[4].question5 === false ? this.hideQuestion() : true;
             
        }  

        if (this.dataValue === 'Question6') {
            
          this.programmeExams= event.target.value;
          this.questionTrack[5].question6 = this.programmeExams==='Yes, I am aware' || this.programmeExams==='I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
          this.questionTrack[5].question6 === false ? this.hideQuestion() : true;
             
        } 
        if (this.dataValue === 'Question7') {
            
          this.UGCGuideLine= event.target.value;
          this.questionTrack[6].question7 = this.UGCGuideLine==='Yes, I understand' || this.UGCGuideLine==='I was unaware earlier, but I understand this and would like to continue.' ? true : false;
          this.questionTrack[6].question7 === false ? this.hideQuestion() : true;
             
        } 
        if (this.dataValue === 'Question8') {
          
          this.passingCriteria= event.target.value;
          this.questionTrack[7].question8 = this.passingCriteria === 'Yes, I am aware' || this.passingCriteria === 'I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
          this.questionTrack[7].question8 === false ? this.hideQuestion() : true;
             
        } 
        if (this.dataValue === 'Question9') {
           this.failCriteria=event.target.value        
          this.questionTrack[8].question9 = this.failCriteria==='Yes, I am aware' || this.failCriteria === 'I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
          this.questionTrack[8].question9 === false ? this.hideQuestion() : true;
           
        }
        if (this.dataValue === 'Question10') {
         
          this.endTermExamination=event.target.value; 
          this.questionTrack[9].question10 = this.endTermExamination==='Yes, I agree' || this.endTermExamination==='I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
          this.questionTrack[9].question10 === false ? this.hideQuestion() : true;
       } 
       if(this.dataValue==='Question11'){
        this.refundPolicy=event.target.value;
        this.questionTrack[10].question11 = this.refundPolicy==='Yes, I understand' || this.refundPolicy==='I was unaware earlier, but I\'m fine with it and would like to continue.' ? true : false;
        this.questionTrack[10].question11 === false ? this.hideQuestion() : true;

       }
       if(this.dataValue==='Question12'){
        this.placementPromises=event.target.value;
        
        this.questionTrack[11].question12 = (this.placementPromises==='Yes, I understand' || this.placementPromises==='I was unaware earlier, but I understand this and would like to continue.') && this.hasLoan ? true : false;
        this.questionTrack[11].question12 === false ? this.hideQuestion() : true;
        //this.programDurationVerification = event.target.value;
        // if (this.placementPromises !== 'Yes, I understand') {
        //     this.hideQuestion();
        // }
        // else if (this.placementPromises === 'Yes, I understand' && this.hasLoan) {
        //     this.questions[11].question12 = true;
        // }
        // else if (this.placementPromises === 'Yes, I understand' && !this.hasLoan) {
        //     this.questions[11].question12 = false;
        //     //this.questions[4].question5 = true;
        // }

       }
       if(this.dataValue==='Question13'){
        this.loanInfo=event.target.value;
       }
    }

    //if question not correct this will hide question
    
    hideQuestion() {
      let check = false;
      let count = 0;

      
      this.questionTrack.forEach(questionObj => {
        
        count = count + 1;
          if (questionObj.hasOwnProperty(this.dataValue.toLowerCase())) {
              check = true;
          }
       
          if (check) {
              let questionKey = `question${count}`;
              questionObj[questionKey] = false;
              let resetData = questionObj.value;
              this[resetData] = '';
              
          }
      });
  }



    //Here All the Option Available

    dobOption = [
         { label: 'Yes, it is correct', value: 'Yes, it is correct' },
         { label: 'No, it does not match', value: 'No, it does not match' },
     ];

     enrolledProgramOption = [
        { label: 'Yes, correct', value: 'Yes, correct' },
        { label: 'No, it is not correct', value: 'No, it is not correct' }
    ];

    programmeDurationOption = [
        { label: 'Yes, I am aware and would like to continue', value: 'Yes, I am aware and would like to continue' },
        { label: 'No, I was unaware and do not wish to continue', value: 'No, I was unaware and do not wish to continue' },
        {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.',value: 'I was unaware earlier, but I\'m fine with it and would like to continue.'}

    ];

    programmeEndDateOption= [
        { label: 'Yes, I am aware', value: 'Yes, I am aware' },
        { label: 'No, I was unaware and disagree', value:'No, I was unaware and disagree' },
        {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.',value: 'I was unaware earlier, but I\'m fine with it and would like to continue.' }

    ];

    programmeExamsOption= [
        { label: 'Yes, I am aware', value: 'Yes, I am aware' },
        { label: 'No, I was unaware and I disagree', value: 'No, I was unaware and I disagree' },
        {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.',value: 'I was unaware earlier, but I\'m fine with it and would like to continue.' }
    ];

    UGCGuideLineOption= [
        { label: 'Yes, I understand', value: 'Yes, I understand' },
        { label: 'No, I had the wrong information and do not agree', value: 'No, I had the wrong information and do not agree' },
        { label: 'I was unaware earlier, but I understand this and would like to continue.', value: 'I was unaware earlier, but I understand this and would like to continue.' }
    ];
    

    passingCriteriaOption=[
      { label: 'Yes, I am aware', value: 'Yes, I am aware' },
      { label: 'No, I was unaware and disagree', value: 'No, I was unaware and disagree' },
      {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.', value: 'I was unaware earlier, but I\'m fine with it and would like to continue.'}
  ]
  
  failCriteriaOption=[
        { label: 'Yes, I am aware', value: 'Yes, I am aware' },
        { label: 'No, I was unaware and disagree', value: 'No, I was unaware and disagree' },
        {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.', value: 'I was unaware earlier, but I\'m fine with it and would like to continue.'}

    ] 
	  endTermExaminationOption=[
        { label: 'Yes, I agree', value: 'Yes, I agree' },
        { label: 'No, I do not agree', value: 'No, I do not agree' },
        {label: 'I was unaware earlier, but I\'m fine with it and would like to continue.', value: 'I was unaware earlier, but I\'m fine with it and would like to continue.'}

    ]
    refundPolicyOption=[
      { label: 'Yes, I understand', value: 'Yes, I understand' },
      { label: 'No, I was unaware and do not agree', value: 'No, I was unaware and do not agree' },
      { label: 'I was unaware earlier, but I\'m fine with it and would like to continue.', value:'I was unaware earlier, but I\'m fine with it and would like to continue.'}
    ]
    placementPromisesOption=[
      { label: 'Yes, I understand', value: 'Yes, I understand' },
      { label: 'No, I had the wrong information and do not wish to continue', value: 'No, I had the wrong information and do not wish to continue' },
      { label: 'I was unaware earlier, but I understand this and would like to continue', value: 'I was unaware earlier, but I understand this and would like to continue.'}
    ]
    loanInfoOption=[
      { label: 'Yes, I understand', value: 'Yes, I understand' },
      { label: 'No, I do not agree', value: 'No, I do not agree' },
      { label:'I was unaware earlier, but I understand this and would like to continue.',value:'I was unaware earlier, but I understand this and would like to continue.'}
    ]
    get question1() {
      return this?.questionTrack[0]?.question1;
  }

  get question2() {
    return this?.questionTrack[1]?.question2;
  }

  get question3() {
    return this?.questionTrack[2]?.question3;
  }

  get question4() {
    return this?.questionTrack[3]?.question4;
  }

  get question5() {
    return this?.questionTrack[4]?.question5;
  }
  get question6() {
    return this?.questionTrack[5]?.question6;
  }
  get question7() {
    return this?.questionTrack[6]?.question7;
  }
  get question8() {
    return this?.questionTrack[7]?.question8;
  }
  get question9() {
    return this?.questionTrack[8]?.question9;
  }
  get question10() {
    return this?.questionTrack[9]?.question10;
  }
  get question11() {
    return this?.questionTrack[10]?.question11;
  }
  get question12() {
    return this?.questionTrack[11]?.question12 && this.hasLoan;
  }


 
    //All Questions Available in the form of label
    get dobLabel(){
      if(this.dobVal!==undefined){
      return `Please could you confirm your Date of Birth?[${this.dobVal}]`   
      }
    }
     get enrolledProgramLabel(){
      return `You have enrolled in the program ${this.accountData.Program__r.Program_Name__c} ${!this.accountData.Specialization__c?'':this.accountData.Specialization__c}. Can you confirm this?`

     }
     get programmeDurationLabel(){
      return `Are you aware that the program duration is ${this.duration} month and mode of delivery is online? Do you wish to continue?`
     }
     get programmeEndDateLabel(){
      return `You will need to complete your program by ${this.batchOfEndDate}. Are you aware of this program validity end date?`
    }
    get programmeExamsLabel(){
      return this.questions[4].Question;
      
    }
    get UGCGuideLineLabel() {   
      return this.questions[5].Question;
    }
    
     get passingCriteriaLabel(){
      return this.questions[6].Question;
    }
    get failCriteriaLabel(){
      return this.questions[7].Question;
    }
    get endTermExaminationLabel(){     
      return this.questions[8].Question;
    }
    get refundPolicyLabel(){     
      return `Please note that the last date of application is ${this.batchOfApplicationEndDate}. As per the ${this.accountData.School__r.Name} refund policy, if a cancellation is applied. <br> i> ≥15 days before the last date - 100% tuition fee is eligible for refund <br> ii. <15 days till the last date - 90% tuition fee is eligible for refund <br> iii. ≤15 days after the last date - 80% tuition fee is eligible for refund <br> iv. 16 to 30 days after the last date - 50% tuition fee is eligible for refund <br> v. >30 days after the last date - No refund is allowed after that.<br> Registration fees rs ${this.appFee.Amount__c} is non-refundable. Are you aware of this policy?`      
    }
    get placementPromisesLabel(){
      return `Please note that ${this.accountData.School__r.Name} does NOT promise or guarantee a job or progression in your current job. Career services, offered by Emeritus, empower you to manage your career proactively. We do not promise placement as a service. Do you wish to continue?`
    }
 
    get loanInfoLabel(){
      if(this.loanData){
      return `We understand that you have opted for financial assistance from ${this.loanData.Loan_Type__c} for an amount of ${this.loanData.Loan_Amount__c} over a tenure of ${this.loanData.Tenure__c}. Please note that the University has no role in this arrangement. The agreement is strictly between you and ${this.loanData.Loan_Type__c}. You must abide by the terms and conditions of this agreement, and any issues arising from it must be resolved directly with them. Do you acknowledge and agree to this?`     
    }
      return '';
    }
  @api validate() {
    this.isNo = false;
    this.isFormFilled = false;
  
    if ((this.questionTrack[0].question1 === true && !this.isNotBlank(this.dob)) ||
          (this.questionTrack[1].question2 === true && !this.isNotBlank(this.enrolledProgram)) ||
          (this.questionTrack[2].question3 === true && !this.isNotBlank(this.programmeDuration)) ||
          (this.questionTrack[3].question4 === true && !this.isNotBlank(this.programmeEndDate)) ||
          (this.questionTrack[4].question5 === true && !this.isNotBlank(this.programmeExams)) ||
          (this.questionTrack[5].question6 === true && !this.isNotBlank(this.UGCGuideLine)) ||
          (this.questionTrack[6].question7 === true && !this.isNotBlank(this.passingCriteria)) ||
          (this.questionTrack[7].question8 === true && !this.isNotBlank(this.failCriteria)) ||
          (this.questionTrack[8].question9 === true && !this.isNotBlank(this.endTermExamination)) ||
          (this.questionTrack[9].question10 === true && !this.isNotBlank(this.refundPolicy)) ||
          (this.questionTrack[10].question11 === true && !this.isNotBlank(this.placementPromises)) ||
          (this.questionTrack[11].question12 === true && !this.isNotBlank(this.loanInfo)) 
        ) {
          
        this.handleShowToast('Error','Please fill all required field','error');
        this.isFormFilled = false;
        return;
    }
    this.isFormFilled = true;
   
    let map1 = {};
    
    map1['Does the students photo in our database match the person on this video call?'] = 'Yes, – Proceed with questionnaire';
    map1[this.dobLabel] = this.dob;
    map1[this.enrolledProgramLabel] = this.enrolledProgram;
    map1[this.programmeDurationLabel] = this.programmeDuration;
    map1[this.programmeEndDateLabel] = this.programmeEndDate;
    map1[this.programmeExamsLabel] = this.programmeExams;
    map1[this.UGCGuideLineLabel] = this.UGCGuideLine;
    map1[this.passingCriteriaLabel] = this.passingCriteria;
    map1[this.failCriteriaLabel] = this.failCriteria;
    map1[this.endTermExaminationLabel] = this.endTermExamination;
    map1[this.refundPolicyLabel] = this.refundPolicy;
    map1[this.placementPromisesLabel] = this.placementPromises;
    map1[this.loanInfoLabel]=this.loanInfo;
    //map1['comments'] = this.comments;
    
    let verify = false;
   
  
//  this.re_registrationAndArrearsFees !== 'No, the student is disagree (I hear you, and I will request the Programme Advisor to get in touch with you; thank you).' && this.isNotBlank(this.re_registrationAndArrearsFees)
    if (this.dob !== 'No, it does not match' && this.isNotBlank(this.dob) &&
  this.enrolledProgram !== 'No, it is not correct' && this.isNotBlank(this.enrolledProgram) &&
  this.programmeDuration !== 'No, I was unaware and do not wish to continue' && this.isNotBlank(this.programmeDuration) &&
  this.programmeEndDate !== 'No, I was unaware and disagree' && this.isNotBlank(this.programmeEndDate) &&
  this.programmeExams !== 'No, I was unaware and I disagree' && this.isNotBlank(this.programmeExams) &&
  this.UGCGuideLine !== 'No, I had the wrong information and do not agree' &&  this.isNotBlank(this.UGCGuideLine) &&
  this.passingCriteria !== 'No, I was unaware and disagree' && this.isNotBlank(this.passingCriteria) &&
  this.failCriteria !== 'No, I was unaware and disagree' && this.isNotBlank(this.failCriteria) &&
  this.endTermExamination !== 'No, I do not agree' && this.isNotBlank(this.endTermExamination) &&
  this.refundPolicy !== 'No, I was unaware and do not agree' && this.isNotBlank(this.refundPolicy) &&
  this.placementPromises !== 'No, I had the wrong information and do not wish to continue' && this.isNotBlank(this.placementPromises) &&
  this.loanInfo !== 'No, I do not agree' 
   
)     {
        verify = true;
    }

    this.content = '<ul>'
    if (this.dob ===  'No, it does not match') {
        this.content = this.content + '<li>' + this.dobLabel +  '</li>';
        this.isNo = true;
    }
   
    if (this.enrolledProgram === 'No, it is not correct') {
        this.content = this.content + '<li>' + this.enrolledProgramLabel + '</li>';
        this.isNo = true;
    }
     
     if (this.programmeDuration === 'No, I was unaware and do not wish to continue') {
        this.content = this.content + '<li>' + this.programmeDurationLabel + '</li>';
        this.isNo = true;
    }
    if (this.programmeEndDate === 'No, I was unaware and disagree') {
        this.content = this.content + '<li>'+ this.programmeEndDateLabel + '</li>';
        this.isNo = true;
    }
    if (this.programmeExams === 'No, I was unaware and I disagree') {
        this.content = this.content + '<li>' + this.programmeExamsLabel + '</li>';
        this.isNo = true;
    }
    if (this.UGCGuideLine === 'No, I had the wrong information and do not agree') {
        this.content = this.content + '<li>' + this.UGCGuideLineLabel + '</li>';
        this.isNo = true;
    }
   

    if (this.passingCriteria === 'No, I was unaware and disagree') {
        this.content = this.content + '<li>' + this.passingCriteriaLabel + '</li>';
        this.isNo = true;
    }
    if (this.failCriteria === 'No, I was unaware and disagree') {
        this.content = this.content + '<li>' + this.failCriteriaLabel + '</li>';
        this.isNo = true;
    }
    
   
    if (this.endTermExamination === 'No, I do not agree') {
        this.content = this.content + '<li>' + this.endTermExaminationLabel + '</li>';
        this.isNo = true;
    }
    if (this.refundPolicy === 'No, I was unaware and do not agree') {
      this.content = this.content + '<li>' + this.refundPolicyLabel + '</li>';
      this.isNo = true;
  }
  if(this.placementPromises === 'No, I had the wrong information and do not wish to continue'){
    this.content = this.content + '<li>' + this.placementPromisesLabel + '</li>';
    this.isNo = true;
  }
  if(this.loanInfo === 'No, I do not agree'){
    this.content = this.content + '<li>' + this.loanInfoLabel + '</li>';
    this.isNo = true;
  }
   
    this.content = this.content + '</ul>';



    //change
    createStudentDataStore({verify : verify,recordId : this.accountId,vvcId : this.taskId,mapOfQuestionAndAns : map1,userName : this.userName}).then(result => {
   
      this.handleShowToast('Success',result.msg,'success');
      //this.ratingId = 'a1dIk000000Dr7k';
      //handleClose();
  }).catch(error => {
   
      this.handleShowToast('Error','Some thing went wrong','error');
      //handleClose();
  })

  }
  handleShowToast(labelValue,setMessage,variantValue) {
   
    Toast.show({
        label: labelValue,
        message: setMessage,
        mode: 'dismissable',
        variant: variantValue
    });
}  
  
  isNotBlank(str) {
    if (str === "" || str === undefined) {
        return false;
    } else {
        return true;
    }
}

  


 }