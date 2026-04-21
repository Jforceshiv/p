/**
 * @description       : 
 * @author            : SHIV GUPTA
 * @group             : 
 * @last modified on  : 12-09-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class BatchClassPushLeadActivityToNetCoreTest {
    private class RestMockII implements HttpCalloutMock {   
        RestMockII() {  
        }   
        public HTTPResponse respond(HTTPRequest req) {  
            String fullJson ='{"Message":"Number of Post office(s) found: 6","Status":"Success","PostOffice":[{"Name":"Alpha Greater Noida","Description":"","BranchType":"Sub Post Office","DeliveryStatus":"Non-Delivery","Taluk":"Noida","Circle":"Noida","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"},{"Name":"Ghori","Description":"","BranchType":"Branch Post Office","DeliveryStatus":"Non-Delivery","Taluk":"Dadri","Circle":"Dadri","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"},{"Name":"Kasna","Description":"","BranchType":"Branch Post Office","DeliveryStatus":"Non-Delivery","Taluk":"Dadri","Circle":"Dadri","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"},{"Name":"Knowledge Park-I","Description":"","BranchType":"Sub Post Office","DeliveryStatus":"Delivery","Taluk":"Gautam Budh Nagar","Circle":"Gautam Budh Nagar","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"},{"Name":"Maicha","Description":"","BranchType":"Branch Post Office","DeliveryStatus":"Delivery","Taluk":"Maicha","Circle":"Maicha","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"},{"Name":"Tugalpur","Description":"","BranchType":"Branch Post Office","DeliveryStatus":"Non-Delivery","Taluk":"A.g.nioda","Circle":"A.g.nioda","District":"Gautam Buddha Nagar","Division":"Ghaziabad","Region":"Lucknow  HQ","State":"Uttar Pradesh","Country":"India"}]}';  
            HTTPResponse res = new HTTPResponse();  
            res.setHeader('Content-Type', 'application/x-www-form-urlencoded'); 
            res.setBody(fullJson);  
            res.setStatusCode(200); 
            return res; 
        }   
    }

    @TestSetup    
    public static void makeData(){  
        Test.setMock(HttpCalloutMock.class, new RestMockII());
        //nmGenericTracker.InsertSerialNo();jlj
        //nmGenericTracker.CreateCenter('Mumbai')
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@gmail.invalid','8844000000','Service Provider - Web','VIT-MBA', 'VIT');
        objLead.Status = 'Not Contacted';
        update objLead;

        School__c objSchool = new School__c(
            id = objLead.School__c,
            Netcore_Auth_Key__c = 'testkey123',
            NetCore_Asset_Id__c = 'test'
        );
        update objSchool;
    }

    @isTest     
    static void UnitTest1() {   
        List<Lead> scope = [SELECT FirstName, LastName, Name, CreatedDate, Lead_Sub_Status__c,Lead.School__r.NetCore_Asset_Id__c, Lead.Update_Description_Date_Time__c,
   Regional_Sales__c, Utm_Campaign__c, Utm_Source__c, Program__c, Service_Provider__c, School__r.Netcore_Auth_Key__c, Status, Email, 
   MobilePhone, Id, Program__r.Name, Batch__r.Name, Service_Provider__r.Name, Country, City, Reference_Number__c,  Owner.Name, Owner.Email, 
    School__c, School__r.Name, IsConverted FROM Lead 
    WHERE LeadSource != 'Service Provider - Referral' AND LastModifiedDate=TODAY];
        
    LeadHistory objLead = new LeadHistory(
            LeadId = scope[0].Id,
            Field = 'Status',
            Lead = scope[0]
        );

        List<LeadHistory> lstLeadHistory = new List<LeadHistory>{objLead};

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMockII());
            // to call the start method
            BatchClassPushLeadActivityToNetCore objBatch = new BatchClassPushLeadActivityToNetCore();
            objBatch.start(null);
            //  to call the execute method
            objBatch.execute(null, lstLeadHistory);
            // to call the finish method
            objBatch.finish(null);
        Test.stopTest();    
    }

}