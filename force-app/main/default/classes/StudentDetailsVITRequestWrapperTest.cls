/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 02-10-2025
 * @last modified by  : @BK
**/
@isTest
private class StudentDetailsVITRequestWrapperTest {
    @isTest
    static void testParse() {
    String json=    '{'+
    '    "student_data": {'+
    '        "name":"TTEST SDC",'+
    '        "email":"ttest.sdc@gmail.com",'+
    '        "amount":12000.0,'+
    '        "gender":"Male",'+
    '        "promotion":10.0,'+
    '        "fee_category":"course_fee",'+
    '        "order_number":"E196349292",'+
    '        "payment_type":"Semester Payment",'+
    '        "program_name":"DEG - VIT Master of Computer Application India",'+
    '        "date_of_birth":"1989-08-09",'+
    '        "contact_number":"7276653421",'+
    '        "admission_session":"DEC-24",'+
    '        "application_number":"3948860"'+
    '    },'+
    '    "gateway_response_payload": {'+
    '            "id":"pay_OJSXq632277777",'+
    '            "amount": 12000.0,'+
    '            "entity": "payment",'+
    '            "method": "netbanking",'+
    '            "status": "captured",'+
    '            "currencyCode": "INR",'+
    '            "order_id": "order_OJSXUAsPJHNQun4",'+
    '            "description": null'+
    '    }'+
    '}';
    StudentDetailsVITRequestWrapper obj = StudentDetailsVITRequestWrapper.parse(json);
    System.assertEquals(true, obj != null, 'Incorrect Data passed Json Parse Failed');
  }
}