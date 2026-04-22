/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 06-11-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class SchoolUtilityTest {
    
    @isTest
    public static void testGetSchoolDetailsBySchoolId() {
        // Create test data
        School__c testSchool = new School__c(
            School_Name__c = 'Test School',
            Brand_Color__c = '#FFFFFF',
            Logo__c = 'test_logo.png',
            Favicon_Name__c = 'favicon.ico',
            Is_Active__c = true,
            Domain_Url__c = 'testschool.com',
            Folder_Name__c = 'test'
        );
        insert testSchool;

        // Set mock parameters
        Test.startTest();
        School__c fetchedSchool = SchoolUtility.getSchoolDetails(testSchool.Id);
        System.assertNotEquals(null, fetchedSchool, 'School record not found');
        System.assertEquals('Test School', fetchedSchool.School_Name__c, 'School name does not match');
        Test.stopTest();
    }

    @isTest
    public static void testGetSchoolDetailsByHost() {
        // Create test data
        School__c testSchool = new School__c(
            School_Name__c = 'Test School',
            Brand_Color__c = '#FFFFFF',
            Logo__c = 'test_logo.png',
            Favicon_Name__c = 'favicon.ico',
            Is_Active__c = true,
            Domain_Url__c = 'testschool.com',
            Folder_Name__c = 'test'
        );
        insert testSchool;

        // Set mock parameters
        Test.startTest();
        ApexPages.currentPage().getParameters().put('sId', null);  // No sId, fall back to domain
        ApexPages.currentPage().getHeaders().put('Host', 'testschool.com');
        School__c fetchedSchool = SchoolUtility.getSchoolDetails(null);  // Pass null to use the domain URL
        System.assertNotEquals(null, fetchedSchool, 'School record not found');
        System.assertEquals('Test School', fetchedSchool.School_Name__c, 'School name does not match');
        Test.stopTest();
    }

    @isTest
    public static void testGetSchoolDetailsBySID() {
        // Create test data
        School__c testSchool = new School__c(
            School_Name__c = 'Test School',
            Brand_Color__c = '#FFFFFF',
            Logo__c = 'test_logo.png',
            Favicon_Name__c = 'favicon.ico',
            Is_Active__c = true,
            Domain_Url__c = 'testschool.com',
            Folder_Name__c = 'test'
        );
        insert testSchool;

        // Set mock parameters
        Test.startTest();
        ApexPages.currentPage().getParameters().put('sId', testSchool.Id);
        School__c fetchedSchool = SchoolUtility.getSchoolDetails(null);  // Pass null to use the domain URL
        System.assertNotEquals(null, fetchedSchool, 'School record not found');
        System.assertEquals('Test School', fetchedSchool.School_Name__c, 'School name does not match');
        Test.stopTest();
    }

    @isTest
    public static void testNoSchoolFound() {

        // Set mock parameters
        Test.startTest();
        School__c fetchedSchool = SchoolUtility.getSchoolDetails(null);  // Pass null to use the domain URL
        System.assertEquals(null, fetchedSchool, 'School record should be null when no matching record found');
        Test.stopTest();
    }
}