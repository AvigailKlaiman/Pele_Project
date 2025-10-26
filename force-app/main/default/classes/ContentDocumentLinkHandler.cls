public with sharing class ContentDocumentLinkHandler extends TriggerHandler {

    /*
    * @date:        01/02/2021
    * @author:      Yulia Liberman
    * @description: ContentDocumentLink Trigger Handler
    */
    private List<ContentDocumentLink> newContentDocumentLinkList;
    private List<ContentDocumentLink> oldContentDocumentLinkList;
    private Map<Id, ContentDocumentLink> newContentDocumentLinkMap;
    private Map<Id, ContentDocumentLink> oldContentDocumentLinkMap;

    public ContentDocumentLinkHandler() {
        newContentDocumentLinkList = (List<ContentDocumentLink>) Trigger.new;
        oldContentDocumentLinkList = (List<ContentDocumentLink>) Trigger.old;
        newContentDocumentLinkMap = (Map<Id, ContentDocumentLink>) Trigger.newMap;
        oldContentDocumentLinkMap = (Map<Id, ContentDocumentLink>) Trigger.oldMap;
    }

    protected override void beforeInsert() {
        ContentDocumentLinkHelper.ShareFiles(newContentDocumentLinkList);
    }

    protected override void afterInsert() {
        ContentDocumentLinkHelper.MoveFileToQuarantine(newContentDocumentLinkList);
    }
}