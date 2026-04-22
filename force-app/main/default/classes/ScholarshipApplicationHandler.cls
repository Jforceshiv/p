/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-26-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class ScholarshipApplicationHandler {
    public static Set<String> setOfSchAppApprovedStatus = new Set<String>{'Applied', 'Approved', 'Initial Approval Granted', 'Final Approval Granted'};
    public static Set<String> setOfSchAppRejectedStatus = new Set<String>{'Not Applied', 'Rejected by L2','Rejected by L1','Not Eligible', 'Withdrawn'};
    public static Set<String> setOfScholarshipStatusOnWhichItCanWithdraw = new Set<String>{'Applied', 'Initial Approval Granted'};

    public static void updateScholarshipStatusOnAccount(set<Id> setOfAccIds) {
        List<Account> lstAccToUpdate = new List<Account>();
        Map<Id, List<Scholarship_Application__c>> mapOfAccIdVsLstSchApp = new Map<Id, List<Scholarship_Application__c>>();
        Map<Id, Id> mapOfAccIdVsSchApplication = new Map<Id, Id>();
        for (Scholarship_Application__c objSchApp : [SELECT Id, Account__c,Program_Scholarship__c, Scholarship_Status__c,Program_Scholarship__r.Scholarship_Name__c, Program_Scholarship__r.Discount__c FROM Scholarship_Application__c WHERE Account__c IN :setOfAccIds  AND Is_University_Rebate__c = false]) {
            List<Scholarship_Application__c> lstSchApp = mapOfAccIdVsLstSchApp.containsKey(objSchApp.Account__c) ? mapOfAccIdVsLstSchApp.get(objSchApp.Account__c) : new List<Scholarship_Application__c>();
            lstSchApp.add(objSchApp);
            mapOfAccIdVsLstSchApp.put(objSchApp.Account__c, lstSchApp);
        }
        
        for (String accId : mapOfAccIdVsLstSchApp.keySet()) {
            Boolean checkIfSchAppIsFinalApproved = false;
            Boolean checkIfSchAppIsInitialApproved = false;
            Boolean checkIfSchAppIsApplied = false;
            Boolean checkIfSchAppIsRejectedbyL1 = false;
            Boolean checkIfSchAppIsRejectedbyL2 = false;
            Boolean checkIfSchAppIsNotEligible = false;
            Boolean checkIfSchAppIsWithdrawn = false;

            Id scholarshipAppId = null;
            for (Scholarship_Application__c objSchApp : mapOfAccIdVsLstSchApp.get(accId)) {
                switch on objSchApp.Scholarship_Status__c {
                    when 'Approved' {
                        checkIfSchAppIsFinalApproved = true;
                        scholarshipAppId = objSchApp.Id;
                    }
                    when 'Initial Approval Granted' {
                        checkIfSchAppIsInitialApproved = true;
                        scholarshipAppId = objSchApp.Id;
                    }
                    when 'Applied' {
                        checkIfSchAppIsApplied = true;
                        scholarshipAppId = objSchApp.Id;
                    }
                    when 'Not Eligible' {
                        checkIfSchAppIsNotEligible = true;
                    }
                    when 'Rejected by L1' {
                        checkIfSchAppIsRejectedbyL1 = true;
                    }
                    when 'Rejected by L2' {
                        checkIfSchAppIsRejectedbyL2 = true;
                    }
                    when 'Withdrawn' {
                        checkIfSchAppIsWithdrawn = true;
                    }
                }
            }
            
            Account objAcc = new Account(Id = accId );
            String status;
            if (checkIfSchAppIsFinalApproved) status = 'Approved';
            else if (checkIfSchAppIsInitialApproved) status = 'Initial Approval Granted';
            else if (checkIfSchAppIsApplied) status = 'Applied';
            else if (checkIfSchAppIsNotEligible) status = 'Not Eligible';
            else if (checkIfSchAppIsRejectedbyL1) status = 'Rejected by L1';
            else if (checkIfSchAppIsRejectedbyL2) status = 'Rejected by L2';
            else if (checkIfSchAppIsWithdrawn) status = 'Withdrawn';

            if (status != null) {
                objAcc.Scholarship_Approved_Status__c = status;
                objAcc.Scholarship_Application__c = (status == 'Approved' || status == 'Initial Approval Granted' || status == 'Applied') ? scholarshipAppId : null;
                mapOfAccIdVsSchApplication.put(objAcc.Id, objAcc.Scholarship_Application__c);
            }
            if (objAcc.Scholarship_Approved_Status__c != null) {
                lstAccToUpdate.add(objAcc);
            }
        }

        if (lstAccToUpdate.size() >0) {
            update lstAccToUpdate;
            List<Opportunity> lstOppToUpdate = new List<Opportunity>();
            for (Opportunity objOpp : [SELECT Id, AccountId FROM Opportunity WHERE AccountId IN :mapOfAccIdVsSchApplication.keySet()]) {
                lstOppToUpdate.add(new Opportunity(Id = objOpp.Id, Scholarship_Application__c = mapOfAccIdVsSchApplication.get(objOpp.AccountId)));
            }
            update lstOppToUpdate;
        }

    }
}