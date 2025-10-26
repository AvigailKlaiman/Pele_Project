public with sharing class CaseTriggerHandler extends TriggerHandler{

    private List<Case> newCaseList;
    private List<Case> oldCaseList;
    private Map<Id, Case> newCaseMap;
    private Map<Id, Case> oldCaseMap;

    public CaseTriggerHandler() {
        newCaseList = (List<Case>) Trigger.new;
        oldCaseList = (List<Case>) Trigger.old;
        newCaseMap = (Map<Id, Case>) Trigger.newMap;
        oldCaseMap = (Map<Id, Case>) Trigger.oldMap;
    }

    protected override void beforeUpdate(){
        System.debug('######beforeUpdate newCaseList: ' + newCaseList);
        CaseTriggerHelper.contactDetailsCheck(oldCaseMap, newCaseList);
        CaseTriggerHelper.updateContactAfterS3(oldCaseMap, newCaseList);
    }

    protected override void afterUpdate(){
        System.debug('######afterUpdate newCaseList: '+newCaseList);
        CaseTriggerHelper.shovalUpdateDate(oldCaseMap, newCaseList);
        CaseTriggerHelper.updateRelatedRequestsOnCaseStatusChange(oldCaseMap, newCaseList);
        CaseTriggerHelper.updateContractFields(newCaseList, oldCaseMap);
    }
    protected override void beforeInsert(){
       CaseTriggerHelper.assginOwnerQueue(newCaseList);
    }
}