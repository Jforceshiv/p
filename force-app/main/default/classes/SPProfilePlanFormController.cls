/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 06-17-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class SPProfilePlanFormController {

    public Service_Provider_Enquiry__c objSPE {get;set;}
    public String message {get; set;}
    public String competitionUnderstanding{get; set;}
    public String recordId;
    public String teamMemberPlanned{get; set;}
    public String salesMarketingTeam{get; set;}
    public String enrollmentPlanned{get; set;}
    public String enquiriesPlanned{get; set;}
    public String indicativePromotion{get; set;}
    public String lstCompetitionUnderstandingSerialized{get; set;}
    public String lstTeamMemberPlannedSerialized{get; set;}
    public String lstSalesMarketingSerialized {get; set;}
    public String lstEnrollmentPlannedSerialized{get; set;}
    public String lstEnquiriesPlannedSerialized{get; set;}
    public String lstIndicativePromotionSerialized{get; set;}
    public String nameOfProspect {get; set;}

    public SPProfilePlanFormController() {
        message = '';
        if(ApexPages.currentPage().getParameters().get('id') !=null && ApexPages.currentPage().getParameters().get('id') !=''){
            this.recordId = ApexPages.currentPage().getParameters().get('id');
        }
        
        if(String.isNotBlank(this.recordId)){
            this.objSPE = getSPE(this.recordId);
            this.nameOfProspect = this.objSPE.First_Name__c +' '+this.objSPE.Last_Name__c;

            this.competitionUnderstanding = objSPE.Competition_Understanding__c;
            this.teamMemberPlanned = objSPE.Team_Members_Planned__c;
            this.salesMarketingTeam = objSPE.Sales_Marketing_Team__c;
            this.enrollmentPlanned = objSPE.Enrollment_Planned__c;
            this.enquiriesPlanned = objSPE.Enquiries_Planned__c;
            this.indicativePromotion = objSPE.Indicative_Promotion_Budget__c;
            
            this.lstCompetitionUnderstandingSerialized = String.isNotBlank(objSPE.Competition_Understanding__c) ? getTabelValueJSON(objSPE.Competition_Understanding__c) : this.lstCompetitionUnderstandingSerialized;
            this.lstTeamMemberPlannedSerialized = String.isNotBlank(objSPE.Team_Members_Planned__c) ? getTabelValueJSON(objSPE.Team_Members_Planned__c) : this.lstTeamMemberPlannedSerialized;
            this.lstSalesMarketingSerialized = String.isNotBlank(objSPE.Sales_Marketing_Team__c) ? getTabelValueJSON(objSPE.Sales_Marketing_Team__c) : this.lstSalesMarketingSerialized;
            this.lstEnrollmentPlannedSerialized = String.isNotBlank(objSPE.Enrollment_Planned__c) ? getTabelValueJSON(objSPE.Enrollment_Planned__c) : this.lstEnrollmentPlannedSerialized;
            this.lstEnquiriesPlannedSerialized = String.isNotBlank(objSPE.Enquiries_Planned__c) ? getTabelValueJSON(objSPE.Enquiries_Planned__c) : this.lstEnquiriesPlannedSerialized;
            this.lstIndicativePromotionSerialized = String.isNotBlank(objSPE.Indicative_Promotion_Budget__c) ? getTabelValueJSON(objSPE.Indicative_Promotion_Budget__c) : this.lstIndicativePromotionSerialized;

        }else{
            this.objSPE = new Service_Provider_Enquiry__c();
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getYesNo(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Married__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getAge(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Age__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getStream(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Stream__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getWhoWillManage(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Who_will_manage__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

   

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getNatureOfIndustry(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Nature_of_Industry__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getFunctionOfTeam(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Function_of_team__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getAnnualHouseholdIncome(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Annual_Household_Income__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-23-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getInvestmentCapability(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Investment_capability__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 12-23-2024 
    * @return List<SelectOption> 
    **/
    public List<SelectOption> getTimeLineOption(){
        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = Service_Provider_Enquiry__c.Recruitment__c.getDescribe();
        List<Schema.PicklistEntry> pickLists = fieldResult.getPicklistValues();
        options.add(new SelectOption('','--None--'));
        for( Schema.PicklistEntry option : pickLists) {
            options.add(new SelectOption(option.getLabel(), option.getValue()));
        }
        return options;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @param recordId 
    * @return Service_Provider_Enquiry__c 
    **/
    public Service_Provider_Enquiry__c getSPE(String recordId){
       String SPEQuery = SPEQuery();
       SPEQuery = SPEQuery + ' WHERE Id = :recordId LIMIT 1';
       List<Service_Provider_Enquiry__c> lstSPE = DataBase.query(SPEQuery);
       return lstSPE.size() > 0 ? lstSPE[0].clone() : null;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    * @return String 
    **/
    public String SPEQuery(){
        return 'Select Id,Married__c,Age__c,Email__c,Aadhar_Number__c,State__c,City_of_Residence__c,Residence__c,Indicative_cost_of_property_if_owned__c,Highest_Educational_Qualification__c,Stream__c,Time_to_start_the_business__c,' +
        'Name_of_the_college__c,Name_of_the_University__c,Who_will_manage__c,First_Name__c,Last_Name__c,Establishment_Type_Freelancer_Occupation__c,Type_of_the_establishment__c,City_of_Residence_Other__c,' + 
        'Nature_of_Industry__c,Sales_Background__c,Team_size__c,Function_of_team__c,Team_management_experience__c,Worked_for_Emeritus_Directly_In_directly__c,Anyone_you_know_worked_at_Emeritus__c,Average_Admission_Done_Per_Semester__c,' +
        'Specify_the_University_Details__c,Team_Size_Deployed__c,Major_assignment_taken_in_last_1_year__c,Success_metrics_Team__c,Success_metrics_Revenue_Clocked__c,Outcome_of_the_efforts__c,Spouse_Father_Name_if_unmarried__c,Type_of_industry__c,'+
        'Annual_Household_Income__c,Family_occupation__c,Years_of_professional_exp_Family__c,Family_Organisation__c,Name_of_the_enterprise_Family__c,Number_of_employees_Family__c,Turn_over_last_year_Family__c,Father_s_Name__c,Father_s_background__c,'+
        'Mother_s_Name__c,Mother_s_background__c,Brother_s_Background__c,Sister_s_Background__c,Number_of_dependents__c,Does_your_family_have_political_ties__c,Is_some_one_in_family_a_lawyer__c,Is_some_one_in_family_a_CA__c,'+
        'Any_court_proceeding_against_you_family__c,Any_loan_repayment_defaults_in_the_past__c,Have_you_worked_with_any_of_our_partners__c,Know_Anyone_at_Emeritus_Direct_Indirect__c,Competition_Understanding__c,Prospect_Comments__c,'+
        'Team_Members_Planned__c,Sales_Marketing_Team__c,Working_with_University_Online_Distance__c,Indicative_Promotion_Budget__c,Enquiries_Planned__c,Enrollment_Planned__c,Current_Occupation__c,Years_of_experience__c,'+
        'Investment_capability__c,Property_infrastructure_readiness__c,Recruitment__c,Own_Funds__c,Borrowed_Funds__c,Family_Friends__c,Bank_Loan__c FROM Service_Provider_Enquiry__c';
    }

    /**
    * @description 
    * @author Hrithik Gupta | 11-27-2024 
    **/ 
    public void save(){ 
        try { 
            System.debug('Saving ...') ;
            message = '';
            System.debug('competitionUnderstanding-->'+this.competitionUnderstanding);
            System.debug('teamMemberPlanned-->'+this.teamMemberPlanned);
            System.debug('salesMarketingTeam-->'+this.salesMarketingTeam);
            System.debug('enrollmentPlanned-->'+this.enrollmentPlanned);
            System.debug('enquiriesPlanned-->'+this.enquiriesPlanned);
            System.debug('indicativePromotion-->'+this.indicativePromotion);
            System.debug('objSPE-->'+objSPE);          

            objSPE.Id = this.recordId;
            objSPE.Competition_Understanding__c = this.competitionUnderstanding;
            objSPE.Team_Members_Planned__c = this.teamMemberPlanned;
            objSPE.Sales_Marketing_Team__c = this.salesMarketingTeam;
            objSPE.Enrollment_Planned__c = this.enrollmentPlanned;
            objSPE.Enquiries_Planned__c = this.enquiriesPlanned;
            objSPE.Indicative_Promotion_Budget__c = this.indicativePromotion;
            System.debug('objSPE-->'+objSPE);
            update objSPE;

            objSPE.Id = null;
            message = 'Success';    
        }   
        catch(Exception error){
            System.debug('Error on Update : ' + error.getMessage());
            System.debug('Error Line Number : ' + error.getLineNumber());
            message = 'Error occurred. Contact our team for help'; 
        }
        System.debug('message-->'+message);
    }
    
    /**
    * @description 
    * @author Hrithik Gupta | 04-09-2025 
    **/
    public void submit(){
        try{
            System.debug('Submitting ...');
            message = '';
            objSPE.Id = this.recordId;
            objSPE.Status__c = 'Evaluation of Business';
            objSPE.Sub_status__c = 'Presentation of profile and plan has been uploaded';
            update objSPE;

            objSPE.Id = null;
            message = 'Success';
        }catch(Exception error){
            System.debug('Error on Update : ' + error.getMessage());
            System.debug('Error Line Number : ' + error.getLineNumber());
            message = 'Error occurred. Contact our team for help'; 
        }  
        System.debug('message-->'+message);
    }

    /**
    * @description 
    * @author Hrithik Gupta | 04-09-2025 
    * @param html 
    * @return String 
    **/
    public static String getTabelValueJSON(String html) {
        List< Map<String,String>> lstMapOfColoumnVsValue = new List< Map<String,String>>();

        String rowPattern = '<tr[^>]*>(.*?)</tr>';
        Pattern p = Pattern.compile(rowPattern);
        Matcher m = p.matcher(html);

        while (m.find()) {
            String rowHtml = m.group(1);  
            
            String cellPattern = '<td[^>]*>(.*?)</td>';
            Pattern cellPatternObj = Pattern.compile(cellPattern);
            Matcher cellMatcher = cellPatternObj.matcher(rowHtml);

            List<String> rowData = new List<String>();

            while (cellMatcher.find()) {
                String cellData = cellMatcher.group(1).trim();
                rowData.add(cellData);
            }

            
            if (rowData.size() > 0) {
                Map<String,String> mapOfColoumnVsValue= new Map<String,String>();
                for (Integer i = 0; i < rowData.size(); i++) {
                    mapOfColoumnVsValue.put('Coloumn'+i,rowData[i]);
                }
                System.debug('mapOfColoumnVsValue-->'+mapOfColoumnVsValue);
                lstMapOfColoumnVsValue.add(mapOfColoumnVsValue);
            }
        }

        System.debug('lstMapOfColoumnVsValue.size()-->'+lstMapOfColoumnVsValue.size());
        System.debug('lstMapOfColoumnVsValue-->    '+lstMapOfColoumnVsValue);

        String lstMapOfColoumnVsValueSerialized = JSON.serialize(lstMapOfColoumnVsValue);
        return lstMapOfColoumnVsValueSerialized;
    }
}