public with sharing class ContactDetailsSupplierReTriggerHandler extends TriggerHandler {

    private List<Contact_Details_Supplier_and_customer_Re__c> newContactDetailsSupplierReList;
    private List<Contact_Details_Supplier_and_customer_Re__c> oldContactDetailsSupplierReList;
    private Map<Id, Contact_Details_Supplier_and_customer_Re__c> newContactDetailsSupplierReMap;
    private Map<Id, Contact_Details_Supplier_and_customer_Re__c> oldContactDetailsSupplierReMap;

    public ContactDetailsSupplierReTriggerHandler() {
        newContactDetailsSupplierReList = (List<Contact_Details_Supplier_and_customer_Re__c>) Trigger.new;
        oldContactDetailsSupplierReList = (List<Contact_Details_Supplier_and_customer_Re__c>) Trigger.old;
        newContactDetailsSupplierReMap = (Map<Id, Contact_Details_Supplier_and_customer_Re__c>) Trigger.newMap;
        oldContactDetailsSupplierReMap = (Map<Id, Contact_Details_Supplier_and_customer_Re__c>) Trigger.oldMap;
    }

    protected override void beforeInsert(){
        ContactDetailsSupplierReTriggerHelper.assginOwnerQueue(newContactDetailsSupplierReList);
    }
}