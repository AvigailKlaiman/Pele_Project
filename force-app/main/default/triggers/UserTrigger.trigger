trigger UserTrigger on User (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('User')){
        new UserTriggerHandler().run();
    }
}