trigger AccountTrigger on Account (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('Account')){
        new AccountTriggerHandler().run();
    }
}