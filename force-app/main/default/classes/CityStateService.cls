/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 02-03-2026
 * @last modified by  : Hrithik Gupta
**/
public without sharing class CityStateService {

    public static Map<String, String> mapOfAllCityState {get; private set;}

    @InvocableMethod(label='Get State by City' description='Get State by City Name')
    public static List<String> getStateByCityInvocable(List<String> cityNames) {
        List<String> states = new List<String>();
        for (String cityName : cityNames) {
            if (String.isBlank(cityName)) continue;
            String city = cityName.toLowerCase().trim();
            states.add(getStateByCity(city));
        }
        return states;
    }

    public static String getStateByCity(String cityName) {
        if (String.isBlank(cityName)) return null;
        
        // Suppose the map is loaded from Static Resource JSON
        Map<String, String> cityStateMap = getAllCityStateMap();
        String city = cityName.toLowerCase().trim();
        System.debug('City State Map: ' + cityStateMap);
        return cityStateMap.containsKey(city) ? cityStateMap.get(city) : null;
    }

    // Loads all city–state pairs from static resource JSON
    public static Map<String, String> getAllCityStateMap() {
        try {
            StaticResource sr = [ SELECT Body FROM StaticResource WHERE Name = 'CityStateMapping' LIMIT 1];
            // System.debug('Static Resource Body: ' + sr.Body.toString());
            Map<String, String> cityStateMap = (Map<String, String>)JSON.deserialize(sr.Body.toString(),Map<String, String>.class); 
            // System.debug('City State Map: ' + cityStateMap);
            return cityStateMap;
        } catch (Exception ex) {
            System.debug('Error loading CityStateMap: ' + ex.getMessage());
            return new Map<String, String>();
        }
    }

    public static Map<String, String> getMapOfAllCityState() {
        if (mapOfAllCityState == null) {
            mapOfAllCityState = getAllCityStateMap();
        }
        return mapOfAllCityState;
    }

}