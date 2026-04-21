/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-24-2024
 * @last modified by  : Suyog Deshmukh
**/
@isTest
public without sharing class PageNotFoundControllerTest {
    @TestSetup
    static void makeData(){
        GenericMethodTest.createSchoolBySchoolName('VIT');
    }

    @IsTest
    static void testSchoolAvailable(){
        Test.startTest();
        School__c objSchool = [SELECT Id FROM School__c LIMIT 1];
        PageReference pageRef = Page.PageNotFound;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('sId',objSchool.Id);
        PageNotFoundController objSignIn = new PageNotFoundController();
        objSignIn.redirect();
        Test.stopTest();
        
    }

    @IsTest
    static void testSchoolNotAvailable(){
        Test.startTest();
        PageReference pageRef = Page.PageNotFound;
        Test.setCurrentPage(pageRef);
        
        PageNotFoundController objSignIn = new PageNotFoundController();
        objSignIn.redirect();
        Test.stopTest();
        
    }
}