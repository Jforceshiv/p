/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 07-14-2025
 * @last modified by  : Suyog Deshmukh
**/
public class VTOPWebhookRequestWrapper {
    // Mandatory Fields
    public String transactionId;           // Unique VITOL payment transaction ID
    public String gateWayTranctionId;      // Transaction ID provided by the payment gateway
    public String gateWayName;             // Name of the payment gateway (Paytm/PayU)
    public Long transationDateTime;        // Transaction Date and time in milliseconds
    public Integer clientStatus;           // Transaction status (0 = Failed, 1 = Success)
    public String message;                 // Transaction status message
    public String responseMsg;             // Detailed payment response message
    public String paymentMode;             // Payment method (UPI, DC (Debit Card), etc.)
    public String responseCode;            // Gateway-specific response code
    public String applicationConfirmationNumber;       // Application number provided by Emeritus
    public Decimal paymentAmount;          // Transaction amount (in INR)
    public Integer feeType;                // Fee type (1 = Semester Fee, 2 = Annual Fee)
    public Integer feePercentage;          // Discount/Scholarship percentage (0 = No discount)
    
    // Optional Fields
    public String programme;               // Program code (MBA, MCA, MSC, etc.)
    public String receiptantName;          // Applicant's full name
    public String emailId;                 // Applicant's email
    public String admissionYear;          // Admission year
    
    /**
     * Parse JSON string into VTOPWebhookRequestWrapper object
     * @param jsonString JSON payload from webhook
     * @return Parsed VTOPWebhookRequestWrapper object
     */
    public static VTOPWebhookRequestWrapper parse(String jsonString) {
        return (VTOPWebhookRequestWrapper) System.JSON.deserialize(jsonString, VTOPWebhookRequestWrapper.class);
    }
}