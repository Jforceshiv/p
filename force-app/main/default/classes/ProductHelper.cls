/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 08-11-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class ProductHelper {

    /**
    * @description 
    * @author Suyog Deshmukh | 12-30-2024 
    * @return Set<String> 
    **/
    public static Set<String> getSetOfPaymentMadeStatus() {
        return new Set<String>{'Payment Made', 'Payment Captured', 'Payment Approved'};
    }
    
    /**
    * @description 
    * @author Suyog Deshmukh | 12-30-2024 
    * @return Set<String> 
    **/
    public static Set<String> getSetOfPaymentForApprovedStatus() {
        return new Set<String>{'Payment Made', 'Payment Approved', 'Installment Due'};
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @return Set<String> 
    **/
    public static Set<String> getSetOfPaymentForApprovedStatusForPaymentObject() {
        return new Set<String>{'Payment Made', 'Payment Approved'};
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @return set<String> 
    **/
    public static set<String> getSetOfSchoolWhereInstallmentDueIsAllowed() {
        return new set<String>{'UMASS'};
    }

    /**
    * @description 
    * @author Suyog Deshmukh | 02-05-2025 
    * @return set<String> 
    **/
    public static set<String> getSetOfScholarshipStatusForApprovedStatus() {
        return new Set<String>{'Approved', 'Rejected', 'Withdrawn', 'Not Applied','Rejected by L1','Rejected by L2', 'Not Eligible'};
    }
}