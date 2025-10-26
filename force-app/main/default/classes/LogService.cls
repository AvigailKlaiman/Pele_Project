public without sharing class LogService {

    Enum Action {
        ACT_INSERT, ACT_UPSERT 
    }

    private static List <Custom_Log__c> logsList {
        get {
            if(null == logsList) {
                logsList = new List<Custom_Log__c>();
            }
            return logsList;
        }
        set;
    }

    private static Database.DmlOptions dmlOptions {
        get {
            if(null == DmlOptions) {
                DmlOptions = new Database.DmlOptions();
                DmlOptions.allowFieldTruncation = true;
                DmlOptions.optAllOrNone = false;
            }
            return DmlOptions;
        }
        set;
    }

    public static void insertLogSync(LogEntryData data) {
        insertLogSync(data,true);
    }

    // is used inside outboundService framework to solve the multiple callouts in one transaction problem
    public static void insertLogSync(LogEntryData data,Boolean insertImmediate) {
        if(insertImmediate){
            Database.insert(createCustomLog(data), dmlOptions);
        }
        else{
            logsList.add(createCustomLog(data));
        }

    }
    public static void commitAllLogs() {
        if(!logsList.isEmpty()) {
            Database.insert(logsList, dmlOptions);
        }
    }

    public static void insertLogAsync(LogEntryData data) {
        Custom_Log__c newCustomLog = createCustomLog(data);
        ID jobID = System.enqueueJob(new AsyncLogService(newCustomLog, Action.ACT_INSERT));
    }

    public static void upsertLogSync(LogEntryData data) {

        Database.upsert(createCustomLog(data), Custom_Log__c.Fields.Transaction_Id__c, false);
    }  

    // public static void insertLogListAsync(List<LogEntryData> dataList) {
    //     ID jobID = System.enqueueJob(new CreateCustomLog_Queue(dataList));
    //     List<Custom_Log__c> clList = new List<Custom_Log__c>();
    //     if(!dataList.isEmpty()){
    //         for(LogEntryData led : dataList){
    //             clList.add(createCustomLog(led));
    //         }
    //     }
    //     Database.insert(clList, false);
    // }

    public static void insertLogListSync(List<LogEntryData> dataList){
        List<Custom_Log__c> customLogToUpsertList = new List<Custom_Log__c>();
        for(LogEntryData data : dataList){
            System.debug('***data --> '+Limits.getHeapSize());
            Custom_Log__c custLog = createCustomLog(data);
            customLogToUpsertList.add(custLog);
        }
        Database.upsert(customLogToUpsertList, false); // Custom_Log__c.Fields.Transaction_Id__c,
    }

    public static void upsertLogAsync(LogEntryData data) {
        Custom_Log__c newCustomLog = createCustomLog(data);
        ID jobID = System.enqueueJob(new AsyncLogService(newCustomLog, Action.ACT_UPSERT));
    } 

    public without sharing class AsyncLogService implements Queueable {

        LogService.Action action;
        Custom_Log__c customLog;
        Database.DmlOptions dmlOptions;

        public AsyncLogService(Custom_Log__c customLog, LogService.Action action) {
            this.action     = action;
            this.customLog  = customLog;
            //this.dmlOptions = LogService.dmlOptions;
        }

        public void execute(QueueableContext context) {

            if(action == LogService.Action.ACT_INSERT) {
                Database.insert(this.customLog, LogService.dmlOptions);      
            }
            else if(action == LogService.Action.ACT_UPSERT) {
                Database.upsert(this.customLog, Custom_Log__c.Fields.Transaction_Id__c, false);
            }
        }
    }

    private static Custom_Log__c createCustomLog(LogEntryData data) {

        String dataJson = JSON.serialize(data);
        System.debug('heap size 6 '+Limits.getHeapSize());
        Map<String, Object> dataMap = (Map<String, Object>)JSON.deserializeUntyped(dataJson);
        Map<String, Object> newDataMap = new Map<String, Object>();

        for(String field : dataMap.keySet()) {
            String sfdField = field + '__c';
            newDataMap.put(sfdField, dataMap.get(field));
        }
        
        Custom_Log__c customLog = (Custom_Log__c)JSON.deserialize(JSON.serialize(newDataMap), Custom_Log__c.class);

        customLog.JSON_Request__c = jsonSerializePretty(customLog.JSON_Request__c);
        customLog.JSON_Response__c = jsonSerializePretty(customLog.JSON_Response__c);

        if(null == customLog.Elapsed_Time__c && null != customLog.Start_Date__c &&  null != customLog.End_Date__c) {
            customLog.Elapsed_Time__c = customLog.End_Date__c.getTime() - customLog.Start_Date__c.getTime();
        }

        return customLog;
    }

    private static String  jsonSerializePretty(String jsonStr) {

        String res = jsonStr;
        if(String.isNotBlank(jsonStr)) {
            try {
                res = JSON.serializePretty(JSON.deserializeUntyped(jsonStr));
            } catch (Exception exp) {
                //json is corrupt 
                res = jsonStr;
            }
        }

        return res;
    }

    /**
     * Inner class for input data to insert/upsert Custom Log 
     */
    public class LogEntryData {

        public String    Agent             { get; set; }
        public String    Type              { get; set; }
        public String    JSON_Request      { get; set; }
        public String    JSON_Response     { get; set; }
        public String    Message           { get; set; } 
        public String    Name              { get; set; } 
        public String    From_Source       { get; set; } 
        public String    Service_Endpoint  { get; set; } 
        public String    Service_Name      { get; set; } 
        public String    Transaction_Id    { get; set; } 
        public String    Message_Type      { get; set; }
        public DateTime  Start_Date        { get; set; }
        public DateTime  End_Date          { get; set; }
        public Integer   Elapsed_Time      { get; set; }
    }
}