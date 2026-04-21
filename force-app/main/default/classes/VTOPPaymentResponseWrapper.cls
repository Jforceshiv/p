/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 11-06-2025
 * @last modified by  : @BK
**/
public class VTOPPaymentResponseWrapper {
	public String merchantName;	//VL000000123
	public String clientTransactionId;	//60000
	public String paymentStatus;	//Success
	public String receiptantName;	//arun Kumar
	public String amount;	//1
	public String statusCode; 	//2
	public String transactionId; //2500000203
	public String bankTxnId; //20250408210330000116189139885250037
	public String transactionTimestamp; //2025-04-08 02:17:08.487679
	public String responseMsg; //Success
	public String paymentMode; //UPI
	public String errorCode; //0
	public String gateWayName; //Payu/Paytm

	
	public static VTOPPaymentResponseWrapper parse(String json){
		return (VTOPPaymentResponseWrapper) System.JSON.deserialize(json, VTOPPaymentResponseWrapper.class);
	}

	// Method to parse a list of objects
    public static List<VTOPPaymentResponseWrapper> parseList(String json){
        return (List<VTOPPaymentResponseWrapper>) System.JSON.deserialize(json, List<VTOPPaymentResponseWrapper>.class);
    }
}