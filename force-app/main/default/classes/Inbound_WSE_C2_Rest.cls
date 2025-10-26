@RestResource(urlMapping = '/WSE_C2/')
global inherited sharing class Inbound_WSE_C2_Rest {
    
    private static String message;

    @HttpPost
    global static Inbound_WSE_C2_Object.FullResponse getResponse() {
        
		RestRequest req = RestContext.request;
		Inbound_WSE_C2_Object.Inbound_WSE_C2Request wseRequest;
		Inbound_WSE_C2_Object.FullResponse resp = new Inbound_WSE_C2_Object.FullResponse();
		resp.Status = 'Success';

		try{
			wseRequest = validateAndDeserializeRequest(req);
            updatePowerOfAttorney(wseRequest);
			resp.errorMessage = message;
			Utils_Global_Functions.insertLogWebService('Inbound', 'Info', 'Success', 'Inbound_WSE_C2_Rest', '/services/apexrest/WSE_C2/', 'WSE_C2');
		 } catch (Exception ex){
		 	resp.Status = 'Error';
		 	resp.errorMessage = ex.getMessage();
		 	Utils_Global_Functions.insertLogWebService('Inbound', 'Error', ex.getMessage(), 'Inbound_WSE_C2_Rest', '/services/apexrest/WSE_C2/', 'WSE_C2');
		 }
		return resp;
    }

    private static Inbound_WSE_C2_Object.Inbound_WSE_C2Request validateAndDeserializeRequest(RestRequest req){

        String reqBodyStr = req.requestBody.toString();
        Inbound_WSE_C2_Object.Inbound_WSE_C2Request wseRequest = (Inbound_WSE_C2_Object.Inbound_WSE_C2Request)JSON.deserialize(reqBodyStr, Inbound_WSE_C2_Object.Inbound_WSE_C2Request.class);

        return wseRequest;
    }

    private static void updatePowerOfAttorney(Inbound_WSE_C2_Object.Inbound_WSE_C2Request wseRequest){

        System.debug('powerOfAttorney.Id_Wes__c: ' + wseRequest.recordID);
        List<Power_of_Attorney__c> powerOfAttorneyList = [SELECT Id, Signer_Id__c, Signer_Heb_Name__c, Signer_Email__c, Signer_Name__c, Company_Id__c, Company_Name__c, Signature_Date__c, Sig_Result__c, Notes__c, Doc_Status__c 
                                                		  FROM Power_of_Attorney__c
                                                    	  WHERE Id_Wes__c=:wseRequest.recordID LIMIT 1];
        if(powerOfAttorneyList.isEmpty()){
            throw new BadRequestValuesException('Record with provided id was not found.');
        }

        Power_of_Attorney__c powerOfAttorney = new Power_of_Attorney__c(Id = powerOfAttorneyList[0].Id);
        powerOfAttorney.Notes__c = wseRequest.notes;
        powerOfAttorney.Doc_Status__c = wseRequest.docStatus;

        for(Inbound_WSE_C2_Object.Validations wseReqValidations : wseRequest.validation){
            if(wseReqValidations.signatures != null){
                for(Inbound_WSE_C2_Object.Signatures wseReqSignatures : wseReqValidations.signatures){
                    powerOfAttorney.Signer_Id__c = wseReqSignatures.signerId;
                    powerOfAttorney.Signer_Heb_Name__c = wseReqSignatures.signerHebName;
                    powerOfAttorney.Signer_Email__c = wseReqSignatures.signerEmail;
                    powerOfAttorney.Signer_Name__c = wseReqSignatures.signerName;
                    powerOfAttorney.Company_Id__c = wseReqSignatures.companyId;
                    powerOfAttorney.Company_Name__c = wseReqSignatures.companyHebName;
                    powerOfAttorney.Signature_Date__c = convertToDateTime(wseReqSignatures.signatureDate);
                    powerOfAttorney.Sig_Result__c = wseReqSignatures.sigResult;
                }
            }
        }
        
        update powerOfAttorney;

        ContentDocumentLink cdl = new ContentDocumentLink();
        ContentDocumentLink[] contentDocumentLinkList = [SELECT ContentDocumentId, ContentDocument.LatestPublishedVersion.FileType, ContentDocument.LatestPublishedVersion.Title, ContentDocument.LatestPublishedVersion.PathOnClient FROM ContentDocumentLink  WHERE LinkedEntityId =: powerOfAttorneyList[0].Id Limit 1];
        
        if(contentDocumentLinkList.size()>0){
            cdl = contentDocumentLinkList[0];
            ContentVersion cv1 = new ContentVersion();
            cv1.Title = cdl.ContentDocument.LatestPublishedVersion.Title + '_signed';
            cv1.PathOnClient = cdl.ContentDocument.LatestPublishedVersion.Title + '_signed.'+ cdl.ContentDocument.LatestPublishedVersion.FileType;
            cv1.VersionData = wseRequest.signedDocument;
            //cv1.contentDocumentId = cdl.ContentDocumentId;
            insert cv1;
            
            Id newContentDocumentId = [Select contentDocumentId From ContentVersion Where id=:cv1.id Limit 1].contentDocumentId;
            ContentDocumentLink cdlNew = new ContentDocumentLink();
            cdlNew.ContentDocumentId = newContentDocumentId;
            cdlNew.LinkedEntityId = powerOfAttorneyList[0].Id;
            cdlNew.ShareType = 'I';
            cdlNew.Visibility = 'AllUsers';
            insert cdlNew;
        }

        

    }

    public static DateTime convertToDateTime(String input){
        Map<String, String> monthes = new Map<String, String>();
        monthes.put('January', '1');
        monthes.put('February', '2');
        monthes.put('March', '3');
        monthes.put('April', '4');
        monthes.put('May', '5');
        monthes.put('June', '6');
        monthes.put('July', '7');
        monthes.put('August', '8');
        monthes.put('September', '9');
        monthes.put('October', '10');
        monthes.put('November', '11');
        monthes.put('December', '12');
        String[] SList = input.split(' ');
        String monthNumber;
        String hourMinutes;
        if(SList[4] == 'PM'){
            String[] HMList = SList[3].split(':');
            hourMinutes = String.valueOf(Integer.valueOf(HMList[0])+12 + ':')+HMList[1];
        }
        else{
            hourMinutes=SList[3];
        }

        monthNumber = monthes.get(SList[1]);
        string stringDate = SList[2] + '-' + monthNumber + '-' + SList[0] + ' ' + hourMinutes+  ':' + '00';
        Datetime myDate = Datetime.valueOfGMT(stringDate);
        return myDate;
    }

    private class BadRequestValuesException extends Exception{
	}
}