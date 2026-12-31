trigger TicketTrigger on Support_Ticket__c (before update, after update) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        TicketTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        TicketTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    }
}
