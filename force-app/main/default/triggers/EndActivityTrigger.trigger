trigger EndActivityTrigger on End_Activity__c (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('EndActivity')){
        new EndActivityTriggerHandler().run();
    }
}