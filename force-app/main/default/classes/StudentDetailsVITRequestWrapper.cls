/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 05-02-2025
 * @last modified by  : Hrithik Gupta
**/
public class StudentDetailsVITRequestWrapper{
	public cls_student_data student_data;
	public cls_gateway_response_payload gateway_response_payload;
    
	public class cls_student_data {
		public String name;	//TTEST SDC
		public String email;	//ttest.sdc@gmail.com
		public Decimal amount;	//12000.0
		public String gender;	//Male
		public Decimal promotion;	//10.0
		public String fee_category;	//course_fee
		public String order_number;	//E196349292
		public String payment_type;	//Semester Payment
		public String program_name;	//DEG - VIT Master of Computer Application India
		public String date_of_birth;	//1989-08-09
		public String contact_number;	//7276653421
		public String admission_session;	//DEC-24
		public String application_number;	//3948860
	}

	public class cls_gateway_response_payload {
		public String id;	//pay_OJSXq632277777
		public Decimal amount;	//12000
		public String entity;	//payment
		public String method;	//netbanking
		public String status;	//captured
		public String currencyCode;	//INR
		public String order_id;	//order_OJSXUAsPJHNQun4
		public String transaction_timestamp;	//2022-01-19T06: 	//06:31:06.000Z
		public String description;
	}

	public static StudentDetailsVITRequestWrapper parse(String json){
		return (StudentDetailsVITRequestWrapper) System.JSON.deserialize(json, StudentDetailsVITRequestWrapper.class);
	}
	
}