/* The class is handled the ContactManager LWC.

    * @author         Hadar Saadon   <hsaadon@deloitte.co.il> 
    * @created        25-04-2021    
    * @version        1.0 
    * @modifiedBy   
    * @modifiedIn     DD-MM-YYYY 
    * ───────────────────────────────────────────────────────────────────────┐ 
    * @changes 
    * vX.X            
    * YYYY-MM-DD       
    * ─────────────────────────────────── ───────────────────────────────────┘ 

*/ 
public with sharing class RelatedFiles_LWC_Ctrl {

    /** 
     * The method gets all files from parent obj or the parent's child obj.
     * If childObjName param is not null - the files retrived from child.
     * 
    * ────────────────────────────────────────────────────────────────────────────┐ 
    * @author   Hadar Saadon                <hsaadon@deloitte.co.il> 
    * @param    recordId                    parent record id
    * @param    childObjName                the child object name (if needed)
    * @param    lookupField                 child lookup field (if needed) 
    * @param    isGetParentAndChildFiles    to get all files from children and parent
    * @return   List<ContentVersion>        List of files
    * ────────────────────────────────────────────────────────────────────────────┘ 
    */ 
        
    @AuraEnabled
    public static String getContentDetails(String recordId, Boolean retriveFromChild, String childObjName, String lookupField, Boolean isGetParentAndChildFiles) {
        Set<Id> idSet = new Set<Id>();
        Set<Id> contentDocumentId = new Set<Id>();
        if(retriveFromChild || isGetParentAndChildFiles){
            String whereClouse = lookupField + '=: recordId';
            String sql = 'SELECT Id FROM '+ childObjName + ' WHERE '+ whereClouse;
            List<sObject> sobjList = Database.query(sql);
            for(sObject obj : sobjList){
                idSet.add(obj.Id);
            }
            if(isGetParentAndChildFiles){
                idSet.add(recordId); 
            }
        } else {
            idSet.add(recordId); 
        }
                
        for(ContentDocumentLink cdl : [SELECT ContentDocumentId, LinkedEntityId  
                                       FROM ContentDocumentLink 
                                       WHERE LinkedEntityId IN: idSet]){
            contentDocumentId.add(cdl.ContentDocumentId);
        }
            
        List<ContentVersion> contentVersionList = [SELECT Id, VersionData, FileType, Title, ContentDocument.FileExtension,
                                                    ContentDocument.CreatedBy.Name, ContentDocument.ContentSize,
                                                    CreatedDate, ContentDocumentId, ContentDocument.FileType, ContentDocument.CreatedDate
                                                FROM ContentVersion 
                                                WHERE ContentDocumentId IN : contentDocumentId
                                                AND IsLatest = true
                                                ORDER BY ContentDocument.CreatedDate DESC];
        return JSON.serialize(contentVersionList);
    }

    /** 
    * The method delete the file by ContentDocumentId
    * ────────────────────────────────────────────────────────────────────────────┐ 
    * @author   Hadar Saadon                <hsaadon@deloitte.co.il> 
    * @param    contentDocumentId           contentDocumentId
    * ────────────────────────────────────────────────────────────────────────────┘ 
    */ 

    @AuraEnabled
    public static void deleteContentDocument(String contentDocumentId) {
        Database.delete(new ContentDocument(Id=contentDocumentId));
    }
}