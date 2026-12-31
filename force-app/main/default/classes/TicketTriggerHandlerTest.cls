@isTest
private class TicketTriggerHandlerTest {

    @testSetup
    static void setup() {
        insert new Account(Name = 'Test Co');
    }

    private static List<Support_Ticket__c> makeTickets(Integer n, String status) {
        Account a = [SELECT Id FROM Account WHERE Name = 'Test Co' LIMIT 1];
        List<Support_Ticket__c> l = new List<Support_Ticket__c>();
        for (Integer i = 0; i < n; i++) {
            l.add(new Support_Ticket__c(
                Priority__c = 'High',
                Status__c = status,
                Issue_Description__c = 'Test ' + i,
                Resolution_Notes__c = 'Fixed',
                Account__c = a.Id));
        }
        insert l;
        return l;
    }

    @isTest
    static void positiveEscalationCreatesLog() {
        User u = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(u) {
            List<Support_Ticket__c> l = makeTickets(1, 'In Progress');
            l[0].Status__c = 'Escalated';
            Test.startTest();
            update l;
            Test.stopTest();
            System.assertEquals(1, [SELECT COUNT() FROM Escalation_Log__c WHERE Support_Ticket__c = :l[0].Id], 'One log expected');
            Support_Ticket__c t = [SELECT Is_Escalated__c FROM Support_Ticket__c WHERE Id = :l[0].Id];
            System.assertEquals(true, t.Is_Escalated__c, 'Flag should be set');
        }
    }

    @isTest
    static void negativeClosedTicketCannotEscalate() {
        List<Support_Ticket__c> l = makeTickets(1, 'Closed');
        l[0].Status__c = 'Escalated';
        Database.SaveResult sr = Database.update(l[0], false);
        System.assertEquals(false, sr.isSuccess(), 'Update should fail');
        System.assert(sr.getErrors()[0].getMessage().contains('cannot be escalated'));
        System.assertEquals(0, [SELECT COUNT() FROM Escalation_Log__c]);
    }

    @isTest
    static void bulkEscalation200() {
        List<Support_Ticket__c> l = makeTickets(200, 'New');
        for (Support_Ticket__c t : l) {
            t.Status__c = 'Escalated';
        }
        Test.startTest();
        update l;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM Escalation_Log__c]);
    }
}
