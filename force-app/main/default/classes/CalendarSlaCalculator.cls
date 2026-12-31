public with sharing class CalendarSlaCalculator extends BaseSlaCalculator {
    public override Datetime calculateDeadline(Datetime startTime, String priority) {
        return startTime.addHours(getHours(priority));
    }
}
