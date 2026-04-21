/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 07-11-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class GlobalErrorHandler {

    static Error_Catalog__c errorCatalog;
    
    /**
    * @description 
    * @author Hrithik Gupta | 07-11-2025 
    * @param errorName 
    * @param context 
    * @param source 
    * @param recordId 
    * @return String 
    **/
    public static String handleError(String errorName,String context,String source,String recordId) {
        
        String errorMessage = '';
        errorCatalog = getErrorCatalog(errorName);
        if (errorCatalog != null) {
            createErrorLog(errorName,context,source,recordId);
            errorMessage = 'Error ['+errorCatalog.Error_Code__c + ']: '+errorCatalog.Error_Message__c;
        } else {
            System.debug('Error '+errorName+' does not exist in Error Catalog');
            errorMessage = 'Error ['+errorCatalog.Error_Code__c + ']: '+errorCatalog.Error_Message__c;
        }
        return errorMessage;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-11-2025 
    * @param errorName 
    * @return Error_Catalog__c 
    **/
    private static Error_Catalog__c getErrorCatalog(String errorName) {
        if (!String.isBlank(errorName)) {
            try {
                 Error_Catalog__c errorCatalog = [SELECT Id,Error_Category__c,Error_Code__c,Error_Message__c FROM Error_Catalog__c WHERE Error_Name__c = :errorName LIMIT 1];
                 return errorCatalog;
            }catch(Exception e){
                System.debug('Error while fetching error catalog record');
                return handleExceptionWithErrorCatalog(e, 'Error fetching error catalog for: ' + errorName, 'GlobalErrorHandler.getErrorCatalog',null);
            }
        }else {
            System.debug('Error name is blank or null');
            return null;
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-11-2025 
    * @param errorName 
    * @param context 
    * @param source 
    * @param recordId 
    **/
    public static void createErrorLog(String errorName, String context, String source,String recordId) {

        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Error_Name__c = errorName;
        errorLog.Error_Code__c = errorCatalog.Error_Code__c;
        errorLog.Error_Context__c = context;
        errorLog.Error_Source__c = source;
        errorLog.Error_Timestamp__c = System.now();
        errorLog.User_Error_Message__c = errorCatalog.Error_Message__c;
        if (String.isNotBlank(recordId)) {
            String objectName = getObjName(recordId);
            switch on objectName {
                when 'Account' { errorLog.Account__c = recordId; }
                when 'Lead' { errorLog.Lead__c = recordId; }
            }
        }
        try {
            System.debug('Inserting error log: ' + errorLog);
            insert errorLog;
        } catch (Exception e) {
            System.debug('Failed to insert error log: ' + e.getMessage());
        }
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-11-2025 
    * @param e 
    * @param context 
    * @param source 
    * @param recordId 
    * @return String 
    **/
    public static String handleException(Exception e, String context, String source, String recordId) {
        System.debug('Exception occurred: ' + e.getMessage());

        errorCatalog = getErrorCatalog('SYSTEM_EXCEPTION');

        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Error_Name__c = e.getTypeName();
        // errorLog.Error_Message__c = e.getTypeName();
        errorLog.Error__c = e.getMessage();
        errorLog.Error_Context__c = context;
        errorLog.Error_Source__c = source;
        errorLog.Error_Timestamp__c = System.now();
        errorLog.User_Error_Message__c = (errorCatalog != null) ? errorCatalog.Error_Message__c : 'Unknown system error';
        errorLog.Error_Code__c = (errorCatalog != null) ? errorCatalog.Error_Code__c : 'UNKNOWN';
        if (String.isNotBlank(recordId)) {
            String objectName = getObjName(recordId);
            switch on objectName {
                when 'Account' { errorLog.Account__c = recordId; }
                when 'Lead' { errorLog.Lead__c = recordId; }
            }
        }

        try {
            System.debug('Inserting error log: ' + errorLog);
            insert errorLog;
            System.debug('Error log inserted with ID: ' + errorLog.Id);
        } catch (Exception er) {
            System.debug('Failed to insert error log: ' + er.getMessage());
        }
        System.debug('Return ');
        return 'Error [ '+errorLog.Error_Code__c + ']: '+errorLog.User_Error_Message__c;
    }

    /**
    * @description 
    * @author Hrithik Gupta | 07-11-2025 
    * @param e 
    * @param context 
    * @param source 
    * @param recordId 
    * @return Error_Catalog__c 
    **/
    public static Error_Catalog__c handleExceptionWithErrorCatalog(Exception e, String context, String source, String recordId) {
        System.debug('Exception occurred: ' + e.getMessage());

        errorCatalog = getErrorCatalog('SYSTEM_EXCEPTION');

        Error_Log__c errorLog = new Error_Log__c();
        errorLog.Error_Name__c = e.getTypeName();
        errorLog.Error_Message__c = e.getMessage();
        errorLog.Error__c = e.toString();
        errorLog.Error_Context__c = context;
        errorLog.Error_Source__c = source;
        errorLog.Error_Timestamp__c = System.now();
        errorLog.User_Error_Message__c = (errorCatalog != null) ? errorCatalog.Error_Message__c : 'Unknown system error';
        errorLog.Error_Code__c = (errorCatalog != null) ? errorCatalog.Error_Code__c : 'UNKNOWN';
        if (String.isNotBlank(recordId)) {
            String objectName = getObjName(recordId);
            switch on objectName {
                when 'Account' { errorLog.Account__c = recordId; }
                when 'Lead' { errorLog.Lead__c = recordId; }
            }
        }

        try {
            System.debug('Inserting error log: ' + errorLog);
            insert errorLog;
            System.debug('Error log inserted with ID: ' + errorLog.Id);
        } catch (Exception er) {
            System.debug('Failed to insert error log: ' + er.getMessage());
        }
        System.debug('Return ');
        return errorCatalog;
    }

    private static String getObjName(Id recordId) {
        try {
            return recordId!=null ? recordId.getSObjectType().getDescribe().getName() : null;
        } catch (Exception error) {
            System.debug('Get Object Name Error');
            System.debug(error.getMessage());
            return null;
        }
    }


}