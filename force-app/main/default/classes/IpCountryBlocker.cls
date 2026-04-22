/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 24-06-2025
 * @last modified by  : @BK
**/
public class IpCountryBlocker {
    // Allow ONLY these countries
    private static final Set<String> ALLOWED_COUNTRIES = new Set<String>{ 'IN', 'BD', 'LK', 'NP' };
    private static final String API_ENDPOINT = 'https://api.ipinfo.io/lite';

    public static Boolean isBlockedUser() {
        String ip = getClientIp();
        if (ip == null) { return false; }

        String country = getCountryFromIp(ip);
        if (country == null) { return false; }

        return !ALLOWED_COUNTRIES.contains(country);
    }

    public static String getBlockedMessage() {
        String ip = getClientIp();
        String country = getCountryFromIp(ip);
        return 'Access from your country' + (country != null ? ' (' + country + ')' : '') + ' is not allowed.';
    }

    private static String getClientIp() {
        Map<String, String> headers = ApexPages.currentPage().getHeaders();

        if (headers.containsKey('X-Salesforce-SIP')) {
            return headers.get('X-Salesforce-SIP');
        } else if (headers.containsKey('X-Forwarded-For')) {
            return headers.get('X-Forwarded-For').split(',')[0];
        } else {
            return headers.get('REMOTE_ADDR');
        }
    }

    private static String getCountryFromIp(String ip) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(API_ENDPOINT + '/' + ip + '?token=' + System.Label.IPinfo_Token);
            req.setMethod('GET');
            req.setTimeout(5000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                System.debug('IP Country Lookup Response: ' + res.getBody());
                Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) data.get('country_code');
            }
        } catch (Exception ex) {
            System.debug('IP Country Lookup Failed: ' + ex.getMessage());
        }
        return null;
    }
}