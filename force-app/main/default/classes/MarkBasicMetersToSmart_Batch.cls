public with sharing class MarkBasicMetersToSmart_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {

    private static Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();

    public MarkBasicMetersToSmart_Batch() {
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        String preventBatchRunning = 'Not Existed Status'; // Filtering by this status - won't return any record.
        String smartMeter = '1';
        String basicMeter = '2';

        String queryStr = 'SELECT Id, Status__c, LastMeterReadTypeForMobility__c, LastMeterReadTypeForMobilityCD__c, Customer_Contract__c, Supplier_in_Settlement__r.Hanam_ID__c ' +
                          'FROM Meter__c ' +
                          'WHERE MeterReadType__c =: smartMeter ' +
                          'AND (LastMeterReadTypeForMobility__c =: basicMeter ' +
                          'OR LastMeterReadTypeForMobility__c = null) '+
                          'AND LastMeterReadTypeForMobilityCD__c < TODAY ' +
                          'AND Status__c = \'Valid\' ' +
                          'AND Supplier_in_Settlement__r.Hanam_ID__c != null ' +
                          'AND Supplier_in_Settlement__r.Hanam_ID__c != \'IECIL\'';
        
        if (!(businessDaysCalculation.Start_Date_End_Month_Basic_Checks__c <= Date.today() && businessDaysCalculation.First_Day_of_Next_Month__c > Date.today())) {
        	queryStr += ' AND Status__c =: preventBatchRunning';
            
        }
        return Database.getQueryLocator(queryStr);
    }

    public void execute(Database.BatchableContext bc, List<Meter__c> meterList){
        System.debug('##meterList==> ' + meterList);
        Set<Id> contractsIdSet = new Set<Id>();
        List<Meter__c> metersToUpdateList = new List<Meter__c>();
        List<Contract__c> contractsToUpdateList = new List<Contract__c>();

        for (Meter__c meter : meterList) {
            meter.LastMeterReadTypeForMobility__c = '1';
            meter.LastMeterReadTypeForMobilityCD__c = businessDaysCalculation.First_Day_of_Next_Month__c;
            metersToUpdateList.add(meter);
            contractsIdSet.add(meter.Customer_Contract__c);
        }

        for (Contract__c contr : [SELECT Id, ContainsSmartMeters__c FROM Contract__c WHERE Id IN: contractsIdSet]) {
            contr.ContainsSmartMeters__c = true;
            contractsToUpdateList.add(contr);
        }
        
        System.debug('###metersToUpdateList==> ' + metersToUpdateList);
        System.debug('###contractsToUpdateList==> ' + contractsToUpdateList);
        Utils_Global_Functions.dmlOnObjectListWithLog(metersToUpdateList, 'Meter__c', 'update', 'MarkBasicMetersToSmart_Batch', 'Batch');
        Utils_Global_Functions.dmlOnObjectListWithLog(contractsToUpdateList, 'Contract__c', 'update', 'MarkBasicMetersToSmart_Batch', 'Batch');
    }

    public void execute(SchedulableContext SC){
        Database.executeBatch(new MarkBasicMetersToSmart_Batch());
    }

    public void finish(Database.BatchableContext bc){

    }
}