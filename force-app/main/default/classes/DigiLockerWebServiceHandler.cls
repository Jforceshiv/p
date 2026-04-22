/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 10-29-2025
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class DigiLockerWebServiceHandler {
        public static DigiLockerResponse initializeDigiLocker(DigiLockerRequest request, API_Key__mdt apiKey) {
        HttpRequest httpRequest = new HttpRequest();
        httpRequest.setEndpoint(apiKey.Base_Url__c+'/api/v1/digilocker/initialize');
        httpRequest.setMethod('POST');
        httpRequest.setHeader('Content-Type', 'application/json');
        httpRequest.setHeader('Authorization', 'Bearer ' + apiKey.Token__c);
        
        // Serialize the request object
        String requestBody = JSON.serialize(request, true);
        httpRequest.setBody(requestBody);
        
        Http http = new Http();
        HttpResponse response = http.send(httpRequest);
        system.debug(response.getBody());
        
        if (response.getStatusCode() == 200) {
            DigiLockerResponse digiLockerResponse = (DigiLockerResponse)JSON.deserialize(
                response.getBody(), 
                DigiLockerResponse.class
            );
            return digiLockerResponse;
        } else {
            throw new CalloutException('DigiLocker API call failed: ' + 
                response.getStatusCode() + ' - ' + response.getStatus());
        }
    }

    public static Boolean getStatus(String digiLockerClientId, API_Key__mdt apiKey) {
        HttpRequest httpRequest = new HttpRequest();
        httpRequest.setEndpoint(apiKey.Base_Url__c+'/api/v1/digilocker/status/' + digiLockerClientId);
        httpRequest.setMethod('GET');
        httpRequest.setHeader('Content-Type', 'application/json');
        httpRequest.setHeader('Authorization', 'Bearer ' + apiKey.Token__c);
        
        Http http = new Http();
        HttpResponse response = http.send(httpRequest);
        
        if (response.getStatusCode() == 200) {
            DigiLockerStatusResponse statusResponse = (DigiLockerStatusResponse)JSON.deserialize(
                response.getBody(), 
                DigiLockerStatusResponse.class
            );
            return statusResponse.status_code == 200;
        } else {
            throw new CalloutException('DigiLocker Status API call failed: ' + 
                response.getStatusCode() + ' - ' + response.getStatus());
        }
        
    }

    public static DigiLockerListDocumentsResponse listDocuments(String digiLockerClientId, API_Key__mdt apiKey) {
        HttpRequest httpRequest = new HttpRequest();
        httpRequest.setEndpoint(apiKey.Base_Url__c+'/api/v1/digilocker/list-documents/' + digiLockerClientId);
        httpRequest.setMethod('GET');
        httpRequest.setHeader('Content-Type', 'application/json');
        httpRequest.setHeader('Authorization', 'Bearer ' + apiKey.Token__c);
        
        Http http = new Http();
        HttpResponse response = http.send(httpRequest);
        
        if (response.getStatusCode() == 200) {
            DigiLockerListDocumentsResponse listResponse = (DigiLockerListDocumentsResponse)JSON.deserialize(
                response.getBody(), 
                DigiLockerListDocumentsResponse.class
            );
            return listResponse;
        } else {
            throw new CalloutException('DigiLocker List Documents API call failed: ' + 
                response.getStatusCode() + ' - ' + response.getStatus());
        }
    }

    public static DocumentDataWithMimeTypeWrapper getDocumentFromDigiLocker(String digiLockerClientId, String digiFileId, API_Key__mdt apiKey) {
        try {
            HttpRequest httpRequest = new HttpRequest();
            httpRequest.setEndpoint(apiKey.Base_Url__c + '/api/v1/digilocker/download-document/' + digiLockerClientId + '/' + digiFileId);
            httpRequest.setMethod('GET');
            httpRequest.setHeader('Content-Type', 'application/json');
            httpRequest.setHeader('Authorization', 'Bearer ' + apiKey.Token__c);
            
            Http http = new Http();
            HttpResponse res = http.send(httpRequest);
            
            if(res.getStatusCode() == 200) {
                DigiLockerDocumentResponse responseWrapper = (DigiLockerDocumentResponse)JSON.deserialize(
                    res.getBody(), DigiLockerDocumentResponse.class
                );
                
                if(responseWrapper.success && responseWrapper.data != null) {
                    DocumentDataWithMimeTypeWrapper DocumentDataWithMimeTypeWrapper = new DocumentDataWithMimeTypeWrapper();
                    DocumentDataWithMimeTypeWrapper.mimeType = getMimeType(responseWrapper.data.mime_type);
                    DocumentDataWithMimeTypeWrapper.documentData = downloadDocumentContent(
                        responseWrapper.data.download_url, 
                        responseWrapper.data.mime_type != null && responseWrapper.data.mime_type.containsIgnoreCase('xml'));
                    return DocumentDataWithMimeTypeWrapper;
                }
            }
            
            System.debug('DigiLocker API error: ' + res.getStatusCode() + ' - ' + res.getBody());
            return null;
            
        } catch(Exception e) {
            System.debug('Error in getDownloadUrlFromDigiLocker: ' + e.getMessage());
            return null;
        }
    }
    
    // Helper method to create a request with default values
    public static DigiLockerRequest createInitializeDigiLockerRequest(String fullName, String email, String mobileNumber, String returnUrl, String schoolLogo, Integer expiryTime) {
        DigiLockerRequest request = new DigiLockerRequest();
        request.data = new DigiLockerRequest.Data();
        request.data.prefill_options = new DigiLockerRequest.PrefillOptions();
        
        request.data.prefill_options.full_name = fullName;
        request.data.prefill_options.mobile_number = mobileNumber;
        request.data.prefill_options.user_email = email;
        
        // Set default values
        request.data.expiry_minutes = expiryTime;
        request.data.send_sms = false;
        request.data.send_email = false;
        request.data.verify_phone = false;
        request.data.verify_email = false;
        request.data.signup_flow = false;
        request.data.redirect_url = returnUrl;
        request.data.state = 'test';
        request.data.logo_url = schoolLogo;
        
        return request;
    }

    private static Blob downloadDocumentContent(String downloadUrl, Boolean isXmlFormat) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(downloadUrl);
            req.setMethod('GET');
                
            Http http = new Http();
            HttpResponse res = http.send(req);
                
            if(res.getStatusCode() == 200) {
                if (isXmlFormat) {
                    XmlParser.ExtractedData extractPhtData = XmlParser.parseXmlAttributes(res.getBody());
                    String base64Data = extractPhtData.pht;
                    if (base64Data.contains(',')) {
                        base64Data = base64Data.substringAfter(',');
                    }
                    
                    // Decode base64 string
                    Blob imageBlob = EncodingUtil.base64Decode(base64Data);
                    return imageBlob;
                } else {
                    return res.getBodyAsBlob();
                }
                
            }
                
            System.debug('Download error: ' + res.getStatusCode());
            return null;
            
        } catch(Exception e) {
            System.debug('Error in downloadDocumentContent: ' + e.getMessage());
            return null;
        }
    }

    private static String getMimeType(String mimeType) {
        // return mimeType != null && mimeType.containsIgnoreCase('pdf') ? 'pdf' : mimeType != null && mimeType.containsIgnoreCase('xml') ? 'xml' : null;
        return mimeType != null && mimeType.containsIgnoreCase('pdf') ? 'pdf' : 'png';
    }

}