/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 21-01-2026
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class QuickSearchControllerTest {
    @testSetup
    public static void setUpData() {
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
    }
    
    @isTest
    static void doTest(){
        List<Lead> lstLead = [SELECT id,Email,Name FROM Lead LIMIT 1];
        System.debug('lstLead ==>'+lstLead);
        Test.startTest();
        QuickSearchController.SearchResultWrapper sw = new QuickSearchController.SearchResultWrapper(lstLead[0].Id,'Lead',lstLead[0]);
        List<QuickSearchController.SearchResultWrapper> lst = new List<QuickSearchController.SearchResultWrapper>();
        lst.add(sw);

        QuickSearchController.searchRecords(lstLead[0].Email);
        QuickSearchController.searchRecords(lstLead[0].Name);
        QuickSearchController.searchUsingSOQL(lstLead[0].Name);
        QuickSearchController.getRelativeUrlBase();
        QuickSearchController.checkForRecordAccess(new List<Id>{lstLead[0].Id}, lst);
       
        Test.stopTest();

    }
}