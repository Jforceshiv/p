/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 12-09-2025
 * @last modified by  : @BK
**/
global class DocumentUploadHelper {

    webservice static String uploadFile(String filesUploaded){
        try {
            System.debug('uploadFiles --> ');
            
            FileUploadWrapper fileUpload = (FileUploadWrapper) JSON.deserialize(filesUploaded, FileUploadWrapper.class);
            System.debug('fileUpload ---> ' + fileUpload);
            if(!Test.isRunningTest() && Label.Environment == 'Production'){
                return GoogleCloudStorageBucketController.upload(fileUpload);
            }
            return 'www.google.com';
        } catch (Exception e) {
            System.debug(e.getMessage() + '---' + e.getLineNumber());
		    return null;
        }
    }

}