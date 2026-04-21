/**
 * @description       : 
 * @author            : Hrithik Gupta
 * @group             : 
 * @last modified on  : 08-29-2024
 * @last modified by  : Hrithik Gupta
**/
public with sharing class CalculateLeadRoutingPercentageHandler {
   
    /**
    * @description Calculate Lead Routing Percentage is not more than 100
    * @author Hrithik Gupta | 08-29-2024 
    * @param lstLeadRouting 
    * @return boolean 
    **/
    @InvocableMethod(label='Calculate Lead Routing Percentage')
    public static List<Response> calculateLeadRoutingPercentage(List<Request> lstRequest){

        List<Response> lstResponse = new List<Response>();
        for (Request request : lstRequest) {
            Response response = new Response();
            Decimal sum = 0 ;
            List<Lead_Routing__c> lstLeadRouting = request.lstLeadRouting;
            if (lstLeadRouting.size() > 0) {
                for (Lead_Routing__c leadRouting : lstLeadRouting) {
                    sum += leadRouting.Percentage__c;
                    System.debug('Sum --> '+sum);
                }
            }
            
            response.result = sum <=  100 ? true : false ;
            lstResponse.add(response);
        }

        return lstResponse;
    }

    public class Request{
        @InvocableVariable(required=true)
        public List<Lead_Routing__c> lstLeadRouting;
    }

    public class Response{
        @InvocableVariable
        public boolean result;
    }
}