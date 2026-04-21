/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-20-2025
 * @last modified by  : Suyog Deshmukh
**/
@SuppressWarnings('PMD')
public class DocumentTriggerHandler {
    public static Boolean IsAfterInsertRunOnce = false;
    public static Boolean IsAfterUpdateRunOnce = false;

    public void onAfterInsert(List<Document__c> triggerNew, Map<Id, Document__c> mapOfNewDocument) {
        if(IsAfterInsertRunOnce) return;
        IsAfterInsertRunOnce = true;
        // Add after insert logic here if needed
    }

    public void onAfterUpdate(List<Document__c> triggerNew, Map<Id, Document__c> mapOfOldDocument) {
        if(IsAfterUpdateRunOnce) return;
        IsAfterUpdateRunOnce = true;

        processDocumentStatusChanges(triggerNew, mapOfOldDocument);
        processProvisionalDocumentChanges(triggerNew, mapOfOldDocument);
    }

    public void processDocumentStatusChanges(List<Document__c> triggerNew, Map<Id, Document__c> mapOfOldDocument) {
        Map<Id, Id> leadIdToProgramId = new Map<Id, Id>();
        Map<Id, Id> accountIdToProgramId = new Map<Id, Id>();

        for (Document__c doc : triggerNew) {
            if (doc.Status__c != mapOfOldDocument.get(doc.Id).Status__c && 
                String.isNotBlank(doc.Document_Url__c)) {
                
                if (doc.Lead__c != null) {
                    leadIdToProgramId.put(doc.Lead__c, doc.Program_Id__c);
                }
                if (doc.Account__c != null && doc.Admission_Status__c != 'Confirmed') {
                    accountIdToProgramId.put(doc.Account__c, doc.Program_Id__c);
                }
            }
        }

        if (!leadIdToProgramId.isEmpty()) {
            updateDocumentStatusOnRecords(leadIdToProgramId, 'Lead');
        }
        if (!accountIdToProgramId.isEmpty()) {
            updateDocumentStatusOnRecords(accountIdToProgramId, 'Account');
        }
    }

    public void processProvisionalDocumentChanges(List<Document__c> triggerNew, Map<Id, Document__c> mapOfOldDocument) {
        Set<Id> setOfLeadIds = new Set<Id>();
        Set<Id> setOfAccIds = new Set<Id>();
        List<Document__c> lstOfDocumentsToUpdate = new List<Document__c>();

        for (Document__c doc : triggerNew) {
            Document__c oldDoc = mapOfOldDocument.get(doc.Id);

            if (doc.Is_Provisional__c && 
                doc.Status__c != oldDoc.Status__c && 
                doc.Provisional_Status__c == 'Original Document Uploaded' && 
                doc.Status__c == 'Document Approved') {
                
                lstOfDocumentsToUpdate.add(new Document__c(Id = doc.Id, Is_Provisional__c = false));
            }

            if (doc.Is_Provisional__c != oldDoc.Is_Provisional__c || 
                doc.Provisional_Status__c != oldDoc.Provisional_Status__c) {
                
                if (doc.Lead__c != null) {
                    setOfLeadIds.add(doc.Lead__c);
                }
                if (doc.Account__c != null) {
                    setOfAccIds.add(doc.Account__c);
                }
            }
        }

        if (!lstOfDocumentsToUpdate.isEmpty()) {
            update lstOfDocumentsToUpdate;
        }

        if (!setOfLeadIds.isEmpty()) {
            updateProvisionalDocumentOnProvisionalChanges(setOfLeadIds, 'Lead');
        }

        if (!setOfAccIds.isEmpty()) {
            syncAccountProvisionalStatus(setOfAccIds);
        }
    }

    public void syncAccountProvisionalStatus(Set<Id> accountIds) {
        List<Account> accountsToUpdate = new List<Account>();
        
        Map<Id, Account> accMap = new Map<Id, Account>([
            SELECT Id, Provisional_Admission__c, Provisional_Document_Status__c,
                (SELECT Id, Provisional_Status__c FROM Documents__r WHERE Is_Provisional__c = true) 
            FROM Account WHERE Id IN :accountIds
        ]);

        for (Account acc : accMap.values()) {
            List<Document__c> provDocs = acc.Documents__r;
            Boolean hasProvDocs = !provDocs.isEmpty();
            String calculatedStatus = null; // Default to empty/null

            if (hasProvDocs) {
                Boolean anyOriginal = false;
                Boolean allProvisional = true;

                for (Document__c d : provDocs) {
                    if (d.Provisional_Status__c == 'Original Document Uploaded') {
                        anyOriginal = true;
                    }
                    if (d.Provisional_Status__c != 'Provisional Document Uploaded') {
                        allProvisional = false;
                    }
                }

                if (anyOriginal) {
                    calculatedStatus = 'Original Document Uploaded';
                } else if (allProvisional) {
                    calculatedStatus = 'Provisional Document Uploaded';
                }
            }

            if (acc.Provisional_Admission__c != hasProvDocs || acc.Provisional_Document_Status__c != calculatedStatus) {
                acc.Provisional_Admission__c = hasProvDocs;
                acc.Provisional_Document_Status__c = calculatedStatus;
                accountsToUpdate.add(acc);
            }
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    public void updateProvisionalDocumentOnProvisionalChanges(Set<Id> setOfIds, String objectType) {
        List<String> lstOfConditions = new List<String>();
        lstOfConditions.add(' AND Program_Eligible_Documents__r.Is_Provisional_Option_Available__c = true ');
        lstOfConditions.add(' AND Is_Provisional__c = true ');
        Map<Id, List<Document__c>> recordIdToDocuments = getDocumentsByRecordIds(setOfIds, objectType, lstOfConditions);

        List<SObject> recordsToUpdate = new List<SObject>();
        String provisionalAdmissionField = 'Provisional_Admission__c';

        for (Id recordId : setOfIds) {
            SObject record;
            if (objectType == 'Lead') {
                record = new Lead(Id = recordId);
            } else {
                record = new Account(Id = recordId);
            }

            Boolean hasProvisionalDocs = recordIdToDocuments.containsKey(recordId) && !recordIdToDocuments.get(recordId).isEmpty();
            record.put(provisionalAdmissionField, hasProvisionalDocs); 
            recordsToUpdate.add(record);
        }
    
        try {
            if (!recordsToUpdate.isEmpty()) {
                update recordsToUpdate;
            }
        } catch (Exception e) {
            System.debug('Error updating records: ' + e.getMessage());
        }
    }

    public void updateDocumentStatusOnRecords(Map<Id, Id> recordIdToProgramId, String objectType) {
        Set<Id> programIds = new Set<Id>(recordIdToProgramId.values());
        Map<Id, Set<Id>> programToMandatoryDocIds = getMandatoryDocumentsByProgram(programIds);
        Map<Id, List<Document__c>> recordIdToDocuments = getDocumentsByRecordIds(recordIdToProgramId.keySet(), objectType, new List<String>());
        Map<Id, DocumentWrapper> recordIdToWrapper = new Map<Id, DocumentWrapper>();

        for (Id recordId : recordIdToDocuments.keySet()) {
            Id programId = recordIdToProgramId.get(recordId);
            DocumentWrapper wrapper = createDocumentWrapper(
                recordIdToDocuments.get(recordId),
                programToMandatoryDocIds.get(programId)
            );
            system.debug('wrapper --> ' + JSON.serialize(wrapper));
            recordIdToWrapper.put(recordId, wrapper);
        }

        if (!recordIdToWrapper.isEmpty()) {
            updateRecordStatus(recordIdToWrapper, objectType);
        }
    }

    public Map<Id, Set<Id>> getMandatoryDocumentsByProgram(Set<Id> programIds) {
        Map<Id, Set<Id>> result = new Map<Id, Set<Id>>();
        for (Program_Eligible_Documents__c ped : [
            SELECT Id, Program__c 
            FROM Program_Eligible_Documents__c 
            WHERE Program__c IN :programIds AND isMandatory__c = true
        ]) {
            if (!result.containsKey(ped.Program__c)) {
                result.put(ped.Program__c, new Set<Id>());
            }
            result.get(ped.Program__c).add(ped.Id);
        }
        return result;
    }

    public Map<Id, List<Document__c>> getDocumentsByRecordIds(Set<Id> recordIds, String objectType, List<String> setOfConditions) {
        String relationshipField = objectType + '__c';
        Map<Id, List<Document__c>> resultMap = new Map<Id, List<Document__c>>();
        String query = documentQuery(recordIds, relationshipField, setOfConditions);
        for (Document__c doc : Database.query(query)) {
            Id recordId = (Id)doc.get(relationshipField);
            if (!resultMap.containsKey(recordId)) {
                resultMap.put(recordId, new List<Document__c>());
            }
            resultMap.get(recordId).add(doc);
        }
        
        return resultMap;
    }

    public String documentQuery(Set<Id> recordIds, String relationshipField, List<String> setOfConditions) {
        String query = 'SELECT Id, Status__c, Program_Eligible_Documents__c, ' + 
                    'Is_Provisional__c, Provisional_Status__c, ' +
                    relationshipField + ', Entire_Application_Document_Status__c ' +
                    'FROM Document__c ' +
                    'WHERE ' + relationshipField + ' IN :recordIds ' +
                    'AND Program_Eligible_Documents__r.isMandatory__c = true ';
        if (setOfConditions.size() > 0) {
            for (String conditions : setOfConditions) {
                query += conditions;
            }
        }
        return query;
    }

    public DocumentWrapper createDocumentWrapper(List<Document__c> documents, Set<Id> mandatoryDocIds) {
        Set<Id> submitted = new Set<Id>();
        Set<Id> initialApproved = new Set<Id>();
        Set<Id> finalApproved = new Set<Id>();
        Set<Id> rejectedL1 = new Set<Id>();
        Set<Id> rejectedL2 = new Set<Id>();
        Set<Id> notEligible = new Set<Id>();
        Set<Id> resubmitted = new Set<Id>();
        Set<Id> hold = new Set<Id>();
        Set<String> submittedStatuses = new Set<String>{
            'Document Re-Submitted', 'Document Approved', 
            'Document Submitted', 'Document Initial Approval Granted', 
            'Document Final Approval Granted'
        };

        String appStatus = documents[0].Entire_Application_Document_Status__c;

        for (Document__c doc : documents) {
            if (doc.Status__c == 'Document Rejected by L1') rejectedL1.add(doc.Id);
            if (doc.Status__c == 'Document Rejected by L2') rejectedL2.add(doc.Id);
            if (doc.Status__c == 'Document Not Eligible') notEligible.add(doc.Id);
            if (doc.Status__c == 'Document Re-Submitted') resubmitted.add(doc.Id);
            if (doc.Status__c == 'On Hold') hold.add(doc.Id);
            if (doc.Status__c == 'Document Initial Approval Granted' || 
                doc.Status__c == 'Document Final Approval Granted' || 
                doc.Status__c == 'Document Approved') {
                initialApproved.add(doc.Id);
            }
            if (doc.Status__c == 'Document Final Approval Granted' || 
                doc.Status__c == 'Document Approved') {
                finalApproved.add(doc.Id);
            }
            if (submittedStatuses.contains(doc.Status__c)) submitted.add(doc.Id);
        }

        return new DocumentWrapper(
            mandatoryDocIds, submitted, initialApproved, finalApproved,
            rejectedL1, rejectedL2, hold, notEligible, resubmitted, appStatus
        );
    }

    public void updateRecordStatus(Map<Id, DocumentWrapper> recordIdToWrapper, String objectType) {
        List<SObject> recordsToUpdate = new List<SObject>();
        String statusField = 'Document_Status__c';
        String dateField = 'Document_Submitted_Date_Time__c';
    
        for (Id recordId : recordIdToWrapper.keySet()) {
            SObject record;
            if (objectType == 'Lead') {
                record = new Lead(Id = recordId);
            } else {
                record = new Account(Id = recordId);
            }
            
            DocumentWrapper wrapper = recordIdToWrapper.get(recordId);
            
            Boolean allSubmitted = wrapper.setOfMandatoryDocument.size() <= wrapper.setOfSubmittedDocument.size();
            Boolean allInitialApproved = wrapper.setOfMandatoryDocument.size() <= wrapper.setOfInitialApprovedDocument.size();
            Boolean allFinalApproved = wrapper.setOfMandatoryDocument.size() <= wrapper.setOfFinalApprovedDocument.size();
            // Boolean allRejected = wrapper.setOfMandatoryDocument.size() <= wrapper.setOfRejectedDocument.size();
    
            String newStatus = null;
            if (allFinalApproved ) {
                if(wrapper.entireDocumentApplicationStatus != 'Approved') {
                    newStatus = 'Approved';
                }
            } else if (allInitialApproved) {
                if (wrapper.entireDocumentApplicationStatus != 'Initial Approval Granted') {
                    newStatus = 'Initial Approval Granted';
                }
            }else if (!wrapper.setOfNotEligibleDocument.isEmpty() && wrapper.entireDocumentApplicationStatus != 'Not Eligible') {
                newStatus = 'Not Eligible';
            }else if (!wrapper.setOfRejectedL1Document.isEmpty() && wrapper.entireDocumentApplicationStatus != 'Rejected by L1') {
                newStatus = 'Rejected by L1';
            }else if (!wrapper.setOfRejectedL2Document.isEmpty() && wrapper.entireDocumentApplicationStatus != 'Rejected by L2') {
                newStatus = 'Rejected by L2';
            }else if (!wrapper.setOfHoldDocument.isEmpty() && wrapper.entireDocumentApplicationStatus != 'On Hold') {
                newStatus = 'On Hold';
            }else if (allSubmitted && !wrapper.setOfReSubmittedDocument.isEmpty()) {
                if (wrapper.entireDocumentApplicationStatus != 'Re-submitted') {
                    newStatus = 'Re-submitted';
                    record.put(dateField, Datetime.now());
                }
            } else if (allSubmitted) {
                if (wrapper.entireDocumentApplicationStatus != 'Submitted') {
                    newStatus = 'Submitted';
                    record.put(dateField, Datetime.now());
                    if(objectType == 'Account'){
                        record.put('First_Document_Submitted_Date_Time__c', Datetime.now());
                    }
                }
            }
    
            if (newStatus != null) {
                record.put(statusField, newStatus); 
                recordsToUpdate.add(record);
            }
        }
    
        try {
            if (!recordsToUpdate.isEmpty()) {
                update recordsToUpdate;
            }
        } catch (Exception e) {
            System.debug('Error updating records: ' + e.getMessage());
        }
    }

    public class DocumentWrapper {
        public Set<Id> setOfMandatoryDocument {get;set;}
        public Set<Id> setOfSubmittedDocument {get;set;}
        public Set<Id> setOfInitialApprovedDocument {get;set;}
        public Set<Id> setOfFinalApprovedDocument {get;set;}
        public Set<Id> setOfRejectedL1Document {get;set;}
        public Set<Id> setOfRejectedL2Document {get;set;}
        public Set<Id> setOfNotEligibleDocument {get;set;}
        public Set<Id> setOfReSubmittedDocument {get;set;}
        public Set<Id> setOfHoldDocument {get;set;}
        public String entireDocumentApplicationStatus {get;set;}

        public DocumentWrapper(Set<Id> mandatory, Set<Id> submitted, Set<Id> initialApproved,
                             Set<Id> finalApproved, Set<Id> rejectedL1,Set<Id> rejectedL2,Set<Id> hold,
                             Set<Id> notEligible, Set<Id> resubmitted, String appStatus) {
            this.setOfMandatoryDocument = mandatory;
            this.setOfSubmittedDocument = submitted;
            this.setOfInitialApprovedDocument = initialApproved;
            this.setOfFinalApprovedDocument = finalApproved;
            this.setOfRejectedL1Document = rejectedL1;
            this.setOfRejectedL2Document = rejectedL2;
            this.setOfNotEligibleDocument = notEligible;
            this.setOfReSubmittedDocument = resubmitted;
            this.setOfHoldDocument = hold;
            this.entireDocumentApplicationStatus = appStatus;
        }
    }
}