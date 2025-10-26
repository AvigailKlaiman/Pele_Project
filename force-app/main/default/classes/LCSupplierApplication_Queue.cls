public with sharing class LCSupplierApplication_Queue implements Queueable, Database.AllowsCallouts {

    Boolean requestTypeMobility;
    Boolean requestTypeEndDeal;

    public LCSupplierApplication_Queue(Boolean requestTypeMobility, Boolean requestTypeEndDeal) {
        this.requestTypeMobility = requestTypeMobility;
        this.requestTypeEndDeal = requestTypeEndDeal;
    }

    public void execute(QueueableContext qc){
        String statusHold = 'On Hold';
        Set<String> caseIdsSet = new Set<String>();

        String queryStr = 'SELECT Id, Status__c, Status_Reason__c, Request__c FROM Request_Per_Meter__c WHERE Status__c =: statusHold';
        if(requestTypeMobility){
            queryStr += ' AND (Request__r.Record_Type_Name__c = \'Mobility\' AND Request__r.Deal_Start_Date__c = NEXT_N_MONTHS:2)';
        }
        if(requestTypeEndDeal){
            queryStr += ' AND (Request__r.Record_Type_Name__c =\'End_Deal\' AND Request__r.Requested_End_Deal_Date__c = THIS_MONTH)';
        }

        System.debug(queryStr);
        System.debug('Query result==>' + Database.query(queryStr));
        List<Request_Per_Meter__c> rpmList = Database.query(queryStr);

        for(Request_Per_Meter__c holdRequestPerMeter : rpmList){
            caseIdsSet.add(holdRequestPerMeter.Request__c);
            holdRequestPerMeter.Status__c = 'New';
            holdRequestPerMeter.Status_Reason__c = '';
        }

        List<Case> holdCaseList = [SELECT Id, Status, StatusReason__c FROM Case WHERE Id =: caseIdsSet AND Status = 'On Hold'];

        for(Case holdCase : holdCaseList){
            holdCase.Status = 'New';
            holdCase.StatusReason__c = '';
        }

        Utils_Global_Functions.dmlOnObjectList(rpmList, 'Request_Per_Meter__c', 'update');
        Utils_Global_Functions.dmlOnObjectList(holdCaseList, 'Case', 'update');
    }
}