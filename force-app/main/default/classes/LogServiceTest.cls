@isTest
private class LogServiceTest {
    @isTest
    static void testListInsertLogSync() {

        LogService.LogEntryData data = new  LogService.LogEntryData();
        data.Agent             = '007'; 
        data.Type              = 'Inbound';
        data.Transaction_Id    = '00X-001';
        data.JSON_Request      = '{}}';
        data.JSON_Response     = '{{}';
        data.Start_Date        =  Datetime.now();
        data.End_Date          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time      = null;
        data.FROM_Source = 'SFDC';
        data.Message = 'Message';
        data.Service_Endpoint = 'Service_Endpoint';
        data.Service_Name     = 'Service_Name';
        data.Name             = 'Name';
        data.Message_Type	  = 'Info';

        LogService.insertLogSync(data, false);

        Test.startTest();
        LogService.commitAllLogs();
        Test.stopTest();

        System.assertEquals(1, [SELECT ID, Transaction_Id__c FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'].size());

    }

    @isTest
    static void testLogServiceCleanup_Batch2() {

        Custom_Log__c data = new  Custom_Log__c();
        data.Agent__c             = '007'; 
        data.Type__c                 = 'Inbound';
        data.Transaction_Id__c    = '00X-001';
        data.JSON_Request__c      = '{}';
        data.JSON_Response__c     = '{}';
        data.Start_Date__c        =  Datetime.now();
        data.End_Date__c          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time__c      = null;
        data.Message__c = 'Message';

        Custom_Log__c data2 = new  Custom_Log__c();
        data.Agent__c             = '007'; 
        data.Type__c                 = 'Inbound';
        data.Transaction_Id__c    = '00X-002';
        data.JSON_Request__c      = '{}';
        data.JSON_Response__c     = '{}';
        data.Start_Date__c        =  Datetime.now();
        data.End_Date__c          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time__c      = null;
        data.Message__c = 'Message';

        Database.insert(new List<Custom_Log__c> {data, data2});

        Test.StartTest();
        LogServiceCleanup_Batch batch = new LogServiceCleanup_Batch();
        batch.time_period_in_day = -1;
        batch.execute(null);
        Test.StopTest();

        List<Custom_Log__c> llog = [SELECT ID FROM Custom_Log__c];
        System.assertEquals(0, llog.size());
    }

    @isTest
    static void testLogServiceCleanup_Batch() {

        Custom_Log__c data = new  Custom_Log__c();
        data.Agent__c             = '007'; 
        data.Type__c                 = 'Inbound';
        data.Transaction_Id__c    = '00X-001';
        data.JSON_Request__c      = '{}';
        data.JSON_Response__c     = '{}';
        data.Start_Date__c        =  Datetime.now();
        data.End_Date__c          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time__c      = null;
        data.Message__c = 'Message';

        Custom_Log__c data2 = new  Custom_Log__c();
        data.Agent__c             = '007'; 
        data.Type__c                = 'Inbound';
        data.Transaction_Id__c    = '00X-002';
        data.JSON_Request__c      = '{}';
        data.JSON_Response__c     = '{}';
        data.Start_Date__c        =  Datetime.now();
        data.End_Date__c          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time__c      = null;
        data.Message__c = 'Message';

        Database.insert(new List<Custom_Log__c> {data, data2});

        Test.StartTest();
        ID batchprocessid = Database.executeBatch(new LogServiceCleanup_Batch(-1), 200);
        Test.StopTest();

        List<Custom_Log__c> llog = [SELECT ID FROM Custom_Log__c];
        System.assertEquals(0, llog.size());
    }


    @isTest
    static void testUpsertLogAsync() {

        LogService.LogEntryData data = new  LogService.LogEntryData();
        data.Agent             = '007'; 
        data.Type              = 'Inbound';
        data.Transaction_Id    = '00X-001';
        data.JSON_Request      = '{}';
        data.JSON_Response     = '{}';
        data.Start_Date        =  Datetime.now();
        data.End_Date          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time      = null;
        data.Message = 'Message';

        LogService.insertLogSync(data);

        List<Custom_Log__c> llog = [SELECT ID, Transaction_Id__c, Type__c  FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'];
        System.assertEquals(1, llog.size());
        System.assertEquals('Inbound', llog[0].Type__c);

        LogService.LogEntryData data2 = new  LogService.LogEntryData();
        data2.Type = 'Outbound';
        data2.Transaction_Id    = '00X-001';

        Test.startTest();
        LogService.upsertLogAsync(data2);
        Test.stopTest();

        llog = [SELECT ID, Transaction_Id__c, Type__c  FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'];
        System.assertEquals(1, llog.size());
        System.assertEquals('Outbound', llog[0].Type__c);

    }

    @isTest
    static void testinsertLogAsync() {

        LogService.LogEntryData data = new  LogService.LogEntryData();
        data.Agent             = '007'; 
        data.Type              = 'Inbound';
        data.Transaction_Id    = '00X-001';
        data.JSON_Request      = '{}';
        data.JSON_Response     = '{}';
        data.Start_Date        =  Datetime.now();
        data.End_Date          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time      = null;
        data.Message = 'Message';

        Test.startTest();
        LogService.insertLogAsync(data);
        Test.stopTest();

        System.assertEquals(1, [SELECT ID, Transaction_Id__c FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'].size());

    }

    @isTest
    static void testInsertLogSync() {

        LogService.LogEntryData data = new  LogService.LogEntryData();
        data.Agent             = '007'; 
        data.Type              = 'Inbound';
        data.Transaction_Id    = '00X-001';
        data.JSON_Request      = '{}';
        data.JSON_Response     = '{}';
        data.Start_Date        =  Datetime.now();
        data.End_Date          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time      = null;
        data.Message = 'Message';

        Test.startTest();
        LogService.insertLogSync(data);
        Test.stopTest();

        System.assertEquals(1, [SELECT ID, Transaction_Id__c FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'].size());

    }
    
    @isTest
    static void insertLogListSyncTest(){
        List<LogService.LogEntryData> logList = new List<LogService.LogEntryData>();
        
        LogService.LogEntryData data1 = new  LogService.LogEntryData();
        data1.Agent             = '007'; 
        data1.Type              = 'Inbound';
        data1.Transaction_Id    = '00X-001';
        data1.JSON_Request      = '{}';
        data1.JSON_Response     = '{}';
        data1.Start_Date        =  Datetime.now();
        data1.End_Date          =  Datetime.now().addMinutes(1);
        data1.Elapsed_Time      = null;
        data1.Message = 'Message';
        logList.add(data1);
        
        LogService.LogEntryData data2 = data1.clone();
        data2.Agent             = '008';
        data2.Message			= 'Message2';
        logList.add(data2);
        
        Test.startTest();
        LogService.insertLogListSync(logList);
        Test.stopTest();
        
        Set<String> agentSet = new Set<String>{'007', '008'};
        Map<String, Custom_Log__c> agentToCustomLogMap = new Map<String, Custom_Log__c>();
        
        for(Custom_Log__c cl : [SELECT Id, Type__c, Agent__c, Message__c  FROM Custom_Log__c WHERE Agent__c IN: agentSet]){
            agentToCustomLogMap.put(cl.Agent__c, cl);
        }
        
        System.assertEquals('Message', agentToCustomLogMap.get('007').Message__c);
        System.assertEquals('Message2', agentToCustomLogMap.get('008').Message__c);
    }

    @isTest
    static void testUpsertLogSync() {

        LogService.LogEntryData data = new  LogService.LogEntryData();
        data.Agent             = '007'; 
        data.Type              = 'Inbound';
        data.Transaction_Id    = '00X-001';
        data.JSON_Request      = '{}';
        data.JSON_Response     = '{}';
        data.Start_Date        =  Datetime.now();
        data.End_Date          =  Datetime.now().addMinutes(1);
        data.Elapsed_Time      = null;
        data.Message = 'Message';

        LogService.insertLogSync(data);

        List<Custom_Log__c> llog = [SELECT ID, Transaction_Id__c, Type__c  FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'];
        System.assertEquals(1, llog.size());
        System.assertEquals('Inbound', llog[0].Type__c);

        LogService.LogEntryData data2 = new  LogService.LogEntryData();
        data2.Type              = 'Outbound';
        data2.Transaction_Id    = '00X-001';

        Test.startTest();
        LogService.upsertLogSync(data2);
        Test.stopTest();

        llog = [SELECT ID, Transaction_Id__c, Type__c  FROM Custom_Log__c WHERE Transaction_Id__c = '00X-001'];
        System.assertEquals(1, llog.size());
        System.assertEquals('Outbound', llog[0].Type__c);

    }
}