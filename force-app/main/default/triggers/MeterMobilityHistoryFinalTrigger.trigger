/*
Task: R-0164
Last Modified By: Avigail Klaiman
Last Modified Date: 29/07/2025
Created By: Yael Lerfeld
*/
trigger MeterMobilityHistoryFinalTrigger on Meter_Mobility_History_Final__c (before insert,before update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('MeterMobilityHistoryFinal')){
        new MeterMobilityHistoryFinalTriggerHandler().run();
    }
    
}