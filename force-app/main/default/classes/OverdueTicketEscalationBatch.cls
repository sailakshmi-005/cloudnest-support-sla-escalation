public with sharing class OverdueTicketEscalationBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Datetime nowTime = System.now();
        return Database.getQueryLocator([
            SELECT Id, Status__c
            FROM Support_Ticket__c
            WHERE SLA_Deadline__c < :nowTime
            AND Status__c IN ('New', 'In Progress')
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Support_Ticket__c> scope) {
        for (Support_Ticket__c t : scope) {
            t.Status__c = 'Escalated';
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Overdue ticket escalation batch finished.');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new OverdueTicketEscalationBatch(), 100);
    }
}
