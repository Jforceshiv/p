/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 09-12-2025
 * @last modified by  : @BK
**/
@RestResource(urlMapping='/download/*')
global without sharing class FileProxyService {

    @HttpGet
    global static void downloadFile() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        // 1. Extract File ID from URL
        String fileId = req.requestURI.substring(req.requestURI.lastIndexOf('/') + 1);

        try {
            // 2. CORRECTED QUERY: Using 'FileType' and 'FileExtension' instead of 'ContentType'
            ContentVersion cv = [SELECT Title, FileExtension, VersionData, FileType
                                 FROM ContentVersion
                                 WHERE Id = :fileId
                                 LIMIT 1];

            // 3. Set Response Headers
            // Get the proper MIME type using a helper method
            String mimeType = getMimeType(cv.FileType);
            res.addHeader('Content-Type', mimeType);
            
            // Forces the browser to download the file with the correct name
            res.addHeader('Content-Disposition', 'attachment; filename="' + cv.Title + '.' + cv.FileExtension + '"');
            
            // 4. Serve the File Blob (Remember the ~4.5MB limit!)
            res.responseBody = cv.VersionData;

        } catch (Exception e) {
            // Log the error and return a 404
            System.debug('File download error: ' + e.getMessage());
            res.statusCode = 404;
            res.responseBody = Blob.valueOf('File not found or access denied. Error: ' + e.getMessage());
        }
    }

    /**
     * Helper function to map Salesforce's FileType (from ContentVersion.FileType) 
     * to a standard MIME type required for HTTP Content-Type header.
     */
    private static String getMimeType(String fileType) {
        String mimeType = 'application/octet-stream'; // Default for unknown/raw data
        
        // Use a Map for efficiency instead of multiple if/else statements
        Map<String, String> mimeTypeMap = new Map<String, String>{
            // --- Documents and Text ---
            'pdf'    => 'application/pdf',
            'txt'    => 'text/plain',
            'html'   => 'text/html',
            'csv'    => 'text/csv',
            
            // --- Microsoft Office ---
            // Word
            'docx'   => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            'doc'    => 'application/msword',
            // Excel
            'xlsx'   => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            'xls'    => 'application/vnd.ms-excel',
            // PowerPoint
            'pptx'   => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
            'ppt'    => 'application/vnd.ms-powerpoint',

            // --- Images ---
            'png'    => 'image/png',
            'jpg'    => 'image/jpeg',
            'jpeg'   => 'image/jpeg',
            'gif'    => 'image/gif',
            'webp'   => 'image/webp',
            'svg'    => 'image/svg+xml',
            'ico'    => 'image/x-icon',
            
            // --- Archives and Compression ---
            'zip'    => 'application/zip',
            'rar'    => 'application/vnd.rar',
            'tar'    => 'application/x-tar',
            
            // --- Audio and Video ---
            'mp3'    => 'audio/mpeg',
            'wav'    => 'audio/wav',
            'mp4'    => 'video/mp4',
            'avi'    => 'video/x-msvideo',
            'mov'    => 'video/quicktime'
        };

        // Convert fileType to lowercase and check the map
        String type = fileType.toLowerCase();

        if (mimeTypeMap.containsKey(type)) {
            mimeType = mimeTypeMap.get(type);
        }

        return mimeType;
    }
}