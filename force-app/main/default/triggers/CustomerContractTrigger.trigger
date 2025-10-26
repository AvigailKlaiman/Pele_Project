trigger CustomerContractTrigger on Contract__c (after insert, after update, after delete, after undelete) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('CustomerContract')){
       // lrc_roll_it_up_class.rollUp(trigger.NewMap, trigger.Oldmap, Trigger.isUpdate);
//       RollUpSummary.rollUp(trigger.NewMap, trigger.Oldmap, Trigger.isDelete);
    }
}