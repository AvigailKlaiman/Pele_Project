trigger ContentVersionTrigger on ContentVersion (before insert, after insert) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('ContentVersion')){
        new ContentVersionTriggerHandler().run();
    }
}