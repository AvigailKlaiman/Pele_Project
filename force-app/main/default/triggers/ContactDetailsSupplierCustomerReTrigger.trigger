trigger ContactDetailsSupplierCustomerReTrigger on Contact_Details_Supplier_and_customer_Re__c (before insert, after insert, before update, after update) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('ContactDetailsSupplierRe')){
        new ContactDetailsSupplierReTriggerHandler().run();
    }

}