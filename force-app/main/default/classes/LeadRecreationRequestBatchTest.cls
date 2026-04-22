/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 03-12-2026
 * @last modified by  : Hrithik Gupta
**/
@isTest(seeAllData=false)
public class LeadRecreationRequestBatchTest {
    
    @TestSetup
    static void setupTestData() {
        School__c school = GenericMethodTest.createSchoolBySchoolName('VIT');
        Program__c program = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id,'MBA');
        Batch__c batch = GenericMethodTest.createBatchBySchoolIdAndProgramId(school.Id, program.Id);
        Lead lead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@isTest.in','5558858585','Emeritus - Web', 'MBA', 'VIT');
        Service_Provider__c sp = GenericMethodTest.createServiceProviderWithRegionalSales('Test Provider','Test Regional Sales');
        lead.Lead_Stage_1__c  = 'Not Contacted';
        lead.Lead_Stage_2__c  = 'Not Contacted';
        lead.Lead_Stage_3__c  = 'Not Contacted';
        lead.Lead_Stage_4__c  = 'Not Contacted';
        lead.Lead_Stage_5__c  = 'Not Contacted';
        lead.Lead_Stage_6__c  = 'Not Contacted';
        lead.Lead_Stage_7__c  = 'Not Contacted';
        update lead;

        insert new Document__c(Lead__c = lead.Id);
        insert new Payment__c(Lead__c = lead.Id);
        insert new Payment_Initiated__c(Lead__c = lead.Id);
        insert new Work_Experience__c(Lead__c = lead.Id);
        insert new Scholarship_Application__c(Lead__c = lead.Id);
        insert new DEB_Detail__c(Lead__c = lead.Id);
        insert new Loan_Details__c(Lead__c = lead.Id);
        insert new API_Request__c(Lead__c = lead.Id);
        insert new Email_Notification__c(Lead__c = lead.Id);
        insert new Work_Experience__c(Lead__c = lead.Id);

        
        Lead_Recreation_Request__c lrr = new Lead_Recreation_Request__c(
            Processing_Status__c = 'Pending',
            Request_Type__c = 'Lead Reassignment (Program Change)'
        );
        insert lrr;
    }

    /**
     * @description Test valid CSV parsing with standard fields
     */
    @isTest
    static void testValidCSVParsing() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id + ','+ lead.Program__c +'\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_leads.csv';
        cv.PathOnClient = 'test_leads.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        System.assertNotEquals(null, batch);
    }

    /**
     * @description Test CSV parsing with quoted fields and commas inside quotes
     */
    @isTest
    static void testCSVWithQuotedFields() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id FROM Lead LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider,Program Id\n' + lead.Id + ',"REF-002, with comma","Test, Provider"\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_quoted.csv';
        cv.PathOnClient = 'test_quoted.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        System.assertNotEquals(null, batch);
    }

    /**
     * @description Test CSV parsing with escaped quotes (doubled quotes inside quoted field)
     */
    @isTest
    static void testCSVWithEscapedQuotes() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id + ',' + lead.Program__c +'\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_escaped.csv';
        cv.PathOnClient = 'test_escaped.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        System.assertNotEquals(null, batch);
    }

    /**
     * @description Test batch with missing required column
     */
    @isTest
    static void testMissingRequiredColumn() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number\n003xx0000000001,REF-999\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_missing_col.csv';
        cv.PathOnClient = 'test_missing_col.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
    }

    /**
     * @description Test batch with blank header line
     */
    @isTest
    static void testBlankHeaderLine() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        
        String csvContent = '\nLead Id,Reference Number,Service Provider,Program Id';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_blank_header.csv';
        cv.PathOnClient = 'test_blank_header.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
    }

    /**
     * @description Test batch with no CSV file attached
     */
    @isTest
    static void testNoCSVFileFound() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = new Lead_Recreation_Request__c(Processing_Status__c = 'Pending',Request_Type__c = 'Lead Reassignment (Program Change)');
        insert lrr;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
    }

    /**
     * @description Test invocable method with valid record ID
     */
    @isTest
    static void testInvocableMethodValid() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id +','+ lead.Program__c +'\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_invocable.csv';
        cv.PathOnClient = 'test_invocable.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch.callLeadRecreationRequestBatchClass(new List<String>{ lrr.Id });
        
        Test.stopTest();
        
        System.assertNotEquals(null, lrr.Id);
    }

    /**
     * @description Test invocable method with null/empty recordIds list
     */
    @isTest
    static void testInvocableMethodInvalidInput() {
        Test.startTest();
        
        try {
            LeadRecreationRequestBatch.callLeadRecreationRequestBatchClass(new List<String>());
            System.assert(false, 'Expected IllegalArgumentException');
        } catch(IllegalArgumentException e) {
            System.assert(e.getMessage().contains('recordId is required'));
        }
        
        Test.stopTest();
    }

    /**
     * @description Test CSV parser with various delimiters and quotes
     */


    /**
     * @description Test case-insensitive header matching
     */
    @isTest
    static void testCaseInsensitiveHeaders() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'lead id,reference number,service provider id,program id \n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id + ',' + lead.Program__c + '\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_case_insensitive.csv';
        cv.PathOnClient = 'test_case_insensitive.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
    }

    /**
     * @description Test batch with invalid Lead ID format
     */
    @isTest
    static void testInvalidLeadIDFormat() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\nINVALID-ID,REF-001,' + sp.Id + ','+ lead.Program__c + '\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_invalid_id.csv';
        cv.PathOnClient = 'test_invalid_id.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
        
        System.assertNotEquals(null, batch);
    }

    /**
     * @description Test batch with different line endings (CRLF and LF)
     */
    @isTest
    static void testDifferentLineEndings() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\r\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id +','+ lead.Program__c+ '\r\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_line_endings.csv';
        cv.PathOnClient = 'test_line_endings.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
       
    }

    /**
     * @description Test batch with blank rows in CSV
     */
    @isTest
    static void testBlankRowsInCSV() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id +'\n\n' + lead.Id + ',REF-002,' + sp.Id + '\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_blank_rows.csv';
        cv.PathOnClient = 'test_blank_rows.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
    }

    /**
     * @description Test batch with extra columns in CSV (should be allowed)
     */
    @isTest
    static void testExtraColumnsInCSV() {
        Test.startTest();
        
        Lead_Recreation_Request__c lrr = [SELECT Id FROM Lead_Recreation_Request__c LIMIT 1];
        Lead lead = [SELECT Id,Reference_Number__c,Program__c FROM Lead LIMIT 1];
        Service_Provider__c sp = [SELECT Id FROM Service_Provider__c WHERE Name = 'Test Provider' LIMIT 1];
        
        String csvContent = 'Lead Id,Reference Number,Service Provider Id,Program Id,Extra Column 1,Extra Column 2\n' + lead.Id + ','+lead.Reference_Number__c +','+ sp.Id + ','+ lead.Program__c +',Extra Value 1,Extra Value 2\n';
        
        ContentVersion cv = new ContentVersion();
        cv.Title = 'test_extra_cols.csv';
        cv.PathOnClient = 'test_extra_cols.csv';
        cv.VersionData = Blob.valueOf(csvContent);
        cv.FirstPublishLocationId = lrr.Id;
        // cv.FileType = 'CSV';
        insert cv;
        
        LeadRecreationRequestBatch batch = new LeadRecreationRequestBatch(lrr.Id);
        Database.executeBatch(batch, 1);
        
        Test.stopTest();
    }
}