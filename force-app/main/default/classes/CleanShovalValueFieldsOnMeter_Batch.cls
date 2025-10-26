global with sharing class CleanShovalValueFieldsOnMeter_Batch implements Database.Batchable<sObject>, Schedulable{

    private static Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();

    global Database.QueryLocator start(Database.BatchableContext bc){
        String preventBatchRunning = 'Not Existed Status'; // Filtering by this status - won't return any record.
        String query = 'SELECT Id, PredealReadDate__c, PredealFailurereason__c '+
                       'FROM Meter__c '+ 
                       'WHERE (PredealReadDate__c != null '+
                       'OR PredealFailurereason__c != null)';

        if (businessDaysCalculation.Day_7_of_the_month__c != Date.today()) {
            query += ' AND Status__c =: preventBatchRunning';
        }
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<Meter__c> scope){

        for(Meter__c meterToUpdate : scope){
            meterToUpdate.PredealReadDate__c = null;
            meterToUpdate.PredealFailurereason__c = '';
        }
        Database.SaveResult[] saveResultArray = Database.update(scope, false);

    }
    global void finish(Database.BatchableContext bc){
    
    }

    global void execute(SchedulableContext SC) {
        Database.executeBatch(new CleanShovalValueFieldsOnMeter_Batch());
    }
}