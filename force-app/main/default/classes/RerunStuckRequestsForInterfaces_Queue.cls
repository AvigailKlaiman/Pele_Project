public with sharing class RerunStuckRequestsForInterfaces_Queue implements Queueable{

    private String flowName;
    private static ENV__c env = ENV__c.getInstance();

    public RerunStuckRequestsForInterfaces_Queue(String flowName) {
        this.flowName = flowName;
    }

    public void execute(QueueableContext qc){
        if (env.Env_value__c != 'DEV') {
            Id caseMobilityRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
            String status = 'In Process';
            String statusReason = 'Data Submitted Successfully';

            String queryStr = 'SELECT Id, Status, StatusReason__c '+
                              'FROM Case '+
                              'WHERE Status =: status';
            if (flowName == 'RerunS2ofRequests') {
                queryStr += ' AND StatusReason__c = null';
            }else if (flowName == 'ReqStuckDataSubmittedSuccessfully') {
                queryStr += ' AND RecordTypeId =: caseMobilityRTId AND S3_Succeeded__c = false AND StatusReason__c =: statusReason AND CreatedDate < TODAY';
            }

            List<Case> caseList = Database.query(queryStr);

            Utils_Global_Functions.requestsUpdateForFlowToCodeUtils(caseList, flowName);

        }

        
    }
}