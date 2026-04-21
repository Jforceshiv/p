/**
 * @description       : 
 * @author            : Suyog Deshmukh
 * @group             : 
 * @last modified on  : 09-28-2024
 * @last modified by  : Suyog Deshmukh
**/
public without sharing class InfoGeneratorHandler  {

    // Method to generate full name from First Name and Last Name
    public static String getFullNameForLead(Lead lead) {
        String fullName = '';
        
        // Ensure both first and last names are not null or empty
        if (!String.isEmpty(lead.FirstName)) {
            fullName += lead.FirstName.trim();
        }
        if (!String.isEmpty(lead.LastName)) {
            if (fullName != '') {
                fullName += ' ';
            }
            fullName += lead.LastName.trim();
        }

        return fullName.trim();
    }

    // Method to generate full address from Address fields
    public static String getFullAddressForLead(Lead lead) {
        String fullAddress = '';

        // Concatenate the address fields if they are not null or empty
        if (!String.isEmpty(lead.Street)) {
            fullAddress += lead.Street.replaceAll('\r\n|\n|\r',' ').trim();
        }
        if (!String.isEmpty(lead.City)) {
            fullAddress += ', ' + lead.City.trim();
        }
        if (!String.isEmpty(lead.State)) {
            fullAddress += ', ' + lead.State.trim();
        }
        if (!String.isEmpty(lead.PostalCode)) {
            fullAddress += ' ' + lead.PostalCode.trim();
        }
        if (!String.isEmpty(lead.Country)) {
            fullAddress += ', ' + lead.Country.trim();
        }

        return fullAddress.trim();
    }

    public static Datetime convertDateToDateTime(Date dt) {
        if (dt == null) {
            return null;
        }
        return DateTime.newInstance(dt.year(), dt.month(), dt.day());
    }
}