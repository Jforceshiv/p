/**
 * @description       : Batch class to send matrix email report
 * @author            : @BK
 * @last modified on  : 16-12-2025
 * @last modified by  : @BK
**/
public without sharing class MatrixEmailBatch implements Database.Batchable<SObject>, Schedulable {

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new MatrixEmailBatch(), 1);
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Dummy query, as all logic is in finish
        return Database.getQueryLocator([SELECT Id FROM Account LIMIT 1]);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        // No logic needed here; all processing in finish()
    }

    public void finish(Database.BatchableContext bc) {

        /* ---------------------------------------------
        * STEP 1: Query aggregated data
        * --------------------------------------------- */
        List<AggregateResult> results = [
            SELECT Program__c,
                Regional_Sales__c,
                Admission_Status__c,
                Batch__r.Is_Active__c isActive,
                COUNT(Id) recordCount
            FROM Account
            WHERE Batch__c != null
            AND Admission_Status__c != 'Alumni'
            AND IsPersonAccount = true
            AND Program__c != null
            AND Regional_Sales__c != null
            AND Admission_Status__c != null
            AND Batch__r.Send_For_Registration_Report__c = true
            GROUP BY Program__c,
                    Regional_Sales__c,
                    Admission_Status__c,
                    Batch__r.Is_Active__c
        ];

        Map<Id, Program__c> programMap = new Map<Id, Program__c>([
            SELECT Id, Name FROM Program__c
        ]);

        /* ---------------------------------------------
        * STEP 2: Matrix Structure
        * Program → Region → Status → { ANNUAL, CURRENT }
        * --------------------------------------------- */
        Map<String, Map<String, Map<String, Map<String, Integer>>>> matrix =
            new Map<String, Map<String, Map<String, Map<String, Integer>>>>();

        for (AggregateResult ar : results) {

            String programId = (String) ar.get('Program__c');
            String program   = programMap.containsKey(programId)
                            ? programMap.get(programId).Name
                            : 'Unknown Program';

            String region    = (String) ar.get('Regional_Sales__c');
            String status    = (String) ar.get('Admission_Status__c');
            Boolean isActive = (Boolean) ar.get('isActive');
            Integer count    = (Integer) ar.get('recordCount');

            if (!matrix.containsKey(program)) {
                matrix.put(program, new Map<String, Map<String, Map<String, Integer>>>());
            }
            if (!matrix.get(program).containsKey(region)) {
                matrix.get(program).put(region, new Map<String, Map<String, Integer>>());
            }
            if (!matrix.get(program).get(region).containsKey(status)) {
                matrix.get(program).get(region).put(
                    status,
                    new Map<String, Integer>{ 'ANNUAL' => 0, 'CURRENT' => 0 }
                );
            }

            matrix.get(program).get(region).get(status).put(
                'ANNUAL',
                matrix.get(program).get(region).get(status).get('ANNUAL') + count
            );

            if (isActive) {
                matrix.get(program).get(region).get(status).put(
                    'CURRENT',
                    matrix.get(program).get(region).get(status).get('CURRENT') + count
                );
            }
        }

        /* ---------------------------------------------
        * STEP 3: Fixed Status Order
        * --------------------------------------------- */
        List<String> statusList = new List<String>{
            'Application in Progress',
            'Confirmed',
            'Registration Cancelled',
            'Admission Cancelled'
        };

        /* ---------------------------------------------
        * STEP 4: HTML Generation
        * --------------------------------------------- */
        String html = '<html><body>';
        html += '<p>Dear Sir,</p>';
        html += '<p>Please find below the system-generated, program-wise registrations report.</p>';

        html += '<table border="1" cellpadding="6" cellspacing="0" style="border-collapse:collapse;font-family:Arial;">';

        /* Header Row 1 */
        html += '<tr style="background:#f2f2f2;">';
        html += '<th rowspan="2">Program</th>';
        html += '<th rowspan="2">Region</th>';
        for (String status : statusList) {
            html += '<th colspan="2">' + status + '</th>';
        }
        html += '<th colspan="2"><b>Total</b></th>';
        html += '</tr>';

        /* Header Row 2 */
        html += '<tr style="background:#f2f2f2;">';
        for (Integer i = 0; i < statusList.size() + 1; i++) {
            html += '<th>Total (Annual)</th><th>Current Cohort</th>';
        }
        html += '</tr>';

        Map<String, Integer> grandAnnualTotals  = new Map<String, Integer>();
        Map<String, Integer> grandCurrentTotals = new Map<String, Integer>();
        Integer grandAnnual  = 0;
        Integer grandCurrent = 0;

        List<String> programList = new List<String>(matrix.keySet());
        programList.sort();

        /* ---------------------------------------------
        * STEP 5: Data Rows
        * --------------------------------------------- */
        for (String program : programList) {

            Map<String, Map<String, Map<String, Integer>>> regionMap = matrix.get(program);
            List<String> regionList = new List<String>(regionMap.keySet());
            regionList.sort();

            Map<String, Integer> programAnnualStatusTotals  = new Map<String, Integer>();
            Map<String, Integer> programCurrentStatusTotals = new Map<String, Integer>();

            Integer programAnnualTotal  = 0;
            Integer programCurrentTotal = 0;

            Boolean firstRow = true;

            for (String region : regionList) {

                html += '<tr>';

                if (firstRow) {
                    html += '<th rowspan="' + (regionList.size() + 1) + '">' + program + '</th>';
                    firstRow = false;
                }

                html += '<th>' + region + '</th>';

                Integer rowAnnual  = 0;
                Integer rowCurrent = 0;

                for (String status : statusList) {

                    Map<String, Integer> bucket =
                        regionMap.get(region).containsKey(status)
                        ? regionMap.get(region).get(status)
                        : null;

                    Integer annual  = bucket != null ? bucket.get('ANNUAL')  : 0;
                    Integer current = bucket != null ? bucket.get('CURRENT') : 0;

                    html += '<td align="center">' + annual + '</td>';
                    html += '<td align="center">' + current + '</td>';

                    rowAnnual  += annual;
                    rowCurrent += current;

                    programAnnualStatusTotals.put(
                        status,
                        (programAnnualStatusTotals.containsKey(status)
                            ? programAnnualStatusTotals.get(status)
                            : 0) + annual
                    );
                    programCurrentStatusTotals.put(
                        status,
                        (programCurrentStatusTotals.containsKey(status)
                            ? programCurrentStatusTotals.get(status)
                            : 0) + current
                    );

                    grandAnnualTotals.put(
                        status,
                        (grandAnnualTotals.containsKey(status)
                            ? grandAnnualTotals.get(status)
                            : 0) + annual
                    );
                    grandCurrentTotals.put(
                        status,
                        (grandCurrentTotals.containsKey(status)
                            ? grandCurrentTotals.get(status)
                            : 0) + current
                    );
                }

                html += '<td align="center"><b>' + rowAnnual + '</b></td>';
                html += '<td align="center"><b>' + rowCurrent + '</b></td>';
                html += '</tr>';

                programAnnualTotal  += rowAnnual;
                programCurrentTotal += rowCurrent;
                grandAnnual  += rowAnnual;
                grandCurrent += rowCurrent;
            }

            /* Subtotal Row (FIXED) */
            html += '<tr style="background:#eef;"><th>Subtotal</th>';
            for (String status : statusList) {
                html += '<td align="center"><b>' + programAnnualStatusTotals.get(status) + '</b></td>';
                html += '<td align="center"><b>' + programCurrentStatusTotals.get(status) + '</b></td>';
            }
            html += '<td align="center"><b>' + programAnnualTotal + '</b></td>';
            html += '<td align="center"><b>' + programCurrentTotal + '</b></td>';
            html += '</tr>';
        }

        /* Grand Total */
        html += '<tr style="background:#d2e4fc;"><td colspan="2"><b>Grand Total</b></td>';
        for (String status : statusList) {
            html += '<td align="center"><b>' + grandAnnualTotals.get(status) + '</b></td>';
            html += '<td align="center"><b>' + grandCurrentTotals.get(status) + '</b></td>';
        }
        html += '<td align="center"><b>' + grandAnnual + '</b></td>';
        html += '<td align="center"><b>' + grandCurrent + '</b></td>';
        html += '</tr>';

        html += '</table>';
        html += '<p>Thank you.</p>';
        html += '<p>Best regards,<br/>System Admin</p>';
        html += '</body></html>';

        /* ---------------------------------------------
        * STEP 6: Send Email
        * --------------------------------------------- */
        sendEmail(html);
    }


    private void sendEmail(String html) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        String displayName = 'Emeritus Noreply';
        email.setReplyTo('noreply@emeritus.org');
        if(System.Label.Environment == 'Production') {
            email.setCcAddresses(new List<String>{'harshad.kasliwal@emeritus.org'});
            email.setBccAddresses(new List<String>{'balakrishnan.ramalingam@emeritus.org'});
        }
        String[] toAddress = System.Label.Executive_Director_EmailId.split(',');
        email.setToAddresses(toAddress);
        OrgWideEmailAddress owe = [SELECT id,Address,DisplayName FROM OrgWideEmailAddress WHERE DisplayName = :displayName LIMIT 1];
        email.setSubject('India Degree LOB - Program-wise Registration Report | ' + System.now().format('dd MMM yyyy'));
        email.setHtmlBody(html);
        email.setOrgWideEmailAddressId(owe.id);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
        System.debug('Email sent successfully to: ' + email.getToAddresses());
    }

}