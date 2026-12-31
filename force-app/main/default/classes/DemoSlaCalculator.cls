public with sharing class DemoSlaCalculator extends BaseSlaCalculator {
    public override Datetime calculateDeadline(Datetime startTime, String priority) {
        return startTime.addMinutes(getHours(priority));
    }
}
