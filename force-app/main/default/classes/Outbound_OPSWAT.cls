public with sharing class Outbound_OPSWAT implements Queueable, Database.AllowsCallouts{

    private ContentVersion cv; 
    private Id contDocId; 
    private Integer counter;
    private Boolean isScheduled = false;
    private Map<Id, ContentVersion> contDocIdToVersionMap = new Map<Id, ContentVersion>();
    public Map<Id, String> cvIdTocvOwnerEmail = new Map<Id, String>();
    public Map<Id, String> cvIdTocvOwnerProfile = new Map<Id, String>();
    public OrgWideEmailAddress[] oweaId = [SELECT Id FROM OrgWideEmailAddress WHERE Address =:Label.SenderEmail];
    public String ownerEmail;
    public String ownerProfile;
    public List<ContentVersion> cvToUpdate = new List<ContentVersion>();
    public List<ContentVersion> cvToInsert = new List<ContentVersion>();
    ENV__c env = ENV__c.getInstance();
    public final String END_POINT_URL_SCAN = 'callout:Opswat_' + env.Env_value__c + '/avbase64syncsf';

    public Outbound_OPSWAT(ContentVersion cv, Id contDocId, Integer counter){
        this.cv = cv;
        this.contDocId = contDocId;
        this.counter = counter;
        this.isScheduled = true;        
    }

    public Outbound_OPSWAT(Map<Id, ContentVersion> contDocIdToVersionMap){ 
        this.contDocIdToVersionMap = contDocIdToVersionMap;
    }

    public void execute(QueueableContext context){
        System.debug('Outbound_OPSWAT.execute');
        if(!isScheduled){
            Map<Id, Map<String, ContentVersion>> contDocToVersionMap = new Map<Id, Map<String, ContentVersion>>();
            Map<Id, ContentVersion> origCvToCvMap = new Map<Id, ContentVersion>();
            Map<Id, Id> idToContDocMap = new Map<Id, Id>();

            for (ContentVersion cv : contDocIdToVersionMap.values()){
                origCvToCvMap.put(cv.Related_Source_File__c, cv);
            }
    
            for (ContentVersion cv : [SELECT Id,  OwnerId, Owner.Email, Owner.Profile.Name, ContentDocumentId, VersionData, Title, IsLatest, IsNeedToScun__c, PathOnClient, Related_Source_File__c
                                     FROM ContentVersion
                                     WHERE Id IN: origCvToCvMap.keySet()]){
                idToContDocMap.put(cv.Id, cv.ContentDocumentId);
                cvIdTocvOwnerEmail.put(cv.Id, cv.Owner.Email);
                cvIdTocvOwnerProfile.put(cv.Id, cv.Owner.Profile.Name);
            }
                
            for (Id cvId : origCvToCvMap.keySet()){
                ContentVersion cv = origCvToCvMap.get(cvId);
                scanFile(cv, idToContDocMap.get(cv.Related_Source_File__c), 0);
            }
    
            if (cvToUpdate.size() > 0){
                Utils_Global_Functions.dmlOnObjectListWithLog(cvToUpdate, 'ContentVersion', 'update', 'Outbound_OPSWAT', 'Outbound');
            }
    
            if (cvToInsert.size() > 0){
                Utils_Global_Functions.dmlOnObjectListWithLog(cvToInsert, 'ContentVersion', 'insert', 'Outbound_OPSWAT', 'Outbound');
            }
        }else{
            if([Select Id, Owner.email, Owner.Profile.Name From contentDocument Where id=:contDocId].size()>0){
                List<contentDocument> querying_for_extra_details = ([Select Id, Owner.email, Owner.Profile.Name From contentDocument Where id=:contDocId]);
                ownerEmail=querying_for_extra_details[0].Owner.email;
                ownerProfile=querying_for_extra_details[0].Owner.Profile.Name;
            }else{
                ownerEmail = Label.SenderEmail;
            }
            scanFile(cv, contDocId, counter);
        }        
    }


    public void scanFile(ContentVersion cv, Id contDocId, Integer counter){
        Outbound_OPSWAT_Rest opswat = new Outbound_OPSWAT_Rest();
        Outbound_OPSWAT_Rest.Response res = opswat.scanFileReq(cv.VersionData, cv.Title);
        System.debug('execute res: ' + res);
        ContentVersion contVersion = new ContentVersion(ContentDocumentId = contDocId, 
                                                        Title = cv.Title, 
                                                        PathOnClient = cv.PathOnClient, 
                                                        IsNeedToScun__c = false, 
                                                        IsOpswatAns__c = true);
                                                        
        if (res != null){ 
            Integer retryNum = 0;               
            if (res.result == 0){
                if(res.cdr){//renewed if cdr =true then you need to get the new version of file
                System.enqueueJob(new OpswatGetCleanFile_Queue(cv,contDocId,res.data_id));
                    /*Outbound_OPSWAT_Rest.Response resClean = opswat.getCleanFileReq(res.data_id);
                    
                    if (resClean != null && resClean.cdrfile != ''){
                        contVersion.OPSWAT_Status__c = 'Renewed';
                        contVersion.VersionData = EncodingUtil.base64Decode(resClean.cdrfile);
                        cvToInsert.add(contVersion);
                    }*/
                } else {//good
                    contVersion.OPSWAT_Status__c = 'Clean';
                    contVersion.VersionData = cv.VersionData;
                    cvToInsert.add(contVersion);                        
                }
            } else if (res.result == 2000){//block
                contVersion.Id = cv.Related_Source_File__c;
                contVersion.OPSWAT_Status__c = 'Infected'; 
                contVersion.Title = cv.title + ' (This file detected as Infected file)';
                if(ownerProfile!='Formtitan user'){
                    sendEmailForInfectedFile(cv);
                }
                else if (cvIdTocvOwnerProfile.keySet().contains(cv.id)){
                    if(cvIdTocvOwnerProfile.get(cv.id)!='Formtitan user'){
                        sendEmailForInfectedFile(cv);
                    }
                }
                
                cvToUpdate.add(contVersion);
                
            } else {//3000 fail - retry after 1 minutes max 3 times   
                if(counter < 3){
                    Integer min = 1;//Integer.valueOf(System.Label.SyncPeleEveryXMinutes);
                    DateTime myDateTime = System.now().addMinutes(min);
                    Integer second = myDateTime.second();
                    Integer minute = myDateTime.minute();
                    Integer hour = myDateTime.hour();
                    Integer day = myDateTime.day();
                    Integer month = myDateTime.month();
                    Integer year = myDateTime.year(); 
                    String sch = second+' '+minute+' '+hour+' '+day+' '+month+' ? '+year;
                    Outbound_OPSWAT_Sched opswatSched = new Outbound_OPSWAT_Sched(cv, contDocId, counter + 1);
                    String jobID = system.schedule('ScunFile_'+contDocId+'_'+counter, sch, opswatSched);
                }                 
            }
        }
    }

    public void sendEmailForInfectedFile (ContentVersion cv){
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        String noNameFile  = '(קובץ ללא שם)';
        String cvOwnerEmail='';
        String PeleHeaderForFlowsRightAlign= Label.PeleHeaderForFlows.replace('<img', '<div style="text-align:right"><img');
        String PeleHeaderForFlowsRightAlign2= PeleHeaderForFlowsRightAlign.replace('"/>', '"/></div>');
        //
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        List<String> sendTo = new List<String>();
        if (ownerEmail==null) {
            cvOwnerEmail = cvIdTocvOwnerEmail.get(cv.Related_Source_File__c);
        }
        else{
            cvOwnerEmail=ownerEmail;
        }
        System.debug('cvOwnerEmail: ' + cvOwnerEmail);
        if(cvOwnerEmail != null){
            sendTo.add(cvOwnerEmail);
            mail.setToAddresses(sendTo);
            mail.setCharset('UTF-8');
            mail.setOrgWideEmailAddressId(oweaId[0].id); 
            mail.setSubject(Label.infectedFileMailSubject); //custom label is added to pele--qa and noga--qa 
            String body = PeleHeaderForFlowsRightAlign2 + '<br>' + Label.infectedFileMailNotification; //custom label is added to pele--qa and noga--qa
            List<String> params = new List<String>{cv.Title == null ? noNameFile:cv.Title};
            String messageBody = String.format(body, params);
            mail.setHtmlBody(messageBody);
            mails.add(mail);
        }
        if(mails.size()>0){
            List<Messaging.SendEmailResult> results = Messaging.sendEmail(mails);
            System.debug('sending email for infected file results: ' +results);
        }
    }
}