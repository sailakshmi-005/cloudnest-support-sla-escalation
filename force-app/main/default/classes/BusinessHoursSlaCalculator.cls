public with sharing class BusinessHoursSlaCalculator extends BaseSlaCalculator {
    private static Id defaultBhId;

    public override Datetime calculateDeadline(Datetime startTime, String priority) {
        if (defaultBhId == null) {
            defaultBhId = [SELECT Id FROM BusinessHours WHERE IsDefault = true LIMIT 1].Id;
        }
        Long ms = getHours(priority) * 60L * 60L * 1000L;
        return BusinessHours.add(defaultBhId, startTime, ms);
    }
}
