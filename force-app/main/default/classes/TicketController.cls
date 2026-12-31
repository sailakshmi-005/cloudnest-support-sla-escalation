public with sharing class TicketController {

    @AuraEnabled(cacheable=true)
    public static Support_Ticket__c getTicket(Id ticketId) {
        List<Support_Ticket__c> l = [
            SELECT Id, Name, Priority__c, Status__c, SLA_Deadline__c,
                   Hours_Remaining__c, Is_Overdue__c, Is_Escalated__c, Escalation_Count__c
            FROM Support_Ticket__c WHERE Id = :ticketId LIMIT 1];
        return l.isEmpty() ? null : l[0];
    }

    @AuraEnabled
    public static void escalate(Id ticketId) {
        try {
            Support_Ticket__c t = [SELECT Id, Status__c FROM Support_Ticket__c WHERE Id = :ticketId LIMIT 1];
            t.Status__c = 'Escalated';
            update t;
        } catch (Exception e) {
            AuraHandledException ex = new AuraHandledException(e.getMessage());
            ex.setMessage(e.getMessage());
            throw ex;
        }
    }
}
