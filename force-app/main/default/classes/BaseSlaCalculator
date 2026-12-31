public abstract with sharing class BaseSlaCalculator implements SlaCalculator {

    protected Integer getHours(String priority) {
        SLA_Policy__mdt p = SLA_Policy__mdt.getInstance(priority);
        return (p == null || p.Hours__c == null) ? 24 : p.Hours__c.intValue();
    }

    public abstract Datetime calculateDeadline(Datetime startTime, String priority);
}
