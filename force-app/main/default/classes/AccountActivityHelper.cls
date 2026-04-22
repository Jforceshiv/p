/**
 * @description       :
 * @author            : SHIV GUPTA
 * @group             :
 * @last modified on  : 12-18-2025
 * @last modified by  : SHIV GUPTA
 **/
public without sharing class AccountActivityHelper {
    public static Map<String,Object> mapAccountFields(AccountData accountData, String assetId) {
        
        Map<String,Object> mapOfFieldVsAccount = new Map<String,Object>();
        mapOfFieldVsAccount.put('APPLICATIONCONFIRMATIONNUMBER',accountData.applicationConfirmationNumber);
        mapOfFieldVsAccount.put('DEBSTATUS',accountData.debStatus);
        mapOfFieldVsAccount.put('ISDEBVERIFIED', accountData.isDebVerified);
        mapOfFieldVsAccount.put('CANCELLATIONSTATUS', accountData.cancellationStatus);
        mapOfFieldVsAccount.put('ADMISSIONSTATUS', accountData.admissionStatus);
        mapOfFieldVsAccount.put('SCHOLARSHIPAPPROVEDSTATUS', accountData.scholarshipApprovedStatus);
        mapOfFieldVsAccount.put('ADMISSIONPAYMENTSTATUS', accountData.admissionPaymentStatus);
        mapOfFieldVsAccount.put('DOCUMENTSTATUS', accountData.documentStatus);
        mapOfFieldVsAccount.put('REFERENCENUMBER', accountData.referenceNumber);
        mapOfFieldVsAccount.put('last_update_status_date',accountData.lastUpdateStatusDate);
        mapOfFieldVsAccount.put('description_last_updated_date',accountData.descriptionLastUpdatedDate);
        return mapOfFieldVsAccount;
    }
    public class AccountData {
        public String applicationConfirmationNumber;
        public String documentStatus;
        public String admissionPaymentStatus;
        public String scholarshipApprovedStatus;
        public String admissionStatus;
        public String cancellationStatus;
        public Boolean isDebVerified;
        public String debStatus;
        public Date lastUpdateStatusDate;
        public Date descriptionLastUpdatedDate;
        public String referenceNumber;
    }
}