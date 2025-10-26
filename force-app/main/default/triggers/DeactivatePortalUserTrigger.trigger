trigger DeactivatePortalUserTrigger on DeactivatePortalUser__e (after insert) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('DeactivatePortalUser')){
        new DeactivatePortalUserTriggerHandler().run();
    }
}