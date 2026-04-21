/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
public class CalculateLeadRoutingPercentageHandleTest {

    /**
    * @description 
    * @author Hrithik Gupta | 08-29-2024 
    **/
    @testSetup
    static void setup() {
        School__c school = GenericMethodTest.createSchoolBySchoolName('TEST');
        Program__c program = GenericMethodTest.createProgramBySchoolIdAndProgramName(school.Id, 'TEST');

        Service_Provider__c regionalsales = GenericMethodTest.createSpForRegionalsales('Regionalsales');

        Id recordTypeIdServiceProvider = Schema.SObjectType.Service_Provider__c.getRecordTypeInfosByName().get('Service Provider').getRecordTypeId();
        Service_Provider__c serviceProvider1 = new Service_Provider__c(Name = 'SP 1', Email__c='serviceProvider1@gmail.com',RecordTypeId = recordTypeIdServiceProvider);
        Service_Provider__c serviceProvider2 = new Service_Provider__c(Name = 'SP 2', Email__c='serviceProvider2@gmail.com',RecordTypeId = recordTypeIdServiceProvider);
        Service_Provider__c serviceProvider3 = new Service_Provider__c(Name = 'SP 1', Email__c='serviceProvider3@gmail.com',RecordTypeId = recordTypeIdServiceProvider);

        insert new List<Service_Provider__c>{ serviceProvider1, serviceProvider2, serviceProvider3 };

        List<Service_Provider__c> lstServiceProviders = new List<Service_Provider__c>();
        List<Lead_Routing__c> leadRoutings = new List<Lead_Routing__c>();
        leadRoutings.add(new Lead_Routing__c(From_Regional_Sales__c = regionalsales.Id, To_Service_Provider__c = serviceProvider1.Id,Program__c = program.Id, Percentage__c = 30,Active__c = true));
        leadRoutings.add(new Lead_Routing__c(From_Regional_Sales__c = regionalsales.Id, To_Service_Provider__c = serviceProvider1.Id,Program__c = program.Id, Percentage__c = 20,Active__c = true));
        leadRoutings.add(new Lead_Routing__c(From_Regional_Sales__c = regionalsales.Id, To_Service_Provider__c = serviceProvider1.Id,Program__c = program.Id, Percentage__c = 50,Active__c = true));
        insert leadRoutings;
    }


    /**
    * @description 
    * @author Hrithik Gupta | 08-29-2024 
    **/
    @isTest
    static void testCalculateLeadRoutingPercentage() {
        List<Lead_Routing__c> leadRoutings = [SELECT Id, Percentage__c FROM Lead_Routing__c];
        CalculateLeadRoutingPercentageHandler.Request request = new CalculateLeadRoutingPercentageHandler.Request();
        request.lstLeadRouting = leadRoutings;
        
        List<CalculateLeadRoutingPercentageHandler.Request> requests = new List<CalculateLeadRoutingPercentageHandler.Request>{ request };
        List<CalculateLeadRoutingPercentageHandler.Response> responses = CalculateLeadRoutingPercentageHandler.calculateLeadRoutingPercentage(requests);
       
    }
}