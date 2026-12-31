@isTest
private class TicketBatchAndStatsTest {

    @testSetup
    static void setup() {
        insert new Account(Name = 'Batch Co');
    }

    @isTest
    static void batchEscalatesOnlyOpenOverdueTickets() {
        Account a = [SELECT Id FROM Account WHERE Name = 'Batch Co' LIMIT 1];
        Support_Ticket__c openT = new Support_Ticket__c(Priority__c = 'High', Status__c = 'New',
            Issue_Description__c = 'Open', Account__c = a.Id);
        Support_Ticket__c closedT = new Support_Ticket__c(Priority__c = 'High', Status__c = 'Closed',
            Issue_Description__c = 'Done', Resolution_Notes__c = 'Fixed', Account__c = a.Id);
        insert new List<Support_Ticket__c>{openT, closedT};
        openT.SLA_Deadline__c = System.now().addHours(-3);
        closedT.SLA_Deadline__c = System.now().addHours(-3);
        update new List<Support_Ticket__c>{openT, closedT};

        Test.startTest();
        Database.executeBatch(new OverdueTicketEscalationBatch(), 200);
        Test.stopTest();

        System.assertEquals('Escalated', [SELECT Status__c FROM Support_Ticket__c WHERE Id = :openT.Id].Status__c);
        System.assertEquals('Closed', [SELECT Status__c FROM Support_Ticket__c WHERE Id = :closedT.Id].Status__c);
        System.assertEquals(1, [SELECT COUNT() FROM Escalation_Log__c]);
    }

    @isTest
    static void scheduleRuns() {
        Test.startTest();
        String jobId = System.schedule('Test Overdue Job', '0 0 0 * * ?', new OverdueTicketEscalationBatch());
        Test.stopTest();
        System.assertNotEquals(null, jobId);
    }

    @isTest
    static void statsReturnData() {
        Account a = [SELECT Id FROM Account WHERE Name = 'Batch Co' LIMIT 1];
        insert new Support_Ticket__c(Priority__c = 'High', Status__c = 'New',
            Issue_Description__c = 'Stats', Account__c = a.Id);
        Map<String, Integer> m = TicketStats.openTicketsByPriority();
        System.assertEquals(1, m.get('High'));
        System.assertEquals(0, TicketStats.overdueTicketsWithAccount().size());
    }
}
