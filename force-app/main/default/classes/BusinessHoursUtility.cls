/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 17-12-2025
 * @last modified by  : @BK
**/
public without sharing class BusinessHoursUtility {
    @InvocableMethod
    public static List<Decimal> getBusinessHoursDiff(List<Inputs> requests) {

        BusinessHours bh = [
            SELECT Id
            FROM BusinessHours
            WHERE Name = 'Support IST Hours'
            LIMIT 1
        ];

        Datetime nowDt = System.now();
        List<Decimal> results = new List<Decimal>();

        for (Inputs req : requests) {

            Datetime startDt = req.createdDate;

            // Normalize ONLY start time
            if (!BusinessHours.isWithin(bh.Id, startDt)) {
                startDt = BusinessHours.nextStartDate(bh.Id, startDt);
            }

            Long diffMs = BusinessHours.diff(
                bh.Id,
                startDt,
                nowDt
            );

            if (diffMs == null || diffMs <= 0) {
                results.add(0);
                continue;
            }

            // Total business minutes
            Integer totalMinutes = (Integer)(diffMs / 60000);

            Integer hours = totalMinutes / 60;
            Integer minutes = Math.mod(totalMinutes, 60);

            // Convert to HH.MM format
            // Example: 24 hours 5 minutes → 24.05
            Decimal displayValue =
                Decimal.valueOf(hours) +
                (Decimal.valueOf(minutes) / 100);

            results.add(displayValue.setScale(2));
        }

        return results;
    }


    public class Inputs {
        @InvocableVariable
        public Datetime createdDate;
    }
}