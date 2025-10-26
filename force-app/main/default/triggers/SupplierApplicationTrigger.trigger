trigger SupplierApplicationTrigger on Supplier_Application__c (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('SupplierApplication')){
        new SupplierApplicationTriggerHandler().run();
    }
}