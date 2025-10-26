/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
// Test: LCSupplierApplicationFormTest
public without sharing class LCSupplierApplicationFormController implements ILCController {
    public Integer counteri=0;
    Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();
    public class LCSupplierApplicationFormException extends Exception {}
    public class LCSupplierApplicationFormSettlementException extends Exception {}
    public class LCSupplierApplicationFormReqTypeException extends Exception {}
    
    public LCResponse executeAction(Map<String, Object> params) {
        String actionName = (String) params.get('actionName');
        switch on actionName {
            when 'getFormDetails' {
                return this.getFormDetails();
            }
            when 'prepareApplication' {
                return this.prepareApplication(
                    (String) params.get('requestType'),
                    (String) params.get('settlementId'));
            }
            when 'uploadFile' {
                return this.uploadFile(
                    (String) params.get('base64Str'),
                    (String) params.get('requestType'),
                    (String) params.get('applicationId')
                );
            }
            when 'submitRecord' {
                System.debug('**** params.get(data) => ' + params.get('data'));
                // List<Object> records  =  (List<Object>) JSON.deserializeUntyped((String)params.get('data'));
                // System.debug('**** tttt => ' + tttt);
                return this.submitRecord(
                    (String) params.get('requestType'),
                    (String) params.get('applicationId'),
                    (String) params.get('typeOfRequest'),
                    //(Map<String, Object>) JSON.deserializeUntyped((String) params.get('data')));
                    (List<Object>) JSON.deserializeUntyped((String)params.get('data')));
                    //(List<Object>) JSON.deserializeUntyped((String)params.get('data')));
            }
            // when 'runJob' {
            //     return this.runJob(
            //         (String) params.get('requestType'),
            //         (String) params.get('applicationId')
            //     );
            // }
            when else {
                throw new LCSupplierApplicationFormException('UNKNOWN ACTION: ' + actionName);
            }
        }
    }
  
    private LCResponse getFormDetails() {
        LCSupplierApplicationFormService.FormDetails formDetails = LCSupplierApplicationFormService.getInstance().getFormDetails();
        return new LCResponse(formDetails);
    }

    private LCResponse prepareApplication(String requestType, String settlementId) {
        Supplier_Application__c application = LCSupplierApplicationFormService.getInstance(requestType).prepareApplication(settlementId);
        System.debug('###prepareApplication application===>' + application);
        return new LCResponse(application.Id);
    }

    private LCResponse uploadFile(String base64Str, String requestType, String applicationId) {
        System.debug('uploadFile 69'+requestType+applicationId);
        Id documentId = LCSupplierApplicationFormService.getInstance(requestType, applicationId).uploadFile(base64Str);
        return new LCResponse(documentId);
    }

    public LCResponse submitRecord(String requestType, String applicationId, String typeOfRequest, List<Object> records) {
        System.debug('#requestType===> ' + requestType+'#applicationId===> ' + applicationId+'#records===> ' + records+'#typeOfRequest===> ' + typeOfRequest);
        Set<String> processedFields = new Set<String>();
        Map<String, CSVMapping__mdt> csvMapping = CSVMappingService.getInstance(requestType).getCSVMapping();
        Map<String, Map<String, String>> fieldNamesMap = CSVMappingService.getInstance(requestType).getFieldNamesMap();
        Set<String> contractNumberSet = new Set<String>();
        String fieldName;
        String contractNumberField = fieldNamesMap.get('Case').get('Contract_Number__c');
        Savepoint sp = Database.setSavepoint();
        // try {
        for(Object obj : records){
            Map<String, Object> data = (Map<String, Object>) obj;
            if(data.get(contractNumberField) != null){
                contractNumberSet.add((String.valueOf(data.get(contractNumberField))).deleteWhitespace());
            }
        }
        Map<String, Object> dataObj = new Map<String, Object>(); 
        if (records != null && !records.isEmpty())  { 
            dataObj = (Map<String, Object>) records[0]; 
        }

        LCSupplierApplicationFormService service = LCSupplierApplicationFormService.getInstance(requestType, applicationId);
        // Calc deal date for fast mobility according to submittion date 
        Date dealDate, initialMobilityDate, EndDealDate;
        Object initialMobilityDateObj = businessDaysCalculation.get('Initial_Mobility_Date__c');
        initialMobilityDate = (Date) initialMobilityDateObj;
        Object EndDealDateObj = businessDaysCalculation.get('First_Day_of_Next_Month__c');
        EndDealDate = (Date) EndDealDateObj;

        dealDate = service.getDealDate(initialMobilityDate, EndDealDate);
        System.debug('CalcDealDateCorrect: ' + dealDate);

        service.updateApplicationDealDate(dealDate, applicationId);
        
        // prepare case
        service.getCases(contractNumberSet,dealDate, fieldNamesMap.get('Case').keySet(), contractNumberField, records, csvMapping, typeOfRequest);
        processedFields.add(fieldNamesMap.get('Case').get('Contract_Number__c'));

        // prepare request per meter
        String shortNumberField = fieldNamesMap.get('Request_Per_Meter__c').get('Short_Number__c');
        String meterCodeField = fieldNamesMap.get('Request_Per_Meter__c').get('Meter_Code__c');
        Map<String,Request_Per_Meter__c> requestsMap = service.getRequest(fieldNamesMap.get('Request_Per_Meter__c').keySet(), shortNumberField, contractNumberField, meterCodeField, records, typeOfRequest);
        System.debug('** 112 requestsMap --> '+requestsMap);
        Map<String, Schema.SObjectField> fieldsMap =  Schema.SObjectType.Request_Per_Meter__c.fields.getMap();
        for(Object obj : records){
            Map<String, Object> data = (Map<String, Object>) obj;
            Request_Per_Meter__c rpm = requestsMap.get((String)data.get(shortNumberField) + ' | ' + (String)data.get(contractNumberField) + ' | ' + (String)data.get(meterCodeField));
        //  Request_Per_Meter__c rpm = (String)dataObj.get('ShortNumber') + ' | ' + (String)dataObj.get('CaseID') + ' | ' + (String)dataObj.get('Code');
            System.debug('###rpm===> ' + rpm);
            for(String fieldName_i : data.keySet()){
                if(csvMapping.containsKey(fieldName_i) && !processedFields.contains(fieldName_i)) {
                    CSVMapping__mdt mapping_i = csvMapping.get(fieldName_i);
                    SObject objct = rpm;
                    if (objct != null && data.get(fieldName_i) != null && fieldsMap.containsKey(mapping_i.FieldAPIName__c)){
                        service.setField(
                        objct,
                        fieldsMap.get(mapping_i.FieldAPIName__c).getDescribe().getType(),
                        mapping_i.FieldAPIName__c,
                        data.get(fieldName_i),
                        mapping_i.WithoutCharacters__c,
                        mapping_i.WithoutSpaces__c
                        );
                    }
                }
            }
        }
        service.updateInvalidDetailsCases();
        //service.finishCase(dealDate);
        //service.finishRequest(requestsMap.Values());
        //upsert existCaseMap.Values();
        System.debug('requestsMap.values() requestsMap: ' + requestsMap.values());
        Integer successRecords = 0;
        Integer failedRecords = 0;
        Boolean isSuccess;
        String ErrorMsg;
        Integer counter=0;
        try{
            Database.UpsertResult[] results = Database.upsert(requestsMap.values(), false);
            System.debug('results ==> ' + results.size());
            System.debug('results ==> ' + results);
        
            for (Database.UpsertResult ur : results) {
            counter++;
                if (ur.isSuccess()) { 
                    successRecords++;
                    System.debug('successRecords ==> ' + successRecords +' isSuccess ' + isSuccess );
                }else{
                    failedRecords++;
                    ErrorMsg += ur.getErrors()[0].getMessage() + '  |  ';
                    System.debug('failedRecords ==> ' + failedRecords +' isSuccess ' + isSuccess );
                }
            }
            isSuccess = successRecords > 0;
            System.debug('LCResponse==> ' + isSuccess + ' ' + successRecords );
            return new LCResponse(isSuccess, successRecords,failedRecords,ErrorMsg);
        } catch (Exception e) {
            System.debug('Error during upsert operation: ' + e.getMessage());
            return new LCResponse(false, 'Error!'+ e.getMessage());
        }
    }

    // private LCResponse runJob(String requestType, String applicationId) {
    //     System.debug('LCSupplierApplicationFormController.runJob...');
    //     Id jobId = LCSupplierApplicationFormService.getInstance(requestType, applicationId).runJob();
    //     return new LCResponse(jobId);
    // }
}