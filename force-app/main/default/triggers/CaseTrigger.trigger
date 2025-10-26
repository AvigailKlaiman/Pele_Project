trigger CaseTrigger on Case (before insert, after insert, after update, before update, after delete, after undelete) {

    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('Case')){
        new CaseTriggerHandler().run();
    }
}