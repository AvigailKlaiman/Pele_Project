public with sharing class LCSupplierApplication_Batch implements Database.Batchable<sObject>{
   
    public Database.QueryLocator start(Database.BatchableContext BC) {

        String statusHold = 'On Hold';

        String query = 'SELECT Id, Status__c, Request__c FROM Request_Per_Meter__c WHERE Status =: statusHold ';
        System.debug(query);
        return Database.getQueryLocator(query);
    }

     public void execute(Database.BatchableContext BC, List<Request_Per_Meter__c> requestPerMeterList) {
        Set<String> caseIdsSet = new Set<String>();
        for(Request_Per_Meter__c holdRequestPerMeter : requestPerMeterList){
            caseIdsSet.add(holdRequestPerMeter.Request__c);
            holdRequestPerMeter.Status__c = 'New';
        }

        List<Case> holdCaseList = [SELECT Id, Status FROM Case WHERE Id =:caseIdsSet AND Status = 'On Hold'];

        for(Case holdCase : holdCaseList){
            holdCase.Status = 'New';
        }

        Utils_Global_Functions.dmlOnObjectList(requestPerMeterList,'Request_Per_Meter__c','update');
        Utils_Global_Functions.dmlOnObjectList(holdCaseList,'Case','update');
        
    }    

    public void finish(Database.BatchableContext BC) {
    }

}