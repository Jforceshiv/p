/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 27-10-2025
 * @last modified by  : @BK
**/
public without sharing class CaseRouter {
    
    public static Set<Id> routeCases(List<Case> newList, Map<Id, Case> oldMap) {
        Set<Id> routedCases = new Set<Id>();
        try {
            Set<String> queueNames = new Set<String>();
            Map<Id, String> queueIdToName = new Map<Id, String>();
            Map<String, CaseRoutingConfig__c> configsByQueueName = new Map<String, CaseRoutingConfig__c>();

            for(Case c : newList){
                if(c.OwnerId != null && String.valueOf(c.OwnerId).startsWith('00G')){
                    queueIdToName.put(c.OwnerId, null); // fetch names later
                }
            }
            if(queueIdToName.isEmpty()) return routedCases;

            // Query the QueueSobject to get queue Names
            for(Group g : [SELECT Id, Name FROM Group WHERE Id IN :queueIdToName.keySet()]){
                queueIdToName.put(g.Id, g.Name);
                queueNames.add(g.Name);
            }

            Map<Id, CaseRoutingConfig__c> configsByIds = new Map<Id, CaseRoutingConfig__c>(
                [SELECT Id, Queue__c, Assignment_Type__c, Active__c
                FROM CaseRoutingConfig__c
                WHERE Queue__c IN :queueNames AND Active__c = true]
            );
            if(configsByIds.isEmpty()) return routedCases;
            for (CaseRoutingConfig__c cfg : configsByIds.values()) {
                if (cfg.Queue__c != null) configsByQueueName.put(cfg.Queue__c, cfg);
            }

            Map<Id, List<CaseRoutingUser__c>> configUsers = new Map<Id, List<CaseRoutingUser__c>>();
            for(CaseRoutingUser__c cru : [
                SELECT Id, User__c, WeekOff_Day__c, IsActive__c, Routing_Config__c 
                FROM CaseRoutingUser__c 
                WHERE Routing_Config__c IN :configsByIds.keySet() AND IsActive__c = true
            ]){
                if(!configUsers.containsKey(cru.Routing_Config__c)){
                    configUsers.put(cru.Routing_Config__c, new List<CaseRoutingUser__c>());
                }
                configUsers.get(cru.Routing_Config__c).add(cru);
            }
            
            String today = DateTime.now().format('EEEE'); 
            
            for(Case c : newList){
                Case oldC = (oldMap != null && oldMap.containsKey(c.Id)) ? oldMap.get(c.Id) : null;
                String qName = queueIdToName.get(c.OwnerId);
                if(qName == null) continue;

                CaseRoutingConfig__c cfg = configsByQueueName.get(qName);
                if(cfg == null) continue;
                
                // --- RE-QUEUED CASE ---
                if(oldC != null && oldC.OwnerId != c.OwnerId && String.valueOf(c.OwnerId).startsWith('00G') 
                && c.Original_Case_Owner__c != null){
                    c.OwnerId = c.Original_Case_Owner__c;
                    continue;
                }

                // --- INITIAL ASSIGNMENT ---
                if(c.Original_Case_Owner__c == null){
                    List<CaseRoutingUser__c> users = configUsers.get(cfg.Id);
                    if(users == null || users.isEmpty()) continue;

                    // filter out week offs
                    List<CaseRoutingUser__c> eligible = new List<CaseRoutingUser__c>();
                    for(CaseRoutingUser__c u : users){
                        if(u.WeekOff_Day__c == null || !u.WeekOff_Day__c.contains(today)){
                            eligible.add(u);
                        }
                    }
                    if(eligible.isEmpty()) continue;

                    // --- ROUND ROBIN BASED ON TODAY'S LOAD ---
                    if(cfg.Assignment_Type__c == 'Round Robin'){
                        // build set of userIds from eligible list
                        Set<Id> eligibleUserIds = new Set<Id>();
                        for (CaseRoutingUser__c u : eligible) eligibleUserIds.add(u.User__c);

                        // aggregate counts per user
                        Map<Id, Integer> userCaseCount = new Map<Id,Integer>();
                        for (AggregateResult ar : [
                            SELECT OwnerId ownerId, COUNT(Id) cnt
                            FROM Case
                            WHERE CreatedDate = TODAY
                            AND OwnerId IN :eligibleUserIds
                            GROUP BY OwnerId
                        ]) {
                            userCaseCount.put((Id)ar.get('ownerId'), (Integer)ar.get('cnt'));
                        }

                        // select user with min count
                        CaseRoutingUser__c selected = null;
                        Integer minCount = 2147483647; // Integer.MAX_VALUE not available in Apex
                        for (CaseRoutingUser__c u : eligible) {
                            Integer count = userCaseCount.containsKey(u.User__c) ? userCaseCount.get(u.User__c) : 0;
                            if (count < minCount) {
                                minCount = count;
                                selected = u;
                            }
                        }
                        if (selected != null) {
                            c.OwnerId = selected.User__c;
                            c.Original_Case_Owner__c = selected.User__c;
                            routedCases.add(c.Id);
                        }
                    } else {
                        // fallback to random
                        Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), eligible.size());
                        CaseRoutingUser__c selected = eligible[idx];
                        c.OwnerId = selected.User__c;
                        c.Original_Case_Owner__c = selected.User__c;
                        routedCases.add(c.Id);
                    }
                }
            }
        } catch (Exception error) {
            System.debug('Error in CaseRouter.routeCases: ' + error.getMessage());
            System.debug('Error line number: ' + error.getLineNumber());
        }
        
        return routedCases;
    }
    
    public static void addCaseTeamMembers(List<Case> newList, Map<Id, Case> oldMap, Set<Id> routedCases) {
        if(routedCases.isEmpty()) return; 
        
        List<CaseTeamRole> roles = [SELECT Id FROM CaseTeamRole WHERE Name = 'Editor' LIMIT 1];
        if(roles.isEmpty()) return;
        
        Id editorRoleId = roles[0].Id;
        List<CaseTeamMember> teamToInsert = new List<CaseTeamMember>();
        
        for(Case c : newList){
            if(routedCases.contains(c.Id)){
                if(c.Original_Case_Owner__c != null){
                    teamToInsert.add(new CaseTeamMember(
                        ParentId   = c.Id,
                        MemberId   = c.Original_Case_Owner__c,
                        TeamRoleId = editorRoleId
                    ));
                }
            }
        }
        
        if(!teamToInsert.isEmpty()){
            insert teamToInsert;
        }
    }
}