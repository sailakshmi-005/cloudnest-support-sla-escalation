@isTest
private class TicketControllerTest {

    @isTest
    static void getAndEscalate() {
        Account a = TestDataFactory.createAccount('Ctrl Co');
        Support_Ticket__c t = TestDataFactory.createTickets(a.Id, 1, 'High', 'New')[0];
        System.assertEquals(t.Id, TicketController.getTicket(t.Id).Id);
        TicketController.escalate(t.Id);
        System.assertEquals('Escalated', [SELECT Status__c FROM Support_Ticket__c WHERE Id = :t.Id].Status__c);
    }

    @isTest
    static void escalateClosedTicketFails() {
        Account a = TestDataFactory.createAccount('Ctrl Co 2');
        Support_Ticket__c t = TestDataFactory.createTickets(a.Id, 1, 'High', 'Closed')[0];
        Boolean failed = false;
        try {
            TicketController.escalate(t.Id);
        } catch (AuraHandledException e) {
            failed = true;
        }
        System.assertEquals(true, failed);
    }
}
