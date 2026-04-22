/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 25-06-2025
 * @last modified by  : @BK
**/
@isTest
private class CurrencyRateBatchTest {

    @TestSetup
    static void makeData(){
        
        Pricebook2 customPB = GenericMethodTest.createCustomPriceBook(Label.Default_Pricebook_Name);
        PricebookEntry pbEntry = GenericMethodTest.createProductPricebookEntry('Application Fee', customPB.Id, 1200, 'Application Fee');
        Lead objLead = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead@test.com', '9854120124', 'Web', 'MBA', 'VIT');
        update new Batch__c(Id= objLead.Batch__c, Price_Book__c = customPB.Id);
        update new Product2(Id=pbEntry.Product2Id, Available_for_New_Admission__c = true, Program__c = objLead.Program__c);
        List<Payment__c> lst = new List<Payment__c>();
        lst.add(new Payment__c(Lead__c = objLead.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead@test.com', Transaction_Date__c = Date.today().addDays(-1)));
        insert lst;

        Service_Provider_Counsellor__c objSPC = new Service_Provider_Counsellor__c();
        objSPC = [SELECT Id,Last_Name__c, Email__c,Mobile_Number__c  FROM Service_Provider_Counsellor__c LIMIT 1];
        objSPC.Last_Name__c = 'testLead';
        objSPC.Email__c = 'testleadsp@test.com';
        objSPC.Mobile_Number__c = '9999999988';
        update objSPC;

        Lead objLead2 = GenericMethodTest.createLeadByProgramNameAndSchoolName('testlead12@test.com', '9284511528', 'Web', 'MBA', 'VIT');
        PricebookEntry pbEntry2 = GenericMethodTest.createProductPricebookEntry('Full Program Fee', customPB.Id, 1200, 'Full Program Fee');
        insert new Payment__c(Lead__c = objLead2.Id, Amount__c = 1200, Product__c = pbEntry.Product2Id, Payment_Status__c = 'Payment Made', Email__c='testlead12@test.com', Transaction_Date__c = Date.today().addDays(-2));
        Tenure__c objTenure = new Tenure__c();
        objTenure.Interest_Rate__c = 0.00;
        objTenure.Loan_Type__c = 'Propelld';
        objTenure.Subvention_rate__c = 8.6;
        objTenure.Tenure__c = '8';
        objTenure.IsActive__c = true;
        objTenure.Program__c = objLead2.Program__c;
        objTenure.Product__c = pbEntry2.Product2Id;
        insert objTenure;
        System.debug('objTenure.Program__c-->' +  objLead2.Program__r.Name + ' ' + pbEntry2.Product2.Name + ' '+ JSON.serialize(objTenure));
    }

    @isTest
    static void testBatchWithMockCallout() {
        // 1. Register the mock HTTP response
        Test.setMock(HttpCalloutMock.class, new CurrencyApiMock());

        // 2. Run the batch
        Test.startTest();
        Database.executeBatch(new CurrencyRateBatch(), 1);
        Test.stopTest();

        // 3. Assert a record was created
        List<Currency_Exchange_Rate__c> records = [SELECT Exchange_Date__c, USD_to_INR__c, EUR_to_USD__c, EUR_to_INR__c FROM Currency_Exchange_Rate__c];
        System.assertEquals(2, records.size(), 'Two exchange rate records should be inserted');

        Currency_Exchange_Rate__c rec = records[0];
        System.assertEquals(DateTime.now().addDays(-1).date(), rec.Exchange_Date__c, 'Exchange date should match the API response date');
        System.assertEquals(1.095158, rec.EUR_to_USD__c.setScale(6), 'EUR to USD rate should match the API response');
        System.assertEquals(94.412961, rec.EUR_to_INR__c.setScale(6), 'EUR to INR rate should match the API response');
        System.assertEquals((94.412961 / 1.095158).setScale(6), rec.USD_to_INR__c, 'USD to INR rate should be calculated correctly');
    }

    @isTest
    static void testBatchWithMockCallout2() {
        insert new Currency_Exchange_Rate__c(
            Exchange_Date__c = Date.today().addDays(-2),
            USD_to_INR__c = (94.412961 / 1.095158).setScale(6),
            EUR_to_USD__c = 1.095158,
            EUR_to_INR__c = 94.412961
        );
        // 1. Register the mock HTTP response
        Test.setMock(HttpCalloutMock.class, new CurrencyApiMock());

        // 2. Run the batch
        Test.startTest();
        Database.executeBatch(new CurrencyRateBatch(), 1);
        Test.stopTest();

        // 3. Assert a record was created
        List<Currency_Exchange_Rate__c> records = [SELECT Exchange_Date__c, USD_to_INR__c, EUR_to_USD__c, EUR_to_INR__c FROM Currency_Exchange_Rate__c];

        Currency_Exchange_Rate__c rec = records[0];
        System.assertEquals(1.095158, rec.EUR_to_USD__c.setScale(6), 'EUR to USD rate should match the API response');
        System.assertEquals(94.412961, rec.EUR_to_INR__c.setScale(6), 'EUR to INR rate should match the API response');
        System.assertEquals((94.412961 / 1.095158).setScale(6), rec.USD_to_INR__c, 'USD to INR rate should be calculated correctly');
    }

    // Custom HTTP Callout Mock
    class CurrencyApiMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{' +
                '"success": true,' +
                '"timestamp": 1744243199,' +
                '"historical": true,' +
                '"base": "EUR",' +
                '"date": "'+ DateTime.now().addDays(-1).format('yyyy-MM-dd') +'",' +
                '"rates": {' +
                    '"USD": 1.095158,' +
                    '"INR": 94.412961' +
                '}' +
            '}');
            return res;
        }
    }
}