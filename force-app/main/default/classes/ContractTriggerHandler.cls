public with sharing class ContractTriggerHandler extends TriggerHandler {

    private List<Contract__c> newContractList;
    private List<Contract__c> oldContractList;
    private Map<Id, Contract__c> newContractMap;
    private Map<Id, Contract__c> oldContractMap;
    

    public ContractTriggerHandler() {
        newContractList = (List<Contract__c>) Trigger.new;
        oldContractList = (List<Contract__c>) Trigger.old;
        newContractMap = (Map<Id, Contract__c>) Trigger.newMap;
        oldContractMap = (Map<Id, Contract__c>) Trigger.oldMap;
    }
    
   protected override void afterUpdate() {
       ContractTriggerHelper.createMeterHistory(newContractList, oldContractMap); 

       if(UserInfo.getProfileId() != System.Label.Custom_Community_Profile_Id){
            ContractTriggerHelper.createNewMeterHistory(newContractList, newContractMap, oldContractMap);
       }
       ContractTriggerHelper.assginLastMobilityDateTometer(newContractList, newContractMap, oldContractMap);
   }

 //  protected override void afterInsert(){
        //ContractTriggerHelper.rollup(newContractMap, oldContractMap, Trigger.isDelete);
 //  }

   protected override void beforeInsert(){
        ContractTriggerHelper.assginOwnerQueue(newContractList, null);
        ContractTriggerHelper.updateCERangeNewContr(newContractList);
         
   }
   protected override void beforeUpdate(){
        ContractTriggerHelper.assginOwnerQueue(newContractList,oldContractMap);
        ContractTriggerHelper.clearFutureDates(newContractList,oldContractMap);
    }
}