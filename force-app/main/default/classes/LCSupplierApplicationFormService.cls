/**
 * @description       :
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             :
 * @last modified on  : 09-22-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
// Test: LCSupplierApplicationFormTest
public without sharing class LCSupplierApplicationFormService {
   
    private static LCSupplierApplicationFormService instance;
    public class LCSupplierApplicationFormReqTypeException extends Exception {}
   
    private static final String KEN_PATTERN = '^(כן|-|)$'; // כן/'-'/' '
    private static final String DIGITS_PATTERN = '^\\s*^[0-9]*\\s*$';
    private static final String DIGITS_4_PATTERN = '^[0-9]{1,4}$';
    private static final String DIGITS_8_PATTERN = '^[0-9]{1,8}$';
    private static final String DIGITS_9_PATTERN = '^[0-9]{1,9}$';
    private static final String HOUR_PATTERN = '^(?:[01]?[0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$';
    private static final String LETTERS_EN_HEB_PATTERN = '^[a-zA-Z\u0590-\u05FF ]+$';
    private static final String LETTERS_N_NUMBERS_HEB_PATTERN = '^[0-9a-zA-Z\u0590-\u05FF]+$';
    private static final String EMAIL_PATTERN = '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}';
    private static final String PHONE_PATTERN = '^(\\+^[0-9]{1,3}[- ]?)?\\(?^[0-9]{3}\\)?[- ]?^[0-9]{3}[- ]?^[0-9]{4}$';
    private static final String DATE_PATTERN = '^(0?[1-9]|[12][0-9]|3[01])[-/.](0?[1-9]|1[012])[-/.]([0-9]{2}|[0-9]{4})$';
    private static final String SPECIAL_CHAR_PATTERN = '^[a-zA-Z0-9]+$';

    Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();
    private Boolean isCaseExist;
    private User currentUser;
    private String requestType;
    private Supplier_Application__c application;
    private Set<Id> newCasesIdsSet;
    List<Case> caseToUpdateList = new List<Case>();
    Map<String, Case> contractNumberByExistCaseMap = new Map<String, Case>();
    Map<String, Case> contractNumberByNewCaseMap = new Map<String, Case>();
   
    private LCSupplierApplicationFormService(String requestType, String applicationId) {
        this.application = LCSupplierApplicationFormUtils.obtainApplicationDetails(applicationId);
        this.currentUser = LCSupplierApplicationFormUtils.obtainUserDetails();
        this.requestType = requestType;
        System.debug('requestType===> ' + requestType);
        System.debug('this.application===> ' + this.application);
    }
 
    public static LCSupplierApplicationFormService getInstance() {
        return getInstance(null);
    }
   
    public static LCSupplierApplicationFormService getInstance(String requestType) {
        return getInstance(requestType, null);
    }
 
    public static LCSupplierApplicationFormService getInstance(String requestType, String applicationId) {
        if (instance == null) {
            instance = new LCSupplierApplicationFormService(requestType, applicationId);
        }
        return instance;
    }
    
    @AuraEnabled
    public static void updateCases(List<Map<String, String>> caseData) {
        System.debug('caseData      '+caseData);
       // List<String> casesToUpdate = new List<Case>();
        // Map<String> casesToUpdate = new Map<String>();

       // List<Case> cases = [SELECT Id, POASignatureTime__c, POASignatureDate__c FROM Case WHERE Contract_Number__c IN casesToUpdate];
        
        // for (Map<String, String> data : caseData) {
        //     String contractNumber = data.get('CaseID');
        //     String poaSignatureTimeStr = data.get('poaSignatureTime');
        //     String poaSignatureDateStr = data.get('poaSignatureDate');
        //     System.debug('updateCases POA and contract ---> ' + poaSignatureDateStr + poaSignatureTimeStr + contractNumber);
        //     // Convert strings to Date and DateTime
        //     Date poaSignatureDate;
        //     DateTime poaSignatureTime;
            
        //     try {
        //         poaSignatureDate = Date.valueOf(poaSignatureDateStr);
        //         poaSignatureTime = DateTime.valueOf(poaSignatureTimeStr);
        //     } catch (Exception e) {
        //         // Handle parsing errors
        //         System.debug('Error parsing date/time: ' + e.getMessage());
        //         continue;
        //     }
            
            // Query the Case object based on Contract_Number__c
      //      if (!cases.isEmpty()) {
                // Case caseToUpdate = cases[0];
               //  caseToUpdate.POASignatureTime__c = poaSignatureTime;
        //         caseToUpdate.POASignatureDate__c = poaSignatureDate;
        //     }
        // }
        
        // if (!casesToUpdate.isEmpty()) {
        //     update casesToUpdate;
        // }
    
    }
   
        public FormDetails getFormDetails() {
        List<RequestType> requestTypes = new List<RequestType>();
        List<TypeRequest> typeRequests = new List<TypeRequest>();
        
       
        List<Submission_Date__c> submissionDates = LCSupplierApplicationFormUtils.obtainSubmissionDates();
        System.debug('submissionDates: size: ' + submissionDates.size() + ' value: ' + submissionDates);
        List<Supplier_in_Settlement__c> supplierInSettlements = LCSupplierApplicationFormUtils.obtainSupplierInSettlements(this.currentUser.Contact.AccountId);
        System.debug('supplierInSettlements: size: ' + supplierInSettlements.size() + ' value: ' + supplierInSettlements);
       
       
        requestTypes.add(new RequestType('mobility', submissionDates, supplierInSettlements,this.currentUser.Contact.AuthorizedSignature__c));
        requestTypes.add(new RequestType('information', submissionDates, supplierInSettlements,this.currentUser.Contact.AuthorizedSignature__c));
        requestTypes.add(new RequestType('endDeal', submissionDates, supplierInSettlements,this.currentUser.Contact.AuthorizedSignature__c));
 
            typeRequests.add(new TypeRequest('IEC',this.currentUser.AuthorizedSignature__c));
            typeRequests.add(new TypeRequest('HistoricalDistributor',this.currentUser.AuthorizedSignature__c));
            System.debug('requestTypes: ' + JSON.serialize(requestTypes));
            System.debug('typeRequests: ' + JSON.serialize(typeRequests));
        
            return new FormDetails(requestTypes,typeRequests);
        }

    public Supplier_Application__c prepareApplication(String settlementId) {
        Supplier_Application__c application = new Supplier_Application__c(

            Request_Type__c = LCSupplierApplicationFormUtils.getRequestPicklistValue(this.requestType),
            Request_Date__c = System.now()
            );
            //if (this.currentUser.Profile_Name__c == 'API User') {
            try{
                    if (this.currentUser.User_Type__c == 'API') {
                    application.Supplier_in_Settlement__c = LCSupplierApplicationFormUtils.obtainSupplierInSettlement(this.currentUser.Account_Id__c, settlementId).Id;
                    application.Application_Contact_Reference__c = this.currentUser.Contact_Id__c;
                    application.Supplier__c = this.currentUser.Account_Id__c;
                }else{
                    application.Supplier_in_Settlement__c = LCSupplierApplicationFormUtils.obtainSupplierInSettlement(this.currentUser.Contact.AccountId, settlementId).Id;
                    application.Application_Contact_Reference__c = this.currentUser.ContactId;
                    application.Create_Application_On_Button__c = 'From community button';
                    application.Supplier__c = this.currentUser.Contact.AccountId;
                }
            } catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormSettlementException e) {
                throw e; 
             } catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormException e) {
                throw e; 
            }
  
           
            insert application;
            System.debug('application: ' + application);
            System.debug('###application.Name===> ' + application.Name);
            return application;
        }
       
    public Id uploadFile(String base64Str) {
        ContentVersion version = new ContentVersion(
            Title = this.application.Name + '.xlsx',
            VersionData = EncodingUtil.base64Decode(base64Str),
            PathOnClient = '/' + this.application.Name + '.xlsx'
            );
            if(Test.isRunningTest()){
                Id networkId = [SELECT Id FROM Network LIMIT 1].Id;
                version.NetworkId = networkId;
            }
            insert version;
           
            version = [SELECT Id, Title, ContentDocumentId FROM ContentVersion WHERE Id =: version.Id];
            System.debug('version: ' + version);
   
            insert new ContentDocumentLink(
            ContentDocumentId = version.ContentDocumentId,
            LinkedEntityId = this.application.Id
        );
       
        return version.ContentDocumentId;
    }
   
    public Date getDealDate(Object startDate, Object endDate) {
        Date dealDate;
       
        if (this.requestType == 'mobility' && startDate != null) {
            if (startDate instanceof Date) {
                dealDate = (Date) startDate; // Use directly if it's already a Date
            } else if (startDate instanceof String) {
                dealDate = this.toDate((String) startDate); // Convert String to Date
            }
        } else if (this.requestType == 'endDeal' && endDate != null) {
            if (endDate instanceof Date) {
                dealDate = (Date) endDate; 
            } else if (endDate instanceof String) {
                dealDate = this.toDate((String) endDate); 
            }
        }
       
        return dealDate;
    }
    // changes
    public void updateApplicationDealDate(Date dealDate, String applicationId) {
        this.application = LCSupplierApplicationFormUtils.obtainApplicationDetails(applicationId);

        System.debug('##application==> ' + this.application);
        if (dealDate != null) {
            if (this.requestType == 'mobility' && (this.application.Deal_Start_Date__c == null || dealDate < this.application.Deal_Start_Date__c)) {
                System.debug('filling out the field: Supplier_Application__c.Deal_Start_Date__c (' + this.application.Deal_Start_Date__c + ') = ' + dealDate);
                this.application.Deal_Start_Date__c = dealDate;
               // update this.application;
            } else if (this.requestType == 'endDeal' && (this.application.End_Deal_Date__c == null || dealDate > this.application.End_Deal_Date__c)) {
                System.debug('filling out the field: Supplier_Application__c.End_Deal_Date__c (' + this.application.End_Deal_Date__c + ') = ' + dealDate);
                this.application.End_Deal_Date__c = dealDate;
                //update this.application;
            }
        }
        update this.application;
    }
   
   
    public void getCases(Set<String> contractNumberSet, Date dealDate, Set<String> fields, String contractNumberFieldName, List<Object> records, Map<String, CSVMapping__mdt> csvMapping, String typeOfRequest){
        System.debug('contractNumberSet --->  :'+contractNumberSet);

        List<Case> caseListToInsert = new List<Case>();
        newCasesIdsSet = new Set<Id>();
        Date daysFromApproval = Date.today().addDays(-Integer.valueOf(System.Label.DaysFromApproval));
        Id requestRTId = LCSupplierApplicationFormUtils.getRequestRTId(this.requestType);
 
        System.debug('***requestRTId ==> '+requestRTId);
        System.debug('***this.application ==> '+this.application);
        System.debug('***this.application ==> '+this.application.Submission_Date__c);
 
        String whereClause = ' WHERE RecordTypeId =: requestRTId  AND Supplier_in_Settlement__c = \'' + this.application.Supplier_in_Settlement__c + '\' AND Contract_Number__c =: contractNumberSet';
        if (this.requestType == 'mobility') {
            whereClause += ' AND Requested_Mobility_Date__c =: dealDate AND (Status = \'In Process\' OR Status = \'In Review\')';
        } else if (this.requestType == 'endDeal') {
            whereClause += ' AND Requested_End_Deal_Date__c =: dealDate AND (Status = \'In Process\' OR Status = \'In Review\')';
        } else if (this.requestType == 'information') {
            whereClause += ' AND (Approve_Request_Date__c >=: daysFromApproval OR Status = \'In Process\' OR Status = \'In Review\')';
        }
        whereClause += ' AND (Status != \'Close\' OR Supplier_Application__c =\'' + this.application.Id + '\') AND Mobility_Due_Customer_Exchange__c = false';
        System.debug('****SELECT Id, ' + String.join(new List<String>(fields), ',') + ' FROM Case' + whereClause);
        List<Case> casList = Database.query('SELECT Id, ' + String.join(new List<String>(fields), ',') + ' FROM Case' + whereClause); // fetch case/request
 
        if(!casList.isEmpty()){
            for(Case cs : casList){
                cs.Supplier_Application__c = this.application.Id;
                contractNumberByExistCaseMap.put(cs.Contract_Number__c, cs);
            }
            System.debug('*** casList after==> '+ casList);
            Database.SaveResult[] results = Database.update(casList, false);
        }
        else{
            // all cases do not exist
        }
        Map<String, Schema.SObjectField> fieldsMap =  Schema.SObjectType.Case.fields.getMap();
        //TODO - check if contains create request with contract number
        for(Object record : records){
            Case cas;
            Map<String, Object> data = (Map<String, Object>) record;
            System.debug('***data ==> '+data);
            if(data.get(contractNumberFieldName) == null){
                cas = new Case( RecordTypeId = requestRTId,
                Supplier_Application__c = this.application.Id,
                Supplier_in_Settlement__c = this.application.Supplier_in_Settlement__c,
                Contract_Number__c = '');
            }else if(data.get(contractNumberFieldName) != null && !contractNumberByExistCaseMap.containsKey(((String)data.get(contractNumberFieldName)).deleteWhitespace())){
                System.debug('inside the else/for loop/getCase');
                    if(!contractNumberByNewCaseMap.containsKey((String.valueOf(data.get(contractNumberFieldName))).deleteWhitespace())){ //validation for same NEW case in the csv
                        cas = new Case( RecordTypeId = requestRTId,
                                    Supplier_Application__c = this.application.Id,
                                    Supplier_in_Settlement__c = this.application.Supplier_in_Settlement__c,
                                    Contract_Number__c = removeCharacters((String.valueOf(data.get(contractNumberFieldName))).deleteWhitespace()));
                        if (this.currentUser.User_Type__c == 'API') {
                            cas.AccountId =this.application.Supplier__c;
                            cas.ContactID = this.application.Application_Contact_Reference__c;
                        }
                     }
            }
            System.debug('cas after new Case'+cas);
            if(cas != null){
              for(String fieldName_i : data.keySet()){             
                    if(csvMapping.containsKey(fieldName_i) && csvMapping.get(fieldName_i).ObjectAPIName__c == 'Case' && fieldName_i != contractNumberFieldName && data.get(fieldName_i) != null){                      
                        CSVMapping__mdt mapping_i = csvMapping.get(fieldName_i);
                        if(fieldsMap.containsKey(mapping_i.FieldAPIName__c)){
                            setField(
                            cas,
                            fieldsMap.get(mapping_i.FieldAPIName__c).getDescribe().getType(),
                            mapping_i.FieldAPIName__c,
                            data.get(fieldName_i),
                            mapping_i.WithoutCharacters__c,
                            mapping_i.WithoutSpaces__c);
                        }
                    System.debug('This fieldName_i ==> ' + fieldName_i);
                    }
                    system.debug('This OldContarctNum__c ==> ' + cas.OldContarctNum__c);
                    if (cas.OldContarctNum__c == null) {
                        cas.Deal_Start_Date__c = dealDate;
                        cas.Requested_Mobility_Date__c = dealDate;
                    }
                     else if (cas.OldContarctNum__c != null) {
                        cas.Deal_Start_Date__c = null;
                        cas.Requested_Mobility_Date__c = null;
                        cas.Mobility_Due_Customer_Exchange__c = true;
                    }
                    if(this.requestType == 'endDeal'){
                    cas.ED_Supplier_Decleration_Signed__c = (String) data.get('signatureStatus');
                     system.debug('This ED_Supplier_Decleration_Signed__c ==> ' + cas.ED_Supplier_Decleration_Signed__c);
        }
                }          
                if(data.get(contractNumberFieldName) != null){
                    contractNumberByNewCaseMap.put((String.valueOf(data.get(contractNumberFieldName))).deleteWhitespace(), cas);
                }else{
                    contractNumberByNewCaseMap.put((String)data.get('ShortNumber'), cas);
                }
            }
        }
        System.debug('***contractNumberByNewCaseMap ==> ' + contractNumberByNewCaseMap);    
        if(!contractNumberByNewCaseMap.isEmpty()){
            Database.SaveResult[] srList = Database.insert(contractNumberByNewCaseMap.values(), false);
            System.debug('srList after Database'+srList);
        }      
    }
   
    /*public void finishCase(Date dealDate) {// List<Case> cases,    
        // if (cas.Contact_Id__c == null &&
        //     cas.Identification_Number__c != null &&
        //     cas.Identification_Number__c.length() <= Schema.SObjectType.Case.fields.Contact_Id__c.getLength()) {
        //         cas.Contact_Id__c = cas.Identification_Number__c;
        // }
        System.debug('##invalidEmailandMobileSet==> ' + invalidEmailandMobileSet);
        for(Case cas : existCaseMap.values()){
            //cas.Deal_Start_Date__c = dealDate;
            //cas.Supplier_Application__c = this.application.Id;
            //cas.Create_Request_On_Button__c = 'From community button';
            //cas.Supplier_in_Settlement__c = this.application.Supplier_in_Settlement__c;
            if (invalidEmailandMobileSet.contains(String.valueOf(cas.Contact_Email__c)) || invalidEmailandMobileSet.contains(String.valueOf(cas.Contact_Mobile_Phone__c))) {
                if (invalidEmailandMobileSet.contains(String.valueOf(cas.Contact_Email__c))) {
                    cas.Contact_Email__c = '';
                }else {
                    cas.Contact_Mobile_Phone__c = '';
                }
                cas.Status = 'Close';
                cas.StatusReason__c = 'Invalid Customer Details';
                System.debug('##if_cas==> ' + cas);
            }
            System.debug('##cas==> ' + cas);
        }
        System.debug('###this.application.Id===> ' + this.application.Id);
        System.debug('###this.application.Name===> ' + this.application.Name);
        System.debug('###existCaseMap.values()===> ' + existCaseMap.values());
        Database.SaveResult[] results = Database.update(existCaseMap.values(), false);
        System.debug('results===> ' + results[0]);
        System.debug('upsr===> ' + results[0].getErrors());
        System.debug('upsr.getId()===> ' + results[0].getId());
        // for(Integer i=0; i< results.size();i++){
        //     if(!results[i].isSuccess()){
        //         System.debug('***results[i] ==> '+existCaseMap.values()[i].Id);
        //     }
        // }
        // for (Database.UpsertResult upsr : results) {
        //     if (String.valueOf(upsr.getErrors()).contains('INVALID_EMAIL_ADDRESS')) {
        //         System.debug('upsr.getId()_if===> ' + upsr.getId());
        //         existCaseMap.get(upsr.getId()).StatusReason__c = 'Invalid Customer Details';
        //         casesWithInvalidContactEmailList.add(existCaseMap.get(upsr.getId()));
        //     }
        // }
        // System.debug('casesWithInvalidContactEmailList==> ' + casesWithInvalidContactEmailList);
        // if (!casesWithInvalidContactEmailList.isEmpty()) {
        //     update casesWithInvalidContactEmailList;
        // }
        //  upsert existCaseMap.values(); // TODO database.upsert
    }*/
 
    public Map<String, Request_Per_Meter__c> getRequest(Set<String> fields, String shortNumberFieldName, String contractNumberField, String meterCodeField, List<Object> records, String typeOfRequest){
        Set<Id> caseIdSet = new Set<Id>();
        System.debug('***records  ==> '+ records);
 
        for(Case cas : contractNumberByExistCaseMap.values()){
            caseIdSet.add(cas.Id);
        }
        System.debug('***caseIdSet==> ' + caseIdSet);
 
        Map<String,Request_Per_Meter__c> shortNumberToRequestMap = new Map<String,Request_Per_Meter__c>();
       
        String whereClause = ' WHERE Request__c IN: caseIdSet ';//AND Short_Number__c IN: shortNumberMeterSet
        List<Request_Per_Meter__c> requestList = Database.query('SELECT Id, Request__c, Request__r.Contract_Number__c, ' + String.join(new List<String>(fields), ',') + ' FROM Request_Per_Meter__c' + whereClause);
        System.debug('***requestList ==> '+requestList);
 
        if(!requestList.isEmpty()){
            System.debug('*** ine 304 inside  if(!requestList.isEmpty() ');
            for(Request_Per_Meter__c rpm : requestList){
                rpm.Supplier_Application__c = this.application.Id;
                shortNumberToRequestMap.put(rpm.Short_Number__c + ' | ' + rpm.Request__r.Contract_Number__c + ' | ' + rpm.Meter_Code__c, rpm);      
                System.debug('***shortNumberToRequestMap NEW!!! ==> ' +  shortNumberToRequestMap + 'rpm:' + rpm);
            }
        }
        System.debug('***shortNumberToRequestMap ==> '+shortNumberToRequestMap);
 
        for(Object record : records){
            Request_Per_Meter__c request;
            Map<String, Object> data = (Map<String, Object>) record;
            // if RPM was not found - create new RPM and relate it to the new case that created before
            if(!shortNumberToRequestMap.containsKey((String)data.get(shortNumberFieldName + ' | ' + contractNumberField + ' | ' + meterCodeField))){
                if(data.get(contractNumberField) == null){
                    request = new Request_Per_Meter__c(Request__c = contractNumberByNewCaseMap.get((String)data.get('ShortNumber'))?.Id, Short_Number__c = (String)data.get(shortNumberFieldName));
                }else if(data.get(contractNumberField) != null && !contractNumberByExistCaseMap.containsKey((String)data.get(contractNumberField))){
                    request = new Request_Per_Meter__c(Request__c = contractNumberByNewCaseMap.get((String)data.get(contractNumberField))?.Id, Short_Number__c = (String)data.get(shortNumberFieldName));                }
                if(request != null){
                    request.Supplier_Application__c = this.application.Id;
                    request.Create_Request_Per_Meter_On_Button__c = 'From community button';  
                    shortNumberToRequestMap.put(request.Short_Number__c + ' | ' + (String)data.get(contractNumberField) + ' | ' + (String)data.get(meterCodeField), request);
                }
            }
        }
        System.debug('***shortNumberToRequestMap ==> '+shortNumberToRequestMap);
        return shortNumberToRequestMap;
    }
   
    public void setField(SObject obj, Schema.DisplayType fieldType, String fieldAPIName, Object value, Boolean isCharacters, Boolean isSpaces) {
        System.debug('Filling out the field: ' + obj.getSObjectType() + '.' + fieldAPIName + ' (' + fieldType + ') = ' + value);
    
        String newValue = String.valueOf(value); // Initialize newValue with the string representation of value
    
        switch on fieldType {
            when EMAIL {
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue;
                if (String.valueOf(obj.getSObjectType()) == 'Case') {
                    if (newValue != null && newValue.trim() != '' && (!Pattern.matches(EMAIL_PATTERN, newValue))) {
                        obj.put('Contact_Email__c', '');
                        obj.put('Status', 'Close');
                        obj.put('StatusReason__c', 'Invalid Customer Details');
                    } else {
                        obj.put(fieldAPIName, newValue);
                    }
                } else {
                    obj.put(fieldAPIName, newValue);
                }
            }
            when PHONE {
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue;
                if (String.valueOf(obj.getSObjectType()) == 'Case') {
                    if (newValue != null && newValue.trim() != '' && !Pattern.matches(PHONE_PATTERN, newValue)) {
                        obj.put('Contact_Mobile_Phone__c', '');
                    }
                }
                obj.put(fieldAPIName, newValue);
            }
            when STRING, TEXTAREA {
                newValue = isCharacters ? removeCharacters(newValue) : newValue;
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue;
                
                System.debug('STRING   ==>'+newValue);
                System.debug('fieldAPIName   ==>' + fieldAPIName);
                if (String.valueOf(obj.getSObjectType()) == 'Case') {
                    if (fieldAPIName == 'Identification_Number__c' && !Pattern.matches(DIGITS_9_PATTERN, newValue)) { //  != null && !Pattern.matches(DIGITS_9_PATTERN, newValue)
                        System.debug('inside the if Identification_Number__c'+fieldAPIName+'   pattern'+Pattern.matches(DIGITS_9_PATTERN, newValue));
                        obj.put('Identification_Number__c', '');
                    } else if (fieldAPIName == 'Contact_First_Name__c' && !Pattern.matches(LETTERS_EN_HEB_PATTERN, newValue)) {
                        obj.put('Contact_First_Name__c', '');
                    } else if (fieldAPIName == 'Contact_Last_Name__c' && !Pattern.matches(LETTERS_EN_HEB_PATTERN, newValue)) {
                        obj.put('Contact_Last_Name__c', '');
                    } else if (fieldAPIName == 'Contact_Id__c' && !Pattern.matches(DIGITS_9_PATTERN, newValue)) {
                        System.debug('Contact_Id__c ===> ' + fieldAPIName + ' new value ' + newValue);
                        obj.put('Contact_Id__c', '');
                    } else {
                        System.debug('else case');
                        obj.put(fieldAPIName, newValue);
                    }
                } else if (String.valueOf(obj.getSObjectType()) == 'Request_Per_Meter__c') {
                    if (fieldAPIName == 'Meter_Code__c' && !Pattern.matches(DIGITS_4_PATTERN, newValue)) {
                        obj.put('Meter_Code__c', '');
                    } else if (fieldAPIName == 'Short_Number__c' && !Pattern.matches(DIGITS_8_PATTERN, newValue)) {
                        obj.put('Short_Number__c', '');
                    } else {
                        System.debug('else Request_Per_Meter__c');
                        obj.put(fieldAPIName, newValue);
                    }
                } else {
                    System.debug('ELSE!  fieldAPIName  | ' + fieldAPIName + '  | newValue ' + newValue);
                    obj.put(fieldAPIName, newValue);
                }
            }
            when PICKLIST {
                Map<String, PicklistUtil.PicklistValue> entriesMap = PicklistUtil.buildPicklistMapping(String.valueOf(obj.getSObjectType()), fieldAPIName, true);
                String label = isSpaces ? String.valueOf(value) : String.valueOf(value);
                //     if ((String.valueOf(obj.getSObjectType()) == 'Case' || String.valueOf(obj.getSObjectType()) == 'Request_Per_Meter__c') && !Pattern.matches(LETTERS_EN_HEB_PATTERN, newValue)) {
                //          obj.put(fieldAPIName, '');
                //    }else{
                        obj.put(fieldAPIName, entriesMap.containsKey(label) ? entriesMap.get(label).value : label);
                    // }
                System.debug('obj ==>' + obj);
            }
            when CURRENCY, DOUBLE, PERCENT {
                obj.put(fieldAPIName, Double.valueOf(newValue));
            }
            when BOOLEAN {
                newValue = isCharacters ? removeCharacters(newValue) : newValue;
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue; 
                System.debug('BOOLEAN   ==>'+newValue);
                 if (String.valueOf(obj.getSObjectType()) != 'Request_Per_Meter__c') {       
                    // if ((String.valueOf(obj.getSObjectType()) == 'Case' ) && !Pattern.matches(KEN_PATTERN, newValue)) {
                    //     obj.put(fieldAPIName, false);
                    //     System.debug('BOOLEAN   ==> inside the if meaning !Pattern.matches(KEN_PATTERN ==> obj'+obj);
                    // }else{
                        obj.put(fieldAPIName, newValue.equals(LCSupplierApplicationFormUtils.YES_HEBREW));
                    }
            }
            when INTEGER {
                newValue = isCharacters ? removeCharacters(newValue) : newValue;
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue;
                if (String.valueOf(obj.getSObjectType()) == 'Request_Per_Meter__c' || fieldAPIName == 'Short_Number__c' && !Pattern.matches(DIGITS_PATTERN, newValue)) {
                    obj.put(fieldAPIName, '');
                    System.debug('###newValueBigger==> ' + newValue);
                } else {
                    obj.put(fieldAPIName, newValue);
                    System.debug('###newValue==> ' + newValue);
                }
            }
            when DATE {
                newValue = isSpaces ? newValue.deleteWhitespace() : newValue; 
                System.debug('DATE obj   ==> obj Final DATE!!!  --> value: '+value+'   toDate:'+this.toDate(String.valueOf(value))+'   string value of   '+this.toDate(String.valueOf(value)));
                if (!Pattern.matches(DATE_PATTERN, fromDate(String.valueOf(this.toDate(String.valueOf(value)))))) {
                    obj.put(fieldAPIName, null);
                } else{
                    obj.put(fieldAPIName, this.toDate(String.valueOf(value)));
                }
            } when else {
                obj.put(fieldAPIName, newValue);  
                System.debug('when else   ==> obj'+obj);
            }
        }

        System.debug('obj   ==> obj'+obj);

    }
     
    public void updateInvalidDetailsCases(){
        System.debug('###caseToUpdateList==> ' + caseToUpdateList);
        if (!caseToUpdateList.isEmpty()) {
            Database.SaveResult[] csUpdate = Database.update(caseToUpdateList);
        }
    }
 
    public static String removeCharacters(String value){
        if(value == null){
            return null;
        }
        String newValue ='';
        List<String> valueLst = value.split('');
            for(String val : valueLst){
                if(val.isAlphanumeric()){
                    newValue += val;
                }
            }
        return newValue;
    }
 
    // dd.MM.yyyy or dd/MM/yyyy or dd-MM-yyyy
    public Date toDate(String dateString) {
        List<String> dateList = dateString.split('[\\./-]');
        return Date.newInstance(Integer.valueOf(dateList[2]), Integer.valueOf(dateList[1]), Integer.valueOf(dateList[0]));
    }

    public String fromDate(String dateString) {
        List<String> dateList = dateString.split('[\\./-]');
        return dateList[2] + '.' + dateList[1] + '.' + dateList[0];
    }
 
    // #,###.## or #.###,##
    public Double toDouble(String doubleString) {
        String integerPart = doubleString.replaceAll('[.,]', '.').substringBeforeLast('.').replaceAll('\\.', '');
        String decimalPart = doubleString.replaceAll('[.,]', '.').substringAfterLast('.');
        return Double.valueOf(integerPart + '.' + decimalPart);
    }
 
   /* public Id runJob() {
        Id jobId ;
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Map<Id, List<Request_Per_Meter__c>> requestsByCaseMap = new Map<Id, List<Request_Per_Meter__c>>();
 
        for (Request_Per_Meter__c request_i : [SELECT  Id, Short_Number__c, Meter_Code__c, Request__r.Status, Request__r.RecordTypeId, Request__c
                                               FROM Request_Per_Meter__c
                                               WHERE Supplier_Application__c =: this.application.Id]) {
            if(!(request_i.Request__r.RecordTypeId == caseInformationRTId && request_i.Request__r.Status == 'Close')){
                if (!requestsByCaseMap.containsKey(request_i.Request__c)) {
                    requestsByCaseMap.put(request_i.Request__c, new List<Request_Per_Meter__c>());
                }
                requestsByCaseMap.get(request_i.Request__c).add(request_i);                                    
            }
        }
        System.debug('requestsByCaseMap: size: ' + requestsByCaseMap.size() + ' value: ' + requestsByCaseMap);
        if(!requestsByCaseMap.isEmpty()){
            jobId = Database.executeBatch(new ShovalUpdateDataBatch(requestsByCaseMap), 100);
        }
        System.debug('jobId: ' + jobId);
       
        return jobId;
    }*/
 
    // WRAPPERS
    public class FormDetails {
        @AuraEnabled
        public List<RequestType> requestTypes {get;set;}
        @AuraEnabled
        public List<TypeRequest> typeRequests {get;set;}
 
        public FormDetails(List<RequestType> requestTypes, List<TypeRequest> typeRequests) {
            this.requestTypes = requestTypes;
            this.typeRequests = typeRequests;
        }
    }
 
    public class RequestType {
        @AuraEnabled
        public String value {get;set;}
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled
        public Boolean isActive {get;set;}
        @AuraEnabled
        public String documentUrl {get;set;}
        @AuraEnabled
        public Boolean isAuthorizedSignature {get;set;}
        @AuraEnabled
        public List<Settlement> settlements {get;set;}
        // @AuraEnabled
        // public List<TypeRequest> typeRequest {get;set;}
 
        private RequestType(String requestType) {
            this.value = requestType;
            this.label = LCSupplierApplicationFormUtils.getRequestLabel(requestType);
            this.documentUrl = LCSupplierApplicationFormUtils.getRequestDocumentUrl(requestType);
        }
 
        public RequestType(String requestType, List<Submission_Date__c> submissionDates, List<Supplier_in_Settlement__c> supplierInSettlements, Boolean isAuthorizedSignature) {
            this(requestType);
            this.isActive = this.isSubmissionAvailable(submissionDates);
            this.settlements = this.getSettlements(supplierInSettlements);
            this.isAuthorizedSignature = isAuthorizedSignature;
            System.debug('########## settlements: '+this.settlements);
        }
 
        private Boolean isSubmissionAvailable(List<Submission_Date__c> submissionDates) {
            Boolean isSubmissionAvailable = false;
 
            if (this.value == 'information') {
                isSubmissionAvailable = true;
            } else {
                String firstDate = LCSupplierApplicationFormUtils.getRequestFirstDate(this.value);
                String lastDate = LCSupplierApplicationFormUtils.getRequestLastDate(this.value);
 
                for (Submission_Date__c submissionDate_i : submissionDates) {
                    if (Date.valueOf(submissionDate_i.get(firstDate)) <= System.today() && System.today() <= Date.valueOf(submissionDate_i.get(lastDate))) {
                        isSubmissionAvailable = true;
                        break;
                    }
                }
            }
 
            return isSubmissionAvailable;
        }
 
        private List<Settlement> getSettlements(List<Supplier_in_Settlement__c> supplierInSettlements) {
            List<Settlement> settlements = new List<Settlement>();
 
            for (Supplier_in_Settlement__c supplierInSettlement_i : supplierInSettlements) {
                System.debug('########## settlement.Status: '+supplierInSettlement_i.Status__c);
                System.debug('########## this.value: '+this.value);
                if (this.value == 'mobility' && (supplierInSettlement_i.Status__c == 'Inactive' || supplierInSettlement_i.Status__c == 'Future')) {
                    continue;
                }
                settlements.add(new Settlement(supplierInSettlement_i));
            }
 
            return settlements;
        }
    }
 
    public class Settlement {
        @AuraEnabled
        public String value {get;set;}
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled
        public String recordTypeName {get;set;}
        @AuraEnabled
        public Boolean isLimitReached {get;set;}
 
 
        public Settlement(Supplier_in_Settlement__c junction) {
            this.value = junction.Settlement__c;
            this.label = junction.Name;
            this.isLimitReached = false;
            this.recordTypeName = junction.Settlement__r.RecordType.Name;
 
            Integer startYear = junction.Settlement__r.StartDate__c.year();
            if (
                (startYear < 2021 && junction.Total_Limit_In_Use__c >= junction.Total_Old_Settlement_Limit__c) ||
                (startYear >= 2021 && junction.Settlement__r.total_limit_is_max__c)
            ) {
                this.isLimitReached = true;
            }
        }
    }
 
    public class TypeRequest{
        @AuraEnabled
        public String value {get;set;}
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled
        public String documentUrl {get;set;}
        @AuraEnabled
        public Boolean isAuthorizedSignature {get;set;}
       
 
        private TypeRequest(String requestType, Boolean isAuthorizedSignature) {
            this.value = requestType;
           
            this.label = LCSupplierApplicationFormUtils.getRequestLabel(requestType);
            this.documentUrl = LCSupplierApplicationFormUtils.getRequestDocumentUrl(requestType);
            this.isAuthorizedSignature = isAuthorizedSignature;
        }
    }
}