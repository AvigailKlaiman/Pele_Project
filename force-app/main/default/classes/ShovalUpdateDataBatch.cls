global with sharing class ShovalUpdateDataBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{

    private static ENV__c env = ENV__c.getInstance();
    global Datetime lastApproveMobilityRun;
    global String fastMobilityOnOff;
    global Map<Id, List<Request_Per_Meter__c>> caseIdToRMPListMap = new Map<Id, List<Request_Per_Meter__c>>();
    private Map<String, String> serviceErrorMap = new Map<String, String>();
    private Map<String, String> caseNumberToErrorMessage = new Map<String, String>();
	// private List<Case> caseToUpdateList = new List<Case>();
    
    public ShovalUpdateDataBatch(Map<Id, List<Request_Per_Meter__c>> caseIdToRMPListMap) {
        this.caseIdToRMPListMap = caseIdToRMPListMap;
        prepareData();
    }
    public ShovalUpdateDataBatch(Datetime lastApproveMobilityRun) {
        this.lastApproveMobilityRun = lastApproveMobilityRun;
        prepareData();
    }
    public ShovalUpdateDataBatch(Datetime lastApproveMobilityRun, String fastMobilityOnOff) {
        this.lastApproveMobilityRun = lastApproveMobilityRun;
        this.fastMobilityOnOff = fastMobilityOnOff;
        prepareData();
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        if (!Test.isRunningTest()) {
            fastMobilityOnOff = System.Label.Fast_Mobility_On_Off;
        }
        Set<String> relevantStatusSet = new Set<String>{'In Process', 'Close', 'Mobility Completed'};
        String preventS2RunInDEVenv = 'Not Existed Status'; // Filtering by this status - won't return any record.
        System.debug('###caseIdToRMPListMap==> ' + caseIdToRMPListMap);
        System.debug('###lastApproveMobilityRun==> ' + lastApproveMobilityRun);

        String query = 'SELECT Id, CaseNumber, Record_Type_Name__c, Status, Mobility_Due_Customer_Exchange__c, Supplier_in_Settlement__r.Supplier__r.ID_BN__c, Contact_Email__c, '
                        + 'Contact_Mobile_Phone__c, Deal_Start_Date__c, Contract_Number__c, Contact_Id__c, Identification_Number__c, Supplier_in_Settlement__r.Hanam_ID__c, '
                        + 'Supplier_in_Settlement__r.ShovalSupplierCode__c, StatusReason__c, Contact_First_Name__c, Contact_Last_Name__c, HistoricalDistributorID__c '
                        + 'FROM Case '
                        + 'WHERE Total_Meters__c != 0 '
                        + 'AND (NOT (Record_Type_Name__c = \'End Deal\' AND Customer_exchange_or_Contract_Terminatio__c = true))';
        if (env.Env_value__c != 'DEV') {
            if (!caseIdToRMPListMap.isEmpty() && lastApproveMobilityRun == null) {
                Set<Id> caseIdsFromMap = caseIdToRMPListMap.keySet();
                query += ' AND Id IN: caseIdsFromMap';
            } else if (caseIdToRMPListMap.isEmpty() && lastApproveMobilityRun != null) {
                if (fastMobilityOnOff == 'On') {
                    relevantStatusSet.add('Approved');
                }
                query += ' AND LastModifiedDate >=: lastApproveMobilityRun' +
                         ' AND Status IN: relevantStatusSet';
            }
        } else { //If ENV value is 'DEV' - we prevent S2 running.
            query += ' AND Status =: preventS2RunInDEVenv';
        }

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<Case> caseList){
        System.debug('@@@caseList: ' + caseList);
        System.debug('heap size 1 '+Limits.getHeapSize());
        Set<String> caseNumberSet = new Set<String>();        
        Map<Id, Case> caseMap = new Map<Id, Case>();
        Map<String, String> caseNumberToErrorMap = new Map<String, String>();
        List<Case> caseToUpdateList = new List<Case>();
        List<Custom_Log__c> customLogToUpsertList = new List<Custom_Log__c>();

        for(Case cs : caseList){
            if((cs.HistoricalDistributorID__c == null || cs.HistoricalDistributorID__c == '' || cs.HistoricalDistributorID__c == 'IECIL')){
                caseMap.put(cs.Id, cs);
            }
        }

        if (lastApproveMobilityRun != null) {
            for(Request_Per_Meter__c rpm : [SELECT Id, Meter_Code__c, Request__c, Short_Number__c FROM Request_Per_Meter__c WHERE Request__c IN: caseMap.keySet()]){
                if (!caseIdToRMPListMap.containsKey(rpm.Request__c)) {
                    caseIdToRMPListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
                }
                caseIdToRMPListMap.get(rpm.Request__c).add(rpm);
            }
        }

        System.debug('@@@caseMap: ' + caseMap);
        System.debug('@@@caseIdToRMPListMap: ' + caseIdToRMPListMap);
        System.debug('heap size 2 '+Limits.getHeapSize());
        Outbound_ShovalUpsertData_SOAP.CasesReq_element casesReq = new Outbound_ShovalUpsertData_SOAP.CasesReq_element();
        Outbound_ShovalUpsertData_SOAP.HTTPS_Port req = new Outbound_ShovalUpsertData_SOAP.HTTPS_Port(); 
        Outbound_ShovalUpsertData_SOAP.Cases_element[] res = new List<Outbound_ShovalUpsertData_SOAP.Cases_element>();
        Outbound_ShovalUpsertData_SOAP.CaseReq_element[] casesReqList = new List<Outbound_ShovalUpsertData_SOAP.CaseReq_element>();

        for(Id caseId : caseMap.keySet()){  
            List<Outbound_ShovalUpsertData_SOAP.MoneReq_element> moneReqElementList = new List<Outbound_ShovalUpsertData_SOAP.MoneReq_element>();
            if (caseIdToRMPListMap.containsKey(caseId)) {
                for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(caseId)){
                    System.debug('@@@@@@@rpm: ' + rpm.Meter_Code__c + ' @@@RPM@@@' + rpm.Short_Number__c);
                    Outbound_ShovalUpsertData_SOAP.MoneReq_element moneReqElement = new Outbound_ShovalUpsertData_SOAP.MoneReq_element();
                    moneReqElement.DeviceCategory = rpm.Meter_Code__c;
                    moneReqElement.DeviceSerial = rpm.Short_Number__c;
                    moneReqElementList.add(moneReqElement);
                }
            }else{
                Outbound_ShovalUpsertData_SOAP.MoneReq_element moneReqElement = new Outbound_ShovalUpsertData_SOAP.MoneReq_element();
                moneReqElement.DeviceCategory = null;
                moneReqElement.DeviceSerial = null;
                moneReqElementList.add(moneReqElement);
            }
            System.debug('@@@moneReqElementList 38: ' + JSON.serialize(moneReqElementList));
            casesReqList.add(createCaseReqElement(caseId, moneReqElementList, caseMap));
        }
        System.debug('@@@@@@@casesReqList: ' + casesReqList);
        System.debug('heap size 3 '+Limits.getHeapSize());
        casesReq.CaseReq = casesReqList;
        res = req.ChangeOfSupplierRequest_Bulk_In(casesReq);
        String reqStr = JSON.serialize(casesReq);
        String resStr = JSON.serialize(res);
        List<ShovalUpdateDataBatch.ErrorData> errorDataList = new List<ShovalUpdateDataBatch.ErrorData>();
        for(Outbound_ShovalUpsertData_SOAP.Cases_element csElem : res){
            for(Outbound_ShovalUpsertData_SOAP.Monim_element monimElem : csElem.Case_x.Monim){
                if(monimElem.Mone.ErrorCode != null && monimElem.Mone.ErrorCode != '0'){
                    String errorMessage = 'Error Code: ' + monimElem.Mone.ErrorCode + ', Device Category: ' + monimElem.Mone.DeviceCategory + ', Device Serial: ' + monimElem.Mone.DeviceSerial + ', Status: ' + monimElem.Mone.Status;
                    Custom_Log__c customLog = new Custom_Log__c();
                    customLog.Agent__c = UserInfo.getName();
                    customLog.Type__c = 'Outbound';
                    customLog.Start_Date__c = Datetime.now();
                    customLog.Message__c = errorMessage;
                    customLog.Message_Type__c = 'Error';
                    customLog.From_Source__c = 'ShovalUpdateDataBatch';
                    customLog.Service_Name__c = 'http://sap.com/xi/WebService/soap1.1';
                    customLog.JSON_Request__c = reqStr;//reqStr;
                    customLog.JSON_Response__c = resStr;//resStr;
                    customLogToUpsertList.add(customLog);
                    /*ShovalUpdateDataBatch.ErrorData errData = new ShovalUpdateDataBatch.ErrorData();
                    errData.message = errorMessage;
                    errData.messageType ='Error';
                    errData.webServiceName ='ShovalUpdateDataBatch';
                    errData.res = JSON.serialize(req.ChangeOfSupplierRequest_Bulk_In(casesReq));//resStr;
                    errData.req = JSON.serialize(casesReq);//reqStr;
                    errData.serviceEndpoint = 'http://sap.com/xi/WebService/soap1.1';
                    errorDataList.add(errData);
                    System.debug('@@@@@@@monimElem.Mone.ErrorCode: ' + monimElem.Mone.ErrorCode);
                    System.debug('@@@@@@@serviceErrorMap: ' + serviceErrorMap);*/
                    if(serviceErrorMap.containskey(monimElem.Mone.ErrorCode)){
                        caseNumberToErrorMap.put(csElem.Case_x.RequestID, serviceErrorMap.get(monimElem.Mone.ErrorCode));
                    }
                    if(errorMessage.contains('Error Code: IEC')){
//                        caseNumberToErrorMessage.put(csElem.Case_x.RequestID, errorMessage.removeStart('Error Code: '));
                        caseNumberToErrorMessage.put(csElem.Case_x.RequestID, monimElem.Mone.ErrorCode);
                    }
                }
            }
        }
        System.debug('heap size 4 '+Limits.getHeapSize());
        // Database.upsert(customLogToUpsertList, Custom_Log__c.Fields.Transaction_Id__c, false);
        Utils_Global_Functions.dmlOnObjectList(customLogToUpsertList, 'Custom_Log__c', 'insert');
        //Utils_Global_Functions.insertListLogCallout(errorDataList);
        System.debug('heap size 5 '+Limits.getHeapSize());

        for(Case cs : caseList){
            Case caseToUpdate = new Case();
            caseToUpdate.Id = cs.Id;
            if(caseNumberToErrorMessage.containsKey(cs.CaseNumber)){
                caseToUpdate.Error_Code_From_Shoval__c = caseNumberToErrorMessage.get(cs.CaseNumber);
            }
              if(caseNumberToErrorMap.containsKey(cs.CaseNumber) && cs.Status == 'In Process'){
                  caseToUpdate.Status = 'Close';
                  caseToUpdate.StatusReason__c = caseNumberToErrorMap.get(cs.CaseNumber);
                  caseToUpdate.Last_S2_Run__c = Datetime.now();
                caseToUpdateList.add(caseToUpdate);
            } else {
                caseToUpdate.Last_S2_Run__c = Datetime.now();
                caseToUpdateList.add(caseToUpdate);
            }          
        }
        if (!caseToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectList(caseToUpdateList, 'Case', 'update');
        }
    }

    global void finish(Database.BatchableContext bc){
        // Utils_Global_Functions.dmlOnObjectList(caseToUpdateList, 'Case', 'update');
    }

    private void prepareData(){

        List<Service_Error_Mapping__mdt> serviceErrorMdtList = Service_Error_Mapping__mdt.getall().values();
        for(Service_Error_Mapping__mdt sem : serviceErrorMdtList){
            if(sem.Is_Close_Case__c){
                serviceErrorMap.put(sem.Error_Code__c, sem.Status_Reason__c);
            }
        }
    }

    private Outbound_ShovalUpsertData_SOAP.CaseReq_element createCaseReqElement(Id caseId, List<Outbound_ShovalUpsertData_SOAP.MoneReq_element> moneReqElementList, Map<Id, Case> caseMap){
        Outbound_ShovalUpsertData_SOAP.CaseReq_element caseReqElement = new Outbound_ShovalUpsertData_SOAP.CaseReq_element();      
        Outbound_ShovalUpsertData_SOAP.MonimReq_element MonimReq = new Outbound_ShovalUpsertData_SOAP.MonimReq_element();

        if(caseMap.get(caseId) != null){
            Case cs = caseMap.get(caseId);
            System.debug('@@@cs: ' + cs);
           
            caseReqElement.RequestID = cs.CaseNumber;
            if (cs.Record_Type_Name__c == 'Information') {
                caseReqElement.RequestType = 'A';
            } else if(cs.Record_Type_Name__c == 'Mobility' && cs.Mobility_Due_Customer_Exchange__c == true){
                caseReqElement.RequestType = 'C';
            } else {
                caseReqElement.RequestType = 'B';
            }
            caseReqElement.RequestCategory = cs.Record_Type_Name__c == 'Information' ? '' : cs.Status == 'Mobility Completed' || (cs.StatusReason__c == 'Mobile to Default Provider' && cs.Status == 'End Deal Completed') ? '2' : (cs.Status == 'In Process' || cs.Status == 'Approved') ? '1' : '3'; //'In Process', 'Approved', 'Close'
            caseReqElement.ContractAccountNumber = cs.Contract_Number__c;
            caseReqElement.BPID = cs.Identification_Number__c;
            caseReqElement.SupplierID = cs.Record_Type_Name__c == 'End_Deal' ? 'IECIL' : cs.Supplier_in_Settlement__r.ShovalSupplierCode__c;
            caseReqElement.ContactID = cs.Contact_Id__c;
            caseReqElement.ContactMail = cs.Contact_Email__c;
            caseReqElement.ContactPhone = cs.Contact_Mobile_Phone__c;
            caseReqElement.ContactFirstName = cs.Contact_First_Name__c;
            caseReqElement.ContactLastName = cs.Contact_Last_Name__c;
            
            if(cs.Deal_Start_Date__c != null ){
                String day = String.valueOf(cs.Deal_Start_Date__c.day()).leftPad(2, '0');
                String month = String.valueOf(cs.Deal_Start_Date__c.month()).leftPad(2, '0');
                String year = String.valueOf(cs.Deal_Start_Date__c.year());
                caseReqElement.StartDate = day+month+year;
            } else {
                caseReqElement.StartDate = '';
            }
            MonimReq.MoneReq = moneReqElementList;
            caseReqElement.MonimReq = MonimReq;
            System.debug('@@@moneReqElementList 73: ' + JSON.serialize(moneReqElementList));
        }
        return caseReqElement;
    }


    public class ErrorData{
        public String message;
        public String messageType;
        public String webServiceName;
        public String res;
        public String req;
        public String serviceEndpoint;
    }
}