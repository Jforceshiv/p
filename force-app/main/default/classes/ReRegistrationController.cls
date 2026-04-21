/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-11-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class ReRegistrationController {
    public ReRegistration objReRegistration { get; set; }
    public String recordId;
    public ErrorMessageWrapper errorMessageWrapper {get;set;}
    public Boolean isDataFetched;
    public String schoolName;
    public List<SelectOption> lstSpecalisation {get;set;}
    public List<SelectOption> lstBatchOption {get;set;}
    
    public ReRegistrationController() {
        objReRegistration = new ReRegistration();
        errorMessageWrapper = new ErrorMessageWrapper();
        isDataFetched =false;
        schoolName = '';
        lstSpecalisation = new List<SelectOption>();
        lstBatchOption = new List<SelectOption>();
    }

    public Id getRecordId() {
        return this.recordId;
    }

 
    public void setRecordId(Id recordId) {
        this.recordId = recordId;
        if(String.isNotBlank(this.recordId) && !isDataFetched) {
            checkReRegistrationIsOpen();
            isDataFetched = true;
        }
    }
    
    public void checkReRegistrationIsOpen() {
        // 1. Fetch Opportunities
        objReRegistration.lstOpportunity = [
            SELECT Id, Semester__c, Session_Month__c, Session_Year__c, StageName, 
                   Account.Program__r.Session_Gap__c, Account.Program__r.Total_Semester__c, 
                   Name, AccountId, Product__c, Program__c, School__c, Account.School__r.Name, Batch__c, 
                   Service_Provider__c, Tagged_PriceBook__c, Scholarship_Application__c, 
                   Scholarship_Discount__c, Account.Program__r.Program_Name__c,
                   Account.Program__c, Account.Batch__c, Re_Registration_Status__c,
                   Account.Batch__r.Admission_Session_Month__c, Account.Batch__r.Admission_Session_Year__c,
                   Account.BatchOption__c, Account.Specialization__c, Batch_Option__c,
                   Account.BatchOption__r.Name, Batch_Option__r.Name
            FROM Opportunity 
            WHERE AccountId = :recordId AND StageName != 'Closed Lost' 
            ORDER BY Semester__c DESC
        ];
    
        // 2. Find the latest Closed Won Opportunity
        for (Opportunity opp : objReRegistration.lstOpportunity) {
            if (opp.StageName == 'Closed Won' && opp.Semester__c != null) {
                Integer currentSemester = Integer.valueOf(opp.Semester__c);
                schoolName = opp.Account.School__r.Name;
                if (currentSemester > objReRegistration.lastClosedWonSemester) {
                    assignLatestClosedWonDetails(opp, currentSemester);
                }
            }
        }
    
        // 3. Check if Re-Registration is open
        if (objReRegistration.totalSemester >= objReRegistration.currentSemester && objReRegistration.programId != null) {
            checkReRegistrationCalendar();
        }
    
        // 4. Check for existing Re-Registration in current session
        if (objReRegistration.objAcademicSession != null && !objReRegistration.isReRegistrationAlreadyDoneForCurrentSession) {
            checkExistingReRegistration();
        }

        configureSpecalisationOption();

        configureBatchOptionChange();

        // 5. Check for closed won pending for payment already paid
        if(objReRegistration.isReRegistrationAvailable && objReRegistration.currentOpportunityId != null && objReRegistration.currentOpportunity != null) {
            checkClosedWonPending();
        }
    }

    public Boolean checkForVITBatch(String batchSessionYear, String batchSessionMonth) {
        if (String.isBlank(batchSessionYear) || String.isBlank(batchSessionMonth)) {
            return false;
        }
        Date batch4date = OpportunityAndLineItemHelper.getSessionDate(2025, 'June', 0);
        Date currentBatchDate = OpportunityAndLineItemHelper.getSessionDate(Integer.valueOf(batchSessionYear), batchSessionMonth, 0);
        return currentBatchDate >= batch4date;
    }

    public void configureSpecalisationOption() {
        Boolean checkIfVITBatchIsGreaterThan4 = checkForVITBatch(objReRegistration.batchSessionYear, objReRegistration.batchSessionMonth);
        
        if(objReRegistration.lastClosedWonOpportunity != null && schoolName == 'VIT' && objReRegistration.currentSemester == 3 && checkIfVITBatchIsGreaterThan4) {
            lstSpecalisation = getProgramSpecialization(objReRegistration.programId);
            if (!lstSpecalisation.isEmpty()) {
                objReRegistration.isSpecalisationChangedAvailable = true;
                objReRegistration.newSlectedSpecalisation = objReRegistration.currentlySelectedSpecalisation;

            }
            List<Change_Request__c> lstChangeRequest = [SELECT Id, New_Program_Specialisation__c FROM Change_Request__c WHERE 
                Opportunity__c = :objReRegistration.currentOpportunityId AND Status__c = 'New' AND Account__c = :recordId 
                AND Opportunity__c != null AND Opportunity__r.Semester__c = '3' AND Type_of_Request__c = 'Specialisation Change - VIT' LIMIT 1];
            objReRegistration.specialisationChangeRequestId = lstChangeRequest.isEmpty() ? null : lstChangeRequest[0].Id;
        }
    }

     public List<SelectOption> getProgramSpecialization(Id programId){
        List<Program__c> lstProgram = [SELECT Id, Program_Speclization__c FROM Program__c WHERE Id = :programId];
        if (lstProgram.isEmpty()) return new List<SelectOption>(); 
        String programSpecialization = lstProgram[0].Program_Speclization__c;
        System.debug('programSpecialization-->'+programSpecialization);
        List<SelectOption> options = new List<SelectOption>();
        if(programSpecialization == null || programSpecialization == ''){
            objReRegistration.isSpecalisationChangedAvailable = true;
            objReRegistration.isSpecalicationAvailable = false;
            return options;
        }
        objReRegistration.isSpecalicationAvailable = true;
        List<String> specializationList = programSpecialization.split(';');
        objReRegistration.isSpecalisationChangedAvailable = true;
        
        for( String option : specializationList) {
            options.add(new SelectOption(option,option));
        }
        return options;
    }

    public void configureBatchOptionChange() {
        Boolean checkIfVITBatchIsGreaterThan4 = checkForVITBatch(objReRegistration.batchSessionYear, objReRegistration.batchSessionMonth);
        if(schoolName == 'VIT' && checkIfVITBatchIsGreaterThan4) {
            objReRegistration.isBatchOptionAvailable = true;
            objReRegistration.currentlySelectedBatchOption = getCurrentlySelectedBatchOption();
            objReRegistration.newSelectedBatchOption = objReRegistration.currentlySelectedBatchOption;
            lstBatchOption = getBatchOptionsForVIT(objReRegistration.batchId);
            List<Change_Request__c> lstChangeRequest = [SELECT Id, New_Program_Specialisation__c FROM Change_Request__c WHERE 
                Opportunity__c = :objReRegistration.currentOpportunityId AND Status__c = 'New' AND Account__c = :recordId 
                AND Opportunity__c != null AND Type_of_Request__c = 'Batch Option Change - VIT' LIMIT 1];
            objReRegistration.batchOptionChangeRequestId = lstChangeRequest.isEmpty() ? null : lstChangeRequest[0].Id;
        }
    }

    public String getCurrentlySelectedBatchOption() {
        return String.isNotBlank(objReRegistration.currentlySelectedBatchOption) ? 
            objReRegistration.currentlySelectedBatchOption : 
            String.isNotBlank(objReRegistration.lastClosedWonOpportunity.Batch_Option__c) ? 
                objReRegistration.lastClosedWonOpportunity.Batch_Option__c : 
                objReRegistration.lastClosedWonOpportunity.Account.BatchOption__c;
    }

    public List<SelectOption> getBatchOptionsForVIT(Id batchId) {
        List<Batch_Option__c> lstBatchOptions = [SELECT Id, Name FROM Batch_Option__c WHERE Batch__c = :batchId];
        List<SelectOption> options = new List<SelectOption>();
        for (Batch_Option__c batchOption : lstBatchOptions) {
            options.add(new SelectOption(batchOption.Id, batchOption.Name));
        }
        objReRegistration.batchChangeRequestOptionAvailable = !options.isEmpty();
        objReRegistration.isBatchOptionAvailable = !options.isEmpty();
        return options;
    }
    
    // Helper method to update latest Closed Won details
    private void assignLatestClosedWonDetails(Opportunity opp, Integer semester) {
        objReRegistration.lastClosedWonSemester = semester;
        objReRegistration.lastClosedWonSessionMonth = opp.Session_Month__c;
        objReRegistration.lastClosedWonSessionYear = opp.Session_Year__c;
        objReRegistration.sessionGap = Integer.valueOf(opp.Account.Program__r.Session_Gap__c);
        objReRegistration.currentSemester = semester + 1;
        objReRegistration.totalSemester = Integer.valueOf(opp.Account.Program__r.Total_Semester__c);
        objReRegistration.lastClosedWonOpportunity = opp;
        objReRegistration.programName = opp.Account.Program__r.Program_Name__c;
        objReRegistration.programId = opp.Account.Program__c;
        objReRegistration.batchId = opp.Account.Batch__c;
        objReRegistration.currentlySelectedSpecalisation = opp.Account.Specialization__c;
        objReRegistration.batchSessionMonth = opp.Account.Batch__r.Admission_Session_Month__c;
        objReRegistration.batchSessionYear = opp.Account.Batch__r.Admission_Session_Year__c;
    }
    
    // Helper method to check Re-Registration calendar
    private void checkReRegistrationCalendar() {
        String currentSemesterStr = String.valueOf(objReRegistration.currentSemester);
        // Date sessionDate = OpportunityAndLineItemHelper.getSessionDate(
        //             Integer.valueOf(objReRegistration.lastClosedWonSessionYear),
        //             objReRegistration.lastClosedWonSessionMonth, 
        //             objReRegistration.sessionGap
        //         );
        List<Academic_Session__c> lstAcademicSession = [
            SELECT Id, Semester__c, Session_Month__c, Session_Year__c 
            FROM Academic_Session__c 
            WHERE Type__c = 'Re-Registration' 
            AND Is_Active__c = true 
            AND Program__c = :objReRegistration.programId 
            AND Start_Date__c <= TODAY 
            AND End_Date__c >= TODAY 
            AND (Semester__c = null OR  (Semester__c != null AND Semester__c INCLUDES (:currentSemesterStr)) )
            // AND Semester__c INCLUDES (:currentSemesterStr) 
            // AND Session_Year__c = :String.valueOf(sessionDate.year())
            // AND Session_Month__c = :OpportunityAndLineItemHelper.getMonthNameFromMonthKey(sessionDate.Month())
            LIMIT 1
        ];
    
        if (!lstAcademicSession.isEmpty()) {
            objReRegistration.objAcademicSession = lstAcademicSession[0];
            if (isSameSessionAsLastClosedWon()) {
                handleAlreadyRegisteredCase();
            } else {
                handleOpenRegistrationCase();
            }
        } else {
            objReRegistration.reRegistrationMessage = 'You have successfully completed your registration for Semester '+objReRegistration.lastClosedWonSemester+'. Please wait for the next registration window to open for the subsequent semester.';
        }
    }
    
    // Helper method to check if session matches last Closed Won
    private Boolean isSameSessionAsLastClosedWon() {
        return objReRegistration.objAcademicSession.Session_Month__c == objReRegistration.lastClosedWonSessionMonth && 
               objReRegistration.objAcademicSession.Session_Year__c == objReRegistration.lastClosedWonSessionYear;
    }
    
    // Helper method for already registered case
    public void handleAlreadyRegisteredCase() {
        objReRegistration.currentSessionMonth = objReRegistration.lastClosedWonSessionMonth;
        objReRegistration.currentSessionYear = objReRegistration.lastClosedWonSessionYear;
        objReRegistration.currentSemester = objReRegistration.lastClosedWonSemester;
        objReRegistration.isReRegistrationAlreadyDoneForCurrentSession = true;
        // objReRegistration.reRegistrationMessage = 'Re-Registration already done for current semester';
        objReRegistration.reRegistrationMessage = 'You have successfully completed your registration for Semester '+objReRegistration.lastClosedWonSemester+'. Please wait for the next registration window to open for the subsequent semester.';
    }
    
    // Helper method for open registration case
    private void handleOpenRegistrationCase() {
        objReRegistration.currentSessionMonth = objReRegistration.objAcademicSession.Session_Month__c;
        objReRegistration.currentSessionYear = objReRegistration.objAcademicSession.Session_Year__c;
        objReRegistration.showReRegistrationPaymentButton = true; // Payment is at VTOP side
        objReRegistration.isReRegistrationAvailable = true;
    }
    
    // Helper method to check existing Re-Registration
    private void checkExistingReRegistration() {
        for (Opportunity opp : objReRegistration.lstOpportunity) {
            if (matchesCurrentSession(opp)) {
                objReRegistration.currentOpportunityId = opp.Id;
                objReRegistration.currentOpportunity = opp;
                objReRegistration.currentlySelectedBatchOption = opp.Batch_Option__c;
                objReRegistration.currentSemBatchOption = opp.Batch_Option__c;
            }
        }
    }

    public void checkClosedWonPending() {
        Decimal totalProductAmount = 0;
        Decimal totalAmountPaid = 0;
        for (OpportunityLineItem objOppLineItem : [SELECT Id, UnitPrice FROM OpportunityLineItem WHERE OpportunityId= :objReRegistration.currentOpportunityId]) {
            totalProductAmount += objOppLineItem.UnitPrice;
        }
        for (Payment__c objPay : [SELECT Id, Amount__c FROM Payment__c WHERE Opportunity__c = :objReRegistration.currentOpportunityId AND Payment_Status__c = :ProductHelper.getSetOfPaymentForApprovedStatusForPaymentObject() ]) {
            totalAmountPaid += objPay.Amount__c;
        }
        if (totalAmountPaid >= totalProductAmount && (objReRegistration.currentOpportunity.StageName == 'Closed Won - Re-registration Pending' || objReRegistration.currentOpportunity.StageName == 'Payment Made')) {
            objReRegistration.showReRegistrationPaymentButton = false;
            objReRegistration.showButtonForClosedWonReRegistrationPending = true;
        }
    }
    
    // Helper method to check if opportunity matches current session
    private Boolean matchesCurrentSession(Opportunity opp) {
        return opp.Session_Month__c == objReRegistration.currentSessionMonth && 
               opp.Session_Year__c == objReRegistration.currentSessionYear && 
               objReRegistration.currentSemester == Integer.valueOf(opp.Semester__c);
    }

    public void makeOpportunityClosedWon() {
        errorMessageWrapper.clearErrorMessage();
        try {
            Decimal totalProductAmount = 0;
            Decimal totalAmountPaid = 0;
            List<OpportunityLineItem> lstOppLineItem = [SELECT Id, UnitPrice FROM OpportunityLineItem WHERE OpportunityId= :objReRegistration.currentOpportunityId];
            if (lstOppLineItem.isEmpty()) {
                errorMessageWrapper.setErrorMessage('error', 'Error', 'Something Went wrong, kindly try again.', 'redirectToCanvas');
            } else {
                for (OpportunityLineItem objOppLineItem : [SELECT Id, UnitPrice FROM OpportunityLineItem WHERE OpportunityId= :objReRegistration.currentOpportunityId]) {
                    totalProductAmount += objOppLineItem.UnitPrice;
                }
                for (Payment__c objPay : [SELECT Id, Amount__c FROM Payment__c WHERE Opportunity__c = :objReRegistration.currentOpportunityId AND Payment_Status__c = :ProductHelper.getSetOfPaymentForApprovedStatusForPaymentObject() ]) {
                    totalAmountPaid += objPay.Amount__c;
                }
                if (totalAmountPaid >= totalProductAmount) {
                    if (objReRegistration.isSpecalisationChangedAvailable && objReRegistration.currentlySelectedSpecalisation != objReRegistration.newSlectedSpecalisation && String.isNotBlank(objReRegistration.newSlectedSpecalisation)) {
                        Change_Request__c objChangeReq = new Change_Request__c(Id = objReRegistration.specialisationChangeRequestId, Status__c = 'New', 
                            Old_Program_Specialisation__c = objReRegistration.currentlySelectedSpecalisation, 
                            New_Program_Specialisation__c = objReRegistration.newSlectedSpecalisation,
                            Type_of_Request__c = 'Specialisation Change - VIT',
                            Reason_For_Change_Request__c = 'Requested by student from Next Sem Page',
                            Account__c = recordId,
                            Opportunity__c = objReRegistration.currentOpportunityId
                        );
                        upsert objChangeReq;
                        update new Change_Request__c(Id = objChangeReq.Id, Status__c = 'Approved');
                        
                    }
                    if (objReRegistration.batchChangeRequestOptionAvailable && objReRegistration.currentlySelectedBatchOption != objReRegistration.newSelectedBatchOption && String.isNotBlank(objReRegistration.newSelectedBatchOption)) {
                        Change_Request__c objBatchChangeReq = new Change_Request__c(Id = objReRegistration.batchOptionChangeRequestId,
                            Status__c = 'New', 
                            Old_Batch_Option__c = objReRegistration.currentlySelectedBatchOption,
                            New_Batch_Option__c = objReRegistration.newSelectedBatchOption,
                            Type_of_Request__c = 'Batch Option Change - VIT',
                            Reason_For_Change_Request__c = 'Requested by student from Next Sem Page',
                            Account__c = recordId,
                            Opportunity__c = objReRegistration.currentOpportunityId
                        );
                        upsert objBatchChangeReq;
                        update new Change_Request__c(Id = objBatchChangeReq.Id, Status__c = 'Approved');
                    }
                    Opportunity objOppToUpdate = new Opportunity(Id = objReRegistration.currentOpportunityId, StageName = 'Closed Won', Re_Registration_Status__c = 'Completed'); 
                    if (objReRegistration.batchChangeRequestOptionAvailable && String.isBlank(objReRegistration.currentSemBatchOption) && String.isNotBlank(objReRegistration.currentlySelectedBatchOption)) {
                        objOppToUpdate.Batch_Option__c = objReRegistration.currentlySelectedBatchOption;
                    }
                    update objOppToUpdate;
                    errorMessageWrapper.setErrorMessage('success', 'Re-Registration Completed', 'Re-Registration Completed, Successfully.', 'redirectToCanvas');
                } else {
                    errorMessageWrapper.setErrorMessage('error', 'Error', 'Something Went wrong, kindly try again.', 'redirectToCanvas');
                }
            }
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getLineNumber());
            errorMessageWrapper.setErrorMessage('error', 'Error', 'Something Went wrong, kindly try again.', 'redirectToCanvas');
        }
    }

    public PageReference makeReRegPayment() {
        errorMessageWrapper.clearErrorMessage(); 
        Savepoint spRB = Database.setSavepoint();
        try {
            // If we don't already have an opportunity ID, create one
            if (objReRegistration.currentOpportunityId == null) {
                // Get price book entry
                String taggedPriceBookId = objReRegistration.lastClosedWonOpportunity.Tagged_PriceBook__c;
                PricebookEntry objPriceBookEntry = PricebookHelper.getPriceBookEntryForCurrentSem(
                    taggedPriceBookId, 
                    objReRegistration.lastClosedWonOpportunity.Program__c, 
                    String.valueOf(objReRegistration.currentSemester)
                );
                
                // Create new opportunity
                Date sessionDate = OpportunityAndLineItemHelper.getSessionDate(
                    Integer.valueOf(objReRegistration.objAcademicSession.Session_Year__c),
                    objReRegistration.objAcademicSession.Session_Month__c, 
                    0
                );
                
                Opportunity objNextOpp = OpportunityAndLineItemHelper.getGenerateNextOpportunity(
                    String.valueOf(objReRegistration.currentSemester), 
                    objReRegistration.lastClosedWonOpportunity, 
                    sessionDate, 
                    'Pending Payment', 
                    true, 
                    false
                );
                
                objNextOpp.Product__c = objPriceBookEntry.Product2Id;
                objNextOpp.Re_Registration_Status__c = 'Completed';
                insert objNextOpp;
                objReRegistration.currentOpportunityId = objNextOpp.Id;
                objReRegistration.currentOpportunity = objNextOpp;
                
                // Create line item
                Decimal unitPrice = objPriceBookEntry.UnitPrice;
                unitPrice -= OpportunityAndLineItemHelper.getDiscountedProductAmount(
                    objPriceBookEntry.UnitPrice, 
                    objReRegistration.lastClosedWonOpportunity.Scholarship_Discount__c != null, 
                    objReRegistration.lastClosedWonOpportunity.Scholarship_Discount__c, 
                    objPriceBookEntry.Product2.Family,
                    '',
                    0
                );
                
                OpportunityLineItem lineItem = OpportunityAndLineItemHelper.createOppLineItem(
                    objNextOpp.Id, 
                    objPriceBookEntry, 
                    unitPrice
                );
                insert lineItem;
            }

            
            if (objReRegistration.isSpecalisationChangedAvailable && objReRegistration.currentlySelectedSpecalisation != objReRegistration.newSlectedSpecalisation && String.isNotBlank(objReRegistration.newSlectedSpecalisation)) {
                upsert new Change_Request__c(Id = objReRegistration.specialisationChangeRequestId, Status__c = 'New', 
                Old_Program_Specialisation__c = objReRegistration.currentlySelectedSpecalisation, 
                New_Program_Specialisation__c = objReRegistration.newSlectedSpecalisation,
                Type_of_Request__c = 'Specialisation Change - VIT',
                Reason_For_Change_Request__c = 'Requested by student from Next Sem Page',
                Account__c = recordId,
                Opportunity__c = objReRegistration.currentOpportunityId
                );
            }
            
            if (objReRegistration.batchChangeRequestOptionAvailable && objReRegistration.currentlySelectedBatchOption != objReRegistration.newSelectedBatchOption && String.isNotBlank(objReRegistration.newSelectedBatchOption)) {
                upsert new Change_Request__c(Id = objReRegistration.batchOptionChangeRequestId,
                Status__c = 'New', 
                Old_Batch_Option__c = objReRegistration.currentlySelectedBatchOption,
                New_Batch_Option__c = objReRegistration.newSelectedBatchOption,
                Type_of_Request__c = 'Batch Option Change - VIT',
                Reason_For_Change_Request__c = 'Requested by student from Next Sem Page',
                Account__c = recordId,
                Opportunity__c = objReRegistration.currentOpportunityId
                );
            }
            
            if (objReRegistration.currentOpportunity != null && objReRegistration.currentOpportunity.Id != null && objReRegistration.currentOpportunity.Re_Registration_Status__c != 'Completed') {
                Opportunity objOppToUpdate = new Opportunity(Id= objReRegistration.currentOpportunity.Id, Re_Registration_Status__c = 'Completed');
                if (objReRegistration.batchChangeRequestOptionAvailable && String.isBlank(objReRegistration.currentSemBatchOption) && String.isNotBlank(objReRegistration.currentlySelectedBatchOption)) {
                    objOppToUpdate.Batch_Option__c = objReRegistration.currentlySelectedBatchOption;
                }
                update objOppToUpdate;
            }

            // Return payment page reference (same for both cases)
            // PageReference pgURL = new PageReference('/ApplicationPayment?Id=' + recordId + 
            //                                       '&oppId=' + objReRegistration.currentOpportunityId + 
            //                                       '&sem=' + objReRegistration.currentSemester + 
            //                                       '&type=ReReg');
            PageReference pgURL ;

            if (schoolName == 'VIT') {
                pgURL = new PageReference('https://vtoponline.vit.ac.in/');
                pgURL.setRedirect(true);
            } else {
                pgURL = new PageReference('/ApplicationPayment?Id=' + recordId + 
                                                  '&oppId=' + objReRegistration.currentOpportunityId + 
                                                  '&sem=' + objReRegistration.currentSemester + 
                                                  '&type=ReReg');
            }
            return pgURL;
        } catch (Exception e) {
            system.debug(e.getMessage());
            system.debug(e.getLineNumber());
            String a;
            String b;
            String c;
            errorMessageWrapper.setErrorMessage('error', 'Error', 'Something Went wrong, kindly try again.', '');
            Database.rollback(spRB);
            return null;
        }
    }
    
    public class ReRegistration {
        public Boolean showReRegistrationSection {get;set;}
        public Boolean isReRegistrationAvailable {get;set;}
        public Integer lastClosedWonSemester {get;set;}
        public String lastClosedWonSessionMonth {get;set;}
        public String lastClosedWonSessionYear {get;set;}
        public Integer currentSemester {get;set;}
        public String currentSessionMonth {get;set;}
        public String currentSessionYear {get;set;}
        public Id currentOpportunityId {get;set;}
        public List<Opportunity> lstOpportunity {get;set;}
        public Integer sessionGap {get;set;}
        public Integer totalSemester {get;set;}
        public Academic_Session__c objAcademicSession {get;set;}
        public Opportunity lastClosedWonOpportunity {get;set;}
        public Opportunity currentOpportunity {get;set;}
        public Boolean isReRegistrationAlreadyDoneForCurrentSession {get;set;}
        public String reRegistrationMessage {get;set;}
        public Boolean showReRegistrationPaymentButton {get;set;}
        public Boolean showButtonForClosedWonReRegistrationPending {get;set;}
        public String programName {get;set;}
        public Id batchId {get;set;}
        public Id programId {get;set;}
        public String currentlySelectedSpecalisation {get;set;}
        public String newSlectedSpecalisation {get;set;}
        public Boolean isSpecalisationChangedAvailable {get;set;}
        public Boolean isSpecalicationAvailable {get;set;}
        public Id specialisationChangeRequestId {get;set;}
        public String batchSessionMonth {get;set;}
        public String batchSessionYear {get;set;}
        public String currentSemBatchOption {get;set;}
        public String currentlySelectedBatchOption {get;set;}
        public String currentlySelectedBatchOptionName {get;set;}
        public String newSelectedBatchOption {get;set;}
        public Boolean batchChangeRequestOptionAvailable {get;set;}
        public Boolean isBatchOptionAvailable {get;set;}
        public Id batchOptionChangeRequestId {get;set;}

        public ReRegistration() {
            this.showReRegistrationSection = true;
            this.isReRegistrationAvailable = false;
            this.lastClosedWonSemester = 0;
            this.lstOpportunity = new List<Opportunity>();
            this.currentOpportunityId = null;
            this.objAcademicSession = null;
            this.lastClosedWonOpportunity = null;
            this.currentOpportunity = null;
            this.isReRegistrationAlreadyDoneForCurrentSession = false;
            this.showReRegistrationPaymentButton = false;
            this.showButtonForClosedWonReRegistrationPending = false;
            this.currentlySelectedSpecalisation = null;
            this.newSlectedSpecalisation = null;
            this.isSpecalisationChangedAvailable = false;
            this.isSpecalicationAvailable = false;
            this.specialisationChangeRequestId = null;
            this.batchChangeRequestOptionAvailable = false;
            this.isBatchOptionAvailable = false;
            this.batchOptionChangeRequestId = null;
        }
    }

    public class ErrorMessageWrapper {
        public String errorMessage {get;set;}
        public String errorTitle {get;set;}
        public String errorEvent {get;set;}
        public String errorIcon {get;set;}
        public String errorInJSON {get;set;}
        public ErrorMessageWrapper() {
            this.errorMessage = '';
            this.errorTitle = '';
            this.errorIcon = '';
            this.errorEvent = '';
            this.errorInJSON = '';
        }

        public void clearErrorMessage() {
            this.errorMessage = '';
            this.errorTitle = '';
            this.errorIcon = '';
            this.errorInJSON = '';
            this.errorEvent = '';
        }

        public void setErrorMessage(String icon, String title, String message, String event) {
            this.errorMessage = message;
            this.errorTitle = title;
            this.errorIcon = icon;
            this.errorEvent = event;
            setErrorInJSON();
        }

        public void setErrorInJSON(){
            Map<String, string> mapOfError = new Map<String, String>{
                'errorMessage' => this.errorMessage,
                'errorTitle' => this.errorTitle,
                'errorIcon' => this.errorIcon,
                'errorEvent' => this.errorEvent
            };
            this.errorInJSON = JSON.serialize(mapOfError);
        }

    }
}