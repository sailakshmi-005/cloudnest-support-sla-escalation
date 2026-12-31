@isTest
private class SlaCalculatorTest {

    @isTest
    static void calendarAddsHours() {
        Datetime start = Datetime.newInstance(2026, 1, 1, 8, 0, 0);
        System.assertEquals(start.addHours(2), new CalendarSlaCalculator().calculateDeadline(start, 'Critical'));
    }

    @isTest
    static void demoAddsMinutes() {
        Datetime start = Datetime.newInstance(2026, 1, 1, 8, 0, 0);
        System.assertEquals(start.addMinutes(4), new DemoSlaCalculator().calculateDeadline(start, 'High'));
    }

    @isTest
    static void businessHoursIsAfterStart() {
        Datetime start = System.now();
        System.assert(new BusinessHoursSlaCalculator().calculateDeadline(start, 'Low') > start);
    }

    @isTest
    static void factoryReturnsRightType() {
        System.assert(SlaCalculatorFactory.getCalculator('DEMO') instanceof DemoSlaCalculator);
        System.assert(SlaCalculatorFactory.getCalculator('BUSINESS') instanceof BusinessHoursSlaCalculator);
        System.assert(SlaCalculatorFactory.getCalculator('X') instanceof CalendarSlaCalculator);
    }

    @isTest
	static void priorityChangeRecalculatesDeadline() {
    	Account a = TestDataFactory.createAccount('SLA Co');
    	Support_Ticket__c t = TestDataFactory.createTickets(a.Id, 1, 'Low', 'New')[0];
    	Datetime before = [SELECT SLA_Deadline__c FROM Support_Ticket__c WHERE Id = :t.Id].SLA_Deadline__c;
    	t.Priority__c = 'Critical';
    	update t;
    	Datetime after = [SELECT SLA_Deadline__c FROM Support_Ticket__c WHERE Id = :t.Id].SLA_Deadline__c;
    	System.debug('before=' + before + ' after=' + after);
    	System.assertNotEquals(before, after);
	}
}
