/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 05-06-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
private class BatchPushPaymentDatatoVITTest {

    @testSetup
    static void setupTestData() {
        // Create test Student Detail records
        List<Student_Detail__c> lstStudentDetails = new List<Student_Detail__c>();
        
        for(Integer i = 0; i < 5; i++) {
            lstStudentDetails.add(new Student_Detail__c(
                Name__c = 'Test Student ' + i,
                Email__c = 'test' + i + '@example.com',
                Contact_Number__c = '987654321' + i,
                Gender__c = 'Male',
                Date_of_Birth__c = Date.newInstance(1995, 1, 1),
                Application_Number__c = '123456' + i,
                Amount__c = 1200,
                Fee_Category__c = 'None',
                Order_Number__c = 'pay_085659' + i,
                Payment_Type__c = 'Admission Fee',
                Program_Name__c = 'MBA',
                Admission_session__c = 'JAN-25',
                Promotion_applied__c = 0,
                Id__c = 'pay_687372' + i,
                Method__c = 'netbanking',
                Order_Id__c = 'order_' + i,
                Transaction_Timestamp__c =  System.now(),
                Reference_Number__c = '205525652' + i
            ));
        }
        
        insert lstStudentDetails;
    }
    
    
    @IsTest
    static void testBatchExecute() {
        // Set up mock HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        BatchPushPaymentDatatoVIT batch = new BatchPushPaymentDatatoVIT();
        Database.executeBatch(batch, 5);
        Test.stopTest();
        
    }
    
    @IsTest
    static void testBatchFinish() {
        // Set up mock HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Create some student records to update
        List<Student_Detail__c> students = [SELECT Id FROM Student_Detail__c LIMIT 2];
        for(Student_Detail__c sd : students) {
            sd.isSuccess__c = true;
        }
        
        Test.startTest();
        BatchPushPaymentDatatoVIT batch = new BatchPushPaymentDatatoVIT();
        batch.lstStudentDeatailToUpdate = students;
        batch.finish(null);
        Test.stopTest();
        
       
    }

    // Mock HTTP response generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Boolean success;
        
        public MockHttpResponseGenerator() {
            this(true);
        }
        
        public MockHttpResponseGenerator(Boolean success) {
            this.success = success;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            if(success) {
                res.setBody('Success');
                res.setStatusCode(200);
            } else {
                res.setBody('{"error":"Failed"}');
                res.setStatusCode(500);
            }
            
            return res;
        }
    }
}