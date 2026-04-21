/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 19-06-2025
 * @last modified by  : @BK
**/
public without sharing class ApplicationRefundController {
    public School__c objSchool {get;set;}
    public Refund_Payment__c refund {get;set;}
    public String refundId {get;set;}
    public RefundDetails refundDetails {get;set;}
    public NEFTDetails neftDetails {get;set;}
    public String errorMessage {get;set;}

    public ApplicationRefundController() {
        refundDetails = new RefundDetails();
        neftDetails = new NEFTDetails();
        refund = new Refund_Payment__c();
        refundId = ApexPages.currentPage().getParameters().get('id');
        errorMessage = '';

        if(!String.isBlank(refundId)) {
            getRefundDetails();
            
        } else {
            refundId = null;
        }
    }

    public void getRefundDetails(){
        List<Refund_Payment__c> lst = [SELECT id,Refund_Status__c,Cancelled_Cheque_Upload_URL__c,Digital_Signature_URL__c,Account__c,Reason_For_Refund__c,
                                    Account__r.School__c,Type_of_Refund__c,Application_Confirmation_Number__c,Reference_Number__c,Bank_Location__c,
                                    Account__r.Admission_Confirmation_Date__c,Account__r.CreatedDate,Refund_Request_Date__c,CreatedDate,Account__r.Name,
                                    Account__r.PersonEmail,Account__r.PersonMobilePhone,Account__r.Program__r.Program_Name__c,Specify_Other_Reason_for_Refund__c,
                                    Refund_Method__c,Account_Holder_Name__c,Relationship__c,Type_Of_Account__c,IFSC_Code__c,MICR_Code__c,Account_Number__c,
                                    Name_of_the_Bank__c,Account__r.Admission_Status__c,Description_for_Additional_Deduction__c,Refund_Amount__c,Deduction__c,
                                    Total_Amount_To_Refund__c
                                    FROM Refund_Payment__c WHERE Id = :refundId];
        if(!lst.isEmpty()) {
            refund = lst[0];
            refund.id = null;
            objSchool = SchoolUtility.getSchoolDetails(refund.Account__r.School__c);
            setRefundDetails();

            //To check the Refund Status to allow form Submit
            if(refund.Refund_Status__c == 'Application Send to Student' || (String.isNotBlank(refund.Refund_Status__c) && refund.Refund_Status__c.contains('Application Rejected'))){
                refundDetails.checkRefundStatus = true;
            }
            
            if (!refundDetails.checkRefundStatus) {
                refundDetails.studentSignatureDocument = refund.Digital_Signature_URL__c;
            } 

            System.debug('checkRefundStatus -->'+refundDetails.checkRefundStatus);
        }
    }

    public String conversionService(Date convertdate) {
        Datetime convertDT;
        String datetimeconveted;
        convertDT = datetime.newInstance(convertdate.year(), convertdate.month(), convertdate.day());
        datetimeconveted = convertDT.format('dd-M-yyyy');
        return datetimeconveted;
    }

    private void setRefundDetails() {
        refundDetails.refNumber = String.isNotBlank(refund.Application_Confirmation_Number__c) 
                        ? refund.Application_Confirmation_Number__c 
                        : refund.Reference_Number__c;
        System.debug('RefNumber --> ' + refundDetails.refNumber);
        refundDetails.studentName = refund.Account__r.Name;
        refundDetails.studentEmail = refund.Account__r.PersonEmail;
        refundDetails.studentPhone = refund.Account__r.PersonMobilePhone;
        refundDetails.programName = refund.Account__r.Program__r.Program_Name__c;
        refundDetails.typeOfRefund = refund.Type_of_Refund__c;

        if(refund.Account__r.Admission_Confirmation_Date__c == null){
            DateTime accountRegDate = refund.Account__r.CreatedDate;
            refundDetails.registrationDate = accountRegDate.format('dd-M-yyyy');
        }else{
            refundDetails.registrationDate = conversionService(refund.Account__r.Admission_Confirmation_Date__c);
        }
        refundDetails.dateOfCancellation = String.isNotBlank(String.valueOf(refund.Refund_Request_Date__c)) ? conversionService(refund.Refund_Request_Date__c) : refund.CreatedDate.format('dd-M-yyyy'); 

        neftDetails.nameOfAccountHolder = refund.Account_Holder_name__c;
        neftDetails.typeOfRelationship = refund.Relationship__c;
        neftDetails.typeOfAccount = refund.Type_Of_Account__c;
        neftDetails.iFSCCode = refund.IFSC_Code__c;
        neftDetails.mICRCode = refund.MICR_Code__c;
        neftDetails.accountNumber = refund.Account_Number__c;
        neftDetails.nameOfTheBank = refund.Name_of_the_Bank__c;
        neftDetails.bankBranch = refund.Bank_Location__c;
        neftDetails.cancelChequeDocument = refund.Cancelled_Cheque_Upload_URL__c;
        neftDetails.accountNumberConfirm = refund.Account_Number__c; // Assuming this is the same as Account_Number__c for initial load
        System.debug('NEFT Details set: ' + neftDetails);
    }

    /**
    * @description 
    * @author @BK | 28-05-2025 
    **/
    public void updateNEFTDetails() {

        if(validateNEFT()) {
            return ; // If validation fails, exit the method
        }

        Refund_Payment__c obj = new Refund_Payment__c(
            Id = refundId,
            Account_Holder_name__c = neftDetails.nameOfAccountHolder,
            Relationship__c = neftDetails.typeOfRelationship,
            Type_Of_Account__c = neftDetails.typeOfAccount,
            IFSC_Code__c = neftDetails.iFSCCode,
            MICR_Code__c = neftDetails.mICRCode,
            Account_Number__c = neftDetails.accountNumber,
            Name_of_the_Bank__c = neftDetails.nameOfTheBank,
            Bank_Location__c = neftDetails.bankBranch,
            Cancelled_Cheque_Upload_URL__c = neftDetails.cancelChequeDocument,
            Refund_Status__c = 'Refund form Submitted',
            Refund_Method__c = 'NEFT'
        );
        try {
            update obj;
            refundDetails.checkRefundStatus = false; // Reset the checkRefundStatus after successful update
        } catch (Exception e) {
            errorMessage = 'Error updating bank details: ' + e.getMessage();
        }
    }

    /**
    * @description 
    * @author @BK | 28-05-2025 
    * @return Boolean 
    **/
    private Boolean validateNEFT() {
        System.debug('updateNEFTDetails called with refundId: ' + refundId);
        System.debug('NEFT Details: ' + neftDetails);
        errorMessage = '';
        if (String.isBlank(refundId)) {
            errorMessage = 'Refund ID is not provided.';
            return true;
        }
        if (String.isBlank(neftDetails.nameOfAccountHolder) || String.isBlank(neftDetails.typeOfRelationship) || String.isBlank(neftDetails.typeOfAccount) || String.isBlank(neftDetails.iFSCCode) || String.isBlank(neftDetails.mICRCode) || String.isBlank(neftDetails.accountNumber) || String.isBlank(neftDetails.nameOfTheBank)) {
            errorMessage = 'Please fill all required fields.';
            return true;
        }
        if (String.isBlank(neftDetails.cancelChequeDocument)) {
            errorMessage = 'Please upload the Cancelled Cheque Document.';
            return true;
        }
        if (String.isBlank(neftDetails.accountNumberConfirm) || neftDetails.accountNumber != neftDetails.accountNumberConfirm) {
            errorMessage = 'Account Number and Confirm Account Number do not match.';
            return true;
        }
        return false;
    }

    public class RefundDetails {
        public String refNumber {get;set;}
        public String studentName {get;set;}
        public String studentEmail {get;set;}
        public String studentPhone {get;set;}
        public String programName {get;set;}
        public String typeOfRefund {get;set;}
        public String registrationDate {get;set;}
        public String dateOfCancellation {get;set;}
        public Boolean checkRefundStatus {get;set;}
        public String studentSignatureDocument {get;set;}
        public String showOption {get;set;}
        public RefundDetails() {
            refNumber = '';
            studentName = '';
            studentEmail = '';
            studentPhone = '';
            programName = '';
            typeOfRefund = '';
            registrationDate = '';
            dateOfCancellation = '';
            checkRefundStatus = false;
            studentSignatureDocument = '';
            showOption = 'NEFT';
        }
    }

    public class NEFTDetails {
        public String nameOfAccountHolder {get;set;}
        public String typeOfRelationship {get;set;}
        public String typeOfAccount {get;set;}
        public String iFSCCode {get;set;}
        public String mICRCode {get;set;}
        public String accountNumber {get;set;}
        public String nameOfTheBank {get;set;}
        public String bankBranch {get;set;}
        public String cancelChequeDocument {get;set;}
        public String accountNumberConfirm {get;set;}

        public NEFTDetails() {
            nameOfAccountHolder = '';
            typeOfRelationship = '';
            typeOfAccount = '';
            iFSCCode = '';
            mICRCode = '';
            accountNumber = '';
            nameOfTheBank = '';
            bankBranch = '';
            cancelChequeDocument = '';
            accountNumberConfirm = '';
        }
    }

}