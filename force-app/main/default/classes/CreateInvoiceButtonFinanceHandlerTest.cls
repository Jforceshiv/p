/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-03-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class CreateInvoiceButtonFinanceHandlerTest {

    /**
    * @description 
    * @author Hrithik Gupta | 02-03-2025 
    **/
    @TestSetup
    static void makeData(){
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        Account objAccount1 = GenericMethodTest.createAccountByProgramNameAndSchoolName('test@test.com', '99999999', 'Emeritus - Web', 'MBA', 'VIT');
        Opportunity objOpportunity1 = GenericMethodTest.createOpportunityByAccount(objAccount1, pbEntry1, '1', false, 'Pending Payment');
        Account objAccount2 = GenericMethodTest.createAccountByProgramNameAndSchoolName('hk@gmial.in', '7028537589', 'Web', 'MCA', 'VIT');
        Opportunity objOpportunity2 = GenericMethodTest.createOpportunityByAccount(objAccount2, pbEntry1, '1', false, 'Pending Payment');
        update new Program__c(Id = objAccount1.Program__c, SP_Share_Percentage__c = 35, SP_Number_Of_Share__c = 2, SP_First_Month_Percentage__c = 60);
        List<OpportunityLineItem> lstOpportunityLineItem = new List<OpportunityLineItem>();
        lstOpportunityLineItem.add(new OpportunityLineItem(OpportunityId= objOpportunity2.Id, Quantity = 1, PriceBookEntryId = pbEntry1.Id, UnitPrice = 40000));
        lstOpportunityLineItem.add(new OpportunityLineItem(OpportunityId= objOpportunity1.Id, Quantity = 1, PriceBookEntryId = pbEntry1.Id, UnitPrice = 40000));
        insert lstOpportunityLineItem;

        List<Opportunity> lstOpportunity = [SELECT Id, Name, StageName, AccountId FROM Opportunity];
        System.debug('lstOpportunity-->'+lstOpportunity);
        for(Opportunity opp : lstOpportunity){
            opp.StageName = 'Closed Won';
        }     
        update lstOpportunity;

        List<SP_Payment_Share__c> lstSPPaymentShare = [SELECT Id,Payment_Year__c,Payment_Month__c,Service_Provider__r.Name FROM SP_Payment_Share__c];
        System.debug('lstSPPaymentShare-->'+lstSPPaymentShare);
       
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-03-2025 
    **/
    @isTest
    static void testGetSchoolList(){

        Test.startTest();
        CreateInvoiceButtonFinanceHandler.getSchoolList();
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-03-2025 
    **/
    @isTest
    static void testGetSpSharesData(){
        School__c school = [SELECT Id, Name FROM School__c LIMIT 1];
        SP_Payment_Share__c objSpShare = [SELECT Id,Payment_Year__c,Service_Provider__c,Payment_Month__c FROM SP_Payment_Share__c LIMIT 1 ];

        Test.startTest();
        CreateInvoiceButtonFinanceHandler.getSpSharesData(objSpShare.Payment_Month__c, objSpShare.Payment_Year__c, school.Id);
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-03-2025 
    **/
    @isTest    
    static void testGetSpSharesDataSchoolAll(){       
        School__c school = [SELECT Id, Name FROM School__c LIMIT 1];
        SP_Payment_Share__c spPaymentShare = [SELECT Id,Payment_Year__c,Payment_Month__c FROM SP_Payment_Share__c LIMIT 1 ];
        Test.startTest();
        CreateInvoiceButtonFinanceHandler.getSpSharesData(spPaymentShare.Payment_Month__c, spPaymentShare.Payment_Year__c,'ALL');
        Test.stopTest();
    }

    /**
    * @description 
    * @author Hrithik Gupta | 02-03-2025 
    **/
    @isTest
    static void testCreateSpInvoice(){
        SP_Payment_Share__c spPaymentShare = [SELECT Id FROM SP_Payment_Share__c LIMIT 1 ];
        List<String> lstString = new List<String>();
        lstString.add(spPaymentShare.Id);
        Test.startTest();
        CreateInvoiceButtonFinanceHandler.createSpInvoice(lstString);
        Test.stopTest();
    }
}