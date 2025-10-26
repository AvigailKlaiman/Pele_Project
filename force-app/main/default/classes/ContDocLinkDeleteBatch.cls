public without sharing class ContDocLinkDeleteBatch implements Database.Batchable<sObject>, Schedulable {

    public ContDocLinkDeleteBatch(){
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        String query = 'SELECT Id, ContentDocumentId FROM ContentVersion WHERE IsNeedToBeDeleted__c = true';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<ContentVersion> contVersionList){
        Set<Id> contentDoumentIdSet = new Set<Id>();
        for(ContentVersion cv : contVersionList){
            contentDoumentIdSet.add(cv.ContentDocumentId);
        }

        List<ContentDocument> contDocToDeleteList = new List<ContentDocument>();
        for(ContentDocumentLink contDocLink : [SELECT Id, LinkedEntityId 
                                               FROM ContentDocumentLink 
                                               WHERE ContentDocumentId IN: contentDoumentIdSet]){
            if(contDocLink.LinkedEntityId.getSObjectType().getDescribe().getName() == 'QuarantineFolder__c'){
                contDocToDeleteList.add(new ContentDocument(Id = contDocLink.ContentDocumentId));
            }
        }

        delete contDocToDeleteList;
    }
    
    public void finish(Database.BatchableContext bc){
    
    }

    public void execute(SchedulableContext SC) {
        Database.executeBatch(new ContDocLinkDeleteBatch());
    }
}