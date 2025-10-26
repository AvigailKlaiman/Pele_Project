public without sharing class ContentDocumentLinkHelper {

    public static final String TRiGGER_CLASS_NAME =  'ContentDocumentLinkHelper';

    public static void MoveFileToQuarantine(List<ContentDocumentLink> newList){
        System.debug('ContentDocumentLinkHelper MoveFileToQuarantine START : '+newList);
        List<ContentVersion> cvToInsertList = new List<ContentVersion>();
        List<ContentVersion> cvToUpdateList = new List<ContentVersion>();
        Set<Id> contDocumentPOfAttIds = new Set<Id>();
        Set<Id> contDocumentIds = new Set<Id>();

        for (ContentDocumentLink contLink : newList){
            if(String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'Power_of_Attorney__c'){
                contDocumentPOfAttIds.add(contLink.ContentDocumentId); 
            } else if(String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'User' && contLink.LinkedEntityId == UserInfo.getUserId()){
                contDocumentIds.add(contLink.ContentDocumentId); 
            }
        }

        for(ContentDocument cd : [SELECT Id, CreatedBy.Name 
                                  FROM ContentDocument 
                                  WHERE Id IN: contDocumentPOfAttIds]){
            if(cd.CreatedBy.Name != 'formtitan'){
                contDocumentIds.add(cd.Id);
            }
        }

        for(ContentVersion cv : [SELECT Id, ContentDocumentId, VersionData, Title, PathOnClient, IsNeedToScun__c, FileExtension 
                                FROM ContentVersion 
                                WHERE ContentDocumentId IN:contDocumentIds]){
            System.debug('cv.IsNeedToScun__c : '+cv.IsNeedToScun__c);
            if(!cv.IsNeedToScun__c){
                ContentVersion cvNew = new ContentVersion();
                cvNew.Related_Source_File__c = cv.Id;
                cvNew.VersionData = cv.VersionData;
                cvNew.Title = cv.Title;
                cvNew.PathOnClient = cv.PathOnClient;
                cvNew.IsNeedToScun__c = true; 
                cvToInsertList.add(cvNew);

                cvToUpdateList.add(new ContentVersion(Id = cv.Id, 
                                                      VersionData = Blob.valueOf(System.Label.ScunningProcess), 
                                                      IsMajorVersion = false, 
                                                      title = cv.Title + System.Label.ScunningProcess)
                                  );
            }
        }

        try{
            if(!cvToUpdateList.isEmpty()){
                System.debug('cvToUpdateList : '+cvToUpdateList);
                Utils_Global_Functions.dmlOnObjectList(cvToUpdateList, 'ContentVersion', 'update');
            }
            if(!cvToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectList(cvToInsertList, 'ContentVersion', 'insert');
            }
        } catch(Exception exp) {
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        } 
    }


    public static void ShareFiles(List<ContentDocumentLink> newList){
        System.debug('ContentDocumentLinkHelper ShareFiles START : '+newList);
        for (ContentDocumentLink contLink : newList){
            if(String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'Power_of_Attorney__c' ||
                String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'Attachment__c' ||
                String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'News_and_Updates__c' ||
                String.valueOf(contLink.LinkedEntityId.getSobjectType()) == 'Special_arrangement__c'){
                    contLink.ShareType = 'I';
                    contLink.Visibility = 'AllUsers';
            }
        }

    }

}