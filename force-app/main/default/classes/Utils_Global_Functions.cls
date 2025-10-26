public with sharing class Utils_Global_Functions {

    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * updates / inserts ObjectList
        * DML Update/Insert sObject
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          15-12-2020
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */ 
        public static void dmlOnObjectList(List<sObject> sObjList, String sObjectType, String action){
            action = action == '' ? 'update' : action;
            Database.SaveResult[] srList;
            if(action == 'update'){
                srList = Database.update(sObjList, false);
            } else {
                srList = Database.insert(sObjList, false);
            }
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug(sObjectType+' fields that affected this error: ' + err.getFields());
                    }
                }
            }
        }
        
    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * updates / inserts ObjectList
        * DML Update/Insert sObject
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          25-04-2021
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */ 
        public static void dmlOnObjectListWithLog(List<sObject> sObjList, String sObjectType, String action, String source, String type){
            String errorDescr = '';
            action = action == '' ? 'update' : action;
            Database.SaveResult[] srList;
            if(action == 'update'){
                srList = Database.update(sObjList, false);
            } else {
                srList = Database.insert(sObjList, false);
            }
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    for(Database.Error err : sr.getErrors()) {
                        errorDescr = 'DML Exception '+err.getStatusCode() + ': ' + err.getMessage()+ ' ' +sObjectType+' fields that affected this error: ' + err.getFields() + '\n';                    
                    }
                } else {
                    System.debug('dmlOnObjectList SUCCSESS'+sr.getId());
                }
            }
            if(errorDescr != ''){
                LogService.LogEntryData clog = customLogMapping (source, errorDescr, type);
                LogService.insertLogSync(clog);
            }
        }
    
    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * generateRandomKey 
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          22-12-2020
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */
        public static String generateRandomKey(Integer keyLength){
            String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
            String randStr = '';
            while (randStr.length() < keyLength) {
                Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
                randStr += chars.substring(idx, idx+1);
            }
            return randStr;
        }
    
    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * generateRandomNumber 
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          22-12-2020
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */
        public static String generateRandomNumber(Integer length) {
            String str = string.valueof(Math.abs(Crypto.getRandomLong()));
            String randomNumber = str.substring(0, length);
            system.debug('Random Number-' + randomNumber);
            return randomNumber; 
        }
    
    
    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * insertLogTrigger 
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          31-01-2021
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */
        public static void insertLogTrigger(String errorDesc, String triggerClassName){
    
            LogService.LogEntryData data = new  LogService.LogEntryData();
            data.Agent             = UserInfo.getName();
            data.Type              = 'Trigger'; 
            data.FROM_Source       = triggerClassName; 
            data.Message           = errorDesc;
            data.Start_Date        = Datetime.now();
            LogService.insertLogSync(data);
        }  
    
        public static void insertLogWebService(String message, String messageType, String webServiceName, String serviceEndpoint, String serviceName, String requestBody){
            LogService.LogEntryData data = new LogService.LogEntryData();
            data.Agent = UserInfo.getName();
            data.Type = 'Inbound'; 
            data.FROM_Source = webServiceName; 
            data.Message = message;
            data.Message_Type = messageType;
            data.Start_Date = Datetime.now();
            data.Service_Endpoint = serviceEndpoint;
            data.Service_Name = serviceName;
            data.JSON_Request = requestBody;
            LogService.insertLogSync(data);
        }
    
        public static void insertLogCallout (String message, String messageType, String webServiceName, String res, String req, String serviceEndpoint){
            LogService.LogEntryData data = new LogService.LogEntryData();
            data.Agent = UserInfo.getName();
            data.Type = 'Outbound';
            data.Start_Date = Datetime.now();
            data.message = message;
            data.Message_Type = messageType;
            data.From_Source = webServiceName;
            data.Service_Name = serviceEndpoint;
            data.JSON_Request = req;
            data.JSON_Response = res;
            LogService.insertLogSync(data);
        }

        public static void insertListLogCallout (List<ShovalUpdateDataBatch.ErrorData> errorDataList){

            List<LogService.LogEntryData> dataList = new List<LogService.LogEntryData>();
            for(ShovalUpdateDataBatch.ErrorData errData : errorDataList){
                LogService.LogEntryData data = new LogService.LogEntryData();
                data.Agent = UserInfo.getName();
                data.Type = 'Outbound';
                data.Start_Date = Datetime.now();
                data.message = errData.message;
                data.Message_Type = errData.messageType;
                data.From_Source = errData.webServiceName;
                data.Service_Name = errData.serviceEndpoint;
                data.JSON_Request = errData.req;
                data.JSON_Response = errData.res;
                dataList.add(data);
            }
        LogService.insertLogListSync(dataList);
    }
    
        public static LogService.LogEntryData customLogMapping (String source, String error, String type){
            LogService.LogEntryData data = new LogService.LogEntryData();
            data.Agent = UserInfo.getName();
            data.Start_Date = Datetime.now();
            data.Type = type; 
            data.FROM_Source = source; 
            data.Message = error;
            return data;
        }

        public without sharing class WithoutSharingWrapper {
            public List<SObject> getRecords(String query) {
                return Database.query(query);
            }
        } 

    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * assginOwnerQueueUtils 
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Ester Zargari          <ezargari@deloitte.co.il>
        * @created          11-12-2023
        * @modifiedBy       
        * @modifiedIn       
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */
 
        public static Map<String,String> assginOwnerQueueUtils(List<sObject> newList){

            Set<String> supplierIdsSet = new Set<String>();
            Map<String,String> supplierQueueIDMap = new Map<String,String>();
    
            for(sObject sObj : newList){
                supplierIdsSet.add((String) sObj.get('Supplier__c'));
            }
            for(Account supplierAcc : [SELECT SupplierQueueId__c FROM Account WHERE Id IN: supplierIdsSet]){
                supplierQueueIDMap.put(supplierAcc.Id, supplierAcc.SupplierQueueId__c);
            }
            return supplierQueueIDMap;
        }
    
    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * Updates Cases and related Requests per meter.
        * Flow to Code conversion. 
        * ───────────────────────────────────────────────────── ─────────────────────────────────────────
        * @author           Maxim Taran          <mtaran@deloitte.co.il>
        * @created          07-03-2024
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */

        public static void requestsUpdateForFlowToCodeUtils(List<Case> caseList, String className){
            Set<String> meterTypeFromMeterRelevantSet = new Set<String>{'Main', 'ראשי'};
            List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
            Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
            Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();

            for (Case cs : caseList) {
                System.debug('##cs==> ' + cs);
                cs.Status = 'New';
                cs.StatusReason__c = '';
                caseIdToCaseMap.put(cs.Id, cs);
            }

            for (Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c, Request__c, Meter__c, Meter_Type_from_meter__c FROM Request_Per_Meter__c WHERE Request__c IN: caseIdToCaseMap.keySet()]){
                if (!caseIdToRPMListMap.containsKey(rpm.Request__c)){
                    caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
                }
                caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
            }

            for (String key : caseIdToRPMListMap.keySet()) {
                for (Request_Per_Meter__c rpm : caseIdToRPMListMap.get(key)) {
                    if (meterTypeFromMeterRelevantSet.contains(rpm.Meter_Type_from_meter__c) || rpm.Meter_Type_from_meter__c == null || rpm.Meter_Type_from_meter__c == 'Error' || rpm.Meter__c == null) {
                        System.debug('##if_rpm==> ' + rpm);
                        rpm.Status__c = 'New';
                        rpm.Status_Reason__c = '';
                    } else if (!meterTypeFromMeterRelevantSet.contains(rpm.Meter_Type_from_meter__c) && rpm.Meter__c != null && rpm.Meter_Type_from_meter__c != 'Error') {
                        System.debug('##else_if_rpm==> ' + rpm);
                        rpm.Status__c = 'Pending Approval';
                        rpm.Status_Reason__c = 'Pending Approval';
                    }
                    rpmToUpdateList.add(rpm);
                }
            }
            System.debug('##cases_to_update==> ' + caseIdToCaseMap.values());
            System.debug('##rpm_to_update==> ' + rpmToUpdateList);
            dmlOnObjectListWithLog(caseIdToCaseMap.values(), 'Case', 'update', className, 'Queue');
            dmlOnObjectListWithLog(rpmToUpdateList, 'Request_Per_Meter__c', 'update', className, 'Queue');
        }
    }