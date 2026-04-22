/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 19-02-2026
 * @last modified by  : @BK
**/
public class PaymentDetailWrapper {
    public String postPaymentPage {get;set;}
    public String udf1 {get;set;}
    public String udf2 {get;set;}
    public String udf3 {get;set;}
    public Decimal depositAmount {get;set;} 
    public String redirectPaymentPage {get;set;}
    public String apiKeyName {get;set;}
    public String transactionId {get;set;}
    public String opportunityId {get;set;}
    public String modeOfPayment {get;set;}
    public String merchantId {get;set;}
    public String bankTXNId {get;set;}
    public String status {get;set;}
    public String responseDescription {get;set;}
    public String responseCode {get;set;}
    public String detailedGatewayResponse {get;set;}
    public String currencyCode {get;set;}
    public Decimal feeChrages {get;set;}
    public Decimal tax {get;set;}
    public DateTime transactionDateTime {get;set;}
    public String paymentGateway {get;set;}
    public String cardholderName {get;set;}
    public String cardLast4Digits {get;set;}
    public String cardType {get;set;}
    public String cardNetwork {get;set;}
    public String cardSubType {get;set;}
    public String cardIssuerCode {get;set;}
    public Boolean isInternationalCard {get;set;}
    public Boolean isEMIApplied {get;set;}
    public String emiIssuerBank {get;set;}
    public Decimal emiRate {get;set;}
    public Integer emiTenure {get;set;}

    public PaymentDetailWrapper() {
        this.depositAmount = 0;
        this.currencyCode = 'INR'; //default currency has been defined.
        this.feeChrages = 0;
        this.tax = 0;
        this.isEMIApplied = false;
        this.isInternationalCard = false;
        this.cardholderName = null;
        this.cardLast4Digits = null;
        this.cardType = null;
        this.cardNetwork = null;
        this.cardSubType = null;
        this.cardIssuerCode = null;
        this.emiIssuerBank = null;
        this.emiRate = null;
        this.emiTenure = null;
    }
}