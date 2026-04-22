/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-30-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public without sharing class PricebookHelperTest {
    @TestSetup
    static void makeData(){
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('test@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        PricebookEntry pbEntry1 = GenericMethodTest.createProductPricebookEntry('Tuition Fee', customPB.Id, 30000, 'Semester 1');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('GST', customPB.Id, 1000, 'GST');
        update new Product2(Id = pbEntry1.Product2Id, Is_Default_Product__c = true, Program__c = objLead.Program__c);
    }

    @IsTest
    static void testOnProductPriceBookMethod(){
        PricebookEntry objPricebook = [SELECT Id, Product2Id, Pricebook2Id, Pricebook2.Name FROM PricebookEntry WHERE Product2.Name = 'Semester 1'  LIMIT 1];
        
        Test.startTest();
        PricebookHelper.getDefaultProductPriceBookLstForFirstOpportnityOnLeadConversion();
        PricebookHelper.getGSTProductPriceBookList();
        PricebookHelper.getLstProcebookByPriceBookNameAndOnlyDepositeCheckbox(objPricebook.Pricebook2.Name, true);
        PricebookHelper.getLstProcebookByPriceBookNameAndProductFamily(objPricebook.Pricebook2.Name, 'Tuition Fee');
        PricebookHelper.getProgramPricebookLstForNewApplicaition(objPricebook.Pricebook2Id, objPricebook.Product2Id);
        PricebookHelper.getTuitionProductPriceBookLst();
        Test.stopTest();
        
    }
}