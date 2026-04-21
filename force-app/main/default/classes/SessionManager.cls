/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 02-12-2025
 * @last modified by  : @BK
**/
public without sharing class SessionManager {

    private Cache.OrgPartition objCache;
    String partitionName = 'local.Application';

    private Boolean isTenant = false;
    private String tenantCookieName = 'JSESSIONID';
    private String tenantCachePrefix = '';
    private Integer tenantTimeout;

    public SessionManager() {
        objCache = Cache.Org.getPartition(partitionName);
        initTenant();
    }

    // ==================================================
    // INIT TENANT LOGIC (ENVIRONMENT BASED)
    // ==================================================
    private void initTenant() {

        tenantTimeout = Integer.valueOf(Label.SessionTimeLimit);

        // ---------- CHECK IF PRODUCTION ----------
        String env = Label.Environment;

        if (!Test.isRunningTest()) {
            // ************ MULTI-TENANT ACTIVE (PRODUCTION ONLY) ************
            School__c school = SchoolUtility.getSchoolDetails(null);

            if (school != null) {
                isTenant = true;
                String prefix = school.Session_Prefix__c;
                if (String.isBlank(prefix)) {
                    prefix = school.Name.replace(' ', '0');
                }
                tenantCookieName = prefix + '_SESSIONID';
                tenantCachePrefix = prefix;
            } else {
                // Fallback to default session cookie
                isTenant = false;
                tenantCookieName = 'JSESSIONID';
                tenantCachePrefix = '';
            }
        }
        else {
            // ************ SANDBOX / DEV / SCRATCH ************
            // USE DEFAULT JSESSIONID (NO MULTITENANCY)
            isTenant = false;
            tenantCookieName = 'JSESSIONID';
            tenantCachePrefix = '';
        }

        System.debug('--- ENVIRONMENT DETAILS ---');
        System.debug('isTenant       = ' + isTenant);
        System.debug('CookieName     = ' + tenantCookieName);
        System.debug('CachePrefix    = ' + tenantCachePrefix);
    }

    // ==================================================
    // TOKEN GENERATION
    // ==================================================
    public String generateRandomString(Integer len) {
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx + 1);
        }

        String key = tenantCachePrefix + randStr;

        if (objCache.contains(key)) {
            randStr = generateRandomString(len);
        }

        return randStr;
    }

    // ==================================================
    // LOGIN
    // ==================================================
    public Boolean loginSuccessFull(String recordId, String objectType, Map<String,String> mapOfUrlParams) {
        try {
            // Delete existing cookie/cache
            Cookie existing = ApexPages.currentPage().getCookies().get(tenantCookieName);
            if (existing != null) {
                String oldToken = existing.getValue();
                if (String.isNotBlank(oldToken) && objCache.contains(tenantCachePrefix + oldToken)) {
                    objCache.remove(tenantCachePrefix + oldToken);
                }
            }

            // Create new token
            String token = generateRandomString(45);

            SessionUser su = new SessionUser();
            su.startTime = System.now();
            su.recordId = recordId;
            su.objType = objectType;
            su.mapOfParameters = mapOfUrlParams;
            su.ipAddress = ApexPages.currentPage().getHeaders().get('X-Salesforce-SIP');
            su.userAgent = ApexPages.currentPage().getHeaders().get('USER-AGENT');
            su.timeLimit = tenantTimeout;

            objCache.put(tenantCachePrefix + token, su);

            // Create cookie
            Cookie cookie = new Cookie(tenantCookieName, token, null, tenantTimeout * 60, true, 'None');
            ApexPages.currentPage().setCookies(new Cookie[]{cookie});

        } catch (Exception e) {
            System.debug('SessionManager Error: ' + e.getMessage());
            System.debug('error Line No :==>'+ e.getLineNumber());
            return false;
        }
        return true;
    }

    // ==================================================
    // SESSION CHECK
    // ==================================================
    public SessionUser isSessionAvailable() {

        SessionUser su = new SessionUser();
        su.isVerified = false;

        try {
            Cookie cookie = ApexPages.currentPage().getCookies().get(tenantCookieName);
            if (cookie == null) {
                clearSession(null, null);
                return su;
            }

            String token = cookie.getValue();
            String key = tenantCachePrefix + token;
            if (!objCache.contains(key)) {
                clearSession(cookie, token);
                return su;
            }

            su = (SessionUser) objCache.get(key);

            if (su.startTime.addMinutes(su.timeLimit) <= System.now() ||
                su.userAgent != ApexPages.currentPage().getHeaders().get('USER-AGENT')) {
                clearSession(cookie, token);
                return su;
            }

            su.isVerified = true;

        } catch (Exception ex) {
            System.debug('isSessionAvailable Error: ' + ex.getMessage());
        }

        return su;
    }

    // ==================================================
    // CLEAR SESSION
    // ==================================================
    public void clearSession(Cookie cookie, String token) {
        if (String.isNotBlank(token)) {
            objCache.remove(tenantCachePrefix + token);
        }

        Cookie expired = new Cookie(tenantCookieName, null, null, 0, true, 'None');
        ApexPages.currentPage().setCookies(new Cookie[]{expired});
    }

    // ==================================================
    // UPDATE SESSION
    // ==================================================
    public void updateSessionData(Map<String,String> mapOfParameters) {
        Cookie cookie = ApexPages.currentPage().getCookies().get(tenantCookieName);
        if (cookie != null) {
            String key = tenantCachePrefix + cookie.getValue();
            if (objCache.contains(key)) {
                SessionUser su = (SessionUser) objCache.get(key);
                su.mapOfParameters = mapOfParameters;
                objCache.put(key, su);
            }
        }
    }

    // ==================================================
    // GET SESSION DATA
    // ==================================================
    public Map<String,String> getSessionData() {
        Cookie cookie = ApexPages.currentPage().getCookies().get(tenantCookieName);
        if (cookie != null) {
            String key = tenantCachePrefix + cookie.getValue();
            if (objCache.contains(key)) {
                SessionUser su = (SessionUser) objCache.get(key);
                return su.mapOfParameters != null ? su.mapOfParameters : new Map<String,String>();
            }
        }
        return new Map<String,String>();
    }
}