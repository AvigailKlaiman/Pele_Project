public with sharing class StandartFileUploader_LWCController {
	
	@AuraEnabled
	public static String updateFilesNames(List<Object> idsList, String fileName){
		List<String> newList = (List<String>)JSON.deserialize(JSON.serialize(idsList), String[].class);
		List<ContentDocument> cdList = new List<ContentDocument>();
		for(Integer i=0; i<newList.size(); i++){
			String cdId = newList[i];
			String fileTitel = i>0 ? fileName+'-'+i : fileName;
			ContentDocument cd = new ContentDocument(Id=cdId, Title = fileTitel);
			cdList.add(cd);
		}
		try{
			System.debug('cdList --> ' + cdList);
			update cdList;
			return 'SUCCESS';
		}
		catch (Exception ex){
			return String.valueOf(ex);
		}
	}


	/* Removes a ContentDocument by a given list of ContentVersion
	 * @return 'SUCCESS' on success or an error otherwise.
	 */
	@AuraEnabled
	public static String removeContentDocument(List<Object> idsList){
		List<String> newList = (List<String>)JSON.deserialize(JSON.serialize(idsList), String[].class);
		List<ContentDocument> cd = new List<contentDocument>([SELECT Id
		                                                      FROM ContentDocument
		                                                      WHERE Id IN :newList]);
		if (cd.size() > 0){
			try{
				delete cd;
				System.debug('Deleted!');
				return 'SUCCESS';
			} catch (Exception e){
				System.debug(String.valueOf(e));
				return String.valueOf(e);
			}
		}
		return 'Error: No files were found';
	}

	/* Search method to retrive a list of all file attached to a parent with a given name
	 * return the contentVersionId of the latest updated file found. Null if none found
	 */
	@AuraEnabled
	public static ContentVersion searchFile(Id idParent){
        list<id> lstConDocs = new list<id>();
		for (ContentDocumentLink cntLink : [SELECT Id, ContentDocumentId
		                                    FROM ContentDocumentLink
		                                    WHERE LinkedEntityId = :idParent]){
			lstConDocs.add(cntLink.ContentDocumentId);
		}
		if (!lstConDocs.isEmpty()){
			List<ContentVersion> cvList = new List<ContentVersion>([SELECT Id, Title, ContentDocumentId
			                                                        FROM ContentVersion
			                                                        WHERE ContentDocumentId  IN :lstConDocs
			                                                        ORDER BY CreatedDate DESC]);
			if (cvList.size() > 0){
				return cvList[0];
			}
		}
		return null;
	}

	/*@Description: checks if the "IsInFileUpload__c "field on the InsuranceFile__c is true
	 * returns the value of the field
	 */
	@AuraEnabled
	public static Boolean checkIfIsInFileUpload(String idParent){
		System.debug('in checkIfIsInFileUpload. idParent: ' + idParent);
		List<ContentDocumentLink> cntLink = [SELECT Id, ContentDocumentId
									   		FROM ContentDocumentLink
									   		WHERE LinkedEntityId = :idParent];
		return cntLink.size()>0;
	}


}