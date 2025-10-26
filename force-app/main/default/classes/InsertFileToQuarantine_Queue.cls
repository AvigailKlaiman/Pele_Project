public without sharing class InsertFileToQuarantine_Queue implements Queueable, Database.AllowsCallouts{

    public Map<Id, ContentVersion> contDocIdToVersionMap = new Map<Id, ContentVersion>();

    public InsertFileToQuarantine_Queue(Map<Id, ContentVersion> contDocIdToVersionMap) {
        this.contDocIdToVersionMap = contDocIdToVersionMap;
    }

    public void execute(QueueableContext context){
        System.debug('InsertFileToQuarantine_Queue.execute ='+Limits.getHeapSize());
        insertToQuarantine();      
    }

    public void insertToQuarantine(){
        AuthenticationDetail.OAuth oAuthDetail = AuthenticationDetail.authenticationDetail;
        System.debug('***oAuthDetail.access_token => '+oAuthDetail.access_token);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('POST');
        request.setEndpoint(oAuthDetail.instance_url + '/services/data/v50.0/sobjects/ContentDocumentLink');
        request.setHeader('Authorization', 'Bearer ' + oAuthDetail.access_token);
        request.setHeader('X-PrettyPrint', '1');
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(20000);

        System.debug('insertToQuarantine CURRENT USER: '+UserInfo.getUserId());
        List<ContentDocumentLink> contDocList = createContDocList();
        String body = (String)JSON.serialize(contDocList[0]).replace('"attributes":{"type":"ContentDocumentLink"},', '');
        System.debug('insertToQuarantine body: '+body);
        request.setBody(body);

        try{
            HttpResponse response = http.send(request);
            System.debug('**response: '+response.getBody());
            Map<String, Object> cdlRes = (Map<String, Object>)JSON.deserializeUntyped(response.getBody());
            //List<Object> cdlRes = (List<Object>)JSON.deserializeUntyped(response.getBody()); //In Fail variant
            System.debug('insertToQuarantine res: '+cdlRes);
            System.enqueueJob(new Outbound_OPSWAT(contDocIdToVersionMap));
        } catch (exception e) {
            System.debug('Error: An exception has been encountered while calling out to getAllJobs:  ' + e.getMessage());
        }

    }
    
    private List<ContentDocumentLink> createContDocList(){
        List<ContentDocumentLink> contDocList = new List<ContentDocumentLink>();
        QuarantineFolder__c qf = QuarantineFolder__c.getInstance();
        for(Id cDocId : contDocIdToVersionMap.keySet()){
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = cDocId;
            cdl.ShareType = 'I';
            cdl.Visibility = 'AllUsers';
            cdl.LinkedEntityId = qf.QuarantineFolder_ID__c;
            contDocList.add(cdl);
        }
        System.debug('createContDocList contDocList: '+contDocList);
        return contDocList;
    }
}