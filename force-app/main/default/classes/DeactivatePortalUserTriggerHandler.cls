public with sharing class DeactivatePortalUserTriggerHandler extends TriggerHandler {
    /*
    * @date:        15/12/2020
    * @author:      Yulia Liberman
    * @description: DeactivatePortalUser__e Trigger Handler
    */
    private List<DeactivatePortalUser__e> newDeactivatePortalUserList;
    private List<DeactivatePortalUser__e> oldDeactivatePortalUserList;
    private Map<Id, DeactivatePortalUser__e> newDeactivatePortalUserMap;
    private Map<Id, DeactivatePortalUser__e> oldDeactivatePortalUserMap;

    public DeactivatePortalUserTriggerHandler() {
        newDeactivatePortalUserList = (List<DeactivatePortalUser__e>) Trigger.new;
        oldDeactivatePortalUserList = (List<DeactivatePortalUser__e>) Trigger.old;
        newDeactivatePortalUserMap = (Map<Id, DeactivatePortalUser__e>) Trigger.newMap;
        oldDeactivatePortalUserMap = (Map<Id, DeactivatePortalUser__e>) Trigger.oldMap;
    }

    protected override void afterInsert() {
        System.debug('###DeactivatePortalUserHandler afterInsert ###');
        DeactivatePortalUserTriggerHelper.DeactivatePortalUser(newDeactivatePortalUserList);
    }
}