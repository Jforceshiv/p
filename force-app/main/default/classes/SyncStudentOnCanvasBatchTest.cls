/**
                         * @description       :
                         * @author            : @BK
                         * @group             :
                         * @last modified on  : 04-13-2026
                         * @last modified by  : SHIV GUPTA
                         **/
                        @isTest(SeeAllData=false)
                        private class SyncStudentOnCanvasBatchTest {
                            
                            private class RestMock implements HttpCalloutMock {
                                
                                private String status;
                                private String accountId;
                                private String opportunityId;
                                
                                // Constructor to accept the parameter for error control
                                public RestMock(String status, String accountId, String opportunityId) {
                                    this.status = status;
                                    this.accountId = accountId;
                                    this.opportunityId = opportunityId;
                                }
                                
                                public HTTPResponse respond(HTTPRequest req) {
                                    HTTPResponse res = new HTTPResponse();
                                    
                                    if (status == 'error') {
                                        // Error Response Example
                                String errorJson = '{"studentErrorList":[{"accountId":"' + accountId + '","opportunityId":"' + opportunityId + '","errorMessage":"Update Failed","errorRecord":true,"sapid":"2415033918"}],"studentSuccessList":[]}';
                                res.setHeader('Content-Type', 'application/json');
                                res.setBody(errorJson);
                                res.setStatusCode(200);  // Internal Server Error for simulating error
                            } else if (status == 'success') {
                                // Success Response Example
                        String fullJson = '{"studentErrorList":[],"studentSuccessList":[{"accountId":"' + accountId + '","opportunityId":"' + opportunityId + '","errorMessage":"","errorRecord":false,"sapid":"2415033918"}]}';
                        res.setHeader('Content-Type', 'application/json');
                        res.setBody(fullJson);
                        res.setStatusCode(200);  // OK status code
                    } else {
                String errorJson = '{"studentErrorList":[{"accountId":"' + accountId + '","opportunityId":"' + opportunityId + '","errorMessage":"Update Failed","errorRecord":true,"sapid":"2415033918"}],"studentSuccessList":[]}';
                res.setHeader('Content-Type', 'application/json');
                res.setBody(errorJson);
                res.setStatusCode(500);  // failed status code
            }
            
            return res;
        }
    }
    
    
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        Opportunity objOpportunity = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
    }
    
    @isTest
    static void testSyncStudentOnCanvasSuccess(){
        Opportunity objOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity  LIMIT 1];
        objOpportunity.StageName = 'Closed Won';
        update objOpportunity;
        
        Account objAccount = [SELECT Id,LMS_Password__c,Admission_Status__c,Application_Confirmation_Number__c, School_Email_Id__c FROM Account WHERE Id=:objOpportunity.AccountId];
        objAccount.LMS_Password__c = 'gngnfggjvb';
        objAccount.Admission_Status__c = 'Confirmed';
        objAccount.Application_Confirmation_Number__c = '2421234560';
        objAccount.School_Email_Id__c = 'test@test.com';
        update objAccount;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new RestMock('success', objAccount.Id, objOpportunity.Id));
        Database.executeBatch(new SyncStudentOnCanvasBatch(), 50);
        
        Test.stopTest();
    }
}