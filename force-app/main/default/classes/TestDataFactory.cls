@isTest
public class TestDataFactory {

    public static Account createAccount(String name) {
        Account a = new Account(Name = name);
        insert a;
        return a;
    }

    public static List<Support_Ticket__c> createTickets(Id accountId, Integer count, String priority, String status) {
        List<Support_Ticket__c> result = new List<Support_Ticket__c>();
        for (Integer i = 0; i < count; i++) {
            result.add(new Support_Ticket__c(
                Account__c = accountId,
                Priority__c = priority,
                Status__c = status,
                Issue_Description__c = 'Factory ticket ' + i,
                Resolution_Notes__c = 'Auto notes'));
        }
        insert result;
        return result;
    }
}
