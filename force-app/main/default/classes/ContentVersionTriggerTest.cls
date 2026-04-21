/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 02-09-2025
 * @last modified by  : @BK
**/
@isTest
public class ContentVersionTriggerTest {
    
    @testSetup
    static void setupData() {
        // Create a custom profile (if needed)
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Portal Access API User' LIMIT 1];
        
        // Create a user with this profile
        User u = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser' + DateTime.now().getTime() + '@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id
        );
        insert u;
    }
    
    @isTest
    static void testContentVersionTrigger() {
        // Get the user created in setup
        User u = [SELECT Id, ProfileId FROM User WHERE Username LIKE 'testuser%' LIMIT 1];
        
        System.runAs(u) {
            // Create a ContentVersion record
            ContentVersion cv = new ContentVersion(
                Title = 'Test File',
                PathOnClient = 'testfile.txt',
                VersionData = Blob.valueOf('Sample content for testing')
            );
            insert cv;
            
            // Fetch the inserted ContentVersion
            ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
            
            // Validate ContentDistribution creation
            List<ContentDistribution> distributions = [SELECT Id, Name, ContentVersionId FROM ContentDistribution WHERE ContentVersionId = :insertedCV.Id];
            System.assertEquals(1, distributions.size(), 'A ContentDistribution should be created.');
            System.assertEquals('Test File', distributions[0].Name, 'ContentDistribution Name should match ContentVersion Title.');
            
            // Validate ContentDocumentLink Visibility update
            List<ContentDocumentLink> docLinks = [
                SELECT Id, Visibility, ContentDocumentId
                FROM ContentDocumentLink
                WHERE ContentDocumentId = :insertedCV.ContentDocumentId
            ];
            Boolean updatedToAllUsers = false;
            for(ContentDocumentLink link : docLinks) {
                if(link.Visibility == 'AllUsers') {
                    updatedToAllUsers = true;
                }
            }
            System.assert(updatedToAllUsers, 'At least one ContentDocumentLink should have Visibility set to AllUsers.');
        }
    }
}