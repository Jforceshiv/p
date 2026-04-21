/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-14-2025
 * @last modified by  : Hrithik Gupta
**/

@isTest
private class ApiRequestHelperTest {
    
    @isTest
    static void testApiRequestsInsertionWithAccount() {
        Account testAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('apitest522@test.com','0000700157','WEB','VIT-MBA','VIT');
        
        List<ApiRequestHelper.ApiRequestWrapper> apiRequestWrapperList = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper apiRequestWrapper = new ApiRequestHelper.ApiRequestWrapper();
        apiRequestWrapper.apiName = 'TestAPI';
        apiRequestWrapper.request = 'Test Request Payload';
        apiRequestWrapper.response = 'Test Response Payload';
        apiRequestWrapper.isSuccess = true;
        apiRequestWrapper.typeOfRequest = 'GET';
        apiRequestWrapper.recordId = testAccount.Id;
        apiRequestWrapperList.add(apiRequestWrapper);

        Test.startTest();
        ApiRequestHelper.apiRequestsInsertion(apiRequestWrapperList);
        Test.stopTest();
        
        API_Request__c result = [SELECT Id, API_Name__c, Request__c, Response__c, Success__c,Type_of_Request__c, Account__c, Lead__c, Opportunity__c FROM API_Request__c LIMIT 1];
        
        Assert.areEqual('TestAPI', result.API_Name__c);
        Assert.areEqual('Test Request Payload', result.Request__c);
        Assert.areEqual('Test Response Payload', result.Response__c);
        Assert.areEqual(true, result.Success__c);
        Assert.areEqual('GET', result.Type_of_Request__c);
        Assert.areEqual(testAccount.Id, result.Account__c);
        Assert.isNull(result.Lead__c);
        Assert.isNull(result.Opportunity__c);
    }
    
    @isTest
    static void testApiRequestsInsertionWithLead() {
        // Create test Lead
        Lead testLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('apitest@test.com','0000758157','WEB','VIT-MBA','VIT');
        
        List<ApiRequestHelper.ApiRequestWrapper> lstApiRequestWrappers = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper wrapper = new ApiRequestHelper.ApiRequestWrapper();
        wrapper.apiName = 'TestAPI';
        wrapper.request = 'Test Request Payload';
        wrapper.response = 'Test Response Payload';
        wrapper.isSuccess = true;
        wrapper.typeOfRequest = 'POST';
        wrapper.recordId = testLead.Id;
        
        lstApiRequestWrappers.add(wrapper);
        Test.startTest();
        ApiRequestHelper.apiRequestsInsertion(lstApiRequestWrappers);
        Test.stopTest();
        
        API_Request__c result = [SELECT Id, API_Name__c, Request__c, Response__c, Success__c,Type_of_Request__c, Account__c, Lead__c, Opportunity__c FROM API_Request__c LIMIT 1];
        
        Assert.areEqual('TestAPI', result.API_Name__c);
        Assert.areEqual('Test Request Payload', result.Request__c);
        Assert.areEqual('Test Response Payload', result.Response__c);
        Assert.areEqual(true, result.Success__c);
        Assert.areEqual('POST', result.Type_of_Request__c);
        Assert.isNull(result.Account__c);
        Assert.areEqual(testLead.Id, result.Lead__c);
        Assert.isNull(result.Opportunity__c);
    }
    
    @isTest
    static void testApiRequestsInsertionWithOpportunity() {
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 50000, 'Semester 1 & 2');
        Account objAccount = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
        objAccount.Is_Mobile_Verified__c = true;
        objAccount.Document_Status__c = 'Approved';
        objAccount.Admission_Status__c = 'Application In Progress';
        objAccount.Is_Email_Verified__c = true;
        update objAccount;
        Opportunity opp = GenericMethodTest.createOpportunityByAccount(objAccount, pbEntry1, '1', false, 'Pending Payment');
        
        List<ApiRequestHelper.ApiRequestWrapper> lstApiRequestWrappers = new List<ApiRequestHelper.ApiRequestWrapper>();
        ApiRequestHelper.ApiRequestWrapper wrapper = new ApiRequestHelper.ApiRequestWrapper();
        wrapper.apiName = 'TestAPI';
        wrapper.request = 'Test Request Payload';
        wrapper.response = 'Test Response Payload';
        wrapper.isSuccess = true;
        wrapper.typeOfRequest = 'PUT';
        wrapper.recordId = opp.Id;
        
        lstApiRequestWrappers.add(wrapper);
        Test.startTest();
        ApiRequestHelper.apiRequestsInsertion(lstApiRequestWrappers);
        Test.stopTest();
        
        API_Request__c result = [SELECT Id, API_Name__c, Request__c, Response__c, Success__c,Type_of_Request__c, Account__c, Lead__c, Opportunity__c FROM API_Request__c LIMIT 1];
        
        Assert.areEqual('TestAPI', result.API_Name__c);
        Assert.areEqual('Test Request Payload', result.Request__c);
        Assert.areEqual('Test Response Payload', result.Response__c);
        Assert.areEqual(true, result.Success__c);
        Assert.areEqual('PUT', result.Type_of_Request__c);
        Assert.isNull(result.Account__c);
        Assert.isNull(result.Lead__c);
        Assert.areEqual(opp.Id, result.Opportunity__c);
    }

    
}