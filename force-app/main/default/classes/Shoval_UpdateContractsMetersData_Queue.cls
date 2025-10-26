/* 
* @author         Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
* @created        20-01-2021    
*/ 
public with sharing class Shoval_UpdateContractsMetersData_Queue implements Queueable, Database.AllowsCallouts{
    
    public List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList = new List<Inbound_Shoval_UpdateData.GeneralRequest>();
    Inbound_Shoval_UpdateData.GeneralResponse response = new Inbound_Shoval_UpdateData.GeneralResponse();
    public Map<String, Account> IDBN_ToUpsertAccountMap = new Map<String, Account>();
    public static Map<String, Id> contractNumberToIdMap = new Map<String, Id>();
    //public static Map<String, Id> customerIdToAccIdMap = new Map<String, Id>(); //!!Max (turned this in to ID_BN__c to Account map)
    public static Map<String, String> contractToAccountMap = new Map<String, String>();
    public static Map<String, String> contractPrivateToAccountMap = new Map<String, String>();
    public static Map<String, String> meterToContractMap = new Map<String, String>();
    public static Map<String, List<Inbound_Shoval_UpdateData.RequestPerMeter>> contracNumberToRPMListMap = new Map<String, List<Inbound_Shoval_UpdateData.RequestPerMeter>>();
    public static Map<String, List<Case>> contractNameToRelevantCaseListMap = new Map<String, List<Case>>();
    // public static Map<String, String> accIdToContIdMap = new Map<String, String>(); //!Max 23.06.24
    public static Map<Id, Boolean> accIdToIsPrivateMap = new Map<Id, Boolean>(); //!Max 23.06.24 check if we need this.
    public static Map<String, List<Case>> contactIdToCaseListMap = new Map<String, List<Case>>();
    public static Map<String, List<Case>> contactIdToCaseListNewMap = new Map<String, List<Case>>();
    public static Map<Id, Id> caseIdToEndCustomerIdMap = new Map<Id, Id>();
    public static Map<Id, Contact_Details__c> contToContDetMap = new Map<Id, Contact_Details__c>();
    public static Set<String> contactIDSet = new Set<String>();
    public static Set<String> rPMShortNumberSet = new Set<String>();

    public Shoval_UpdateContractsMetersData_Queue(List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList, Map<String, Account> IDBN_ToUpsertAccountMap) {
        this.genReqList = genReqList;
        this.IDBN_ToUpsertAccountMap = IDBN_ToUpsertAccountMap;
        //System.debug('###JSON_Request==> ' + JSON.serialize(genReqList));
    }
    
    public void execute(QueueableContext qc){
        
        Shoval_UpdateContractsMetersDataMapping mapping = new Shoval_UpdateContractsMetersDataMapping();
        Set<Id> contractIdSet = new Set<Id>();
        Set<Id> meterIdSet = new Set<Id>();
        // Set<String> accPrivateIDSet = new Set<String>(); //!Max 23.06.24
        Set<String> contactIDSet = new Set<String>();
        Set<String> contractNumberSet = new Set<String>();
        Set<String> existingContactIdSet = new Set<String>();
        // Set<String> accountIDBNSet = new Set<String>(); //!!Max
        Set<String> privateIdTypeSet = new Set<String>{'Passport', 'ID', 'תעודת זהות', 'דרכון'};
        List<Contract__c> contractToUpdatetList = new List<Contract__c>();
        List<Request_Per_Meter__c> requestPerMeterFromShovalList = new List<Request_Per_Meter__c>();
        List<Contract__c> contractToUpsertList = new List<Contract__c>();//Customer__c - Lookup(Account)
        // List<Account> accBuinessToUpsertList = new List<Account>();
        // List<Account> accPrivateToInsertList = new List<Account>(); //!Max 23.06.24
        // List<Account> accPrivateToUpdateList = new List<Account>(); //!Max 23.06.24
        List<Meter__c> meterToUpsertList = new List<Meter__c>();//Customer_Contract__c - Master-Detail(Customer Contract)
        List<Account> accToInsert = new List<Account>();
        List<String> notValidMetersNumberLst = new List<String>();
        Map<String, Date> existMeterInvalidMeterMap = new Map<String, Date>();
        Map<String, Contract__c> contrNameToContractMap = new Map<String, Contract__c>();
        Map<String, Meter__c> oldMeterNameToMeterMap = new Map<String, Meter__c>();
        // Map<String, Account> accBuinessToUpsertMap = new Map<String, Account>(); //!Max 23.06.24
        // Map<String, Account> accPrivateToUpsertMap = new Map<String, Account>(); //!Max 23.06.24
        Map<Id, Contact> contactMap = new Map<Id, Contact>();
        // Map<String, Id> accIDBNToAcctIdMap = new Map<String, Id>();
        // Map<String, Id> privateAccToUpdateMap = new Map<String, Id>(); //!Max 23.06.24
        Map<Id, Set<Id>> contactToAccListMap = new Map<Id, Set<Id>>();
        
        try{
            for(Integer i = 0; i < genReqList.size(); i++){
                System.debug('#######genReqList: ' + i +' ' + genReqList[i].contact);
            }
        /* //!Max 23.06.2024    
            for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqList){
                //prepparing Account to upsert
                Account accToUpsert = mapping.createAccountToUpsert(req, privateIdTypeSet.contains(req.contact.customerIDType));
                System.debug('#####accToUpsert: ' + accToUpsert);
                if(privateIdTypeSet.contains(req.contact.customerIDType)){
                    accPrivateIDSet.add(req.contact.customerID);
                    accPrivateToUpsertMap.put(accToUpsert.ID_BN__c, accToUpsert);
                    System.debug('##########accPrivateIDSet: ' + accPrivateIDSet);
                } else {
                    // accBuinessToUpsertList.add(accToUpsert);
                    accBuinessToUpsertMap.put(accToUpsert.ID_BN__c, accToUpsert);
                    accIdToContIdMap.put(req.contact.customerID, req.customerAuthorized.id);
                }
            }
            
            System.debug('accPrivateToUpsertMap: ' + accPrivateToUpsertMap);
            // System.debug('accBuinessToUpsertList: ' + accBuinessToUpsertList);
            
            if(!accPrivateIDSet.isEmpty()){
                //checking if account exist
                for(Account acc : [SELECT Id, ID_BN__c, ID_Type__c, ConsumerName__c, Name, PersonEmail, PersonMobilePhone
                                   FROM Account
                                   WHERE ID_BN__c IN: accPrivateIDSet FOR UPDATE]){
                                       System.debug('####acc: ' + acc);
                                       privateAccToUpdateMap.put(acc.ID_BN__c, acc.Id); 
                                   }
                System.debug('privateAccToUpdateMap: ' + privateAccToUpdateMap);
                //checking - if exist = accPrivateToUpdateList, if not = accPrivateToInsertList
                System.debug('accPrivateIDSet: ' + accPrivateIDSet);
                for(String idAcc : accPrivateIDSet){
                    if(!privateAccToUpdateMap.containsKey(idAcc)){
                        Account accToINns = accPrivateToUpsertMap.get(idAcc);
                        accPrivateToInsertList.add(accToINns); 
                    } else {
                        Account accToINns = accPrivateToUpsertMap.get(idAcc);
                        accToINns.Id = privateAccToUpdateMap.get(idAcc);
                        accPrivateToUpdateList.add(accToINns); 
                    }
                }
                System.debug('accPrivateToInsertList: ' + accPrivateToInsertList);
                System.debug('accPrivateToUpdateList: ' + accPrivateToUpdateList);
                Set<Id> accTempIdSet = new Set<Id>();
                Database.SaveResult[] accPrivateSRList = Database.insert(accPrivateToInsertList);
                System.debug('@@@@@accPrivateSRList: ' + accPrivateSRList);
                
                for(Database.SaveResult sr : accPrivateSRList){
                    accTempIdSet.add(sr.getId());
                }
                //TODO
                //Utils_Global_Functions.dmlOnObjectListWithLog(accPrivateToUpdateList, 'Account', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
                //System.debug('@@@@@accTempIdSet: ' + accTempIdSet);
                
                //Add to update list all the new Accounts.
                accPrivateToUpdateList.addAll([SELECT Id, ID_BN__c FROM Account WHERE Id IN: accTempIdSet]);
                for(Account acc : accPrivateToUpdateList){
                    System.debug('@@@@@acc.ID_BN__c: ' + acc.ID_BN__c);
                    accIdToIsPrivateMap.put(acc.Id, true);
                    customerIdToAccIdMap.put(acc.ID_BN__c, acc.Id);
                }
            }
            
            System.debug('#######customerIdToAccIdMap: ' + customerIdToAccIdMap);
            System.debug('#######accBuinessToUpsertMap: ' + accBuinessToUpsertMap);
            // System.debug('accBuinessToUpsertList: ' + accBuinessToUpsertList);
            //Upserts Account buiseness list
            Schema.SObjectField accId = Account.Fields.ID_BN__c;
            Database.UpsertResult[] accURList = Database.upsert(accBuinessToUpsertMap.values(), accId, false);
            for(Database.UpsertResult UR : accURList){
                System.debug('UR: ' + UR);
            }
            
            for(Account acc : accBuinessToUpsertMap.values()){
                customerIdToAccIdMap.put(acc.ID_BN__c, acc.Id);
                accIdToIsPrivateMap.put(acc.Id, false);
                
            }
            System.debug('#######accIdToIsPrivateMap: '+ accIdToIsPrivateMap);
            */
            for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqList){
                // if(!privateIdTypeSet.contains(req.contact.customerIDType)){ //!!Max
                //     //creating Map of ContactId to List of AccountIds for AccountContactRelationship object creation
                //     System.debug('#######row 103 request.Account: '+ req.contact);
                //     accountIDBNSet.add(req.Contact.customerID);
                // }
                System.debug('#######row 103 request: '+ req);
                //!!--Contract--!!
                if(req.contract != null){
                    for(Inbound_Shoval_UpdateData.Contract contr : req.contract){
                        System.debug('###ContractToAccount==> ' + contr.contractNumber + '==>' + req.contact.customerID);
                        //Check if contract is private
                        if(contr.isPrivate){
                            contractPrivateToAccountMap.put(contr.contractNumber, req.contact.customerID); 
                        } else {
                            contractToAccountMap.put(contr.contractNumber, req.contact.customerID);
                        }
                        if (!contrNameToContractMap.containsKey(contr.contractNumber)) {
                            Contract__c contractToUpsert = mapping.createContractToUpsert(contr);
                            contrNameToContractMap.put(contractToUpsert.Name, contractToUpsert);
                        }
                        System.debug('###contr.meters===> ' + contr.meters);
                        System.debug('###contrNameToContractMap===> ' + contrNameToContractMap);
                        //!!--Request Per Meter By Contract--!!
                        if(contr.requestsPerMeter != null){
                            for(Inbound_Shoval_UpdateData.RequestPerMeter rpm : contr.requestsPerMeter){
                                if (!contracNumberToRPMListMap.containsKey(contr.contractNumber)) {
                                    contracNumberToRPMListMap.put(contr.contractNumber, new List<Inbound_Shoval_UpdateData.RequestPerMeter>());
                                }
                                contracNumberToRPMListMap.get(contr.contractNumber).add(rpm);
                                rPMShortNumberSet.add(rpm.shortNumber);
                            }
                        }
                        //!!--Meter By Contract--!!
                        if(contr.meters != null){
                            for(Inbound_Shoval_UpdateData.Meter meter : contr.meters){
                                meterToContractMap.put(meter.longMeterNumber, contr.contractNumber);
                                meterToUpsertList.add(mapping.createMeterToUpsert(meter));
                                System.debug('############meterToUpsertList: ' + meterToUpsertList);
                                System.debug('#######meterToContractMap: '+meterToContractMap);
                                if(meter.status == 'Not Valid'){
                                    notValidMetersNumberLst.add(meter.longMeterNumber);
                                }
                            }
                        }
                    }
                }
            }

            List<Meter__c> existMeterForVAlidMetersLst = [SELECT Id, Invalid_Meter_Date_From_S3__c, Name
                                                          FROM Meter__c
                                                          WHERE Name IN: notValidMetersNumberLst  ];//AND Invalid_Meter_Date_From_S3__c != null
            for(Meter__c existMtr : existMeterForVAlidMetersLst){
                existMeterInvalidMeterMap.put(existMtr.Name,existMtr.Invalid_Meter_Date_From_S3__c);
            }
            
            List<Case> relevantCasesList = [SELECT Id, Contract_Number__c, Customer_Contract__r.Name
                                            FROM Case
                                            WHERE RecordType.DeveloperName = 'Information'
                                            AND Contract_Number__c IN: contracNumberToRPMListMap.keySet()];

            System.debug('###rPMShortNumberSet===> ' + rPMShortNumberSet);
            System.debug('###relevantCasesList===> ' + relevantCasesList);
            Set<Id> releventCaseIdSet = new Set<Id>();
            for (Case cs : relevantCasesList){
                if(!contractNameToRelevantCaseListMap.containsKey(cs.Contract_Number__c)){
                    contractNameToRelevantCaseListMap.put(cs.Contract_Number__c, new List<Case>());
                }
                contractNameToRelevantCaseListMap.get(cs.Contract_Number__c).add(cs);
                releventCaseIdSet.add(cs.Id);
            }
 
            System.debug('###releventCaseIdSet==> ' + releventCaseIdSet);
            Map<Id, List<Request_Per_Meter__c>> caseToExistingRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
            for (Request_Per_Meter__c rpm : [SELECT Id, Name, Short_Number__c, Request__c, Contract_Number__c
                                             FROM Request_Per_Meter__c
                                             WHERE Short_Number__c IN: rPMShortNumberSet
                                             AND Request__c IN: releventCaseIdSet
                                             AND Contract_Number__c IN: contractNameToRelevantCaseListMap.keySet()
                                             AND Historical_Info_Data_Without_Meters__c = true]) {
                if (!caseToExistingRPMListMap.containsKey(rpm.Request__c)) {
                    caseToExistingRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
                }
                caseToExistingRPMListMap.get(rpm.Request__c).add(rpm);
            }                
            
            System.debug('###caseToExistingRPMListMap===> ' + caseToExistingRPMListMap);
            
            for (String contrName : contractNameToRelevantCaseListMap.keySet()) {
                for (Case cs : contractNameToRelevantCaseListMap.get(contrName)) {
                    for (Inbound_Shoval_UpdateData.RequestPerMeter rm : contracNumberToRPMListMap.get(contrName)) {
                        if (!caseToExistingRPMListMap.containsKey(cs.Id)) {
                            Request_Per_Meter__c rpm = mapping.createRequestPerMeterToInsert(rm);
                            rpm.Request__c = cs.Id;
                            requestPerMeterFromShovalList.add(rpm);
                        }
                    }                    
                }
            }
            System.debug('###contracNumberToRPMListMap===> ' + contracNumberToRPMListMap);
            System.debug('###contractNameToRelevantCaseListMap===> ' + contractNameToRelevantCaseListMap);
            
            //Inserting Request_Per_Meter__c
            System.debug('###requestPerMeterFromShovalList===> ' + requestPerMeterFromShovalList);
            if(!requestPerMeterFromShovalList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(requestPerMeterFromShovalList, 'Request_Per_Meter__c', 'Insert', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
            }
            System.debug('###contractPrivateToAccountMap===> ' + contractPrivateToAccountMap);
            System.debug('###contractToAccountMap===> ' + contractToAccountMap);
            
            // for(Account acc : [SELECT Id, ID_BN__c FROM Account WHERE ID_BN__c IN: accountIDBNSet]){
            //     accIDBNToAcctIdMap.put(acc.ID_BN__c, acc.Id);
            // }
            // System.debug('#######accIDBNToAcctIdMap ' + accIDBNToAcctIdMap);

            //!Max 23.06.24 start
            for(Account acc : [SELECT Id, ID_BN__c FROM Account WHERE ID_BN__c IN: IDBN_ToUpsertAccountMap.keySet()]){
                accIdToIsPrivateMap.put(acc.Id, false);
            }
            System.debug('#######accIdToIsPrivateMap==> ' + accIdToIsPrivateMap);
            //!Max 23.06.24 end

            for(Contract__c newContr : contrNameToContractMap.values()){
                //!!! update customer of contract by upsert
                if(contractToAccountMap.containsKey(newContr.Name)){
                    newContr.Customer__c = IDBN_ToUpsertAccountMap.get(contractToAccountMap.get(newContr.Name))?.Id;
                } else if(contractPrivateToAccountMap.containsKey(newContr.Name)){
                    newContr.Customer__c = IDBN_ToUpsertAccountMap.get(contractPrivateToAccountMap.get(newContr.Name))?.Id;
                }
            }
            
            Schema.SObjectField contractName = Contract__c.Fields.Name;
            Database.UpsertResult[] contractURList = Database.upsert(contrNameToContractMap.values(), contractName, false);
            System.debug('#######contRactUR ' + contractURList);
            
            for(Database.UpsertResult contractUR : contractURList){
                contractIdSet.add(contractUR.getId());
            }
            System.debug('###ContractsToUpser===> ' + contrNameToContractMap.values());
            contractToUpsertList = [SELECT Id, Name, Customer__c, Customer__r.PersonContactId
                                    FROM Contract__c
                                    WHERE Id IN: contractIdSet FOR UPDATE];
            System.debug('contractToUpsertList ~~~~> ' + contractToUpsertList);
            updateContracts(contractToUpsertList); 
            updateCase(contractToUpsertList, contractIdSet, genReqList);

            for (Meter__c oldMeter : [SELECT Id, Name, Status__c, S3FieldsChanged__c, Voltage__c, VoltageShoval__c, Voltage_Change_Date__c, VoltageChangeDateShoval__c, Meter_Type__c, MeterTypeShoval__c, MultiplyingFactor__c
                                      FROM Meter__c
                                      WHERE Name IN: meterToContractMap.keySet()]) {
                oldMeterNameToMeterMap.put(oldMeter.Name, oldMeter);
            }
            System.debug('###oldMeterNameToMeterMap==> '+ oldMeterNameToMeterMap);
            
            for(Meter__c meter : meterToUpsertList){
                System.debug('#######meter: '+ meter);
                System.debug('#######meterToContractMap: '+meterToContractMap);
                System.debug('#######contractNumberToIdMap: '+contractNumberToIdMap);
                System.debug('#######meter.Customer_Contract__c: '+contractNumberToIdMap.get(meterToContractMap.get(meter.Name)));
                //if this meter is a new meter from Shoval and it's not exist:
                if (!oldMeterNameToMeterMap.containsKey(meter.Name)) {
                    meter.Voltage__c = meter.VoltageShoval__c;
                    meter.Voltage_Change_Date__c = meter.VoltageChangeDateShoval__c;
                    meter.Meter_Type__c = meter.MeterTypeShoval__c;
                    if (meter.MultiplyingFactor__c == null) {
                        meter.MultiplyingFactor__c = 1;
                    }
                } else {
                    Meter__c oldMeter = oldMeterNameToMeterMap.get(meter.Name);
                    if (String.isEmpty(meter.Status__c) && !String.isEmpty(oldMeter.Status__c)) {
                        meter.Status__c = oldMeter.Status__c;
                    }
                    if (meter.MultiplyingFactor__c == null && oldMeter.MultiplyingFactor__c != null) {
                        meter.MultiplyingFactor__c = oldMeter.MultiplyingFactor__c;
                    }
                    if (meter.MultiplyingFactor__c == null && oldMeter.MultiplyingFactor__c == null) {
                        meter.MultiplyingFactor__c = 1;
                    }
                    if (oldMeter.Voltage__c == null && oldMeter.VoltageShoval__c != null) {
                        meter.Voltage__c = meter.VoltageShoval__c;
                    } else if (oldMeter.Voltage__c != meter.VoltageShoval__c && meter.VoltageShoval__c != null) {
                        meter.Voltage__c = meter.VoltageShoval__c;
                        meter.S3FieldsChanged__c = true;
                    }
                    if (oldMeter.Voltage_Change_Date__c == null && oldMeter.VoltageChangeDateShoval__c != null) {
                        meter.Voltage_Change_Date__c = meter.VoltageChangeDateShoval__c;
                    } else if (oldMeter.Voltage_Change_Date__c != meter.VoltageChangeDateShoval__c && meter.VoltageChangeDateShoval__c != null) {
                        meter.Voltage_Change_Date__c = meter.VoltageChangeDateShoval__c;
                        meter.S3FieldsChanged__c = true;
                    }
                    if (oldMeter.Meter_Type__c == null && oldMeter.MeterTypeShoval__c != null) {
                        meter.Meter_Type__c = meter.MeterTypeShoval__c;
                    } else if (oldMeter.Meter_Type__c != meter.MeterTypeShoval__c && meter.MeterTypeShoval__c != null && meter.MeterTypeShoval__c != 'Error') {
                        meter.Meter_Type__c = meter.MeterTypeShoval__c;
                        meter.S3FieldsChanged__c = true;
                    }
                }
                meter.Customer_Contract__c = contractNumberToIdMap.get(meterToContractMap.get(meter.Name));
                if(contractToAccountMap.containsKey(meterToContractMap.get(meter.Name))){
                    meter.End_Customer__c = IDBN_ToUpsertAccountMap.get(contractToAccountMap.get(meterToContractMap.get(meter.Name)))?.Id;
                } else if(contractPrivateToAccountMap.containsKey(meterToContractMap.get(meter.Name))){
                    meter.End_Customer__c =  IDBN_ToUpsertAccountMap.get(contractPrivateToAccountMap.get(meterToContractMap.get(meter.Name)))?.Id;
                }
                if(meter.Invalid_Meter_Date_From_S3__c != null) {
                    if(existMeterInvalidMeterMap.containsKey(meter.Name)){
                        if(meter.Invalid_Meter_Date_From_S3__c != null){
                            meter.Invalid_Meter_Date_From_S3__c = existMeterInvalidMeterMap.get(meter.Name);
                        }else{
                            meter.Invalid_Meter_Date_From_S3__c = null;
                        }
                    }
                }
                
            }
            
            Schema.SObjectField meterNr = Meter__c.Fields.Name;
            Database.UpsertResult[] meterURList = Database.upsert(meterToUpsertList, meterNr, false);
            
            System.debug('########meterURList: ' + meterURList);
            for(Database.UpsertResult metertUR : meterURList){
                meterIdSet.add(metertUR.getId());
            }
            System.debug('###meterIdSet===> ' + meterIdSet);

            for(Contract__c contr : contractToUpsertList){
                contractNumberSet.add(contr.Name);
            }
            System.debug('###contractNumberSet===> ' + contractNumberSet);
            
            meterToUpsertList = [SELECT Id, Customer_Contract__c, Name, ShortNumber__c, Meter_Type__c, Customer_Contract__r.Name, Meter_Code__c, MultiplyingFactor__c, Voltage__c, KVA__c
                                 FROM Meter__c
                                 WHERE Id IN: meterIdSet];
            
            updateRequestPerMeter(meterToUpsertList);
            Utils_Global_Functions.insertLogWebService('Success', 'Info', 'Shoval_UpdateContractsMetersData', '/SapShoval/Pele/ChangeOfSupplierRequest', 'Shoval_UpdateContractsMetersData', JSON.serialize(genReqList));
        } catch (Exception e) {
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Shoval_UpdateContractsMetersData', '/SapShoval/Pele/ChangeOfSupplierRequest', 'Shoval_UpdateContractsMetersData', JSON.serialize(genReqList));
        }
    }
    
    //check if need this method
    private static void updateContracts(List<Contract__c> contractToUpsertList){
        for(Contract__c contr : contractToUpsertList){
            contr.Last_S3_Run__c = DateTime.now();
            contractNumberToIdMap.put(contr.Name, contr.Id);
            //Checking if Contract is Lookup of Buiseness or Private Account
            // if(contractToAccountMap.containsKey(contr.Name)){
            //     contr.Customer__c = customerIdToAccIdMap.get(contractToAccountMap.get(contr.Name));
            // } else if(contractPrivateToAccountMap.containsKey(contr.Name)){
            //     contr.Customer__c = customerIdToAccIdMap.get(contractPrivateToAccountMap.get(contr.Name));
            // }
        }
        
        Utils_Global_Functions.dmlOnObjectListWithLog(contractToUpsertList, 'Contract__c', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
    }
    
    private static void updateCase(List<Contract__c> contractToUpsertList, Set<Id> contractIdSet, List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList){
        Map<String, Contract__c> contractMap = new Map<String, Contract__c>();
        Map<String, Id> contactIdToAccIdMap = new Map<String, Id>();
        Map<String, Id> contactIDTocontactIdMap = new Map<String, Id>();
        Map<String, Id> contactIdNrToAccFromCaseMap = new Map<String, Id>();
        Map<Id, Contact> accToContactMap = new Map<Id, Contact>();
        Map<Id, Id> contactToAccMap = new Map<Id, Id>();
        Set<Id> customerIdSet = new Set<Id>();
        Set<String> contIdSet = new Set<String>();
        
        for(Contract__c cont : contractToUpsertList){
            contractMap.put(cont.Name, cont);
        }
        
        System.debug('#######contractMap: ' + contractMap);
        List<Case> caseToUpdateList = new List<Case>();
        // String contIds = '';
        
        for(Case cs : [SELECT Id, CaseNumber, End_Customer__c, Customer_Contract__c, Contract_Number__c, Customer_Contact_From_Shoval__c, Contact_Id__c, Contact_Mobile_Phone__c, Contact_Email__c, Customer_Contact_Details_From_Shoval__c,
                       Contact_First_Name__c, Contact_Last_Name__c, AccountId, ContactId, RecordType.DeveloperName, Identification_Number__c
                       FROM Case
                       WHERE Contract_Number__c IN: contractMap.keySet()
                       AND Status = 'In Process'
                       AND StatusReason__c = 'Data Submitted Successfully']){
            
            if (!contactIdToCaseListMap.containsKey(cs.Contact_Id__c)) {
                contactIdToCaseListMap.put(cs.Contact_Id__c, new List<Case>());
            }
            contactIdToCaseListMap.get(cs.Contact_Id__c).add(cs);
            Contract__c contr = contractMap.get(cs.Contract_Number__c);
            Case caseToUpdate = new Case();
            contactIdToAccIdMap.put(cs.Contact_Id__c, contr.Customer__c);
            caseToUpdate.Id = cs.Id;
            caseToUpdate.AccountId = cs.AccountId;
            caseToUpdate.Contact_Id__c = cs.Contact_Id__c;
            caseToUpdate.Contact_Email__c = cs.Contact_Email__c;
            caseToUpdate.Contact_Mobile_Phone__c = cs.Contact_Mobile_Phone__c;
            caseToUpdate.Contract_Number__c = cs.Contract_Number__c;
            caseToUpdate.Customer_Contract__c = contr.Id;
            caseToUpdate.End_Customer__c = contr.Customer__c;
            caseIdToEndCustomerIdMap.put(cs.Id, contr.Customer__c);
            contIdSet.add(caseToUpdate.Contact_Id__c);
            // contIds += '\'' + cs.Contact_Id__c + '\'' + ',';
            System.debug('#@#@#@#cs===> ' + cs);
            // System.debug('######isPrivate: ' + accIdToIsPrivateMap.get(contr.Customer__c)); //!Max 23.06.24
            System.debug('######contr.Customer__c: ' + contr.Customer__c);
            System.debug('######contr.Customer__r.PersonContactId: ' + contr.Customer__r.PersonContactId);
            System.debug('######cs.CaseNumber: ' + cs.CaseNumber);
            if(!accIdToIsPrivateMap.containsKey(contr.Customer__c)){
                customerIdSet.add(contr.Customer__c);
                System.debug('@#####contr.Customer__c: ' + contr.Customer__c);
            }
            caseToUpdateList.add(caseToUpdate);
            contactIdNrToAccFromCaseMap.put(cs.Contact_Id__c, cs.AccountId);
        }
        // System.debug('####contIds: ' + contIds);
        System.debug('@#####contIdSet: ' + contIdSet);
        //need to check what kind of encryption the ID__c field is.
        for(Contact cnt : [SELECT Id, ID__c FROM Contact WHERE ID__c IN: contIdSet]){
            contactIDTocontactIdMap.put(cnt.ID__c, cnt.Id);
        }
        // Utils_Global_Functions.WithoutSharingWrapper withoutShareQuery = new Utils_Global_Functions.WithoutSharingWrapper();
        // String queryString = 'SELECT Id, ID__c'+ 
        //     				 ' FROM Contact '+
        //     				 ' WHERE ID__c IN ('+contIds.removeEnd(',')+')';            
        // List<Contact> contactList = withoutShareQuery.getRecords(queryString);
        // System.debug('#####contactList ' + contactList);
        // for(Contact cont : contactList){                                       
        //     contactIDTocontactIdMap.put(cont.ID__C, cont.Id);
        // }
        System.debug('#####contactIDTocontactIdMap===> ' + contactIDTocontactIdMap);
        for(Case cs : caseToUpdateList){
            cs.Customer_Contact_From_Shoval__c = contactIDTocontactIdMap?.get(cs.Contact_Id__c);
        }
        Map<String, Id> contactIdToContactMap = upsertContact(caseToUpdateList, contactIdToAccIdMap, contactIdNrToAccFromCaseMap); 
        System.debug('@#@##@@contactIdToContactMap: ' + contactIdToContactMap);
        //check if we can marge to "fors" [310] and [316] here
        for(Case cs : caseToUpdateList){
            cs.S3_Succeeded__c = true;
            //need to check if we need to populate the cs.ContactId
            // cs.ContactId = contactIdToContactMap?.get(cs.Contact_Id__c);
        }

        System.debug('@######customerIdSet: '+ customerIdSet);
        // System.debug('@######accIdToContIdMap: '+ accIdToContIdMap); //!Max 23.06.24
        System.debug('@######caseToUpdateList: '+ caseToUpdateList);
        
        if(!customerIdSet.isEmpty()){
            // for(Contact cont : [SELECT Id, AccountId, ID__c, Account.ID_BN__c FROM Contact WHERE AccountId IN: customerIdSet]){ //!Max 23.06.24
            //     if(accIdToContIdMap.get(cont.Account.ID_BN__c) == cont.ID__c){
            //         accToContactMap.put(cont.AccountId, cont);
            //     }
            // }
            // System.debug('#######accToContactMap: '+ accToContactMap);
            
            Map<Id, Id> accToContFromACRMap = new Map<Id, Id>();
            for(AccountContactRelation acr : [SELECT Id, ContactId, AccountId FROM AccountContactRelation WHERE AccountId IN: customerIdSet]){
                accToContFromACRMap.put(acr.AccountId, acr.ContactId);
            }
            System.debug('#######accToContFromACRMap: '+ accToContFromACRMap);
        }
        Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
    } 
    
    private static Map<String, Id> upsertContact(List<Case> caseToUpdateList, Map<String, Id> contactIdToAccIdMap, Map<String, Id> contactIdNrToAccFromCaseMap){
        
        Map<String, Contact> newContIdToNewContMap = new Map<String, Contact>();
        Map<String, List<Case>> caseListLookupFieldsMap = new Map<String, List<Case>>();
        Map<String, List<Case>> caseListLookupFieldsFullMap = new Map<String, List<Case>>();
        List<Contact> foundAndCreatedContactsList = new List<Contact>();
        Set<String> contactIdNumberSet = new Set<String>();

        for(Case cs : caseToUpdateList){
            contactIdNumberSet.add(cs.Contact_Id__c); //this may be duplicated
            if (!contactIdToCaseListNewMap.containsKey(cs.Contact_Id__c)) {
                contactIdToCaseListNewMap.put(cs.Contact_Id__c, new List<Case>());
            }
            contactIdToCaseListNewMap.get(cs.Contact_Id__c).add(cs);
        }

        Map<Id,Id> accToContactMap = new Map<Id,Id>();
        //this query may be duplicated
        List<Contact> contactFromCaseList = [SELECT Id, AccountId, ID__c, FirstName, LastName, Email, MobilePhone
                                             FROM Contact
                                             WHERE ID__c IN: contactIdNumberSet];

        System.debug('@##@contactIdNumberSet: ' + contactIdNumberSet);
        System.debug('@##@contactFromCaseList: ' + contactFromCaseList);
        
        Map<String, Contact> contactIdToContactMap = new Map<String, Contact>();
        if(!contactFromCaseList.isEmpty()) {
            for(Contact cont : contactFromCaseList){
                contactIdToContactMap.put(cont.ID__c, cont);
            }
        }
        System.debug('###contactIdToContactMap===> ' + contactIdToContactMap);

        Id businessRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        Id privateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();
        
        System.debug('$#contactIdToAccIdMap==> ' + contactIdToAccIdMap);
        for(String contId : contactIdNumberSet){
            for(Case cs : contactIdToCaseListMap.get(contId)){              
                System.debug('###cs===> ' + cs);
                System.debug('###cs.RecordType.DeveloperName===> ' + cs.RecordType.DeveloperName);
                if(cs.RecordType.DeveloperName != 'End_Deal'){
                    if(!contactIdToContactMap.containsKey(contId)){
                        Contact contToInsert = new Contact();
                        System.debug('#$%$#contactIdToAccIdMap.get(cs.Contact_Id__c): ' + contactIdToAccIdMap.get(cs.Contact_Id__c));
                        // System.debug('#$%$#cs.accIdToIsPrivateMap: ' + accIdToIsPrivateMap); //!Max 23.06.24
                        // contToInsert.RecordTypeId = accIdToIsPrivateMap.get(contactIdToAccIdMap.get(cs.Contact_Id__c)) ? privateRTId : businessRTId; //!Max 23.06.24
                        contToInsert.RecordTypeId = privateRTId; //!Max 23.06.24
                        contToInsert.FirstName = cs.Contact_First_Name__c;
                        contToInsert.LastName = cs.Contact_Last_Name__c;
                        contToInsert.ID__c = cs.Contact_Id__c;
                        contToInsert.AccountId = contactIdToAccIdMap?.get(cs.Contact_Id__c);
                        System.debug('@#@#@contToInsert: ' + contToInsert);
                        newContIdToNewContMap.put(contToInsert.ID__c, contToInsert);
                        System.debug('@##@newContIdToNewContMap: ' + newContIdToNewContMap);
                    } else {
                        accToContactMap.put(contactIdToAccIdMap.get(cs.Contact_Id__c), contactIdToContactMap.get(contId).Id);
                        System.debug('@##@contactIdToContactMap.get(contId).Id: ' + contactIdToContactMap.get(contId).Id);
                    } 
                    break;
                }
            }
        }
        System.debug('###accToContactMap===> ' + accToContactMap);
        Map<String, Id> contactToPopulateInCaseMap = new Map<String, Id>();
        if(!newContIdToNewContMap.isEmpty()){
            Insert newContIdToNewContMap.values(); 
        }
        System.debug('###newContIdToNewContMap===> ' + newContIdToNewContMap);

        //Filling the List of all contacts (created and fond)
        foundAndCreatedContactsList.addAll(contactFromCaseList);
        foundAndCreatedContactsList.addAll(newContIdToNewContMap.values());
        System.debug('###foundAndCreatedContactsList===>' + foundAndCreatedContactsList);
        
        for(String contId : contactIdNumberSet){
            for(Case cs : contactIdToCaseListMap.get(contId)){
                if (!caseListLookupFieldsMap.containsKey(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c)) {
                    caseListLookupFieldsMap.put(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c, new List<Case>());
                }
                caseListLookupFieldsMap.get(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c).add(cs);
                if (!caseListLookupFieldsFullMap.containsKey(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c)) {
                    caseListLookupFieldsFullMap.put(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c, new List<Case>());
                }
                caseListLookupFieldsFullMap.get(cs.AccountId + ':' + contactIdToAccIdMap.get(cs.End_Customer__c) + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c).add(cs);
            }
        }
        System.debug('@##@caseListLookupFieldsMap: ' + caseListLookupFieldsMap);
        System.debug('@##@caseListLookupFieldsFullMap: ' + caseListLookupFieldsFullMap);

        //Request in tracker2 01340
        //GOOD LUCK AND GOD HELP YOU!!!
        //if Contact was not foud:
        createAccContRelation(newContIdToNewContMap.values());
        contToContDetMap = createContactDetails(newContIdToNewContMap.values());
        //if Contact was found:
        if(!accToContactMap.isEmpty()){
            createACRForExistingContact(accToContactMap);
        }
        createContactDetailsForExistingContact(foundAndCreatedContactsList, contToContDetMap, contactIdNrToAccFromCaseMap, contactIdToAccIdMap, caseListLookupFieldsMap, caseListLookupFieldsFullMap);
        
        for(Contact cont : [SELECT Id, ID__c FROM Contact WHERE ID__c IN: contactIdToContactMap.keySet() OR ID__c IN: newContIdToNewContMap.keySet()]){
            System.debug('@#$#@cont: ' + cont);
            contactToPopulateInCaseMap.put(cont.ID__c, cont.Id);
        }
        System.debug('@##@contactToPopulateInCaseMap: ' + contactToPopulateInCaseMap);
        return contactToPopulateInCaseMap;
    }
    
    private static void createAccContRelation(List<Contact> contactList){
        List<AccountContactRelation> acrToInsertList = new List<AccountContactRelation>();
        
        for(Contact cont : contactList){
            AccountContactRelation acrToInsert = new AccountContactRelation();
            acrToInsert.ContactId = cont.Id;
            acrToInsert.AccountId = cont.AccountId;
            acrToInsertList.add(acrToInsert);
        }
        System.debug('#######acrToInsertList: '+ acrToInsertList);
        Database.SaveResult[] acrSR = Database.insert(acrToInsertList, false);
        System.debug('#######acrSR: '+ acrSR);
    }
    
    private static Map<Id, Contact_Details__c> createContactDetails(List<Contact> contactList){
        Map<Id, String> contactSFIdToContactIdMap = new Map<Id, String>();
        List<Contact_Details__c> contDetailsToInsertList = new List<Contact_Details__c>();
        List<Case> caseToUpdateList = new List<Case>();
        Map<Id, Contact_Details__c> contToContDetMap = new Map<Id, Contact_Details__c>();
        Set<Id> contactIdSet = new Set<Id>();
        for(Contact cont : contactList){
            for (Case cs : contactIdToCaseListNewMap?.get(cont.ID__c)) {   
                Contact_Details__c contDet = new Contact_Details__c();
                contDet.Contact__c = cont.Id;
                contDet.Email__c = cs.Contact_Email__c;
                contDet.Mobile__c = cs.Contact_Mobile_Phone__c;
                contDetailsToInsertList.add(contDet);
                contToContDetMap.put(cont.Id,contDet);
                contactSFIdToContactIdMap.put(cont.Id, cont.ID__c);
                contactIdSet.add(contDet.Contact__c);
                
                break;
            }
        }
        System.debug('@##@contDetailsToInsertList: ' + contDetailsToInsertList);
        System.debug('@##@contToContDetMap: ' + contToContDetMap);
        Utils_Global_Functions.dmlOnObjectListWithLog(contDetailsToInsertList, 'Contact_Details__c', 'insert', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
        
        for (Contact_Details__c contDet : [SELECT Id, Contact__c FROM Contact_Details__c WHERE Contact__c IN: contactIdSet]){
            for(Case cs : contactIdToCaseListMap.get(contactSFIdToContactIdMap.get(contDet.Contact__c))){
                cs.Customer_Contact_Details_From_Shoval__c = contDet.Id;
                //Need to check if Case is not duplicated
                caseToUpdateList.add(cs);
            }
        }
        Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch'); 
        return contToContDetMap;
    }
    
    private static void createACRForExistingContact(Map<Id,Id> accToContactMap){
        
        List<AccountContactRelation> acrToInsertList = new List<AccountContactRelation>();
        
        List<AccountContactRelation> acrList = [SELECT Id, AccountId, ContactId
                                                FROM AccountContactRelation
                                                WHERE AccountId IN: accToContactMap.keySet()
                                                AND ContactId IN: accToContactMap.values()];
        System.debug('@##@acrList: ' + acrList);
        if(!acrList.isEmpty()){
            for(AccountContactRelation acr : acrList){
                if(accToContactMap.get(acr.AccountId) == acr.ContactId){
                    accToContactMap.remove(acr.AccountId);
                }
            }
        }
        if(!accToContactMap.isEmpty()){
            for(Id accId : accToContactMap.keySet()){
                AccountContactRelation acr = new AccountContactRelation();
                acr.AccountId = accId;
                acr.ContactId = accToContactMap.get(accId);
                acrToInsertList.add(acr);
            }
            System.debug('@##@acrToInsertList: ' + acrToInsertList);
            Utils_Global_Functions.dmlOnObjectListWithLog(acrToInsertList, 'AccountContactRelation', 'insert', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
        }
    }
    
    private static void createContactDetailsForExistingContact(List<Contact> contactList, Map<Id, Contact_Details__c> contToContDetMap, Map<String, Id> contactIdNrToAccFromCaseMap, Map<String, Id> contactIdToAccIdMap, Map<String, List<Case>> caseListLookupFieldsMap, Map<String, List<Case>> caseListLookupFieldsFullMap){
    
        List<Case> caseToUpdateList = new List<Case>();
        Map<Id, Contact_Details__c> contactToContactDetailsMap = new Map<Id, Contact_Details__c>();
        Map<Id, Contact> contactMap = new Map<Id, Contact>();
        Map<String, Contact> contactIdMap = new Map<String, Contact>();
        Map<String, Id> contactIDTocontactIdMap = new Map<String, Id>();
        Set<Id> accFromCaseIdSet = new Set<Id>();
        Set<Id> endCustomerFromCaseIdSet = new Set<Id>();
        Set<String> contactIdFromCaseSet = new Set<String>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrFullMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        
        for(Contact cont : contactList){
            contactMap.put(cont.Id, cont);
            contactIdMap.put(cont.ID__c, cont);
            for (Case cs : contactIdToCaseListNewMap?.get(cont.ID__c)) {
                accFromCaseIdSet.add(cs.AccountId);
                endCustomerFromCaseIdSet.add(caseIdToEndCustomerIdMap?.get(cs.Id));
                contactIdFromCaseSet.add(cs.Customer_Contact_From_Shoval__c);
            }
        }

        System.debug('@$$@contactList===> ' + contactList);
        System.debug('###contactIdToCaseListMap===> ' + contactIdToCaseListMap);
        System.debug('###contactIdToCaseListNewMap===> ' + contactIdToCaseListNewMap);
        System.debug('@##@contactMap: ' + contactMap);
        System.debug('###contactIdMap===> ' + contactIdMap);
        System.debug('###accFromCaseIdSet===> ' + accFromCaseIdSet);
        System.debug('###endCustomerFromCaseIdSet===> ' + endCustomerFromCaseIdSet);
        System.debug('###contactIdFromCaseSet===> ' + contactIdFromCaseSet);
        System.debug('###caseIdToEndCustomerIdMap===> ' + caseIdToEndCustomerIdMap);

        List<Contact_Details_Supplier_and_customer_Re__c> existingCdsacrList = [SELECT Id, Supplier__c, Customer__c, Contact_Details__c, Contact_Details__r.ID__c, Contact_Details__r.Contact_Record_ID__c, Contact_Details__r.Contact__c, Email__c, Mobile__c
                                                                                FROM Contact_Details_Supplier_and_customer_Re__c
                                                                                WHERE Supplier__c IN: accFromCaseIdSet
                                                                                AND Customer__c IN: endCustomerFromCaseIdSet
                                                                                AND Contact_Details__r.Contact_Record_ID__c IN: contactIdFromCaseSet];
        System.debug('@##@existingCdsacrList: ' + existingCdsacrList);
        if(!existingCdsacrList.isEmpty()){
            for(Contact_Details_Supplier_and_customer_Re__c cdsacr : existingCdsacrList){
                relatedCaseFieldsToCdsacrMap.put(cdsacr.Supplier__c + ':' + cdsacr.Customer__c + ':' + cdsacr.Contact_Details__r.ID__c, cdsacr);
                relatedCaseFieldsToCdsacrFullMap.put(cdsacr.Supplier__c + ':' + cdsacr.Customer__c + ':' + cdsacr.Contact_Details__r.ID__c + ':' + cdsacr.Email__c + ':' + cdsacr.Mobile__c, cdsacr);
            }
            System.debug('@##@relatedCaseFieldsToCdsacrMap: ' + relatedCaseFieldsToCdsacrMap);
            System.debug('@##@relatedCaseFieldsToCdsacrFullMap: ' + relatedCaseFieldsToCdsacrFullMap);
        }
        
        Set<Id> caseIdSet = new Set<Id>();
        List<Case> caseWithNoRelationObjectList = new List<Case>();

        for(String contId : contactIdToCaseListNewMap.keySet()){
            for(Case cs : contactIdToCaseListNewMap.get(contId)) {
                caseIdSet.add(cs.Id);
            }
        }
        System.debug('###caseIdSet===> ' + caseIdSet);

        //need to check if this query is not duplicated from [306]
        for(Contact cnt : [SELECT Id, ID__c FROM Contact WHERE ID__c IN: contactIdToCaseListNewMap.keySet()]){
            contactIDTocontactIdMap.put(cnt.ID__c, cnt.Id);
        }

        for (String contId : contactIdToCaseListNewMap.keySet()) {
            for(Case cs : contactIdToCaseListNewMap.get(contId)) {
                Contact_Details_Supplier_and_customer_Re__c cDSaCR = relatedCaseFieldsToCdsacrFullMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c);
                System.debug('###cDSaCR_Full===> ' + cDSaCR);
                if(cDSaCR != null) {
                    cs.Customer_Contact_Details_From_Shoval__c = cDSaCR.Contact_Details__c;
                    cs.Customer_Contact_From_Shoval__c = contactIDTocontactIdMap.get(cs.Contact_Id__c); 
                    caseToUpdateList.add(cs); 
                } else if (relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c) != null){
                    cDSaCR = relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c);
                    System.debug('###cDSaCR_Basic===> ' + cDSaCR);
                    cs.Customer_Contact_From_Shoval__c = contactIDTocontactIdMap.get(cs.Contact_Id__c);
                } else {
                    caseWithNoRelationObjectList.add(cs);
                }
            }
        }
        if (!caseToUpdateList.isEmpty()) {
            Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
        }

        System.debug('###caseToUpdateList===> ' + caseToUpdateList);
        System.debug('###caseWithNoRelationObjectList===> ' + caseWithNoRelationObjectList);
        if(!caseWithNoRelationObjectList.isEmpty()){
            Map<Id, Contact_Details__c> caseToFoundContDetMap = new Map<Id, Contact_Details__c>();
            Set<String> contactIdFromCaseWithNoRelationSet = new Set<String>();
            Set<String> contactEmailFromCaseWithNoRelationSet = new Set<String>();
            Set<String> contactMobileFromCaseWithNoRelationSet = new Set<String>();
            for(Case cs : caseWithNoRelationObjectList){
                System.debug('###contactIdToCaseListMap.get(cs.Contact_Id__c)===> ' + contactIdToCaseListMap.get(cs.Contact_Id__c));
                contactIdFromCaseWithNoRelationSet.add(cs.Contact_Id__c);
                contactEmailFromCaseWithNoRelationSet.add(cs.Contact_Email__c);
                contactMobileFromCaseWithNoRelationSet.add(cs.Contact_Mobile_Phone__c);
            }
            System.debug('###contactIdFromCaseWithNoRelationSet===> ' + contactIdFromCaseWithNoRelationSet);
            System.debug('###contactEmailFromCaseWithNoRelationSet===> ' + contactEmailFromCaseWithNoRelationSet);
            System.debug('###contactMobileFromCaseWithNoRelationSet===> ' + contactMobileFromCaseWithNoRelationSet);
            Map<String, Contact_Details__c> contactIdToFoundContDetMap = new Map<String, Contact_Details__c>();
            Map<String, Contact_Details__c> keyToCDMap = new Map<String, Contact_Details__c>();
            //get Contact_Details__c related to caseWithNoRelationObjectList
            List<Contact_Details__c> contactDetailsList = [SELECT Id, Contact__c, ID__c, ID_Number__c, Email__c, Mobile__c 
                                                           FROM Contact_Details__c 
                                                           WHERE ID_Number__c IN: contactIdFromCaseWithNoRelationSet
                                                           AND Email__c IN: contactEmailFromCaseWithNoRelationSet
                                                           AND Mobile__c IN: contactMobileFromCaseWithNoRelationSet];
            System.debug('###contactDetailsList===> ' + contactDetailsList);
            if(!contactDetailsList.isEmpty()){
                //prepare Map with Contact ID, Contact Email, Contact Mobile from Contact_Details__c as a key and Contact_Details as a value.
                for(Contact_Details__c cd : contactDetailsList){
                    keyToCDMap.put(cd.ID__c + ':' + cd.Email__c + ':' + cd.Mobile__c, cd);
                    contactIdToFoundContDetMap.put(cd.ID_Number__c, cd);
                }
            }

            List<Contact> contList = [SELECT Id, ID__c FROM Contact WHERE ID__c IN: contactIdToCaseListMap.keySet()];
            Map<String, Id> contactIdToContactSFIdMap = new Map<String, Id>();
            for (Contact cont : contList) {
                contactIdToContactSFIdMap.put(cont.ID__c, cont.Id);
            }

            System.debug('###contactIdToContactSFIdMap===> '+ contactIdToContactSFIdMap);
            System.debug('###contactIdToFoundContDetMap===> ' + contactIdToFoundContDetMap);
            System.debug('###keyToCDMap===> ' + keyToCDMap);
            Map<Id, Contact_Details__c> caseToCDMap = new Map<Id, Contact_Details__c>();
            Map<String, Contact_Details__c> keyToSingleCDMap = new Map<String, Contact_Details__c>();
            //checking if Contact_Details__c exists for caseWithNoRelationObjectList by the key.
            for(Case cs : caseWithNoRelationObjectList){
                if(!keyToCDMap.containsKey(cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c)){
                    Contact_Details__c contDet = new Contact_Details__c();
                    contDet.Contact__c = contactIdToContactSFIdMap?.get(cs.Contact_Id__c);
                    contDet.Email__c = contactIdToCaseListMap?.get(cs.Contact_Id__c)[0]?.Contact_Email__c;
                    contDet.Mobile__c = contactIdToCaseListMap?.get(cs.Contact_Id__c)[0]?.Contact_Mobile_Phone__c; 
                    caseToCDMap.put(cs.Id, contDet); 
                } else {
                    caseToFoundContDetMap.put(cs.Id, contactIdToFoundContDetMap.get(cs.Contact_Id__c));
                }
            }
            for (Contact_Details__c cd : caseToCDMap.values()) {
                if(!keyToSingleCDMap.containsKey(cd.ID__c + ':' + cd.Email__c + ':' + cd.Mobile__c)) {
                    keyToSingleCDMap.put(cd.ID__c + ':' + cd.Email__c + ':' + cd.Mobile__c, cd);
                }
            }
            Utils_Global_Functions.dmlOnObjectListWithLog(keyToSingleCDMap.values(), 'Contact_Details__c', 'insert', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
            System.debug('###caseToCDMap===> ' + caseToCDMap);
            System.debug('###caseToFoundContDetMap===> ' + caseToFoundContDetMap);
            
            Map<String, Contact_Details_Supplier_and_customer_Re__c> contactDetailsTocDSaCReMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
            
            for(Case cs : caseWithNoRelationObjectList){
                if (contactIdMap.containsKey(cs.Contact_Id__c)) {  
                    Contact_Details_Supplier_and_customer_Re__c cDSaCRe = new Contact_Details_Supplier_and_customer_Re__c();
                    Id contDetId;
                    Contact_Details__c contDet = new Contact_Details__c();
                    //taking the right Contact_Details__c (Created or Found) to populate in Contact_Details_Supplier_and_customer_Re__c
                    if (caseToFoundContDetMap.containsKey(cs.Id)) {
                        contDetId = caseToFoundContDetMap?.get(cs.Id)?.Id;
                        contDet = caseToFoundContDetMap?.get(cs.Id);
                        System.debug('###contDet_1===> ' + contDet);
                    } else {
                        contDetId = caseToCDMap?.get(cs.Id)?.Id;
                        contDet = caseToCDMap?.get(cs.Id);
                        System.debug('###contDet_2===>' + contDet);
                    }
                    if (!contactDetailsTocDSaCReMap.containsKey(cs.AccountId + ':' + cs.End_Customer__c + ':' + contDetId)) {
                        cDSaCRe.Supplier__c = cs.AccountId;
                        cDSaCRe.Customer__c = cs.End_Customer__c;
                        cDSaCRe.Contact_Details__c = contDetId;
                        contactDetailsTocDSaCReMap.put(cs.AccountId + ':' + cs.End_Customer__c + ':' + contDetId, cDSaCRe);
                    }
                    cs.Customer_Contact_Details_From_Shoval__c = contDetId;
                    cs.Customer_Contact_From_Shoval__c = contDet.Contact__c;
                    
                    System.debug('@#@contDetId===> ' + contDetId);
                    System.debug('@#@contDet===> ' + contDet);
                }
            }
            System.debug('###contactDetailsTocDSaCReMap===> ' + contactDetailsTocDSaCReMap);
            if (!contactDetailsTocDSaCReMap.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(contactDetailsTocDSaCReMap.values(), 'Contact_Details_Supplier_and_customer_Re__c', 'insert', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
            }
            //need to check if we also need the update from [600]
            System.debug('###caseWithNoRelationObjectList===> ' + caseWithNoRelationObjectList);
            Utils_Global_Functions.dmlOnObjectListWithLog(caseWithNoRelationObjectList, 'Case', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
        }
    } 
    
    private static void updateRequestPerMeter(List<Meter__c> meterToUpsertList){
        
        Set<String> meterShortNrSet = new Set<String>();
        Set<String> rpmRelevantStatusSet = new Set<String>{'New'};
        Set<Id> customerConrtractIdSet = new Set<Id>();
        Map<String, Meter__c> meterMap = new Map<String, Meter__c>();
        Map<Id, Set<Id>> customerContractIdToRequestIdSetMap = new Map<Id, Set<Id>>();
        Map<Id, Set<String>> shortNumberToRequestIdMap = new Map<Id, Set<String>>();
        Map<String, Map<Id, List<Case>>> meterShortNumberToContractIdToCaseListMapMap = new Map<String, Map<Id, List<Case>>>();
        
        List<Request_Per_Meter__c> reqPerMeterToInsertList = new List<Request_Per_Meter__c>();
        for(Meter__c meter : meterToUpsertList){
            meterMap.put(meter.ShortNumber__c, meter);
            customerConrtractIdSet.add(meter.Customer_Contract__c);
            if(!meterShortNumberToContractIdToCaseListMapMap.containsKey(meter.ShortNumber__c)){
                meterShortNumberToContractIdToCaseListMapMap.put(meter.ShortNumber__c, new Map<Id, List<Case>>()); 
            }
            meterShortNumberToContractIdToCaseListMapMap.get(meter.ShortNumber__c).put(meter.Customer_Contract__c, new List<Case>());
        }
        meterShortNrSet = meterMap.keySet();
        System.debug('######meterMap.keySet: ' + meterMap.keySet());
        System.debug('####customerConrtractIdSet: ' + customerConrtractIdSet);
        System.debug('@##@meterShortNumberToContractIdToCaseListMapMap: ' + meterShortNumberToContractIdToCaseListMapMap);
        
        
        List<Request_Per_Meter__c> reqPerMeterToUpdateList = [SELECT Id, Name, Short_Number__c, Request__c, Contract_Number__c
                                                              FROM Request_Per_Meter__c
                                                              WHERE Short_Number__c IN: meterMap.keySet()
                                                              AND Historical_Info_Data_Without_Meters__c = false
                                                              AND Status_Reason__c = ''
                                                              AND Status__c IN: rpmRelevantStatusSet];
        for(Request_Per_Meter__c rpm : reqPerMeterToUpdateList){
            System.debug('######containsKey: ' + meterMap.containsKey(rpm.Short_Number__c));
            System.debug('######rpm.Short_Number__c: ' + rpm.Short_Number__c);
            System.debug('######rpm.Contract_Number__c: ' + rpm.Contract_Number__c);
            System.debug('######meterMap.get(rpm.Short_Number__c).Customer_Contract__r.Name: ' + meterMap.get(rpm.Short_Number__c).Customer_Contract__r.Name);
            if(meterMap.containsKey(rpm.Short_Number__c) && rpm.Contract_Number__c == meterMap.get(rpm.Short_Number__c).Customer_Contract__r.Name){ 
                rpm.Meter__c = meterMap.get(rpm.Short_Number__c).Id;
                System.debug('######rpm.Meter__c: ' + rpm.Meter__c);
            }
        }
        
        System.debug('####shortNumberToRequestIdMap: ' + shortNumberToRequestIdMap);
        Set<Id> relevantCaseIdSet = new Set<Id>();
        for(Case cs : [SELECT Id, Customer_Contract__c
                       FROM Case
                       WHERE Customer_Contract__c IN: customerConrtractIdSet
                       AND Status = 'In Process'
                       AND StatusReason__c = 'Data Submitted Successfully']){
                           relevantCaseIdSet.add(cs.Id);
                           if(!customerContractIdToRequestIdSetMap.containsKey(cs.Customer_Contract__c)){
                               customerContractIdToRequestIdSetMap.put(cs.Customer_Contract__c, new Set<Id>()); 
                           }
                           customerContractIdToRequestIdSetMap.get(cs.Customer_Contract__c).add(cs.Id);
                       }
        
        for(Request_Per_Meter__c rpm : [SELECT Id, Request__c, Short_Number__c, Meter__c
                                        FROM Request_Per_Meter__c
                                        WHERE Request__c IN: relevantCaseIdSet
                                        AND Short_Number__c IN: meterShortNrSet]){ 
                                            if(!shortNumberToRequestIdMap.containsKey(rpm.Request__c)){
                                                shortNumberToRequestIdMap.put(rpm.Request__c, new Set<String>());
                                            }
                                            shortNumberToRequestIdMap.get(rpm.Request__c).add(rpm.Short_Number__c);
                                            System.debug('>>>>>shortNumberToRequestIdMap: ' + shortNumberToRequestIdMap);
                                            
                                        }
        
        System.debug('######meterShortNrSet: ' + meterShortNrSet);
        System.debug('######customerContractIdToRequestIdMap: ' + customerContractIdToRequestIdSetMap);
        
        for(String shortNumber : meterShortNrSet){
            System.debug('######meterMap.get(shortNumber): ' + meterMap.get(shortNumber));
            System.debug('######customerContractIdToRequestIdMap.get(meterMap.get(shortNumber).Customer_Contract__c): ' + customerContractIdToRequestIdSetMap.get(meterMap.get(shortNumber).Customer_Contract__c));
            if(meterMap.containsKey(shortNumber) && customerContractIdToRequestIdSetMap.containsKey(meterMap.get(shortNumber).Customer_Contract__c)){
                for(Id requestId : customerContractIdToRequestIdSetMap.get(meterMap.get(shortNumber).Customer_Contract__c)){
                    if(shortNumberToRequestIdMap.containsKey(requestId)){ // this is the new line!
                        if(meterMap.get(shortNumber).Meter_Type__c != 'Main' && !shortNumberToRequestIdMap.get(requestId).contains(shortNumber)){
                            System.debug('######requestId: ' + requestId);
                            reqPerMeterToInsertList.add(createRequestPerMeter(meterMap.get(shortNumber), requestId));
                        } 
                    }
                }
            } 
        }
        System.debug('reqPerMeterToInsertList: ' + reqPerMeterToInsertList);
        
        //insert reqPerMeterToInsertList;
        Database.SaveResult[] reqPerMeterSaveResultList = Database.insert(reqPerMeterToInsertList);
        for(Database.SaveResult rpmSR : reqPerMeterSaveResultList){
            System.debug('######rpmSR: ' + rpmSR);
        }
        
        Utils_Global_Functions.dmlOnObjectListWithLog(reqPerMeterToUpdateList, 'Request_Per_Meter__c', 'update', 'Shoval_UpdateContractsMetersData_Queue', 'Batch');
    }
    
    @TestVisible
    private static Request_Per_Meter__c createRequestPerMeter(Meter__c meter, Id requestId){
        Request_Per_Meter__c rpmToInsert = new Request_Per_Meter__c();
        rpmToInsert.Request__c = requestId;
        rpmToInsert.Status__c = 'New';
        rpmToInsert.Fictitious_Request_Per_Meter__c = true;
        rpmToInsert.Name = meter.Name;
        rpmToInsert.Short_Number__c = meter.ShortNumber__c;
        rpmToInsert.Meter__c = meter.Id;
        rpmToInsert.Meter_Code__c = meter.Meter_Code__c;
        rpmToInsert.Meter_Type__c = meter.Meter_Type__c;
        System.debug('rpmToInsert: ' + rpmToInsert);
        return rpmToInsert;
    }
}