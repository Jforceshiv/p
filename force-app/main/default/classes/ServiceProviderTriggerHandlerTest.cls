/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-08-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest
public class ServiceProviderTriggerHandlerTest {

    /**
    * @description 
    * @author Hrithik Gupta | 10-08-2024 
    **/
    @testSetup
    static void setupTestData(){
       Service_Provider__c regionalSales =  new Service_Provider__c(Name = 'Regional Sales', Email__c='regionalSales@gmail.com',
       RecordTypeId = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Regional Sales').getRecordTypeId(),
       Cities__c = 'Mumbai;Navi Mumbai;Thane;Nagpur;');
       insert regionalSales;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 10-08-2024 
    **/
    @isTest
    static void testCheckDuplicateCities() {
        Test.startTest();
        Service_Provider__c regionalSales = [SELECT Id, Name, Cities__c FROM Service_Provider__c WHERE Name = 'Regional Sales'];
        regionalSales.Cities__c = 'Thane;Pune;Raigad';
        update regionalSales;
        Test.stopTest();
    }


}