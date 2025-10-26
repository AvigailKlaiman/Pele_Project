global with sharing class RequestPerMeterCheckBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts, Schedulable{
    public List<Outbound_ManamMeterValidation.Meter> metersArray = new List<Outbound_ManamMeterValidation.Meter>();
    Outbound_ManamMeterValidation.ArrayOfMeter arrayOfMeter = new Outbound_ManamMeterValidation.ArrayOfMeter();
    public String randomKey;
    public List<Meter__c> meterToUpdateList;

    global RequestPerMeterCheckBatch(){
        this.randomKey = Utils_Global_Functions.generateRandomKey(18);
        this.meterToUpdateList = new List<Meter__c>();
    }

    global Database.QueryLocator start(Database.BatchableContext bc){
        return DataBase.getQueryLocator([SELECT Id, Status__c, Short_Number__c, Status_Power_of_Attorney__c, Status_Reason__c, Meter__c, Meter_Code__c, Meter__r.Manam_RequestDate__c, Meter__r.Manam_RequestNumber__c
                                         FROM Request_Per_Meter__c
                                         WHERE Meter__c != null 
                                         AND (
                                             (Status_Reason__c = 'After First Check in Shoval') 
                                             OR 
                                             (Status_Reason__c = 'After Approved Power of Attorney' AND Request__r.Today_Is_7_Days_Before_Mobility__c = TRUE) 
                                         OR (Status_Reason__c = 'Pending Approval' AND (Request__r.StatusReason__c = 'Preliminary Tests Successfully Passed' OR Request__r.Today_Is_7_Days_Before_Mobility__c = TRUE))) 
                                         AND Meter__r.Status__c != 'Removed/Replaced']);
    }

    global void execute(Database.BatchableContext bc, List<Request_Per_Meter__c> reqPerMeterList){
        System.debug('reqPerMeterList LENGTH ' + reqPerMeterList.size());
        Set<Id> meterIds = new Set<Id>();
        for (Request_Per_Meter__c rpm : reqPerMeterList){
            System.debug('rpm ' + rpm);
            if(!meterIds.contains(rpm.Meter__c)){
                Outbound_ManamMeterValidation.Meter meter = new Outbound_ManamMeterValidation.Meter();
                meter.MeterCode = String.valueOf(rpm.Meter_Code__c);
                meter.MeterSerial = String.valueOf(rpm.Short_Number__c);
                metersArray.add(meter);

                meterToUpdateList.add(createMeterToUpdate(rpm.Meter__c));                
            }
            meterIds.add(rpm.Meter__c);
        }
    }

    global void finish(Database.BatchableContext bc){
        Outbound_ManamMeterValidation.MeterList meterList = new Outbound_ManamMeterValidation.MeterList();
        arrayOfMeter.Meter = metersArray;
        meterList.meterList = arrayOfMeter;
        System.enqueueJob(new RequestPerMeterCheck_Queue(meterToUpdateList, randomKey, meterList));
    }

    private Meter__c createMeterToUpdate(Id meterId){
        Meter__c meterToUpdate = new Meter__c();
        meterToUpdate.Id = meterId;
        meterToUpdate.Manam_RequestNumber__c = randomKey;
        meterToUpdate.Manam_RequestDate__c = DateTime.now();
        meterToUpdate.Status__c = 'In Review';

        return meterToUpdate;
    }

    global void execute(SchedulableContext SC){
        System.debug('RequestPerMeterCheckBatch.execute...');
        Database.executeBatch(new RequestPerMeterCheckBatch());
    }
}