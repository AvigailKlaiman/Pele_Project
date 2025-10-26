trigger ContentDocumentLinkTrigger on ContentDocumentLink (before insert, after insert) {
    TriggerSetting triggerObj = TriggerSetting.getInstance();
    if(TriggerSetting.isTriggerActive('ContentDocumentLink')){
        new ContentDocumentLinkHandler().run();
    }
}