public with sharing class TicketStats {

    public static Map<String, Integer> openTicketsByPriority() {
        List<String> openStatuses = new List<String>{'New', 'In Progress', 'Escalated'};
        Map<String, Integer> result = new Map<String, Integer>();
        for (AggregateResult ar : [SELECT Priority__c pr, COUNT(Id) cnt
                                   FROM Support_Ticket__c
                                   WHERE Status__c IN :openStatuses
                                   GROUP BY Priority__c]) {
            result.put((String) ar.get('pr'), (Integer) ar.get('cnt'));
        }
        return result;
    }

    public static List<Support_Ticket__c> overdueTicketsWithAccount() {
        Datetime nowTime = System.now();
        return [SELECT Id, Name, Account__r.Name, SLA_Deadline__c
                FROM Support_Ticket__c
                WHERE SLA_Deadline__c < :nowTime
                AND Status__c IN ('New', 'In Progress')
                ORDER BY SLA_Deadline__c
                LIMIT 50];
    }
}
