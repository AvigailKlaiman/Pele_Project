public with sharing class ContactTriggerHandler extends TriggerHandler {

    /*
    * @date:        15/12/2020
    * @author:      Yulia Liberman
    * @description: Contact Trigger Handler
    */
    private List<Contact> newContactList;
    private List<Contact> oldContactList;
    private Map<Id, Contact> newContactMap;
    private Map<Id, Contact> oldContactMap;

    public ContactTriggerHandler() {
        newContactList = (List<Contact>) Trigger.new;
        oldContactList = (List<Contact>) Trigger.old;
        newContactMap = (Map<Id, Contact>) Trigger.newMap;
        oldContactMap = (Map<Id, Contact>) Trigger.oldMap;
    }
    
    protected override void afterUpdate() {
        ContactTriggerHelper.CreatePortalUser(newContactList, oldContactMap);
    }

    protected override void afterInsert() {
        ContactTriggerHelper.CreatePortalUser(newContactList, null);
    }
    
    // protected override void beforeUpdate() {
    //     ContactTriggerHelper.updateForGefenFlag(newContactMap, oldContactMap);
    // }
}