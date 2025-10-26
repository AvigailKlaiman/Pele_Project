public without sharing class ContentVersionTriggerHandler extends TriggerHandler {

    /*
    * @date:        01/02/2021
    * @author:      Yulia Liberman
    * @description: ContentVersion Trigger Handler
    */
    private List<ContentVersion> newContentVersionList;
    private List<ContentVersion> oldContentVersionList;
    private Map<Id, ContentVersion> newContentVersionMap;
    private Map<Id, ContentVersion> oldContentVersionMap;

    public ContentVersionTriggerHandler() {
        newContentVersionList = (List<ContentVersion>) Trigger.new;
        oldContentVersionList = (List<ContentVersion>) Trigger.old;
        newContentVersionMap = (Map<Id, ContentVersion>) Trigger.newMap;
        oldContentVersionMap = (Map<Id, ContentVersion>) Trigger.oldMap;
    }

    protected override void beforeInsert(){
        ContentVersionTriggerHelper.preventVersionsCreation(newContentVersionList);
    }

    protected override void afterInsert() {
        ContentVersionTriggerHelper.MoveFileToQuarantine(newContentVersionList);
    }
}