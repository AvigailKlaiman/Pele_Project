public with sharing class HistoricalDistributorInfoForCases_Batch implements Database.Batchable<sObject>, Database.Stateful, Schedulable{

    public HistoricalDistributorInfoForCases_Batch() {
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        String status = 'In Process';
        String histDistIECIL = 'IECIL';
        
        String queryStr = 'SELECT Id, RecordTypeId, AccountId, End_Customer__c, End_Customer__r.Record_Type_Developer_Name__c, Status, StatusReason__c, Supplier_in_Settlement__c, CaseNumber, Customer_Contract__c, '+
        'ContactId, Contact_Id__c, Contact_First_Name__c, Contact_Last_Name__c, Contact_Email__c, Contact_Mobile_Phone__c, Consumer_Name__c, Consumer_Type__c, Customer_Contact_From_Shoval__c, Private__c, '+
        'Contract_Number__c, Customer_Contact_Details_From_Shoval__c, HistoricalDistributor__c, HistoricalDistributorID__c, Identification_Number__c '+
        'FROM Case '+
        'WHERE HistoricalDistributorID__c !=: histDistIECIL '+
        'AND HistoricalDistributorID__c != null '+
        'AND StatusReason__c = null '+
        'AND Status =: status';
        
        return Database.getQueryLocator(queryStr);
    }
    
    public void execute(Database.BatchableContext bc, List<Case> caseList){
        Id caseEndDealRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Id caseMobilityRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();

        String contIds = '';
        List<Case> casesToUpdateList = new List<Case>();
        List<Meter__c> metersToInsertList = new List<Meter__c>();
        List<Meter__c> meterToUpdateList = new List<Meter__c>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        List<Contract__c> contractToInsertList = new List<Contract__c>();
        List<Contact> foundAndCreatedContactsList = new List<Contact>();
        List<Contact> contactToInsertList = new List<Contact>();
        List<Account> accountToInsertList = new List<Account>();
        Map<Id, String> caseIdToRecordTypeNameMap = new Map<Id, String>();
        Map<Id, Case> relevantCaseIdToCaseMap = new Map<Id, Case>();
        Map<String, Contact> existingContactIDToContactMap = new Map<String, Contact>();
        Map<String, Contact> contactIdMap = new Map<String, Contact>();
        Map<String, Contact> newContactIDToContactMap = new Map<String, Contact>();
        Map<String, Account> relatedAccountIdBnToAccountMap = new Map<String, Account>();
        Map<String, Account> newAccountIDBNToAccountMap = new Map<String, Account>();
        // Map<String, Meter__c> meterShortNumberToMeterMap = new Map<String, Meter__c>();
        Map<String, Meter__c> meterNameToMeterMap = new Map<String, Meter__c>();
        Map<String, Meter__c> newMeterNameToMeterMap = new Map<String, Meter__c>();
        Map<String, List<Case>> IdNumberToCaseListMap = new Map<String, List<Case>>();
        Map<Id, Request_Per_Meter__c> rpmIdToRPMMap = new Map<Id, Request_Per_Meter__c>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        // Map<Id, List<Request_Per_Meter__c>> meterIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Map<String, List<Request_Per_Meter__c>> rpmHistDistShortNumToRPMListMap = new Map<String, List<Request_Per_Meter__c>>();
        Map<String, Case> hisDisCaseNumToCaseMap = new Map<String, Case>();
        Map<String, Case> hisDisContrNumToCaseMap = new Map<String, Case>();
        Map<String, List<Case>> contactIdToCaseListMap = new Map<String, List<Case>>();
        Map<String, List<Case>> newAccountIDBNToCaseListMap = new Map<String, List<Case>>();
        Map<String, List<Case>> newContractHistDistCaseListMap = new Map<String, List<Case>>();
        Map<String, List<Case>> newContactIDToCaseListMap = new Map<String, List<Case>>();
        Map<String, List<Request_Per_Meter__c>> newMeterNameToRPMListMap = new Map<String, List<Request_Per_Meter__c>>();
        Map<Id, Contract__c> contractIdToContractMap = new Map<Id, Contract__c>();
        Map<String, Contract__c> newContractHistDistToContractMap = new Map<String, Contract__c>();
        Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();
        // Map<String, Contract__c> contractNameToRelatedContractMap = new Map<String, Contract__c>();
        // Map<String, Contract__c> contractNameToNotRelatedContractMap = new Map<String, Contract__c>();
        for (Case cs : caseList){
            System.debug('###css==> ' + cs);
            System.debug('###cs.Status==> ' + cs.Status);
            System.debug('###cs.StatusReason__c==> ' + cs.StatusReason__c);
            System.debug('###cs.HistoricalDistributorID__c==> ' + cs.HistoricalDistributorID__c);
            relevantCaseIdToCaseMap.put(cs.Id, cs);
            contIds += '\'' + cs.Contact_Id__c + '\'' + ',';
            if (!IdNumberToCaseListMap.containsKey(cs.Identification_Number__c)) {
                IdNumberToCaseListMap.put(cs.Identification_Number__c, new List<Case>());
            }
            IdNumberToCaseListMap.get(cs.Identification_Number__c).add(cs);
            
            if (!String.isEmpty(cs.Contract_Number__c)) {
                // Construct the string to check for
                String checkString = cs.HistoricalDistributorID__c + '-';
                // Check if Contract_Number__c contains the HistoricalDistributorID__c followed by a hyphen
                if (cs.Contract_Number__c.contains(checkString)) {
                    hisDisContrNumToCaseMap.put(cs.Contract_Number__c, cs);
                } else {
                    hisDisContrNumToCaseMap.put(cs.HistoricalDistributorID__c + '-' + cs.Contract_Number__c, cs);
                }
            } else {
                hisDisCaseNumToCaseMap.put(cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber, cs);
            }
            if (!contactIdToCaseListMap.containsKey(cs.Contact_Id__c)) {
                contactIdToCaseListMap.put(cs.Contact_Id__c, new List<Case>());
            }
            contactIdToCaseListMap.get(cs.Contact_Id__c).add(cs);

        }
        List<Case> relevantCaseList = [SELECT Id, End_Customer__r.Record_Type_Developer_Name__c
                                       FROM Case 
                                       WHERE Id IN: relevantCaseIdToCaseMap.keySet()];
        for (Case cs : relevantCaseList) {
            caseIdToRecordTypeNameMap.put(cs.Id, cs.End_Customer__r.Record_Type_Developer_Name__c);
        }

        System.debug('####contIds==> ' + contIds);
        System.debug('####caseIdToRecordTypeNameMap==> ' + caseIdToRecordTypeNameMap);
        System.debug('####relevantCaseList==> ' + relevantCaseList);
        System.debug('###contactIdToCaseListMap==> ' + contactIdToCaseListMap);
        System.debug('###IdNumberToCaseListMap==> ' + IdNumberToCaseListMap);
        System.debug('###relevantCaseIdToCaseMap==> ' + relevantCaseIdToCaseMap);
        System.debug('###hisDisContrNumToCaseMap==> ' + hisDisContrNumToCaseMap);
        System.debug('###hisDisCaseNumToCaseMap==> ' + hisDisCaseNumToCaseMap);
        if (!relevantCaseIdToCaseMap.isEmpty()) {
            for (Contract__c contr : [SELECT Id, Name, Customer__c, Private__c, Status__c, HistoricalDistributor__c, ParentContract__c, Supplier_License__c
                                      FROM Contract__c
                                      WHERE Name IN: hisDisContrNumToCaseMap.keySet()
                                      OR Name IN: hisDisCaseNumToCaseMap.keySet()]){
                contractNameToContractMap.put(contr.Name, contr);
                contractIdToContractMap.put(contr.Id, contr);
            }
            System.debug('###contractIdToContractMap==> ' + contractIdToContractMap);
            
            for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Short_Number__c, Status_Reason__c, Request__c, HistoricalDistributorIDNew__c, Meter__c, MeterSettlementType__c, 
                                            MeterSettlementTypeFromMeter__c, Meter__r.MeterSettlementType__c, Meter__r.Status__c, Meter_Type__c, KVA__c, MulFactorHistoricalDis__c, voltage__c                                          
                                            FROM Request_Per_Meter__c 
                                            WHERE Request__c IN: relevantCaseIdToCaseMap.keySet()]){
                if (!caseIdToRPMListMap.containsKey(rpm.Request__c)){
                    caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
                }
                caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
                if (!rpmHistDistShortNumToRPMListMap.containsKey((rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c).leftPad(8, '0'))) {
                    rpmHistDistShortNumToRPMListMap.put(rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c, new List<Request_Per_Meter__c>());
                }
                rpmHistDistShortNumToRPMListMap?.get(rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c).add(rpm);
                rpmIdToRPMMap.put(rpm.Id, rpm);
            }

            for (Meter__c meter : [SELECT Id, Name, Customer_Contract__c, ShortNumber__c, Status__c, Status_Reason__c, HistoricalDistributor__c, KVA__c, Meter_Type__c, 
                                   MultiplyingFactor__c, Voltage__c
                                   FROM Meter__c
                                   WHERE Name IN: rpmHistDistShortNumToRPMListMap.keySet()]) {
                // meterShortNumberToMeterMap.put(meter.ShortNumber__c, meter);
                meterNameToMeterMap.put(meter.Name, meter);
            }

            for (Account acc : [SELECT Id, Name, ID_BN__c, Record_Type_Developer_Name__c, ConsumerName__c
                                FROM Account 
                                WHERE ID_BN__c IN: IdNumberToCaseListMap.keySet()]) {
                relatedAccountIdBnToAccountMap.put(acc.ID_BN__c, acc);
            }

            Utils_Global_Functions.WithoutSharingWrapper withoutShareQuery = new Utils_Global_Functions.WithoutSharingWrapper();
            String contId = contIds.removeEnd(',');
            // String queryString = 'SELECT Id, ID__c, Email, MobilePhone'+ 
            //                     ' FROM Contact'+
            //                     ' WHERE ID__c IN ('+contIds.removeEnd(',')+')';
            System.debug('#####contId ' + contId);
            String queryString = 'SELECT Id, AccountId, ID__c, Email, Phone, MobilePhone' +
                                ' FROM Contact' +
                                ' WHERE ID__c IN ('+contId+')';
            List<Contact> contactList = withoutShareQuery.getRecords(queryString);
            System.debug('#####contactList ' + contactList);
            for(Contact cont : contactList){                                       
                existingContactIDToContactMap.put(cont.ID__C, cont);
            }
            // for (Contact cont : [SELECT Id, RecordTypeId, FirstName, LastName, Phone, Email, AccountId, Account.Record_Type_Developer_Name__c, TypeID__c, ID__c  
            //                      FROM Contact 
            //                      WHERE ID__c IN: contactIdToCaseListMap.keySet()]) {
            //     existingContactIDToContactMap.put(cont.ID__c, cont);
            // }
            
            System.debug('###existingContactIDToContactMap==> ' + existingContactIDToContactMap);
            System.debug('###relatedAccountIdBnToAccountMap==> ' + relatedAccountIdBnToAccountMap);
            System.debug('###meterNameToMeterMap==> ' + meterNameToMeterMap);
            System.debug('###rpmHistDistShortNumToRPMListMap==> ' + rpmHistDistShortNumToRPMListMap);
            System.debug('###caseIdToRPMListMap==> ' + caseIdToRPMListMap);
            System.debug('###contractNameToContractMap==> ' + contractNameToContractMap);
            // System.debug('###contractNameToRelatedContractMap==> ' + contractNameToRelatedContractMap);
            // System.debug('###contractNameToNotRelatedContractMap==> ' + contractNameToNotRelatedContractMap);
            
            for (Case cs : relevantCaseIdToCaseMap.values()){
                if (relatedAccountIdBnToAccountMap.containsKey(cs.Identification_Number__c)) {
                    Account acc = relatedAccountIdBnToAccountMap.get(cs.Identification_Number__c);
                    cs.End_Customer__c = acc.Id;
                    // casesToUpdateList.add(cs);
                }else if (cs.RecordTypeId != caseEndDealRTId) {
                    accountToInsertList.add(createAccountToInsert(cs, newAccountIDBNToCaseListMap, newAccountIDBNToAccountMap));
                }
                casesToUpdateList.add(cs);
            }
            if (!accountToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(accountToInsertList, 'Account', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }

            for (Case cs : relevantCaseIdToCaseMap.values()){
                if (newAccountIDBNToAccountMap.containsKey(cs.Identification_Number__c)) {
                    Account acc = newAccountIDBNToAccountMap.get(cs.Identification_Number__c);
                    cs.End_Customer__c = acc.Id;
                }
                if (existingContactIDToContactMap.containsKey(cs.Contact_Id__c)) {
                    Contact cont = existingContactIDToContactMap.get(cs.Contact_Id__c);
                    cs.Customer_Contact_From_Shoval__c = cont.Id;
                    // casesToUpdateList.add(cs);
                }else {
                    contactToInsertList.add(createContactToInsert(cs, newContactIDToCaseListMap, newContactIDToContactMap, caseIdToRecordTypeNameMap));
                }
                // if (!contractIdToContractMap.isEmpty()) {
                Contract__c contr = contractNameToContractMap?.get(cs.Contract_Number__c);
                if (contr != null) {
                    cs.Customer_Contract__c = contractNameToContractMap?.get(cs.Contract_Number__c).Id;
                } else if (contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber) != null) {
                    cs.Customer_Contract__c = contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber).Id;
                } else if (cs.RecordTypeId != caseEndDealRTId){
                    contractToInsertList.add(createContractToInsert(cs, newContractHistDistCaseListMap, newContractHistDistToContractMap, contractNameToContractMap));
                }
                casesToUpdateList.add(cs);
            }
            if (!contractToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(contractToInsertList, 'Contract__c', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }

            for (Case cs : relevantCaseIdToCaseMap.values()){
                if (cs.Status != 'Rejected') {
                    Contract__c contr = contractNameToContractMap?.get(cs.Contract_Number__c);
                    if (contr != null) {
                        cs.Customer_Contract__c = contractNameToContractMap?.get(cs.Contract_Number__c).Id;
                    } else if (contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.Contract_Number__c) != null) {
                        cs.Customer_Contract__c = contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.Contract_Number__c).Id;
                    } else {
                        cs.Customer_Contract__c = contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber).Id;
                    }
                    if (caseIdToRPMListMap.containsKey(cs.Id)) {
                        for (Request_Per_Meter__c rpm : caseIdToRPMListMap.get(cs.Id)) {
                            if (meterNameToMeterMap.containsKey(cs.HistoricalDistributor__c + rpm.Short_Number__c)) {
                                Meter__c meter = meterNameToMeterMap.get(cs.HistoricalDistributor__c + rpm.Short_Number__c);
                                rpm.Meter__c = meter.Id;
                                rpmToUpdateList.add(rpm);
                            }else {
                                metersToInsertList.add(createMetersToInsert(cs, rpm, newMeterNameToRPMListMap, newMeterNameToMeterMap));
                            }
                        }
                    }
                    casesToUpdateList.add(cs);
                }
            }
            System.debug('###relevantCaseIdToCaseMapAfter===> ' + relevantCaseIdToCaseMap);
            System.debug('###meterToUpdateList===> ' + meterToUpdateList);
            System.debug('###contractToInsertList==> ' + contractToInsertList);
            System.debug('###metersToInsertList==> ' + metersToInsertList);
            System.debug('###accountToInsertList==> ' + accountToInsertList);
            System.debug('###contactToInsertList==> ' + contactToInsertList);
            System.debug('###casesToUpdateList==> ' + casesToUpdateList);
            System.debug('###newContractHistDistCaseListMap==> ' + newContractHistDistCaseListMap);
            System.debug('###newAccountIDBNToCaseListMap==> ' + newAccountIDBNToCaseListMap);
            System.debug('###newContactIDToCaseListMap==> ' + newContactIDToCaseListMap);
            System.debug('###newContractHistDistToContractMap===> '+ newContractHistDistToContractMap);
            System.debug('###newAccountIDBNToAccountMap===> '+ newAccountIDBNToAccountMap);
            System.debug('###newContactIDToContactMap===> '+ newContactIDToContactMap);
            if (!contactToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(contactToInsertList, 'Contact', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            if (!metersToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(metersToInsertList, 'Meter__c', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            
            for (Request_Per_Meter__c rpm : rpmIdToRPMMap.values()) {
                if (newMeterNameToMeterMap.containsKey((rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c).leftPad(8, '0'))) {
                    rpm.Meter__c = newMeterNameToMeterMap.get((rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c).leftPad(8, '0')).Id;
                    rpmToUpdateList.add(rpm);
                }
            }

            for (String key : newContractHistDistCaseListMap.keySet()) {
                casesToUpdateList.addAll(newContractHistDistCaseListMap.get(key));
            }
            for (String key : newAccountIDBNToCaseListMap.keySet()) {
                casesToUpdateList.addAll(newAccountIDBNToCaseListMap.get(key));
            }
            for (String key : newContactIDToCaseListMap.keySet()) {
                casesToUpdateList.addAll(newContactIDToCaseListMap.get(key));
            }
            
            Map<Id, Case> caseToUpdateIdToCaseMap = new Map<Id, Case>();
            for (Case cs : casesToUpdateList) {
                caseToUpdateIdToCaseMap.put(cs.Id, cs);
            }
            for (Case cs : caseToUpdateIdToCaseMap.values()) {
                // if (contractNameToContractMap.containsKey(cs.HistoricalDistributorID__c +'-'+ cs.Contract_Number__c)) {
                //     cs.Customer_Contract__c = contractNameToContractMap.get(cs.HistoricalDistributorID__c +'-'+ cs.Contract_Number__c).Id;
                // } else {
                //     cs.Customer_Contract__c = contractNameToContractMap?.get(cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber).Id;
                // }
                if (newAccountIDBNToAccountMap.containsKey(cs.Identification_Number__c)) {
                    cs.End_Customer__c = newAccountIDBNToAccountMap.get(cs.Identification_Number__c).Id;
                }
                if (newContactIDToContactMap.containsKey(cs.Contact_Id__c)) {
                    // cs.ContactId = newContactIDToContactMap.get(cs.Contact_Id__c).Id;
                    cs.Customer_Contact_From_Shoval__c = newContactIDToContactMap.get(cs.Contact_Id__c).Id;
                }
            }
            
            if (!caseToUpdateIdToCaseMap.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateIdToCaseMap.values(), 'Case', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            
            foundAndCreatedContactsList.addAll(contactToInsertList);
            foundAndCreatedContactsList.addAll(existingContactIDToContactMap.values());
                
            System.debug('###caseToUpdateIdToCaseMap==> ' + caseToUpdateIdToCaseMap);
            System.debug('###foundAndCreatedContactsList==> ' + foundAndCreatedContactsList);
            for (Contact cont : foundAndCreatedContactsList) {
                contactIdMap.put(cont.ID__c, cont);
            }
            
            Set<Id> accountFromCaseIdSet = new Set<Id>();
            Set<Id> contactFromCaseIdSet = new Set<Id>();
            Set<Id> endCustomerFromCaseIdSet = new Set<Id>();
            Set<String> contactIDFromCaseSet = new Set<String>();
            List<Case> caseToUpdateList = new List<Case>();
            List<Case> caseWithNoRelationObjectList = new List<Case>();
            List<AccountContactRelation> acrToInsertList = new List<AccountContactRelation>();
            Map<String, AccountContactRelation> accAndContFromACRToACRMap = new Map<String, AccountContactRelation>();
            Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
            Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrFullMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
            for (Case cs : casesToUpdateList) {
                if (cs.RecordTypeId != caseEndDealRTId) {
                    accountFromCaseIdSet.add(cs.AccountId);
                    contactFromCaseIdSet.add(cs.ContactId);
                    contactIDFromCaseSet.add(cs.Customer_Contact_From_Shoval__c);
                    endCustomerFromCaseIdSet.add(cs.End_Customer__c);
                }
            }
            
            System.debug('###contactIdMap==> ' + contactIdMap);
            System.debug('###accountFromCaseIdSet==> ' + accountFromCaseIdSet);
            System.debug('###contactFromCaseIdSet==> ' + contactFromCaseIdSet);
            System.debug('###contactIDFromCaseSet==> ' + contactIDFromCaseSet);
            System.debug('###endCustomerFromCaseIdSet==> ' + endCustomerFromCaseIdSet);
            for (AccountContactRelation acr : [SELECT Id, AccountId, ContactId 
                                               FROM AccountContactRelation 
                                               WHERE AccountId IN: endCustomerFromCaseIdSet 
                                               AND ContactId IN: contactFromCaseIdSet]) {
                accAndContFromACRToACRMap.put(acr.AccountId + ':' + acr.ContactId, acr);
            }

            System.debug('###accAndContFromACRToACRMap==> ' + accAndContFromACRToACRMap);
            for (Contact_Details_Supplier_and_customer_Re__c cdsacr : [SELECT Id, ID__c, Supplier__c, Customer__c, Contact_Details__c, Contact_Details__r.Contact_Record_ID__c, Contact_Details__r.ID__c,
                                                                       Contact_Details__r.Contact__c, Email__c, Mobile__c
                                                                       FROM Contact_Details_Supplier_and_customer_Re__c
                                                                       WHERE Supplier__c IN: accountFromCaseIdSet
                                                                       AND Customer__c IN: endCustomerFromCaseIdSet
                                                                       AND Contact_Details__r.Contact_Record_ID__c IN: contactIDFromCaseSet]) {
                relatedCaseFieldsToCdsacrMap.put(cdsacr.Supplier__c + ':' + cdsacr.Customer__c + ':' + cdsacr.Contact_Details__r.ID__c, cdsacr);
                relatedCaseFieldsToCdsacrFullMap.put(cdsacr.Supplier__c + ':' + cdsacr.Customer__c + ':' + cdsacr.Contact_Details__r.ID__c + ':' + cdsacr.Email__c + ':' + cdsacr.Mobile__c, cdsacr);
            }
            
            // for (Contact_Details__c contDet : [SELECT Id, ID__c, Contact__c, Email__c, Mobile__c FROM Contact_Details__c
            //                                    WHERE ID__c IN: contactIDFromCaseSet
            //                                    AND Email__c IN: emailFromCaseIdSet
            //                                    AND Mobile__c IN: mobileFromCaseIdSet]) {
            // }
            
            System.debug('###relatedCaseFieldsToCdsacrMap==> ' + relatedCaseFieldsToCdsacrMap);
            System.debug('###relatedCaseFieldsToCdsacrFullMap==> ' + relatedCaseFieldsToCdsacrFullMap);

            if (!caseToUpdateIdToCaseMap.isEmpty()) {
                for (Case cs : caseToUpdateIdToCaseMap.values()) {
                    if (cs.RecordTypeId != caseEndDealRTId) {
                        if (!accAndContFromACRToACRMap.containsKey(cs.AccountId + ':' + cs.ContactId)) {
                            // Contact cont = newContactIDToContactMap?.get(cs.Contact_Id__c);
                            Contact cont = contactIdMap?.get(cs.Contact_Id__c);
                            AccountContactRelation acrToInsert = new AccountContactRelation();
                            acrToInsert.AccountId = cont.AccountId;
                            acrToInsert.ContactId = cont.Id;
                            // acrToInsert.ContactId = cs.ContactId;
                            acrToInsertList.add(acrToInsert);
                        }
                        Contact_Details_Supplier_and_customer_Re__c cDSaCR = relatedCaseFieldsToCdsacrFullMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c);
                        System.debug('###cDSaCR_Full===> ' + cDSaCR);
                        if(cDSaCR != null) {
                            cs.Customer_Contact_Details_From_Shoval__c = cDSaCR.Contact_Details__c;
                            cs.Customer_Contact_From_Shoval__c = cDSaCR.Contact_Details__r.Contact__c; 
                        } else if (relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c) != null){
                            cDSaCR = relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c);
                            System.debug('###cDSaCR_Basic===> ' + cDSaCR);
                            cs.Customer_Contact_From_Shoval__c = cDSaCR.Contact_Details__r.Contact__c;
                            cs.Status = 'In Review';
                            cs.StatusReason__c = 'Contact Details Under Review';
                            // caseToUpdateList.add(cs);
                            if (caseIdToRPMListMap.containsKey(cs.Id)) {
                                for (Request_Per_Meter__c rpm : caseIdToRPMListMap.get(cs.Id)) {
                                    if (rpm.Request__c == cs.Id) {
                                        rpm.Status__c = 'In Review';
                                        rpm.Status_Reason__c = '';
                                        rpmToUpdateList.add(rpm);
                                    }
                                }
                            }
                        } else {
                            caseWithNoRelationObjectList.add(cs);
                        }
                        caseToUpdateList.add(cs); 
                    }
                }
            }
            for (String key : newMeterNameToRPMListMap.keySet()) {
                rpmToUpdateList.addAll(newMeterNameToRPMListMap.get(key));
            }

            Map<Id, Request_Per_Meter__c> rpmToUpdateIdToRPMMap = new Map<Id, Request_Per_Meter__c>();
            for (Request_Per_Meter__c rpm : rpmToUpdateList) {
                rpmToUpdateIdToRPMMap.put(rpm.Id, rpm);
            }

            System.debug('###acrToInsertList===> ' + acrToInsertList);
            System.debug('###rpmToUpdateList===> ' + rpmToUpdateList);
            System.debug('###caseToUpdateList===> ' + caseToUpdateList);
            System.debug('###caseWithNoRelationObjectList===> ' + caseWithNoRelationObjectList);
            if (!acrToInsertList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(acrToInsertList, 'AccountContactRelation', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            if (!meterToUpdateList.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(meterToUpdateList, 'Meter__c', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            if (!rpmToUpdateIdToRPMMap.isEmpty()){
                Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateIdToRPMMap.values(), 'Request_Per_Meter__c', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
            if (!caseToUpdateList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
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

                //!!! CHECK THIS MAP. it should be from contact ID to contact ListMap?
                List<Contact> contList = [SELECT Id, AccountId, ID__c FROM Contact WHERE ID__c IN: contactIdToCaseListMap.keySet()];
                Map<String, Id> contactIdToContactSFIdMap = new Map<String, Id>();
                for (Contact cont : contList) {
                    contactIdToContactSFIdMap.put(cont.ID__c, cont.Id);
                }

                System.debug('###contactIdToContactSFIdMap===> '+ contactIdToContactSFIdMap);
                System.debug('###contactIdToFoundContDetMap===> ' + contactIdToFoundContDetMap);
                System.debug('###keyToCDMap===> ' + keyToCDMap);
                Map<Id, Contact_Details__c> caseToCDMap = new Map<Id, Contact_Details__c>();
                //checking if Contact_Details__c exists for caseWithNoRelationObjectList by the key.
                for(Case cs : caseWithNoRelationObjectList){
                    if(!keyToCDMap.containsKey(cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c)){
                        Contact_Details__c contDetToInsert = new Contact_Details__c();
                        // contDetToInsert.Contact__c = newContactIDToContactMap?.get(cs.Contact_Id__c).Id;
                        contDetToInsert.Contact__c = contactIdToContactSFIdMap?.get(cs.Contact_Id__c);
                        contDetToInsert.Email__c = contactIdToCaseListMap?.get(cs.Contact_Id__c)[0]?.Contact_Email__c;
                        contDetToInsert.Mobile__c = contactIdToCaseListMap?.get(cs.Contact_Id__c)[0]?.Contact_Mobile_Phone__c; 
                        caseToCDMap.put(cs.Id, contDetToInsert); 
                    } else {
                        caseToFoundContDetMap.put(cs.Id, contactIdToFoundContDetMap.get(cs.Contact_Id__c));
                    }
                }
                
                Utils_Global_Functions.dmlOnObjectListWithLog(caseToCDMap.values(), 'Contact_Details__c', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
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
                    Utils_Global_Functions.dmlOnObjectListWithLog(contactDetailsTocDSaCReMap.values(), 'Contact_Details_Supplier_and_customer_Re__c', 'insert', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
                }
                System.debug('###caseWithNoRelationObjectList===> ' + caseWithNoRelationObjectList);
                if (!caseWithNoRelationObjectList.isEmpty()) {
                    Utils_Global_Functions.dmlOnObjectListWithLog(caseWithNoRelationObjectList, 'Case', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
                }
            }
            
            System.debug('###caseToUpdateIdToCaseMap===> ' + caseToUpdateIdToCaseMap);
            List<Case> casesForFinalUpdateList = new List<Case>();
            if (!caseToUpdateIdToCaseMap.isEmpty()) {
                for (Case cs : caseToUpdateIdToCaseMap.values()) {
                    if (cs.RecordTypeId == caseMobilityRTId && cs.Status == 'In Process' && String.isEmpty(cs.StatusReason__c)) {
                        cs.StatusReason__c = 'Data Submitted Successfully';
                        casesForFinalUpdateList.add(cs);               
                    }
                }
            }
            System.debug('###casesForFinalUpdateList===> ' + casesForFinalUpdateList);
            if (!casesForFinalUpdateList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(casesForFinalUpdateList, 'Case', 'update', 'HistoricalDistributorInfoForCases_Batch', 'Batch');
            }
        }
    }
    
    private static Account createAccountToInsert(Case cs, Map<String, List<Case>> newAccountIDBNToCaseListMap, Map<String, Account> newAccountIDBNToAccountMap){
        Id accPrivateRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Private').getRecordTypeId();
        Id accBusinessRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business').getRecordTypeId();
        Account accToInsert = new Account();
        accToInsert.Name = cs.Consumer_Name__c;
        accToInsert.ID_BN__c = cs.Identification_Number__c;
        if (cs.Consumer_Type__c == 'Home') {
            accToInsert.RecordTypeId = accPrivateRTId;    
        }
        if (cs.Consumer_Type__c == 'Business') {
            accToInsert.RecordTypeId = accBusinessRTId;
            accToInsert.ConsumerName__c = cs.Consumer_Name__c;
        }
        if(!newAccountIDBNToCaseListMap.containsKey(accToInsert.ID_BN__c)){
            newAccountIDBNToCaseListMap.put(accToInsert.ID_BN__c, new List<Case>());
        }
        newAccountIDBNToCaseListMap.get(accToInsert.ID_BN__c).add(cs);
        newAccountIDBNToAccountMap.put(accToInsert.ID_BN__c, accToInsert);
        return accToInsert;
    }
    
    private static Contact createContactToInsert(Case cs, Map<String, List<Case>> newContactIDToCaseListMap, Map<String, Contact> newContactIDToContactMap, Map<Id, String> caseIdToRecordTypeNameMap){
        // Id contPrivateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();
        // Id contBusinessRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        // Map<String, Schema.RecordTypeInfo> accRTMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        Map<String, Schema.RecordTypeInfo> contRTMap = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        System.debug('###CaseInContactForInert==> ' + cs);
        Contact contToInsert = new Contact();
        contToInsert.AccountId = cs.End_Customer__c;
        contToInsert.ID__c = cs.Contact_Id__c;
        contToInsert.FirstName = cs.Contact_First_Name__c;
        contToInsert.LastName = cs.Contact_Last_Name__c;        
        // contToInsert.MobilePhone = cs.Contact_Mobile_Phone__c;
        // contToInsert.Phone = cs.Contact_Mobile_Phone__c;
        // contToInsert.Email = cs.Contact_Email__c;
        System.debug('###caseIdToRecordTypeNameMap.get(cs.Id)==> ' + caseIdToRecordTypeNameMap.get(cs.Id));
        System.debug('###Record_Type_Developer_Name__c for Contact==> ' + cs.End_Customer__r.Record_Type_Developer_Name__c);
        if (cs.Consumer_Type__c == 'Home') {
            System.debug('###1RecordTypeId==>');
            contToInsert.RecordTypeId = contRTMap.get('Private_Customer_Contact').getRecordTypeId();
        }
        if (cs.Consumer_Type__c == 'Business') {
            System.debug('###2RecordTypeId==>');
            contToInsert.RecordTypeId = contRTMap.get('Business_Customer_Contact').getRecordTypeId();
        }
        if(!newContactIDToCaseListMap.containsKey(contToInsert.ID__c)){
            newContactIDToCaseListMap.put(contToInsert.ID__c, new List<Case>());
        }
        newContactIDToCaseListMap.get(contToInsert.ID__c).add(cs);
        newContactIDToContactMap.put(contToInsert.ID__c, contToInsert);
        return contToInsert;
    }
    
    private static Contract__c createContractToInsert(Case cs, Map<String, List<Case>> newContractHistDistCaseListMap, Map<String, Contract__c> newContractHistDistToContractMap, Map<String, Contract__c> contractNameToContractMap){
        Contract__c contrToInsert = new Contract__c();
        contrToInsert.HistoricalDistributor__c = cs.HistoricalDistributor__c;
        contrToInsert.Private__c = cs.Private__c;
        contrToInsert.Status__c = 'Active';
        contrToInsert.Supplier_License__c = cs.Supplier_in_Settlement__c;
        contrToInsert.Customer__c = cs.End_Customer__c;
        if (String.isEmpty(cs.Contract_Number__c)){
            contrToInsert.Name = cs.HistoricalDistributorID__c +'-'+ cs.CaseNumber;
        }else {
            contrToInsert.Name = cs.HistoricalDistributorID__c +'-'+ cs.Contract_Number__c;
        }
        contractNameToContractMap.put(contrToInsert.Name, contrToInsert);
        if(!newContractHistDistCaseListMap.containsKey(contrToInsert.HistoricalDistributor__c)){
            newContractHistDistCaseListMap.put(contrToInsert.HistoricalDistributor__c, new List<Case>());
        }
        newContractHistDistCaseListMap.get(contrToInsert.HistoricalDistributor__c).add(cs);
        newContractHistDistToContractMap.put(contrToInsert.HistoricalDistributor__c, contrToInsert);
        return contrToInsert;
    }
    
    private static Meter__c createMetersToInsert(Case cs, Request_Per_Meter__c rpm, Map<String, List<Request_Per_Meter__c>> newMeterNameToRPMListMap, Map<String, Meter__c> newMeterNameToMeterMap){
        Meter__c meterToInsert = new Meter__c();
        meterToInsert.Voltage__c = rpm.Voltage__c;
        meterToInsert.HistoricalDistributor__c = cs.HistoricalDistributor__c;
        meterToInsert.KVA__c = rpm.KVA__c;
        meterToInsert.Meter_Type__c = rpm.Meter_Type__c;
        meterToInsert.Customer_Contract__c = cs.Customer_Contract__c;
        meterToInsert.ShortNumber__c = rpm.Short_Number__c;
        meterToInsert.MultiplyingFactor__c = rpm.MulFactorHistoricalDis__c;
        meterToInsert.Name = (rpm.HistoricalDistributorIDNew__c + rpm.Short_Number__c).leftPad(8, '0');
        if(!newMeterNameToRPMListMap.containsKey(meterToInsert.Name)){
            newMeterNameToRPMListMap.put(meterToInsert.Name, new List<Request_Per_Meter__c>());
        }
        newMeterNameToRPMListMap.get(meterToInsert.Name).add(rpm);
        newMeterNameToMeterMap.put(meterToInsert.Name, meterToInsert);
        return meterToInsert;
    }
    
    public void execute(SchedulableContext SC){
        Database.executeBatch(new HistoricalDistributorInfoForCases_Batch());
    }
    
    public void finish(Database.BatchableContext bc){
    
    }
}