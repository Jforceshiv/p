public class CryptoUtils {

	public CryptoUtils() {}

	public String generateRandomString(Integer length) {
        String charString = '9876543210ZYXWVUTSRQPONMLKJIHGFEDCBAabcdefghijklmnopqrstuvwxyz!@#$&_';
        String randomNew = '';
        while (randomNew.length() < length) {
            Integer changeInt5 = Math.mod(Math.abs(Crypto.getRandomInteger()), charString.length());
            randomNew += charString.substring(changeInt5 , changeInt5 +1);
        }
        randomNew = randomNew.left(4);
        return randomNew;
    }

	public String getSHA256(String value) {
        String hashValue = '';
        try {
            System.debug('value of hash -->'+value);
            Blob targetBlob = Blob.valueOf(value);
            Blob hash = Crypto.generateDigest('SHA-256', targetBlob);
            hashValue = EncodingUtil.convertToHex(hash);
            System.debug('hashValue -->'+hashValue);
        }
        catch (Exception e) {
            System.debug('Error in getSHA256 -->'+e);
        }
        return hashValue;
    }

	public String getLastNChars(String inputString, Integer subStringLength) {
        if ((inputString != null) && (inputString.length() > 0)) {
            Integer length = inputString.length();
            if (length <= subStringLength) {
                return inputString;
            }
            Integer startIndex = length - subStringLength;
            return inputString.substring(startIndex);
        }
        return '';
    }
}