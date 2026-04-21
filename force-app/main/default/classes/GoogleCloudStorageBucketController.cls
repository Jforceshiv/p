/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 11-25-2025
 * @last modified by  : Hrithik Gupta
**/
public without sharing class GoogleCloudStorageBucketController {
    private static String createStringMultipartForm( String fileName,String base64Body, string contentType) {
		return '--foo_bar_baz\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n {\r\n"name": "' +
			fileName +
			'"\r\n}\r\n\r\n--foo_bar_baz\r\nContent-Transfer-Encoding: base64\r\nContent-Type: '+contentType+'\r\n\r\n' +
			base64Body +
			'\r\n--foo_bar_baz--';
	}
      
    private static HttpResponse sendUploadRequest(String fileName, String body) {
          	String namedCredential = label.GCS_Named_Credential; // Your Named Credential
          	String bucketName= label.GCS_bucket;
          	Http http = new Http();
          	HttpRequest request = new HttpRequest();
          	request.setEndpoint(
          	  'callout:' +  namedCredential+ '/upload/storage/v1/b/' + bucketName + '/o?uploadType=multipart&name=' +
          	  fileName
          	);
          	request.setHeader(
          	  'Content-Type',
          	  'multipart/related; boundary=foo_bar_baz'
          	);
          	request.setHeader('Content-Length', Blob.valueOf(body).size() + '');
          	request.setMethod('POST');
			request.setTimeout(10000);
          	request.setBody(body);
      
          	return http.send(request);
        }
      
    @AuraEnabled
    public static String upload(FileUploadWrapper fileUpload) {
		try {
			System.debug('fileUpload --->'+fileUpload);
			// Set document URL 
			String documentUrl = String.isNotBlank(fileUpload.documentBaseURL) ? fileUpload.documentBaseURL + '/': label.GCS_Bucket_Public_URL;
			String folderName = String.isNotBlank(fileUpload.folderName) ? fileUpload.folderName + '/' : '';
			String referenceNumber = String.isNotBlank(fileUpload.referenceNumber) ? fileUpload.referenceNumber + '/' : '';
			string extesion = (fileUpload.title.substringAfterLast('.')).toLowerCase();
			String contentType = extesion == 'pdf' ? 'application/pdf' : 'image/png';
			String generatedFileName = folderName + referenceNumber + generateFileName(fileUpload.title, extesion); //
			String body = createStringMultipartForm(generatedFileName, EncodingUtil.base64Encode(fileUpload.versionData), contentType);
			HttpResponse response = sendUploadRequest(generatedFileName, body);
			System.debug('Response --->'+response);
			system.debug(response);
			system.debug(response.getBody());
			if(response.getStatusCode() == 200) {
				// return 'OK';
				Map<String, Object> mapOfresponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
				return documentUrl + (string)mapOfresponse.get('name');
			}
			return 'NOT OK';
		} catch (Exception e) {
			system.debug(e.getMessage() + ' --- ' + e.getLineNumber());
			return 'NOT OK';
		}
    }

	public static string generateFileName(string fileName, String extesion){
		DateTime dt = DateTime.now();
		String strTodayKey = dt.format('yy') + dt.format('dd') +dt.format('MM');
		return strTodayKey + String.valueOf(System.now().millisecond()) + String.valueOf((Integer)Math.floor(1000 + Math.random()*9000)) + '.' + extesion;
	}
}