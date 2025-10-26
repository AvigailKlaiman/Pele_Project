public with sharing class EndActivityTriggerHandler extends TriggerHandler{

    private List<End_Activity__c> newEndActivityList;
    private List<End_Activity__c> oldEndActivityList;
    private Map<Id, End_Activity__c> newEndActivityMap;
    private Map<Id, End_Activity__c> oldEndActivityMap;

    public EndActivityTriggerHandler() {
        newEndActivityList = (List<End_Activity__c>) Trigger.new;
        oldEndActivityList = (List<End_Activity__c>) Trigger.old;
        newEndActivityMap = (Map<Id, End_Activity__c>) Trigger.newMap;
        oldEndActivityMap = (Map<Id, End_Activity__c>) Trigger.oldMap;
    }

    protected override void beforeInsert(){
        EndActivityTriggerHelper.assginOwnerQueue(newEndActivityList);
    }
}