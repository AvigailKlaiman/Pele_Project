/**
 *  Batch to delete old records of Custom_Log__c
 */
global without sharing class LogServiceCleanup_Batch  implements 
                             Database.Batchable<sObject>, Database.Stateful, Schedulable {

    private static final String CM_FIELD_LOG_CLEANUP_BATCH_SIZE = 'Log_Cleanup_Batch_Size';
    private static final String CM_FIELD_LOG_CLEANUP_TRESHHOLD  = 'Log_Cleanup_TreshHold';                         

    global Integer scope_number         { get; set; }
    global Integer time_period_in_day   { get; set; }
    global String query                 { get; set; }

    global LogServiceCleanup_Batch() {
        
        Map<String, Integer> orgSettingMap = new Map<String, Integer>();

        for(Application_Setting__mdt  orgSetting : [
                                SELECT DeveloperName, Number_Value__c
                                FROM Application_Setting__mdt 
                                WHERE DeveloperName IN: new List<String>{CM_FIELD_LOG_CLEANUP_BATCH_SIZE, CM_FIELD_LOG_CLEANUP_TRESHHOLD}
                            ])
        {
            if(null != orgSetting.Number_Value__c) {
                orgSettingMap.put(orgSetting.DeveloperName, orgSetting.Number_Value__c.intValue());
            }
        } 

        if(!orgSettingMap.isEmpty()) {
            new LogServiceCleanupException('Application_Setting__mdt is not set !');
        }

        this.scope_number       = orgSettingMap.get(CM_FIELD_LOG_CLEANUP_BATCH_SIZE);
        this.time_period_in_day = orgSettingMap.get(CM_FIELD_LOG_CLEANUP_TRESHHOLD);
    }
    
    @testVisible
    private LogServiceCleanup_Batch(Integer time_period_in_day) {

        this.time_period_in_day = time_period_in_day; 

        DateTime timeLimit  = Datetime.now().addDays(-time_period_in_day);
        String timeLimitStr = timeLimit.format('YYYY-MM-dd') + 'T00:00:00Z';

        this.query = 'SELECT Id FROM Custom_Log__c WHERE CreatedDate <= ' + timeLimitStr; 
    }

    //Schedulable 
    global void execute(SchedulableContext SC) {
        Database.executeBatch( new LogServiceCleanup_Batch(this.time_period_in_day), this.scope_number);    
    }
    //Batch
    public Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug(query);
        return Database.getQueryLocator(query);
    }
    //Batch
    public void execute(Database.BatchableContext BC, List<sObject> scope) {

        Database.delete(scope, false);
    }    
    //Batch
    public void finish(Database.BatchableContext BC) {
    }

    public class LogServiceCleanupException extends Exception {}
}