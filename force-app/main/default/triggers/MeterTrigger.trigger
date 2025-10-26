trigger MeterTrigger on Meter__c (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('Meter')){
        new MeterTriggerHandler().run();
    }
}