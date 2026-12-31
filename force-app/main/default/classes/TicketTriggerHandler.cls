public with sharing class TicketTriggerHandler {

    private static Set<Id> escalatedIds = new Set<Id>();

    private static Boolean isEnabled() {
        Trigger_Setting__mdt s = Trigger_Setting__mdt.getInstance('Ticket_Trigger');
        return s == null || s.Is_Active__c == true;
    }

    private static String slaMode() {
        Trigger_Setting__mdt s = Trigger_Setting__mdt.getInstance('Ticket_Trigger');
        return (s == null || String.isBlank(s.SLA_Mode__c)) ? 'CALENDAR' : s.SLA_Mode__c;
    }

    public static void beforeUpdate(List<Support_Ticket__c> newList, Map<Id, Support_Ticket__c> oldMap) {
        if (!isEnabled()) { return; }
        SlaCalculator calc = SlaCalculatorFactory.getCalculator(slaMode());
        for (Support_Ticket__c t : newList) {
            Support_Ticket__c oldT = oldMap.get(t.Id);

            if (t.Priority__c != oldT.Priority__c
                && t.Status__c != 'Resolved' && t.Status__c != 'Closed') {
                t.SLA_Deadline__c = calc.calculateDeadline(System.now(), t.Priority__c);
            }

            if (t.Status__c == 'Escalated' && oldT.Status__c != 'Escalated') {
                if (oldT.Status__c == 'Resolved' || oldT.Status__c == 'Closed') {
                    t.addError('Resolved or Closed tickets cannot be escalated.');
                } else {
                    t.Is_Escalated__c = true;
                }
            }
        }
    }

    public static void afterUpdate(List<Support_Ticket__c> newList, Map<Id, Support_Ticket__c> oldMap) {
        if (!isEnabled()) { return; }
        List<Escalation_Log__c> logs = new List<Escalation_Log__c>();
        for (Support_Ticket__c t : newList) {
            Support_Ticket__c oldT = oldMap.get(t.Id);
            if (t.Status__c == 'Escalated' && oldT.Status__c != 'Escalated'
                && !escalatedIds.contains(t.Id)) {
                escalatedIds.add(t.Id);
                Escalation_Log__c log = new Escalation_Log__c();
                log.Support_Ticket__c = t.Id;
                log.Reason__c = t.Is_Overdue__c ? 'SLA Breached' : 'Manual Escalation';
                logs.add(log);
            }
        }
        if (!logs.isEmpty()) {
            insert logs;
        }
    }
}
