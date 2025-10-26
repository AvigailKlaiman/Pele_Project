public with sharing class MeterTriggerHandler extends TriggerHandler {

    private List<Meter__c> newMeterList;
    private List<Meter__c> oldMeterList;
    private Map<Id, Meter__c> newMeterMap;
    private Map<Id, Meter__c> oldMeterMap;

    public MeterTriggerHandler() {
        newMeterList = (List<Meter__c>) Trigger.new;
        oldMeterList = (List<Meter__c>) Trigger.old;
        newMeterMap = (Map<Id, Meter__c>) Trigger.newMap;
        oldMeterMap = (Map<Id, Meter__c>) Trigger.oldMap;
    }

    protected override void beforeInsert() {
        MeterTriggerHelper.updateOnMeterChange(newMeterList, null);
   //     MeterTriggerHelper.assignSupplierInSettlementToMeter(newMeterList);
        MeterTriggerHelper.onMeterRemoval(newMeterList, null);
        MeterTriggerHelper.changeContractOnMeter(newMeterList, null);
    }
    
    protected override void afterInsert() {
        MeterTriggerHelper.createMeterHistory(newMeterList, null);
         MeterTriggerHelper.createNewMeterHistory(newMeterList, null);
    }

   protected override void afterUpdate() {
       MeterTriggerHelper.createMeterHistory(newMeterList, oldMeterMap);

        if(UserInfo.getProfileId() != System.Label.Custom_Community_Profile_Id){
            MeterTriggerHelper.createNewMeterHistory(newMeterList, oldMeterMap);
        }
   }

   protected override void beforeUpdate() {
        MeterTriggerHelper.updateOnMeterChange(newMeterList, oldMeterMap);
        MeterTriggerHelper.onMeterRemoval(newMeterList, oldMeterMap);
        MeterTriggerHelper.changeContractOnMeter(newMeterList, oldMeterMap);
        MeterTriggerHelper.updateMetersOnSupplierInSettlementChange(newMeterMap, oldMeterMap);
   }
}