public with sharing class MarkMetersForMobility implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Status_First_Check__c, InMeterTestRange__c, Meter__r.Status__c, Meter__r.Meter_Type__c, request__r.RecordType.Name ' +
                       'FROM Request_per_meter__c ' +
                       'WHERE Status_First_Check__c = null ' +
                       'AND InMeterTestRange__c = TRUE ' +
                       'AND Meter__r.Status__c = \'Valid\' ' +
          			  'AND request__r.RecordType.Name = \'Mobility\'';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Request_Per_Meter__c> MetersList) {
        List<Request_per_meter__c> requestsToUpdate = new List<Request_per_meter__c>();
        
        for(Request_per_meter__c rpm : MetersList) {
            if(rpm.request__r.RecordType.Name == 'Mobility') {
                rpm.Status_First_Check__c = 'Valid';
                requestsToUpdate.add(rpm);
            }
            
        }
        
        if(requestsToUpdate.size() > 0) {
            Utils_Global_Functions.dmlOnObjectListWithLog(requestsToUpdate, 'Request_per_meter__c', 'update', 'MarkMetersForMobility', 'Batch');
        }
    }
    
    public void execute(SchedulableContext CS) {
        Database.executeBatch(new MarkMetersForMobility());
    }
    
    public void finish(Database.BatchableContext bc) {
    }
}