trigger ContractTrigger on Contract__c (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('Contract')){
        new ContractTriggerHandler().run();
    }
}