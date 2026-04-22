/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 10-25-2025
 * @last modified by  : Hrithik Gupta
**/
@isTest
public class CityStateServiceTest { 
    
    @isTest
    static void testGetStateByCityInvocable() {
        List<String> cityNames = new List<String>{'Agra'};
        List<String> states = CityStateService.getStateByCityInvocable(cityNames);
    }
    
    @isTest
    static void testGetStateByCity() {
        String state1 = CityStateService.getStateByCity('Mumbai');
    }
}