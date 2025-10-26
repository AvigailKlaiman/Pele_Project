trigger PowerOfAttornyTrigger on Power_of_Attorney__c (after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('PowerOfAttorny')){
        new PowerOfAttornyTriggerHandler().run();
    }
}