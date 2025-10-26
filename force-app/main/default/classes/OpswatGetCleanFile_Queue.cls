public with sharing class OpswatGetCleanFile_Queue implements Queueable, Database.AllowsCallouts{
    public String dataId;
    private ContentVersion cv;
    private Id contDocId;

    public OpswatGetCleanFile_Queue(ContentVersion cv, Id contDocId, String dataId) {
        this.dataId = dataId;
        this.cv = cv;
        this.contDocId = contDocId;
    }

    public void execute(QueueableContext context){ 
        Outbound_OPSWAT_Rest opswat = new Outbound_OPSWAT_Rest();

        ContentVersion contVersion = new ContentVersion(ContentDocumentId = contDocId, 
                                                        Title = cv.Title, 
                                                        PathOnClient = cv.PathOnClient, 
                                                        IsNeedToScun__c = false, 
                                                        IsOpswatAns__c = true);
        Outbound_OPSWAT_Rest.Response resClean = opswat.getCleanFileReq(dataId);
        if(resClean.status == 200){
            if (resClean != null && resClean.cdrfile != ''){
                contVersion.OPSWAT_Status__c = 'Renewed'; 
                contVersion.VersionData = EncodingUtil.base64Decode(resClean.cdrfile);
                // cvToInsert.add(contVersion);
                insert contVersion;
            }
        }
        else if(resClean.status == 401){ 
            contVersion.Description = 'Invalid Credentials'; 
            contVersion.VersionData = EncodingUtil.base64Decode('OPSWAT response code = 401 \n\n Invalid Credentials');
            System.debug('OPSWAT response code = 401 \n\n Invalid Credentials');
            insert contVersion;
        }
        else if(resClean.status == 500){
            contVersion.Description = 'Transaction Blocked or Failed'; 
            contVersion.VersionData = EncodingUtil.base64Decode('OPSWAT response code = 500 \n\n file scanned but blocked or failed');
            System.debug('OPSWAT response code = 500 \n\n file scanned but blocked or failed');
            insert contVersion;
        }
    }
}