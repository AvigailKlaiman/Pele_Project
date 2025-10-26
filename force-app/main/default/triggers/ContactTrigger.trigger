trigger ContactTrigger on Contact (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('Contact')){
        new ContactTriggerHandler().run();
    }
}