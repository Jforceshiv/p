/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 22-12-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
private class BatchPushAcctActivityNetCoreTest {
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
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        objAccount.Admission_Status__c = 'Confirmed';
        update objAccount;

        School__c objSchool = new School__c(
            id = objAccount.School__c,
            Netcore_Auth_Key__c = 'testkey123',
            NetCore_Asset_Id__c = 'test'
        );
        update objSchool;

        Batch__c objBatch = new Batch__c(
            id = objAccount.Batch__c,
            DEB_Verification__c = true
        );
        update objBatch;
    }

    @isTest     
    static void UnitTest1() {   
        List<Account> scope = [SELECT Application_Confirmation_Number__c, Reference_Number__c, Document_Status__c,
            School__r.NetCore_Asset_Id__c, School__r.Netcore_Auth_Key__c, DEB_Status__c, Is_DEB_Verified__c, Admission_Status__c, 
            Scholarship_Approved_Status__c, Cancellation_Status__c, Admission_Payment_Status__c, Batch__r.DEB_Verification__c FROM Account 
            WHERE LastModifiedDate=TODAY];
        
        AccountHistory objLead = new AccountHistory(
            AccountId = scope[0].Id,
            Field = 'Admission_Status__c',
            Account = scope[0]
        );

        List<AccountHistory> lstAccountHistory = new List<AccountHistory>{objLead};

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMockII());
            // to call the start method
            BatchClassPushAccountActivityToNetCore objBatch = new BatchClassPushAccountActivityToNetCore();
            objBatch.start(null);
            //  to call the execute method
            objBatch.execute(null, lstAccountHistory);
            // to call the finish method
            objBatch.finish(null);
        Test.stopTest();    
    }
}