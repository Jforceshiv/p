/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 05-08-2025
 * @last modified by  : @BK
**/
@isTest(seeAllData=false)
public class BatchClassPushLeadToNetCoreTest {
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

        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'Owner',
            Email = 'testowner@example.com',
            Username = 'testowner' + DateTime.now().getTime() + '@example.com',
            Alias = 'towner',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert testUser;
        System.runAs(testUser) {
            Test.setMock(HttpCalloutMock.class, new RestMockII());
            Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@gmail.invalid','8844000000','Service Provider - Web','VIT-MBA', 'VIT');
            School__c objSchool = [SELECT Id, Netcore_Auth_Key__c FROM School__c WHERE Name = 'VIT' LIMIT 1];
            objSchool.Netcore_Auth_Key__c = '250782615688';
            update objSchool;
        }

    }

    @isTest     
    static void UnitTest1() {   
        List<Lead> scope = [SELECT FirstName,LastName,Name,CreatedDate,Lead_Sub_Status__c,Regional_Sales__c,Utm_Campaign__c,Utm_Source__c,OwnerId,Service_Provider__c,Program__c,School__r.Netcore_Auth_Key__c,
                        Id,Status,Email,MobilePhone,Program__r.Name,Service_Provider__r.Name,Country,City,Reference_Number__c,Owner.Name,Owner.Email,School__c,School__r.Name FROM Lead 
                        WHERE LastModifiedDate=TODAY];

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, new RestMockII());
            // to call the start method
            BatchClassPushLeadToNetCore objBatch = new BatchClassPushLeadToNetCore();
            objBatch.start(null);
            //  to call the execute method
            objBatch.execute(null, scope);
            // to call the finish method
            objBatch.finish(null);
        Test.stopTest();    
        System.assertEquals(1, [SELECT COUNT() FROM Lead], 'Lead should be created');
    }
}