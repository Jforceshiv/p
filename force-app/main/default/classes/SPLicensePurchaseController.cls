/**
 * @description       : 
 * @TestClass         : SPLicensePurchaseControllerTest
 * @author            : @BK
 * @group             : 
 * @last modified on  : 10-04-2026
 * @last modified by  : @BK
**/
public without sharing class SPLicensePurchaseController {
    
    /**
     * Gets Service Provider details for the given user, including active counsellors.
     * @param userId Salesforce User Id.
     * @return ServiceProvider record.
     * @throws AuraHandledException if not found or error occurs.
     */
    @AuraEnabled(cacheable=true)
    public static ServiceProvider getServiceProviderDetails(String userId) {
        try {
            System.debug('userId --> ' + userId);
            ServiceProvider result = new ServiceProvider();
            Service_Provider__c sp = fetchServiceProvider(userId);
            if (sp == null) {
                throw new AuraHandledException('No service provider found for the given user.');
            }

            result.Id = sp.Id;
            result.Name = sp.Name;
            result.counselors = sp.Service_Provider_Counsellors__r;

            Set<Id> counselorIds = getActiveCounselorIds(sp);
            if (counselorIds.isEmpty()) { return result; }

            Set<Id> counselorIdsToExclude = getCounselorIdsMappedToContacts(sp.Business_Account__c, counselorIds);
            if (counselorIdsToExclude.isEmpty()) { return result; }

            result.counselors = filterCounsellors(sp.Service_Provider_Counsellors__r, counselorIdsToExclude);
            return result;

        } catch (Exception e) {
            System.debug('Error --> ' + e.getMessage());
            System.debug('Line Number --> ' + e.getLineNumber());
            throw new AuraHandledException('Error occurred while validating the service provider user: ' + e.getMessage());
        }
    }

    /**
    * @description Fetches the Service Provider record for the given userId.
    **/
    private static Service_Provider__c fetchServiceProvider(String userId) {
        List<Service_Provider__c> spList = [
            SELECT Id, Name, Business_Account__c,
                (SELECT Id, Name, Full_Name__c, Email__c
                    FROM Service_Provider_Counsellors__r
                    WHERE IsActive__c = TRUE AND Email__c != null)
            FROM Service_Provider__c
            WHERE Id IN (SELECT Service_Provider__c FROM Service_Provider_User__c WHERE User__c = :userId)
            LIMIT 1
        ];
        return spList.isEmpty() ? null : spList[0];
    }

    /**
    * @description Returns a set of active counselor IDs for the given Service Provider.
    **/
    private static Set<Id> getActiveCounselorIds(Service_Provider__c sp) {
        Set<Id> counselorIds = new Set<Id>();
        if (sp.Service_Provider_Counsellors__r != null) {
            for (Service_Provider_Counsellor__c c : sp.Service_Provider_Counsellors__r) {
                counselorIds.add(c.Id);
            }
        }
        return counselorIds;
    }

    /**
    * @description Returns a set of counselor IDs that are mapped to Contacts.
    **/
    public static Set<Id> getCounselorIdsMappedToContacts(Id accountId, Set<Id> counselorIds) {
        List<Contact> contacts = [
            SELECT Id, Service_Provider_Counsellor__c
            FROM Contact
            WHERE AccountId = :accountId
            AND Service_Provider_Counsellor__c IN :counselorIds
        ];
        Set<Id> counselorIdsToExclude = new Set<Id>();
        for (Contact ct : contacts) {
            if (ct.Service_Provider_Counsellor__c != null) { 
                counselorIdsToExclude.add(ct.Service_Provider_Counsellor__c);
            }
        }
        return counselorIdsToExclude;
    }

    /**
    * @description Filters out counsellors that are mapped to contacts.
    **/
    public static List<Service_Provider_Counsellor__c> filterCounsellors(List<Service_Provider_Counsellor__c> counsellors, Set<Id> excludeIds) {
        List<Service_Provider_Counsellor__c> filtered = new List<Service_Provider_Counsellor__c>();
        if (counsellors != null) {
            for (Service_Provider_Counsellor__c c : counsellors) {
                if (!excludeIds.contains(c.Id)) {
                    filtered.add(c);
                }
            }
        }
        return filtered;
    }

    // public static Object fetchLicenseBillingData(String type) {
    //     try {
    //         Date expiryDate;
    //         Date billingStartDate;
    //         Date today = System.today();

    //         expiryDate = String.isNotBlank(System.Label.SPLicenseExpiryDate)
    //             ? Date.parse(System.Label.SPLicenseExpiryDate)
    //             : null;

    //         Integer day = today.day();
    //         Integer month = today.month();
    //         Integer year = today.year();

    //         if (day >= 1 && day <= 15) {
    //             billingStartDate = Date.newInstance(year, month, 20);
    //         } else {
    //             // Handle December overflow
    //             if (month == 12) {
    //                 billingStartDate = Date.newInstance(year + 1, 1, 5);
    //             } else {
    //                 billingStartDate = Date.newInstance(year, month + 1, 5);
    //             }
    //         }

    //         // Ensure we don’t use past billing dates
    //         if (billingStartDate < today) {
    //             billingStartDate = today;
    //         }

    //         if (type == 'startDate') {
    //             return billingStartDate;
    //         }

    //         if (expiryDate == null || expiryDate <= today) {
    //             return 0;
    //         }

    //         // Calculate months between billingStartDate and expiryDate
    //         Integer startYear = billingStartDate.year();
    //         Integer startMonth = billingStartDate.month();
    //         Integer endYear = expiryDate.year();
    //         Integer endMonth = expiryDate.month();

    //         Decimal monthsBetween = ((endYear - startYear) * 12) + (endMonth - startMonth);

    //         // Calculate the fraction of the last month
    //         Integer daysInLastMonth = Date.daysInMonth(expiryDate.year(), expiryDate.month());
    //         Integer daysUsedInLastMonth = expiryDate.day();
    //         Decimal fractionOfMonth = (Decimal.valueOf(daysUsedInLastMonth) / Decimal.valueOf(daysInLastMonth));

    //         // If expiry date is after billing start date, add the fraction of the last month
    //         if (expiryDate > billingStartDate) {
    //             monthsBetween += fractionOfMonth;
    //         }

    //         System.debug('monthsBetween: ' + monthsBetween.setScale(2));
    //         return monthsBetween.setScale(2);

    //     } catch (Exception e) {
    //         throw new AuraHandledException(e.getMessage());
    //     }
    // }

    // @AuraEnabled(cacheable=true)
    // public static Date getBillingStartDate() {
    //     return (Date) fetchLicenseBillingData('startDate');
    // }

    // @AuraEnabled(cacheable=true)
    // public static Decimal getMonthsCount() {
    //     return (Decimal) fetchLicenseBillingData('months');
    // }

    @AuraEnabled(cacheable=true)
    public static License_Cycle_Config__mdt getActiveLicenseCycle() {
        Integer currentMonth = Date.today().month();
        
        List<License_Cycle_Config__mdt> configs = [
            SELECT Cycle_Number__c, Cycle_Label__c,
                Start_Month__c, End_Month__c,
                Allocation_Day__c, Allocation_Month__c, Allocation_Year_Offset__c,
                Validity_End_Day__c, Validity_End_Month__c, Validity_Year_Offset__c,
                Renewal_Deadline_Day__c, Renewal_Deadline_Month__c, Renewal_Year_Offset__c
            FROM License_Cycle_Config__mdt
            WHERE Start_Month__c <= :currentMonth
            AND End_Month__c   >= :currentMonth
            LIMIT 1
        ];
        
        if (configs.isEmpty()) {
            // System.debug('No active license cycle configuration found for current month: ' + currentMonth);
            throw new AuraHandledException('No active license cycle configuration found for current month: ' + currentMonth);
        }
        
        return configs[0];
    }

    // @AuraEnabled
    // public static Service_Provider__c saveCentersDetails(Integer numberOflicense , String centerId) {
    //     Service_Provider__c centerObj = new Service_Provider__c();
    //     try {
    //         centerObj.Id = centerId;
    //         System.debug('centerObj '+centerObj);
    //         update centerObj;
    //     } catch (Exception e) {
    //         throw new AuraHandledException(e.getMessage());
    //     }
        
    //     return centerObj;
    // }

    @AuraEnabled
    public static Boolean validatePassword(String spId, String password){
        try {
            List<Service_Provider__c> spList = [SELECT Id, Password__c FROM Service_Provider__c WHERE Id = :spId AND Password__c = :password LIMIT 1];
            if(!spList.isEmpty()) {
                return true;
            }
            return false;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String saveCentersDetailsForOnline(PayLoadData payload) {

        System.debug('======================================>');
        System.debug('Payload received in Apex: ' + payload);
        System.debug('======================================>');
        Service_Provider_Change_Request__c spServiceRequest = new Service_Provider_Change_Request__c();
        String spSRId = null;
        try {
            List<Service_Provider__c> lstSP = [SELECT Id,Name,Emeritus_Email__c,Reports_To__r.Emeritus_Email__c FROM Service_Provider__c WHERE Id =: payload.centerId LIMIT 1];
            if(!lstSP.isEmpty()) {
                spServiceRequest.Email__c = lstSP[0].Emeritus_Email__c;
                spServiceRequest.RO_Email__c = lstSP[0].Reports_To__r.Emeritus_Email__c;
            }
            spServiceRequest.Number_of_Licenses_Requested__c = payload.numberOflicense;
            spServiceRequest.Applicable_Charges__c = payload.amount;
            spServiceRequest.Payload_Data__c = payload.cpusers;
            spServiceRequest.Service_Provider__c = payload.centerId;
            spServiceRequest.Type_of_Change__c = 'Purchase License';
            spServiceRequest.Status__c = 'Pending Information';
            spServiceRequest.License_Duration__c = 12;
            spServiceRequest.Mode_of_Payment__c = 'Online';
            spServiceRequest.License_Billing_Start_Date__c = payload.allocationDate;
            spServiceRequest.License_Validity_End_Date__c = payload.validityEndDate;
            spServiceRequest.License_Renewal_Due_Date__c = payload.renewalDeadline;
            spServiceRequest.License_Request_Quarter__c = payload.licenseRequestQuarter;
            spServiceRequest.RecordTypeId = Schema.SObjectType.Service_Provider_Change_Request__c.getRecordTypeInfosByName().get('License Purchase').getRecordTypeId();
            System.debug('spServiceRequest '+spServiceRequest);
            insert spServiceRequest;
            spSRId = spServiceRequest.Id;
        } catch (Exception e) {
            System.debug('Error occurred while saving Service Provider Change Request: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        System.debug('spSRId ' + spSRId);

        return spSRId;
    }

    @AuraEnabled
    public static String createDebitShareEntry(String AEPId,Decimal licensesFee){
        // Date today = Date.Today();
        // System.debug('AEPId--->'+AEPId+' licensesFee--->'+licensesFee);
        // List<IC_Payment__c> lstofICPayment = [select id,Payment_Month__c,Payment_Year__c,Amount__c,Payment_Due_Date__c,
        //                                         Centers__c,nm_CenterName__c ,Net_Amount__c,Payment_Month_and_Year_to_Date__c
        //                                         from IC_Payment__c where Centers__c  =:AEPId
        //                                         and Net_Amount__c >=: licensesFee and  Share_Processed__c = false 
        //                                         ORDER BY Payment_Month_and_Year_to_Date__c ASC limit 1];

        // if(lstofICPayment.size()>0)
        // {
        //     try{          
        //         IC_Payment_Transaction__c ip = new IC_Payment_Transaction__c ();        
        //         ip.Amount__c =  licensesFee;
        //         ip.Narration__c = 'Community Licenses Fee - AdjustmentDebit'  ;
        //         ip.IC_Payment__c = lstofICPayment[0].Id;   
        //         ip.Transaction_Type__c = 'Adjustment - Debit';
        //         ip.Due_Date__c = lstofICPayment[0].Payment_Due_Date__c;
        //         ip.Date__c = today;
        //         insert ip;
        //         // return new pageReference(Label.Site_Url+ 'nmRegistrationThankYou?id='+ip.id);
        //         return 'success '+ip.id;
        //     } catch(DmlException e){
        //         System.debug(e.getMessage());
        //         return e.getMessage();
        //     }
        // }
        // else
        // {
        //     return 'No Credit Found to Debit Licenses Fee';           
        // }
        return 'No Credit Found to Debit Licenses Fee';
    }

    // rollback changes if any error occured
    @AuraEnabled
    public static String rollbackDebitShareEntry(String AEPId){
        // System.debug('AEPId--->'+AEPId);
        // List<IC_Payment_Transaction__c > lstICPaymentTran = [Select Id ,Amount__c , Narration__c ,IC_Payment__c , Transaction_Type__c , Due_Date__c, Date__c
        //                                                     From IC_Payment_Transaction__c Where Narration__c = 'Community Licenses Fee - AdjustmentDebit' and 
        //                                                     Transaction_Type__c = 'Adjustment - Debit' and (Date__c = today OR CreatedDate = TODAY) order by Date__c ASC];
        // if(lstICPaymentTran.size()>0)
        // {
        //     try{          
        //         delete lstICPaymentTran;
        //         return 'IC Paymnet Transaction record deleted';
        //     } catch(DmlException e){
        //         System.debug(e.getMessage());
        //         return e.getMessage();
        //     }
        // }
        // else
        // {
        //     return 'No record Found to delete';           
        // }
        return 'No record Found to delete';
    }


    // @AuraEnabled(Cacheable=true) 
    // public static nm_UserMapping__c getCenterUserData(String userId) {
    
    //     nm_UserMapping__c centerUser = new nm_UserMapping__c();
    //     try{
    //         String profileName = [SELECT Profile.Name FROM User WHERE Id =:UserInfo.getUserId()].Profile.Name;
    //         System.debug('userId -->'+userId);
    //         List<nm_UserMapping__c> lstcenterDetails = new List<nm_UserMapping__c>();
    //         if(String.isNotBlank(profileName) && (profileName.startsWith('Information Center') || profileName.startsWith('pp profile'))) {
    //             lstcenterDetails = [SELECT Id, nm_Centers__c, nm_Centers__r.Name,nm_Centers__r.recordtype__c,
    //             nm_Centers__r.Center_Name__c,nm_Head__c,UserId__c,nm_Centers__r.Password__c FROM nm_UserMapping__c WHERE 
    //             UserId__c =:userId AND nm_User__r.UserRole.Name LIKE '%Executive' ORDER BY CreatedDate DESC LIMIT 1];
    //         } else if(String.isNotBlank(profileName) && profileName.startsWith('Learning Center')) {
    //             lstcenterDetails = [SELECT Id, nm_Centers__c, nm_Centers__r.Name,nm_Centers__r.recordtype__c,
    //             nm_Centers__r.Center_Name__c,nm_Head__c,UserId__c,nm_Centers__r.Password__c FROM nm_UserMapping__c WHERE 
    //             UserId__c=:userId AND nm_Head__c=true AND nm_Centers__r.recordtype__c='Learning Center' ORDER BY CreatedDate DESC LIMIT 1];
    //         }
            
    //         System.debug('lstcenterDetails-->'+lstcenterDetails);
    //         if(lstcenterDetails.size()>0){
    //             centerUser = lstcenterDetails[0];
    //             System.debug('lstcenterDetails-->'+lstcenterDetails);
    //         }
    //     }catch(Exception e){
    //         System.debug('Exception '+e.getMessage());
    //     }   
    //     return centerUser;
    // }

    public class ServiceProvider {
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public List<Service_Provider_Counsellor__c> counselors { get; set; }

        public ServiceProvider() {
            counselors = new List<Service_Provider_Counsellor__c>();
            Name = '';
            Id = null;
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<CounsellorsWrapper> getCounsellorsFromPayload(Id recordId) {
        // 1. Fetch the parent record and read the JSON field
        Service_Provider_Change_Request__c parent = [
            SELECT Payload_Data__c
            FROM Service_Provider_Change_Request__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        if (String.isBlank(parent.Payload_Data__c)) {
            return new List<CounsellorsWrapper>();
        }

        // 2. Deserialize JSON — keys are record IDs, values are roles (ignored)
        Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(
            parent.Payload_Data__c
        );

        Map<Id, String> counsellorIdsWithRoles = new Map<Id, String>();
        for (String key : payloadMap.keySet()) {
            if (key instanceOf Id) {
                counsellorIdsWithRoles.put((Id) key, (String) payloadMap.get(key));
            }
        }

        if (counsellorIdsWithRoles.isEmpty()) {
            return new List<CounsellorsWrapper>();
        }

        // 3. Query counsellor records
        List<Service_Provider_Counsellor__c> counsellors = [
            SELECT Id, Name, Full_Name__c, Service_Provider__r.Name
            FROM Service_Provider_Counsellor__c
            WHERE Id IN :counsellorIdsWithRoles.keySet()
            ORDER BY Name ASC
        ];

        // 4. Wrap for LWC (includes record URL for clickable link)
        List<CounsellorsWrapper> result = new List<CounsellorsWrapper>();
        for (Service_Provider_Counsellor__c c : counsellors) {
            result.add(new CounsellorsWrapper(c, counsellorIdsWithRoles.get(c.Id)));
        }
        return result;
    }

    public class CounsellorsWrapper {
        @AuraEnabled public String recordId;
        @AuraEnabled public String name;
        @AuraEnabled public String fullName;
        @AuraEnabled public String serviceProviderName;
        @AuraEnabled public String recordUrl;
        @AuraEnabled public String role;

        public CounsellorsWrapper(Service_Provider_Counsellor__c c, String role) {
            this.recordId          = c.Id;
            this.name              = c.Name;
            this.fullName          = c.Full_Name__c;
            this.serviceProviderName = c.Service_Provider__r != null
                                       ? c.Service_Provider__r.Name
                                       : '';
            this.recordUrl         = '/lightning/r/Service_Provider_Counsellor__c/' + c.Id + '/view';
            this.role              = role; // Set the role from the payload
        }
    }

    public class PayLoadData {
        @AuraEnabled public Decimal numberOflicense { get; set; }
        @AuraEnabled public Decimal amount { get; set; }
        @AuraEnabled public String cpusers { get; set; }
        @AuraEnabled public String centerId { get; set; }
        @AuraEnabled public Date allocationDate { get; set; }
        @AuraEnabled public Date validityEndDate { get; set; }
        @AuraEnabled public Date renewalDeadline { get; set; }
        @AuraEnabled public String licenseRequestQuarter { get; set; }

        public PayLoadData() {
            this.numberOflicense = 0;
            this.amount = 0;
            this.cpusers = '';
            this.centerId = '';
            this.allocationDate = null;
            this.validityEndDate = null;
            this.renewalDeadline = null;
            this.licenseRequestQuarter = null;
        }
    }
    
}