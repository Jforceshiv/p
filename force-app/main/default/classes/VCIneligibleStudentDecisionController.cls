/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-27-2026
 * @last modified by  : Hrithik Gupta
**/

public without sharing class VCIneligibleStudentDecisionController {

    public School__c objSchool {get;set;}
    public String recordId {get;set;}
    public String message {get;set;}
    public String decision {get;set;}

    public VCIneligibleStudentDecisionController() {
        message = '';
        objSchool = SchoolUtility.getSchoolDetails(null);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 03-26-2026 
    **/
    public void updateVCDecision() {
        objSchool = SchoolUtility.getSchoolDetails(null);
        decision = ApexPages.currentPage().getParameters().get('ac');
        recordId = ApexPages.currentPage().getParameters().get('rec');
        System.debug('recordId--> '+ recordId + ' -- decision --> '+decision);
        if(recordId != null && recordId != '' && decision != '' && decision != 'null'){
            Account objAccount = [SELECT Id, VC_Ineligible_Student_Decision__c FROM Account WHERE Id =: recordId LIMIT 1];
            if(objAccount == null){
                message = 'Student not found';
                return;
            }else if(objAccount.VC_Ineligible_Student_Decision__c == 'Pending VC Approval'){
                if(decision == 'ap'){
                    objAccount.VC_Ineligible_Student_Decision__c = 'Approve';
                }else if(decision == 're'){
                    objAccount.VC_Ineligible_Student_Decision__c = 'Reject';
                }else{  
                    message = 'Invalid decision';
                    return;
                }
                try{
                    update objAccount;
                    return;
                }catch(Exception e){
                    System.debug('Error while updating decision --> '+e.getMessage());
                    message = 'Error while updating decision';
                    return;
                }
            }else{
                message = 'Student is not pending Approval';
            }
        }else{
            message = 'Invalid parameters';
        }
        System.debug('message --> ' + message);
    }
}