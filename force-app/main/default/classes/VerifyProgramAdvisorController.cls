/**
 * @description       :
 * @author            : @BK
 * @group             :
 * @last modified on  : 03-13-2026
 * @last modified by  : SHIV GUPTA
 **/
public class VerifyProgramAdvisorController {
    
    public School__c school { get; set; }
    public Boolean isExists { get; set; }
    public String counselorName { get; set; }
    public Boolean isActive { get; set; }
    public String universityName { get; set; }
    public String mobileNumber {get;set;}
    public Boolean showResult {get; set;}
    public String recordId {get; set;}
    
    
    public VerifyProgramAdvisorController() {
        school = SchoolUtility.getSchoolDetails(null);
        // Example values – replace with real logic
        //themeColor = '#7F1D1D'; // #9d2235 | #7F1D1D | #4f3982
        isExists = false;
        isActive = false;
        showResult = false;
        universityName = (school != null && school.School_Name__c != null) ? school.School_Name__c : '';
        recordId = ApexPages.currentPage().getParameters().get('Id');
        getCPProfile();
        
    }
    
    public void getCPProfile() {
        try{
            if(String.isBlank(recordId) && String.isBlank(mobileNumber)) {
                return;
            }
            List<Service_Provider_Counsellor__c> lst;
            
            if(recordId != null){
                recordId = recordId.escapeHtml4();
                lst = [
        SELECT Id, Name, Email__c, First_Name__c, Last_Name__c, IsActive__c
        FROM Service_Provider_Counsellor__c
        WHERE Id = :recordId
        LIMIT 1
    ];
            }
            else if(mobileNumber != null){
                lst = [
        SELECT Id, Name, Email__c, First_Name__c, Last_Name__c, IsActive__c
        FROM Service_Provider_Counsellor__c
        WHERE Mobile_Number__c = :mobileNumber
        LIMIT 1
    ];
            }
            showResult=true;
            if (lst.isEmpty()) {
                return;
            }
            
            isExists = lst[0].IsActive__c;
            counselorName = getCounselorName(lst[0].First_Name__c, lst[0].Last_Name__c);
            isActive = lst[0].IsActive__c;
        }
        catch(Exception e){
            System.debug('--->'+e.getMessage());
            System.debug('---->'+e.getLineNumber());
        }
    }
    
    public String getCounselorName(String firstNameVal, String lastNameVal) {
        String firstName = String.isBlank(firstNameVal)
            ? ''
            : firstNameVal.trim();
        
        String lastName = String.isBlank(lastNameVal)
            ? ''
            : lastNameVal.trim();
        
        String counselorName = '';
        
        // Handle First Name
        if (!String.isBlank(firstName)) {
            counselorName +=
                firstName.substring(0,1).toUpperCase() +
                (firstName.length() > 1 ? firstName.substring(1).toLowerCase() : '');
        }
        
        // Handle Last Name initial
        if (!String.isBlank(lastName)) {
            String lastInitial = lastName.split(' ')[0].substring(0,1).toUpperCase();
            counselorName += (counselorName != '' ? ' ' : '') + lastInitial + '.';
        }
        
        return counselorName;
    }
}