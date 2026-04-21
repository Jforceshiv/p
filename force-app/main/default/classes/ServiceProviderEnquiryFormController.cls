/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 04-30-2025
 * @last modified by  : Hrithik Gupta
**/
@SuppressWarnings('PMD')
public without sharing class ServiceProviderEnquiryFormController {

    public Service_Provider_Enquiry__c objSPE { get; set; }
    public String message { get; set; }
    public String recordId;

    /**
     * @description Constructor to initialize the controller
     * @author Hrithik Gupta | 11-27-2024 
     **/
    public ServiceProviderEnquiryFormController() {
        message = '';

        String id = ApexPages.currentPage().getParameters().get('id');
        if (String.isNotBlank(id)) {
            this.recordId = id;
        }

        if (String.isNotBlank(this.recordId)) {
            this.objSPE = getSPE(this.recordId);
        } else {
            this.objSPE = new Service_Provider_Enquiry__c();
        }
    }

    /**
     * @description Fetches the Service Provider Enquiry record and clones it for editing
     * @author Hrithik Gupta | 11-27-2024 
     * @param recordId - ID of the Service_Provider_Enquiry__c record
     * @return Service_Provider_Enquiry__c - Cloned record
     **/
    public Service_Provider_Enquiry__c getSPE(String recordId) {
        String query = SPEQuery() + ' WHERE Id = :recordId LIMIT 1';
        List<Service_Provider_Enquiry__c> lstSPE = Database.query(query);
        return lstSPE.size() > 0 ? lstSPE[0].clone() : null;
    }

    /**
     * @description Constructs the SOQL query string for Service_Provider_Enquiry__c fields
     * @author Hrithik Gupta | 11-27-2024 
     * @return String - SOQL query
     **/
    public String SPEQuery() {
        return 'SELECT Id, Years_of_experience__c, Current_Occupation__c,Social_Media_Link__c, ' +
               'Type_of_industry__c, Segment__c, Sales_Background__c,Type_of_the_establishment__c,Establishment_Type_Freelancer_Occupation__c, ' +
               'Team_management_experience__c, Social_Media_Account__c, Time_to_start_the_business__c, ' +
               'Know_anyone_in_a_similar_business__c, Person_Name_Propect_Know__c, Establishment_name_Propect_Know__c ' +
               'FROM Service_Provider_Enquiry__c';
    }

    /**
     * @description 
     * @author Hrithik Gupta | 11-27-2024 
     **/
    public void submit() {
        try {
            System.debug('Saving ...');
            message = '';
            objSPE.Id = this.recordId;
            System.debug('objSPE --> ' + objSPE);

            update objSPE;

            objSPE.Id = null; // Resetting for potential reuse
            message = 'Success';
        } catch (Exception error) {
            System.debug('Error on Update: ' + error.getMessage());
            System.debug('Error Line Number: ' + error.getLineNumber());
            message = 'Error occurred. Contact our team for help';
        }
        System.debug('message --> ' + message);
    }
}