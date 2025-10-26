public with sharing class Outbound_WSE_C1 implements Queueable, Database.AllowsCallouts{
    public static Map<String,String> comdaC1MDT = new Map<String,String>(); 
 
    static{
        for(Comda_C1__mdt c1 : [select id, field__c, value__c from Comda_C1__mdt]){
            comdaC1MDT.put(c1.field__c, c1.value__c);
        }
         
    }

    public void execute(QueueableContext context) {
        Map<String, String> ContentVersionIdToPoaId = new Map<String, String>();
        Map<String, String> PoaIdToVersionData = new Map<String, String>();
        List<Power_of_Attorney__c> POAListForUpdate= new List<Power_of_Attorney__c>();   
        //query
        List<Power_of_Attorney__c> POAList = [Select id, Authorized_Contact_Details__r.Contact__r.Name, Authorized_Contact_Details__r.Mobile__c,
                                            Authorized_Contact_Details__r.Email__c, Name, 
                                            (Select id, ContentDocument.LatestPublishedVersionId from ContentDocumentLinks),Id_Wes__c
                                            From Power_of_Attorney__c 
                                            Where Signature_Type__c = 'Approved Signature' AND Status__c = 'Created' AND Next_notify_date__c = TODAY];

        for(Power_of_Attorney__c POA : POAList){
            ContentVersionIdToPoaId.put(POA.ContentDocumentLinks[0].ContentDocument.LatestPublishedVersionId, POA.id);
        }
        for(ContentVersion cv : [Select id, VersionData From ContentVersion Where id IN:ContentVersionIdToPoaId.keySet()]){
            PoaIdToVersionData.put(ContentVersionIdToPoaId.get(cv.id), EncodingUtil.base64Encode(cv.VersionData));
        }
        
        //Preparations
        if(POAList.size()>0){
            for(Power_of_Attorney__c POA : POAList){
                Outbound_WSE_C1_Object.Fields Fields4Res = new Outbound_WSE_C1_Object.Fields();
                //String  ? unique Like id..
                Fields4Res.name = comdaC1MDT.get('Fields4Res_name');
                //integer  ? 0 - signature | 1- text
                Fields4Res.type = 0; //Integer.valueOf(comdaC1MDT.get('Fields4Res_type'));
                //integer  ? page to present
                Fields4Res.page = Integer.valueOf(comdaC1MDT.get('Fields4Res_page'));
                //Decimal  ? pixels/%
                Fields4Res.x = Decimal.valueOf(comdaC1MDT.get('Fields4Res_x')); 
                //Decimal  ? pixels/%
                Fields4Res.y = Decimal.valueOf(comdaC1MDT.get('Fields4Res_y')); 
                //Decimal  ? pixels/%
                Fields4Res.width = Decimal.valueOf(comdaC1MDT.get('Fields4Res_width')); 
                 //Decimal  ? pixels/%
                Fields4Res.height = Decimal.valueOf(comdaC1MDT.get('Fields4Res_height'));
    
                Outbound_WSE_C1_Object.FullRequest FullReq = new Outbound_WSE_C1_Object.FullRequest();
                //String ?
                //FullReq.base64 = PoaIdToVersionData.get(POA.id); 
                // if(Test.isRunningTest()){
                //     FullReq.base64 = pdfBase64; 
                // }else{
                    FullReq.base64 = EncodingUtil.base64Encode([SELECT ContentDocument.LatestPublishedVersion.VersionData FROM ContentDocumentLink where LinkedEntityId in ( SELECT Id FROM Power_of_Attorney__c Where id =: POA.id )][0].ContentDocument.LatestPublishedVersion.VersionData);
                //}
                FullReq.documentName = POA.Name;
                FullReq.contactName = POA.Authorized_Contact_Details__r.Contact__r.Name;
                FullReq.contactMeans = POA.Authorized_Contact_Details__r.Email__c;
                //FullReq.contactMeans = POA.Authorized_Contact_Details__r.Mobile__c;
                FullReq.contactOTPMeans = POA.Authorized_Contact_Details__r.Mobile__c;
                //String ? מסך אחרי חתימה...
                //FullReq.redirectUrl = ''; 
                //Integer ? 0-% | 1-pixels
                FullReq.cordinateType = 0; //Integer.valueOf(comdaC1MDT.get('FullReq_cordinateType'));
                //Integer ? should be 2 
                FullReq.signatureType = Integer.valueOf(comdaC1MDT.get('FullReq_signatureType'));
                //String ? default user
                //FullReq.user = ''; 
                //String ? default user
                //FullReq.password = ''; 
                System.debug('Fields4Res ----> ' + JSON.serialize(Fields4Res));
                FullReq.fields.add(Fields4Res);

                
                //callout
                Outbound_WSE_C1_REST c1 = new Outbound_WSE_C1_REST (); 
                System.debug('entered C1   FullReq -----> ' + (JSON.serialize(FullReq)));
                HttpResponse res = c1.sendPOAForSignature(JSON.serialize(FullReq));
                System.debug('c1 res.getBody() ------> ' + JSON.Serialize(res.getBody()));
                if(res.getStatusCode() == 200){
                    Outbound_WSE_C1_REST.Response resp = new Outbound_WSE_C1_REST.Response(); 
                    resp = (Outbound_WSE_C1_REST.Response)JSON.deserialize(res.getBody(), Outbound_WSE_C1_REST.Response.class);
                    System.debug('c1 resp after JSON.deserialize: ------> ' + JSON.serialize(resp));                 
                    //update POA:
                    if(resp != null && resp.wrapperInternalId != null){ 
                    System.debug('c1 resp.wrapperInternalId: ------> ' + resp.wrapperInternalId );
                    Power_of_Attorney__c POA4Update = new Power_of_Attorney__c(id=POA.id, Id_Wes__c=resp.wrapperInternalId);
                    POAListForUpdate.add(POA4Update);
                }
                }
                else{
                    try {
                    Outbound_WSE_C1_REST.ResponseErr respErr = new Outbound_WSE_C1_REST.ResponseErr();
                    respErr = (Outbound_WSE_C1_REST.ResponseErr)JSON.deserialize(res.getBody(), Outbound_WSE_C1_REST.ResponseErr.class); 
                    System.debug('c1 ERROR. ------> res status: ' + res.getStatusCode() + '------> res.getBody(): ' + JSON.Serialize(res.getBody()));   
                    } catch (Exception ex) {
                        System.debug(ex);
                    }
                }
    
               
            }
            if(POAListForUpdate.size()>0){
                update POAListForUpdate;
            }
        }
    }
}