global with sharing class CleanShovalValueFieldsOnMeter_Sched implements Schedulable {

    global void execute(SchedulableContext SC) {
        CleanShovalValueFieldsOnMeter_Sched cleanShovalValue_sched = new CleanShovalValueFieldsOnMeter_Sched();
        Business_Days_Calculation__c BusinessDaysCS = Business_Days_Calculation__c.getInstance();
        Date day7InMonth = (BusinessDaysCS.Day_7_of_the_month__c).addMonths(1);
        DateTime myDateTime = System.now();
        Integer second = myDateTime.second();
        Integer minute = myDateTime.minute();
        Integer hour = myDateTime.hour();
        Integer day = day7InMonth.day();
        Integer month = day7InMonth.month();
        Integer year = day7InMonth.year(); 
        String sch = second+' '+minute+' '+hour+' '+day+' '+month+' ? '+year;
        String jobID = system.schedule('CleanShovalValueFields_'+day7InMonth, sch, cleanShovalValue_sched);

    }
}