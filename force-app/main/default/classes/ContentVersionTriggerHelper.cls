public without sharing class ContentVersionTriggerHelper{
    
    public static final String TRiGGER_CLASS_NAME = 'ContentVersionTriggerHelper';

    public static void moveFileToQuarantine(List<ContentVersion> newList){
        System.debug('ContentVersionTriggerHelper START : ' + newList);
        List<ContentDocumentLink> cdlToInsertList = new List<ContentDocumentLink>();
        Map<Id, ContentVersion> contDocIdToVersionMap = new Map<Id, ContentVersion>();

        for (ContentVersion cv : newList){
            System.debug('cv.IsNeedToScun__c:  ' + cv.IsNeedToScun__c);
            System.debug('*** after insert cv.ContentSize  ==> '+cv.ContentSize);
            Decimal fileSizeLimit = Decimal.valueOf(Label.File_Size_Limit);
            if((cv.ContentSize / 1000000) >= fileSizeLimit){ 
                cv.addError('This file is too large please insert smaler one');
            }
            if (cv.IsNeedToScun__c){ 
                contDocIdToVersionMap.put(cv.ContentDocumentId, cv);
            }
        }

        try{
            System.debug('ContentVersionTriggerHelper contDocIdToVersionMap:  ' + contDocIdToVersionMap);
            if (!contDocIdToVersionMap.isEmpty()){                 
                System.enqueueJob(new InsertFileToQuarantine_Queue(contDocIdToVersionMap));               
            }
        } catch (Exception exp){
            Utils_Global_Functions.insertLogTrigger(exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME);
        }
    }

    public static void preventVersionsCreation(List<ContentVersion> newList){ 
        System.debug('ContentVersionTriggerHelper START : ' + newList);
        List<ContentDocumentLink> cdlToInsertList = new List<ContentDocumentLink>();
        Map<Id, List<ContentVersion>> docToVersionMap = new Map<Id, List<ContentVersion>>();
        Set<Id> contDocId = new Set<Id>();
        for (ContentVersion cv : newList){
            System.debug('*** befor insert cv.ContentSize  ==> '+cv.ContentSize);
            contDocId.add(cv.ContentDocumentId);
        }

        for (ContentVersion cv : [SELECT Id, ContentDocumentId, VersionNumber, Security_Check_Status__c
                                  FROM ContentVersion
                                  WHERE ContentDocumentId IN:contDocId]){
            if (docToVersionMap.containsKey(cv.ContentDocumentId)){
                docToVersionMap.get(cv.ContentDocumentId).add(cv);
            } else{
                docToVersionMap.put(cv.ContentDocumentId, new List<ContentVersion>{ cv });
            }
        }

        for (ContentVersion cv : newList){
            System.debug('cv.IsNeedToScun__c:  ' + cv.IsNeedToScun__c);
            if (!cv.IsNeedToScun__c && !UserInfo.getName().toLowercase().contains('opswat') && !cv.IsOpswatAns__c &&
                (docToVersionMap.containsKey(cv.ContentDocumentId) && docToVersionMap.get(cv.ContentDocumentId).size() > 1)){
                cv.ContentDocumentId.addError(System.Label.AdditionalVersion);
            }
        }
    }

    public static void updateFileName(List<ContentVersion> newList){
        Set<Id> contDocIds = new Set<Id>();
        Map<Id, String> cvOriginMap = new Map<Id, String>();
        System.debug('####newList: ' + newList);
        for (ContentVersion cv : newList){
            if (cv.Security_Check_Status__c == 'passed'){
                contDocIds.add(cv.ContentDocumentId);
            }
        }
		System.debug('###contDocIds: ' + contDocIds);
        for (ContentVersion cv : [SELECT Id, ContentDocumentId, File_Name__c
                                  FROM ContentVersion
                                  WHERE ContentDocumentId IN:contDocIds AND IsMajorVersion = true]){
            cvOriginMap.put(cv.ContentDocumentId, cv.File_Name__c);
            System.debug('###File_Name__c: ' + cv.File_Name__c);
        }
        System.debug('###cvOriginMap: ' + cvOriginMap.values());
        for (ContentVersion cv : newList){
            if(cvOriginMap.containsKey(cv.ContentDocumentId) && cvOriginMap.get(cv.ContentDocumentId) != null){
                cv.Title = cvOriginMap.get(cv.ContentDocumentId);
            }            
        }
    }
}