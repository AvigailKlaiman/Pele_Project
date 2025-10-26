/*
Task: R-0164
Last Modified By: Avigail Klaiman
Last Modified Date: 27/07/2025
Created By: Avigail
*/

public with sharing class MeterMobilityHistoryFinalTriggerHandler extends TriggerHandler {
    private List<Meter_Mobility_History_Final__c> newMeterMobilityHistoryFinalList;
    private List<Meter_Mobility_History_Final__c> oldMeterMobilityHistoryFinalList;
    private Map<Id, Meter_Mobility_History_Final__c> newMeterMobilityHistoryFinalMap;
    private Map<Id, Meter_Mobility_History_Final__c> oldMeterMobilityHistoryFinalMap;
   
    public MeterMobilityHistoryFinalTriggerHandler() {
        newMeterMobilityHistoryFinalList = (List<	Meter_Mobility_History_Final__c>) Trigger.new;
        oldMeterMobilityHistoryFinalList = (List<	Meter_Mobility_History_Final__c>) Trigger.old;
        newMeterMobilityHistoryFinalMap = (Map<Id, Meter_Mobility_History_Final__c>) Trigger.newMap;
        oldMeterMobilityHistoryFinalMap = (Map<Id, Meter_Mobility_History_Final__c>) Trigger.oldMap;
    }
   
    protected override void beforeInsert() {
        MeterMobilityHistoryFinalTriggerHelper.ownerAssociation(newMeterMobilityHistoryFinalList,null);
    }
   
    protected override void beforeUpdate() {
        MeterMobilityHistoryFinalTriggerHelper.ownerAssociation(newMeterMobilityHistoryFinalList,oldMeterMobilityHistoryFinalMap);
        
    }
}