/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 08-04-2025
 * @last modified by  : @BK
**/
@isTest
private class VTOPPaymentResponseWrapperTest {

    @isTest
    static void testParse() {
		String json=		'{'+
		'    "bankTxnId": "32423423423",'+
		'    "merchantName":"VL000000123",'+
		'    "clientTransactionId": "60000",'+
		'    "transactionId": "VL000002456",'+
		'    "paymentStatus": "Success",'+
		'    "receiptName": "arun Kumar",'+
		'    "transactionTimestamp": "2025-04-08 02:17:08.487679",'+
		'    "amount": "1"'+
		'}';
        VTOPPaymentResponseWrapper obj = VTOPPaymentResponseWrapper.parse(json);
		System.assertEquals(true, String.isNotBlank(obj.merchantName), 'Merchant Name is not present');
	}
}