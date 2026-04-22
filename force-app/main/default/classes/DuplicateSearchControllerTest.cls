/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-07-2025
 * @last modified by  : @BK
**/
@isTest(SeeAllData=false)
public class DuplicateSearchControllerTest {

    @testSetup
    public static void setUpData() {
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '99999999', 'Web', 'MBA', 'VIT');
    }
    
    @isTest
    static void doTest(){
        List<Lead> lstLead = [SELECT id,Email,Name FROM Lead LIMIT 1];
        System.debug('lstLead ==>'+lstLead);
        Test.startTest();
        DuplicateSearchController.SearchResultWrapper sw = new DuplicateSearchController.SearchResultWrapper(lstLead[0].Id,'Lead',lstLead[0]);
        List<DuplicateSearchController.SearchResultWrapper> lst = new List<DuplicateSearchController.SearchResultWrapper>();
        lst.add(sw);

        DuplicateSearchController.searchRecords(lstLead[0].Email);
        DuplicateSearchController.searchRecords(lstLead[0].Name);
        Test.stopTest();
    }
}