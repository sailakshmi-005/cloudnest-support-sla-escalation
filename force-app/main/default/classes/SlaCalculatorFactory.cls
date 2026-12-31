public with sharing class SlaCalculatorFactory {
    public static SlaCalculator getCalculator(String mode) {
        if (mode == 'DEMO') { return new DemoSlaCalculator(); }
        if (mode == 'BUSINESS') { return new BusinessHoursSlaCalculator(); }
        return new CalendarSlaCalculator();
    }
}
