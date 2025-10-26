public with sharing class PowerOfAttornyTriggerHandler extends TriggerHandler {

    /*
    * @date:        24/10/2022
    * @author:      Sagi Shavit
    * @description: Power_of_Attorney__c Trigger Handler
    */
    private List<Power_of_Attorney__c> newPoaList;
    private List<Power_of_Attorney__c> oldPoaList;
    private Map<Id, Power_of_Attorney__c> newPoaMap;
    private Map<Id, Power_of_Attorney__c> oldPoaMap;

    public PowerOfAttornyTriggerHandler() {
        newPoaList = (List<Power_of_Attorney__c>) Trigger.new;
        oldPoaList = (List<Power_of_Attorney__c>) Trigger.old;
        newPoaMap = (Map<Id, Power_of_Attorney__c>) Trigger.newMap;
        oldPoaMap = (Map<Id, Power_of_Attorney__c>) Trigger.oldMap;
    }

    protected override void afterUpdate() {
        System.debug('###PowerOfAttornyTriggerHandler afterUpdate ###');
        PowerOfAttornyTriggerHelper.WSEDeletePOA(newPoaList, oldPoaMap);
    }
}