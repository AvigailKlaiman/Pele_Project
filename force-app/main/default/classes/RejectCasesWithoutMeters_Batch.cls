public with sharing class RejectCasesWithoutMeters_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {

    public RejectCasesWithoutMeters_Batch() {
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        String status = 'New';

        String queryStr = 'SELECT Id, Comments__c, Status, StatusReason__c '+
                          'FROM Case '+
                          'WHERE Status =: status '+
                          'AND Total_Meters__c = 0';

        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Case> caseList){
        List<Case> caseToUpdateList = new List<Case>();
        for (Case cs : caseList) {
            cs.Status = 'Close';
            cs.StatusReason__c = 'Not all mandatory fields have comed';
            caseToUpdateList.add(cs);
        }
        TriggerHandler.bypass('CaseTriggerHandler');
        Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'RejectCasesWithoutMeters_Batch', 'Batch');
        TriggerHandler.clearBypass('CaseTriggerHandler');
    }

    public void execute(SchedulableContext SC){
        Database.executeBatch(new RejectCasesWithoutMeters_Batch());
    }

    public void finish(Database.BatchableContext bc){
    }
}