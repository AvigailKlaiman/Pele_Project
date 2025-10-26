public with sharing class Shoval_UpdateContractsMetersDataQueue implements Queueable, Database.AllowsCallouts{

    public List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList = new List<Inbound_Shoval_UpdateData.GeneralRequest>();
    public static Map<String, List<Inbound_Shoval_UpdateData.RequestPerMeter>> contracNumberToRPMListMap = new Map<String, List<Inbound_Shoval_UpdateData.RequestPerMeter>>();
    public static Map<String, List<Case>> contractNameToRelevantCaseListMap = new Map<String, List<Case>>();
    public Map<String, Contact> newcontactToUpsertMap = new Map<String, Contact>();
    public Map<String, Contract__c> contrNameToContractMap = new Map<String, Contract__c>();
    public Map<String, Contract__c> oldContrNameToContractMap = new Map<String, Contract__c>();
    public Map<String, String> meterToContractMap = new Map<String, String>();
    public Map<String, Account> IDBN_ToUpsertAccountMap = new Map<String, Account>();
    public Map<String, String> contractToAccountMap = new Map<String, String>();
    
    public Shoval_UpdateContractsMetersDataQueue(List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList, Map<String, Account> IDBN_ToUpsertAccountMap) {
        this.genReqList = genReqList;
        this.IDBN_ToUpsertAccountMap = IDBN_ToUpsertAccountMap;
    }
    
    public void execute(QueueableContext qc){
        
        Shoval_UpdateContractsMetersDataMapping mapping = new Shoval_UpdateContractsMetersDataMapping();
        
        //MAP
        Map<String, List<Case>> contactIDCToCaseListMap = new Map<String, List<Case>>();
        Map<String, Case> keyCaseMap = new Map<String, Case>();
        Map<String, Meter__c> meterFullKeyToMeterToUpsertMap = new Map<String, Meter__c>();
        Map<String, Meter__c> meterShortKeyToMeterToUpsertMap = new Map<String, Meter__c>();
        Map<String, Meter__c> meterNameToMeterToUpsertMap = new Map<String, Meter__c>();
        Map<String, Contact> existContactIDcMap = new Map<String, Contact>();
        Map<String, Contact_Details__c> existContactDetailsKeyMap = new Map<String, Contact_Details__c>();
        Map<String, Contact_Details__c> newContactDetailsMap = new Map<String, Contact_Details__c>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> relatedCaseFieldsToCdsacrFullMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> contactDetailsTocDSaCReMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<Id, Case> caseIdToCaseToUpdateMap = new Map<Id, Case>();
        // Map<String, Contact_Details_Supplier_and_customer_Re__c> existKeyToConDetailSuppReMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        
        //SET
        Set<String> privateIdTypeSet = new Set<String>{'Passport', 'ID', 'תעודת זהות', 'דרכון'};
        Set<String> caseEmailSet = new Set<String>();
        Set<String> caseMobileSet = new Set<String>();
        Set<Id> existContactDetailsIdsSet = new Set<Id>();
        Set<String> meterCodeSet = new Set<String>();
        Set<String> meterShortNumberSet = new Set<String>();
        Set<String> removeMeterShortNumberSet = new Set<String>();
        Set<String> notValidMetersNumberSet = new Set<String>();
        Set<Id> meterIdSet = new Set<Id>();
        Set<Id> customerConrtractFromMeterIdSet = new Set<Id>();
        Set<Id> supplierIdsSet = new Set<Id>();
        Set<Id> endCustomerIdsSet = new Set<Id>();

        // LIST
        List<Account> accountToUpsertLst = new List<Account>();
        List<Case> caseToUpdateList = new List<Case>();
        List<AccountContactRelation> accConRelationToInsertLst = new List<AccountContactRelation>();
        // List<Contact_Details_Supplier_and_customer_Re__c> newConDetSuppCustomerToInsertLst = new List<Contact_Details_Supplier_and_customer_Re__c>();
        
        // contact record type
        Id businessRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        Id privateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();

        for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqList){

            // Account accountToUpsert = mapping.createAccountToUpsert(req, privateIdTypeSet.contains(req.contact.customerIDType));
            // IDBN_ToUpsertAccountMap.put(accountToUpsert.ID_BN__c, accountToUpsert);

            if(req.contract != null){
                for(Inbound_Shoval_UpdateData.Contract contr : req.contract){
                    contractToAccountMap.put(contr.contractNumber, req.contact.customerID);
                    Contract__c contractToUpsert = mapping.createContractToUpsert(contr);
                    contrNameToContractMap.put(contractToUpsert.Name, contractToUpsert);

                    if(contr.meters != null){
                        for(Inbound_Shoval_UpdateData.Meter meter : contr.meters){
                            meterCodeSet.add(meter.longNumber);
                            meterShortNumberSet.add(meter.ShortNumber);
                            meterToContractMap.put(meter.longMeterNumber, contr.contractNumber);
                            meterNameToMeterToUpsertMap.put(meter.longMeterNumber, mapping.createMeterToUpsert(meter));
                            if(meter.status == 'Not Valid'){
                                notValidMetersNumberSet.add(meter.longMeterNumber);
                            }
                        }
                    }

                    if(contr.requestsPerMeter != null){
                        for(Inbound_Shoval_UpdateData.RequestPerMeter rpm : contr.requestsPerMeter){
                            if (!contracNumberToRPMListMap.containsKey(contr.contractNumber)) {
                                contracNumberToRPMListMap.put(contr.contractNumber, new List<Inbound_Shoval_UpdateData.RequestPerMeter>());
                            }
                            contracNumberToRPMListMap.get(contr.contractNumber).add(rpm);
                            removeMeterShortNumberSet.add(rpm.shortNumber);
                        }
                    }
                }
            }
        }
        System.debug('##meterCodeSet==> ' + meterCodeSet);//!Max
        System.debug('##contractToAccountMap==> ' + contractToAccountMap);//!Max
        System.debug('##IDBN_ToUpsertAccountMap==> ' + IDBN_ToUpsertAccountMap);//!Max
        System.debug('##contrNameToContractMap==> ' + contrNameToContractMap);//!Max
        System.debug('##meterNameToMeterToUpsertMap==> ' + meterNameToMeterToUpsertMap);//!Max
        System.debug('##removeMeterShortNumberSet==> ' + removeMeterShortNumberSet);//!Max

        //Creating data to relate recieved from shoval removed meters (Request_Per_Meter__c) to their cases.
        Set<Id> releventCaseIdSet = new Set<Id>();
        Map<Id, List<Request_Per_Meter__c>> caseToExistingRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();

        for(Case relevantCasesList : [SELECT Id, Contract_Number__c, Customer_Contract__r.Name 
                                      FROM Case 
                                      WHERE RecordType.DeveloperName = 'Information' 
                                      AND Contract_Number__c IN: contracNumberToRPMListMap.keySet()]){
            if(!contractNameToRelevantCaseListMap.containsKey(relevantCasesList.Contract_Number__c)){
                contractNameToRelevantCaseListMap.put(relevantCasesList.Contract_Number__c, new List<Case>());
            }
            contractNameToRelevantCaseListMap.get(relevantCasesList.Contract_Number__c).add(relevantCasesList);
            releventCaseIdSet.add(relevantCasesList.Id);
        }
        System.debug('###contractNameToRelevantCaseListMap===> ' + contractNameToRelevantCaseListMap);
        System.debug('###releventCaseIdSet===> ' + releventCaseIdSet);
        for (Request_Per_Meter__c rpm : [SELECT Id, Name, Short_Number__c, Request__c, Contract_Number__c
                                         FROM Request_Per_Meter__c
                                         WHERE Short_Number__c IN: removeMeterShortNumberSet
                                         AND Request__c IN: releventCaseIdSet
                                         AND Contract_Number__c IN: contractNameToRelevantCaseListMap.keySet()
                                         AND Historical_Info_Data_Without_Meters__c = true]) {
            if (!caseToExistingRPMListMap.containsKey(rpm.Request__c)) {
                caseToExistingRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseToExistingRPMListMap.get(rpm.Request__c).add(rpm);
        }                
        
        System.debug('###caseToExistingRPMListMap===> ' + caseToExistingRPMListMap);

        // Upsert Account
        // Schema.SObjectField accountFieldName = Account.Fields.ID_BN__c;
        // Database.UpsertResult[] accountURList = Database.upsert(IDBN_ToUpsertAccountMap.values(), accountFieldName, false);
        System.debug('##IDBN_ToUpsertAccountMap_AFTER_UPSERT==> ' + IDBN_ToUpsertAccountMap);//!Max
        for(Contract__c oldContr : [SELECT Id, Name, Status__c, Old_Customer_Contract_Number__c 
                                    FROM Contract__c 
                                    WHERE Name IN :contrNameToContractMap.keySet()]){
            oldContrNameToContractMap.put(oldContr.Name, oldContr);                            
        }
        System.debug('*** oldContractMap: '+oldContrNameToContractMap.values());
        updateOldCustomerContractNumber(contrNameToContractMap.values(), oldContrNameToContractMap);
        for(Contract__c upsertContr : contrNameToContractMap.values()){
            upsertContr.Last_S3_Run__c = DateTime.now();
            upsertContr.Customer__c = IDBN_ToUpsertAccountMap.get(contractToAccountMap.get(upsertContr.Name))?.Id;
        }
        // Upsert Contract
        Schema.SObjectField contractName = Contract__c.Fields.Name;
        Database.UpsertResult[] contractURList = Database.upsert(contrNameToContractMap.values(), contractName, false);

        // GET CASES
        for(Case cs : [SELECT Id, Status, StatusReason__c, S3_Succeeded__c, Contract_Number__c, Contact_Id__c, Identification_Number__c, 
                       Contact_Email__c, Contact_First_Name__c, Contact_Last_Name__c, Contact_Mobile_Phone__c, AccountId, End_Customer__c, 
                       Customer_Contact_From_Shoval__c, Means_of_Identification__c
                       FROM Case
                       WHERE Contract_Number__c IN: contrNameToContractMap.keySet()
                       AND Status = 'In Process'
                       AND StatusReason__c = 'Data Submitted Successfully']){
        // UPDATE CASES
            cs.Customer_Contract__c = contrNameToContractMap.get(cs.Contract_Number__c)?.Id;
            cs.End_Customer__c = contrNameToContractMap.get(cs.Contract_Number__c)?.Customer__c;
            //cs.Customer_Contact_From_Shoval__c = existContactIDcMap.get(cs.Contact_Id__c).Id;
            //cs.Customer_Contact_Details_From_Shoval__c = existContactDetailsKeyMap.get(cs.Contact_Email__c + cs.Contact_Mobile_Phone__c + cs.Contact_Id__c).Id;
            cs.S3_Succeeded__c = true;

            caseToUpdateList.add(cs);
            keyCaseMap.put(cs.Contact_Email__c + cs.Contact_Mobile_Phone__c + cs.Contact_Id__c, cs);
            caseEmailSet.add(cs.Contact_Email__c);
            caseMobileSet.add(cs.Contact_Mobile_Phone__c);
            supplierIdsSet.add(cs.AccountId);
            endCustomerIdsSet.add(cs.End_Customer__c);
            if (!contactIDCToCaseListMap.containsKey(cs.Contact_Id__c)) {
                contactIDCToCaseListMap.put(cs.Contact_Id__c, new List<Case>());
            }
            contactIDCToCaseListMap.get(cs.Contact_Id__c).add(cs);
            System.debug('My Map: '+contactIDCToCaseListMap.values());
        }
        System.debug('##caseToUpdateList==> ' + caseToUpdateList);//!Max
        Database.SaveResult[] updateCasesResult = Database.update(caseToUpdateList, false);

        // System.debug('##contactIDCToCaseMap==> ' + contactIDCToCaseMap);//!Max
        System.debug('##contactIDCToCaseListMap==> ' + contactIDCToCaseListMap);//!Max
        System.debug('##keyCaseMap==> ' + keyCaseMap);//!Max
        System.debug('##caseEmailSet==> ' + caseEmailSet);//!Max
        System.debug('##caseMobileSet==> ' + caseMobileSet);//!Max
        System.debug('##supplierIdsSet==> ' + supplierIdsSet);//!Max
        System.debug('##endCustomerIdsSet==> ' + endCustomerIdsSet);//!Max

        // HANDLE CONTACT
        List<Contact> existContactLst = [SELECT Id, ID__c 
                                         FROM Contact 
                                         WHERE ID__c IN: contactIDCToCaseListMap.keySet() OR ID__c IN: newcontactToUpsertMap.keySet()];
        for(Contact exisCon : existContactLst){
            existContactIDcMap.put(exisCon.ID__c, exisCon);
        }
        System.debug('existContactIDcMap--> ' + existContactIDcMap);

        for(String conIDc : contactIDCToCaseListMap.keySet()){
            for(Case cs : contactIDCToCaseListMap.get(conIDc)){
                if(!existContactIDcMap.containsKey(conIDc)){
                    Contact newCon = new Contact();
                    newCon.ID__c = conIDc;
                    newCon.TypeID__c = cs.Means_of_Identification__c;
                    newCon.AccountId = cs.End_Customer__c;
                    newCon.LastName = cs.Contact_Last_Name__c;
                    newCon.FirstName = cs.Contact_First_Name__c;
                    newCon.RecordTypeId = privateRTId;//accIdToIsPrivateMap.get(contactIdToAccIdMap.get(cs.Contact_Id__c)) ? privateRTId : businessRTId;
                    newcontactToUpsertMap.put(newCon.ID__c, newCon);
                }
            }
        }
        System.debug('newcontactToUpsertMap--> ' + newcontactToUpsertMap);
        //TODO check if this solution works  
        // This solution for issue of parallel async transactions
        Map<String, Contact> existedContactIDtoContactMap = new Map<String, Contact>();
        Map<String, Contact> notExistedContactIDtoContactMap = new Map<String, Contact>();
       /* for (Contact con : [SELECT Id, ID__c FROM Contact WHERE ID__c IN: newcontactToUpsertMap.keySet()]) {
            existedContactIDtoContactMap.put(con.ID__c, con);
        }*/

        for (Contact newCon : newcontactToUpsertMap.values()) {
            if (!existedContactIDtoContactMap.containsKey(newCon.ID__c)) {
                notExistedContactIDtoContactMap.put(newCon.ID__c, newCon);
            }
        }

        // Database.SaveResult[] contactURList = Database.insert(newcontactToUpsertMap.values(), false);
        Database.SaveResult[] contactURList = Database.insert(notExistedContactIDtoContactMap.values(), false);
        // add to one Map
        // existContactIDcMap.putAll(newcontactToUpsertMap);
        existContactIDcMap.putAll(notExistedContactIDtoContactMap);

        // HANDLE AccountContactRelation
        // for(Contact con : newcontactToUpsertMap.values()){
        for(Contact con : notExistedContactIDtoContactMap.values()){
            AccountContactRelation newAccConRelation= new AccountContactRelation();
            newAccConRelation.AccountId = con.AccountId;
            newAccConRelation.ContactId = con.Id;
            accConRelationToInsertLst.add(newAccConRelation);
        }
        System.debug('##accConRelationToInsertLst==> ' + accConRelationToInsertLst);//!Max
        Database.SaveResult[] accContactRelationURList = Database.insert(accConRelationToInsertLst, false);

        // HANDLE Contact Details
        List<Contact_Details__c> existContactDetailsLst = [SELECT Id, Email__c, Mobile__c, ID__c, ID_Number__c
                                                           FROM Contact_Details__c
                                                           WHERE Email__c IN: caseEmailSet 
                                                           AND Mobile__c IN: caseMobileSet 
                                                           AND ID_Number__c IN: contactIDCToCaseListMap.keySet()];

        for(Contact_Details__c existConDetails: existContactDetailsLst){
            existContactDetailsKeyMap.put(existConDetails.Email__c+existConDetails.Mobile__c+existConDetails.ID_Number__c,existConDetails);
            existContactDetailsIdsSet.add(existConDetails.Id);
        }
        System.debug('##existContactDetailsKeyMap==> '+existContactDetailsKeyMap);//!Max
        System.debug('##existContactDetailsIdsSet==> '+existContactDetailsIdsSet);//!Max
        for(String caseKey : keyCaseMap.keySet()){
            if(!existContactDetailsKeyMap.containsKey(caseKey)){
                Case cas = keyCaseMap.get(caseKey);
                Contact_Details__c newContactDetails = new Contact_Details__c();
            //    newContactDetails.Contact_Record_ID__c = cas.ContactId;
                newContactDetails.Contact__c = existContactIDcMap.get(cas.Contact_Id__c).Id;
                newContactDetails.ID_Number__c = cas.Contact_Id__c;
                newContactDetails.Mobile__c = cas.Contact_Mobile_Phone__c;
                newContactDetails.Email__c = cas.Contact_Email__c;
                newContactDetailsMap.put(newContactDetails.Email__c+newContactDetails.Mobile__c+newContactDetails.ID_Number__c,newContactDetails);
            }
        }
        Database.SaveResult[] contactDetailsURList = Database.insert(newContactDetailsMap.values(), false);
        System.debug('##newContactDetailsMap==> ' + newContactDetailsMap);//!Max
        
        // To get all relevant contact details in one map
        existContactDetailsKeyMap.putAll(newContactDetailsMap);

        System.debug('##existContactDetailsKeyMap==> ' + existContactDetailsKeyMap);//!Max
        System.debug('##IDBN_ToUpsertAccountMap_BEFORE CASE UPDATE==> ' + IDBN_ToUpsertAccountMap);//!Max
        /*
        // UPDATE CASES
        for(Case updateCase : contactIDCToCaseMap.values()){
            updateCase.Customer_Contract__c = contrNameToContractMap.get(updateCase.Contract_Number__c).Id;
            updateCase.End_Customer__c = IDBN_ToUpsertAccountMap.get(updateCase.Identification_Number__c)?.Id;
            updateCase.Customer_Contact_From_Shoval__c = existContactIDcMap.get(updateCase.Contact_Id__c).Id;
            updateCase.Customer_Contact_Details_From_Shoval__c = existContactDetailsKeyMap.get(updateCase.Contact_Email__c + updateCase.Contact_Mobile_Phone__c + updateCase.Contact_Id__c).Id;
            updateCase.S3_Succeeded__c = true;
        }
        System.debug('##contactIDCToCaseMap.values==> ' + contactIDCToCaseMap.values());//!Max
        Database.SaveResult[] updateCasesResult = Database.update(contactIDCToCaseMap.values(), false);    
        */
        
        // HANDLE Contact_Details_Supplier_and_customer_Re__c
        List<Contact_Details_Supplier_and_customer_Re__c> existConDetailSuppReList = [SELECT Id, Email__c, Mobile__c, ID__c, Supplier__c, Customer__c, Contact_Details__c, Contact_Details__r.ID__c
                                                                                      FROM Contact_Details_Supplier_and_customer_Re__c
                                                                                      WHERE Contact_Details__c IN: existContactDetailsIdsSet 
                                                                                      AND Supplier__c IN: supplierIdsSet 
                                                                                      AND Customer__c IN: endCustomerIdsSet];
        
        if (!existConDetailSuppReList.isEmpty()) {
            for(Contact_Details_Supplier_and_customer_Re__c existConDetailSuppRe : existConDetailSuppReList){
                relatedCaseFieldsToCdsacrMap.put(existConDetailSuppRe.Supplier__c + ':' + existConDetailSuppRe.Customer__c + ':' + existConDetailSuppRe.Contact_Details__r.ID__c, existConDetailSuppRe);
                relatedCaseFieldsToCdsacrFullMap.put(existConDetailSuppRe.Supplier__c + ':' + existConDetailSuppRe.Customer__c + ':' + existConDetailSuppRe.Contact_Details__r.ID__c + ':' + existConDetailSuppRe.Email__c + ':' + existConDetailSuppRe.Mobile__c, existConDetailSuppRe);
                // existKeyToConDetailSuppReMap.put(existConDetailSuppRe.Email__c + existConDetailSuppRe.Mobile__c + existConDetailSuppRe.ID__c, existConDetailSuppRe);
            }
        }
        System.debug('@##@relatedCaseFieldsToCdsacrMap: ' + relatedCaseFieldsToCdsacrMap);
        System.debug('@##@relatedCaseFieldsToCdsacrFullMap: ' + relatedCaseFieldsToCdsacrFullMap);
        // System.debug('##existKeyToConDetailSuppReMap==> ' + existKeyToConDetailSuppReMap);//!Max
        List<Case> caseWithNoRelationObjectList = new List<Case>();
        List<Case> casesWithoutCDfromShovalList = new List<Case>();
       // List<Request_Per_Meter__c> rPMsOfCaseWithoutCDfromShovalList = new List<Request_Per_Meter__c>();

        for (String contId : contactIDCToCaseListMap.keySet()) {
            for (Case cs : contactIDCToCaseListMap.get(contId)) {
                Contact_Details_Supplier_and_customer_Re__c cDSaCR = relatedCaseFieldsToCdsacrFullMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c);
                System.debug('###cDSaCR_Full===> ' + cDSaCR);
                if(cDSaCR != null) {
                        cs.Customer_Contact_Details_From_Shoval__c = cDSaCR.Contact_Details__c;
                        cs.Customer_Contact_From_Shoval__c = existContactIDcMap.get(cs.Contact_Id__c).Id; 
                        caseIdToCaseToUpdateMap.put(cs.Id, cs); 
                    } /* Not working properly!!*/else if (relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c) != null){
                        cDSaCR = relatedCaseFieldsToCdsacrMap?.get(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c);
                        System.debug('###cDSaCR_Basic===> ' + cDSaCR);
                        casesWithoutCDfromShovalList.add(cs);
                        cs.Customer_Contact_From_Shoval__c = existContactIDcMap.get(cs.Contact_Id__c).Id;
                    } else {
                        caseWithNoRelationObjectList.add(cs);
                    }
                // Contact_Details_Supplier_and_customer_Re__c newConDetSuppCustomer = new Contact_Details_Supplier_and_customer_Re__c();
                // if(!relatedCaseFieldsToCdsacrFullMap.containsKey(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c)) {
                //     if (!relatedCaseFieldsToCdsacrMap.containsKey(cs.AccountId + ':' + cs.End_Customer__c + ':' + cs.Contact_Id__c)) {
                //         newConDetSuppCustomer.Supplier__c = cs.AccountId;
                //         newConDetSuppCustomer.Customer__c = cs.End_Customer__c;
                //         newConDetSuppCustomer.Contact_Details__c = existContactDetailsKeyMap.get(cs.Contact_Email__c + cs.Contact_Mobile_Phone__c + cs.Contact_Id__c).Id;
                //         contactDetailsTocDSaCReMap.put(cs.AccountId + ':' + cs.End_Customer__c + ':' + contDetId, cDSaCRe);
                //     }
                // }
                // cs.Customer_Contact_Details_From_Shoval__c = ;
                // cs.Customer_Contact_From_Shoval__c = .Contact__c;
            }
        }
        /*  Should be on the case trigger 
        if (!casesWithoutCDfromShovalList.isEmpty()) {
            for (Case cs : casesWithoutCDfromShovalList) {
                cs.Status = 'In Review';
                cs.StatusReason__c = 'Contact Details Under Review';
                caseIdToCaseToUpdateMap.put(cs.Id, cs);
                for (Request_Per_Meter__c rpm : caseToExistingRPMListMap.get(cs.Id)) {
                    rpm.Status__c = 'In Review';
                    rpm.Status_Reason__c = '';
                    rPMsOfCaseWithoutCDfromShovalList.add(rpm);
                }
            }
        }*/

        if (!caseWithNoRelationObjectList.isEmpty()) {
            Set<String> contactIdFromCaseWithNoRelationSet = new Set<String>();
            Set<String> contactEmailFromCaseWithNoRelationSet = new Set<String>();
            Set<String> contactMobileFromCaseWithNoRelationSet = new Set<String>();
            Map<Id, Contact_Details__c> caseToFoundContDetMap = new Map<Id, Contact_Details__c>();
            Map<Id, Contact_Details__c> caseToNewContDetMap = new Map<Id, Contact_Details__c>();
            Map<String, Contact_Details__c> contactIdToFoundContDetMap = new Map<String, Contact_Details__c>();
            Map<String, Contact_Details__c> keyToCDMap = new Map<String, Contact_Details__c>();

            for (Case cs : caseWithNoRelationObjectList) {
                contactIdFromCaseWithNoRelationSet.add(cs.Contact_Id__c);
                contactEmailFromCaseWithNoRelationSet.add(cs.Contact_Email__c);
                contactMobileFromCaseWithNoRelationSet.add(cs.Contact_Mobile_Phone__c);
            }
            System.debug('##contactIdFromCaseWithNoRelationSet==> ' + contactIdFromCaseWithNoRelationSet);//!Max
            System.debug('##contactEmailFromCaseWithNoRelationSet==> ' + contactEmailFromCaseWithNoRelationSet);//!Max
            System.debug('##contactMobileFromCaseWithNoRelationSet==> ' + contactMobileFromCaseWithNoRelationSet);//!Max

            for (Contact_Details__c cd : [SELECT Id, Contact__c, ID__c, ID_Number__c, Email__c, Mobile__c 
                                               FROM Contact_Details__c 
                                               WHERE ID_Number__c IN: contactIdFromCaseWithNoRelationSet
                                               AND Email__c IN: contactEmailFromCaseWithNoRelationSet
                                               AND Mobile__c IN: contactMobileFromCaseWithNoRelationSet]) {
                keyToCDMap.put(cd.ID__c + ':' + cd.Email__c + ':' + cd.Mobile__c, cd);
                contactIdToFoundContDetMap.put(cd.ID_Number__c, cd);
            }
            System.debug('##keyToCDMap==> ' + keyToCDMap);//!Max
            //checking if Contact_Details__c exists for caseWithNoRelationObjectList by the key.
            for(Case cs : caseWithNoRelationObjectList){
                if(!keyToCDMap.containsKey(cs.Contact_Id__c + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c)){
                    Contact_Details__c newContDet = new Contact_Details__c();
                    newContDet.Contact__c = existContactIDcMap.get(cs.Contact_Id__c).Id;//Chana!
                    newContDet.ID_Number__c = cs.Contact_Id__c;//Chana!
                    newContDet.Email__c = cs.Contact_Email__c;
                    newContDet.Mobile__c = cs.Contact_Mobile_Phone__c;
                    caseToNewContDetMap.put(cs.Id, newContDet); 
                } else {
                    caseToFoundContDetMap.put(cs.Id, contactIdToFoundContDetMap.get(cs.Contact_Id__c));
                }
            }

            System.debug('##caseToNewContDetMap==> ' + caseToNewContDetMap);//!Max
            System.debug('##caseToFoundContDetMap==> ' + caseToFoundContDetMap);//!Max
            if (!caseToNewContDetMap.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(caseToNewContDetMap.values(), 'Contact_Details__c', 'insert', 'Shoval_UpdateContractsMetersDataQueue', 'Queue');
            }

            // Map<String, Contact_Details_Supplier_and_customer_Re__c> contactDetailsTocDSaCReMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();

            for(Case cs : caseWithNoRelationObjectList){
                System.debug('****caseId: '+cs.Id);
                if (existContactIDcMap.containsKey(cs.Contact_Id__c)) {  
                    Contact_Details_Supplier_and_customer_Re__c cDSaCRe = new Contact_Details_Supplier_and_customer_Re__c();
                    Id contDetId;
                    Contact_Details__c contDet = new Contact_Details__c();
                    //taking the right Contact_Details__c (Created or Found) to populate in Contact_Details_Supplier_and_customer_Re__c
                    if (caseToFoundContDetMap.containsKey(cs.Id)) {
                        contDetId = caseToFoundContDetMap?.get(cs.Id)?.Id;
                        contDet = caseToFoundContDetMap?.get(cs.Id);
                        System.debug('###contDet_1===> ' + contDet);
                    } else {
                        contDetId = caseToNewContDetMap?.get(cs.Id)?.Id;
                        contDet = caseToNewContDetMap?.get(cs.Id);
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
                    System.debug('איש קשר לקוח '+cs.Customer_Contact_From_Shoval__c);
                    System.debug('פרטי איש קשר לקוח '+cs.Customer_Contact_Details_From_Shoval__c);
                    caseIdToCaseToUpdateMap.put(cs.Id, cs);
                    System.debug('@#@contDetId===> ' + contDetId);
                    System.debug('@#@contDet===> ' + contDet);
                }
            }
            // caseToUpdateList.addAll(casesWithoutCDfromShovalList);
            // caseToUpdateList.addAll(caseWithNoRelationObjectList);
            
            // System.debug('###caseToUpdateList===> ' + caseToUpdateList);

            // if (!caseToUpdateList.isEmpty()) {
            //     Utils_Global_Functions.dmlOnObjectListWithLog(caseToUpdateList, 'Case', 'update', 'Shoval_UpdateContractsMetersDataQueue', 'Queue');
            // }

            // Update RPMs
          /*  if (!rPMsOfCaseWithoutCDfromShovalList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(rPMsOfCaseWithoutCDfromShovalList, 'Request_Per_Meter__c', 'update', 'Shoval_UpdateContractsMetersDataQueue', 'Queue');
            }*/
            // Insert new Contact_Details_Supplier_and_customer_Re__c
            System.debug('##contactDetailsTocDSaCReMap==> ' + contactDetailsTocDSaCReMap);//!Max
            Database.SaveResult[] conDetSuppCustomerResult = Database.insert(contactDetailsTocDSaCReMap.values(), false);
        }
    /*    
        for(String caseKey : keyCaseMap.keyset()){
            if(!existKeyToConDetailSuppReMap.containsKey(caseKey)){
                Case cas = keyCaseMap.get(caseKey);
                Contact_Details_Supplier_and_customer_Re__c newConDetSuppCustomer = new Contact_Details_Supplier_and_customer_Re__c();
                newConDetSuppCustomer.Supplier__c = cas.AccountId;
                newConDetSuppCustomer.Customer__c = cas.End_Customer__c;
                newConDetSuppCustomer.Contact_Details__c = existContactDetailsKeyMap.get(caseKey)?.Id;
                newConDetSuppCustomerToInsertLst.add(newConDetSuppCustomer);
            }
        }
        System.debug('##newConDetSuppCustomerToInsertLst==> ' + newConDetSuppCustomerToInsertLst);//!Max
        
        //Insert new Contact_Details_Supplier_and_customer_Re__c
        Database.SaveResult[] conDetSuppCustomerResult = Database.insert(newConDetSuppCustomerToInsertLst, false); 
    */
    System.debug('###caseIdToCaseToUpdateMap===> ' + caseIdToCaseToUpdateMap);
    // Update Cases
    if (!caseToUpdateList.isEmpty()) {
        Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToCaseToUpdateMap.values(), 'Case', 'update', 'Shoval_UpdateContractsMetersDataQueue', 'Queue');
    }
    meterToUpsertCheck(meterNameToMeterToUpsertMap, notValidMetersNumberSet, contrNameToContractMap, meterToContractMap, contractToAccountMap, IDBN_ToUpsertAccountMap, customerConrtractFromMeterIdSet, meterIdSet, meterShortKeyToMeterToUpsertMap, meterFullKeyToMeterToUpsertMap);

    updateExistRequestPerMeter(meterNameToMeterToUpsertMap, contractToAccountMap, meterShortNumberSet, meterCodeSet, meterFullKeyToMeterToUpsertMap, meterShortKeyToMeterToUpsertMap);

    createRequestPerMeter(meterNameToMeterToUpsertMap, customerConrtractFromMeterIdSet, meterShortNumberSet);//!Max 08/07/24

    createRemovalRequestPerMeter(caseToExistingRPMListMap, mapping);
    }

    public static void meterToUpsertCheck(Map<String, Meter__c> meterNameToMeterToUpsertMap, Set<String> notValidMetersNumberSet, Map<String, Contract__c> contrNameToContractMap, Map<String, String> meterToContractMap, Map<String, String> contractToAccountMap, Map<String, Account> IDBN_ToUpsertAccountMap, Set<Id> customerConrtractFromMeterIdSet, Set<Id> meterIdSet, Map<String, Meter__c> meterShortKeyToMeterToUpsertMap, Map<String, Meter__c> meterFullKeyToMeterToUpsertMap){
        Map<String,Meter__c> oldMeterNameToMeterMap = new Map<String,Meter__c>();
        Map<String,Date> existMeterInvalidMeterMap = new Map<String,Date>();

        // get the older exist meter version.
        for (Meter__c oldMeter : [SELECT Id, Name, Customer_Contract__c, Customer_Contract__r.Name, Status__c, ShortNumber__c, S3FieldsChanged__c, Voltage__c, VoltageShoval__c, Voltage_Change_Date__c, VoltageChangeDateShoval__c, Meter_Type__c,
                                  Meter_Code__c, MeterTypeShoval__c, MultiplyingFactor__c, Invalid_Meter_Date_From_S3__c
                                  FROM Meter__c 
                                  WHERE Name IN: meterNameToMeterToUpsertMap.keySet()]) {
                if(notValidMetersNumberSet.contains(oldMeter.Name)){
                    existMeterInvalidMeterMap.put(oldMeter.Name, oldMeter.Invalid_Meter_Date_From_S3__c);
                }
                oldMeterNameToMeterMap.put(oldMeter.Name, oldMeter);
        }

        System.debug('##existMeterInvalidMeterMap==> ' + existMeterInvalidMeterMap);//!Max
        System.debug('##oldMeterNameToMeterMap==> ' + oldMeterNameToMeterMap);//!Max
        for(Meter__c meter : meterNameToMeterToUpsertMap.values()){
            // if this meter is a new meter from Shoval and it's not exist:
            if (!oldMeterNameToMeterMap.containsKey(meter.Name)) {
                meter.Voltage__c = meter.VoltageShoval__c;
                meter.Voltage_Change_Date__c = meter.VoltageChangeDateShoval__c;
                meter.Meter_Type__c = meter.MeterTypeShoval__c;
            } else {
                Meter__c oldMeter = oldMeterNameToMeterMap.get(meter.Name);
                if (String.isEmpty(meter.Status__c) && !String.isEmpty(oldMeter.Status__c)) {
                    meter.Status__c = oldMeter.Status__c;
                }
                if (meter.MultiplyingFactor__c == null && oldMeter.MultiplyingFactor__c != null) {
                    meter.MultiplyingFactor__c = oldMeter.MultiplyingFactor__c;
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
            meter.Customer_Contract__c = contrNameToContractMap.get(meterToContractMap.get(meter.Name))?.Id;
            // TODO check if work good
            meter.End_Customer__c = IDBN_ToUpsertAccountMap.get(contractToAccountMap.get(meterToContractMap.get(meter.Name)))?.Id;
            customerConrtractFromMeterIdSet.add(meter.Customer_Contract__c);
            if(meter.Invalid_Meter_Date_From_S3__c != null) {
                if(existMeterInvalidMeterMap.containsKey(meter.Name)){
                    if(meter.Invalid_Meter_Date_From_S3__c != null){
                        meter.Invalid_Meter_Date_From_S3__c = existMeterInvalidMeterMap.get(meter.Name);
                    // }else{ //!! Do we need this else? (Max) 
                    //     meter.Invalid_Meter_Date_From_S3__c = null;
                    }
                }
            }
            
        }
        System.debug('##customerConrtractFromMeterIdSet==> ' + customerConrtractFromMeterIdSet);//!Max
        System.debug('##meterNameToMeterToUpsertMap.values==> ' + meterNameToMeterToUpsertMap.values());//!Max
        // Upsert Meters 
        Schema.SObjectField meterNr = Meter__c.Fields.Name;
        Database.UpsertResult[] meterURList = Database.upsert(meterNameToMeterToUpsertMap.values(), meterNr, false);
        
        for(Database.UpsertResult metertUR : meterURList){//!Max
            meterIdSet.add(metertUR.getId());
        }
        System.debug('###meterIdSet===> ' + meterIdSet);

        for (Meter__c meter : [SELECT Id, ShortNumber__c, Meter_Code__c, Customer_Contract__r.Name 
                               FROM Meter__c
                               WHERE Name IN: meterNameToMeterToUpsertMap.keySet()]) {
            meterFullKeyToMeterToUpsertMap.put(meter.ShortNumber__c + ' : ' + meter.Meter_Code__c + ' : ' + meter.Customer_Contract__r.Name, meter);
            meterShortKeyToMeterToUpsertMap.put(meter.ShortNumber__c + ' : ' + meter.Customer_Contract__r.Name, meter);
        }
        System.debug('##meterFullKeyToMeterToUpsertMap==> ' + meterFullKeyToMeterToUpsertMap);//!Max
        System.debug('##meterShortKeyToMeterToUpsertMap==> ' + meterShortKeyToMeterToUpsertMap);//!Max
    }

    public static void updateExistRequestPerMeter(Map<String, Meter__c> meterNameToMeterToUpsertMap, Map<String, String> contractToAccountMap, Set<String> meterShortNumberSet, Set<String> meterCodeSet, Map<String, Meter__c> meterFullKeyToMeterToUpsertMap, Map<String, Meter__c> meterShortKeyToMeterToUpsertMap){
        List<Request_Per_Meter__c> existRequestPerMeterToUpdateLst = new List<Request_Per_Meter__c>();

        List<Request_Per_Meter__c> reqPerMeterToUpdateList = [SELECT Id, Name, Short_Number__c, Meter_Code__c, Long_Number_Meter__c, Request__c, Contract_Number__c
                                                              FROM Request_Per_Meter__c
                                                              WHERE Short_Number__c IN: meterShortNumberSet
                                                              AND Contract_Number__c IN: contractToAccountMap.keySet()
                                                              AND Historical_Info_Data_Without_Meters__c = false
                                                              AND Status_Reason__c = ''
                                                              AND Status__c = 'New'];
        System.debug('###reqPerMeterToUpdateList==> ' + reqPerMeterToUpdateList);
        if(!reqPerMeterToUpdateList.isEmpty()){
            for(Request_Per_Meter__c rpm : reqPerMeterToUpdateList){
                if(meterFullKeyToMeterToUpsertMap.containsKey(rpm.Short_Number__c + ' : ' + rpm.Meter_Code__c + ' : ' + rpm.Contract_Number__c) ){
                    rpm.Meter__c = meterFullKeyToMeterToUpsertMap.get(rpm.Short_Number__c + ' : ' + rpm.Meter_Code__c + ' : ' + rpm.Contract_Number__c).Id;
                    System.debug('##if##rpm.Meter__c: ' + rpm.Meter__c);
                    existRequestPerMeterToUpdateLst.add(rpm);
                } else if (meterShortKeyToMeterToUpsertMap.containsKey(rpm.Short_Number__c + ' : ' + rpm.Contract_Number__c)) {
                    rpm.Meter__c = meterShortKeyToMeterToUpsertMap.get(rpm.Short_Number__c + ' : ' + rpm.Contract_Number__c).Id;
                    System.debug('##elseif##rpm.Meter__c: ' + rpm.Meter__c);
                    existRequestPerMeterToUpdateLst.add(rpm);
                }
            }
            System.debug('##existRequestPerMeterToUpdateLst==> ' + existRequestPerMeterToUpdateLst);//!Max
            Database.SaveResult[] existRequestPerMeterToUpdate = Database.update(existRequestPerMeterToUpdateLst, false);
        }
    }

    private static void createRequestPerMeter(Map<String, Meter__c> meterNameToMeterToUpsertMap, Set<Id> customerConrtractFromMeterIdSet, Set<String> meterShortNumberSet){ //!Max
        Set<Id> relevantCaseIdSet = new Set<Id>();
        List<Request_Per_Meter__c> reqPerMeterToInsertList = new List<Request_Per_Meter__c>();
        Map<Id, Set<Id>> customerContractIdToRequestIdSetMap = new Map<Id, Set<Id>>();
        Map<Id, Set<String>> caseIdFromRPMToMeterLongNumberMap = new Map<Id, Set<String>>();
        for(Case cs : [SELECT Id, Customer_Contract__c
                       FROM Case
                       WHERE Customer_Contract__c IN: customerConrtractFromMeterIdSet
                       AND Status = 'In Process'
                       AND StatusReason__c = 'Data Submitted Successfully']){
            relevantCaseIdSet.add(cs.Id);
            if(!customerContractIdToRequestIdSetMap.containsKey(cs.Customer_Contract__c)){
                customerContractIdToRequestIdSetMap.put(cs.Customer_Contract__c, new Set<Id>()); 
            }
            customerContractIdToRequestIdSetMap.get(cs.Customer_Contract__c).add(cs.Id);
        }

        for(Request_Per_Meter__c rpm : [SELECT Id, Request__c, Short_Number__c, Meter__c, Meter__r.Name, Meter__r.MeterTypeShoval__c
                                        FROM Request_Per_Meter__c
                                        WHERE Request__c IN: relevantCaseIdSet
                                        AND Short_Number__c IN: meterShortNumberSet]){ 
            if(!caseIdFromRPMToMeterLongNumberMap.containsKey(rpm.Request__c)){
                caseIdFromRPMToMeterLongNumberMap.put(rpm.Request__c, new Set<String>());
            }
            caseIdFromRPMToMeterLongNumberMap.get(rpm.Request__c).add(rpm.Meter__r.Name);
        }
        System.debug('###relevantCaseIdSet==> ' + relevantCaseIdSet);
        System.debug('###customerContractIdToRequestIdSetMap==> ' + customerContractIdToRequestIdSetMap);
        System.debug('###caseIdFromRPMToMeterLongNumberMap==> ' + caseIdFromRPMToMeterLongNumberMap);
        for(String longNumber : meterNameToMeterToUpsertMap.keySet()){
            System.debug('######meterNameToMeterToUpsertMap.get(longNumber): ' + meterNameToMeterToUpsertMap.get(longNumber));
            System.debug('######customerContractIdToRequestIdMap.get(meterNameToMeterToUpsertMap.get(longNumber).Customer_Contract__c): ' + customerContractIdToRequestIdSetMap.get(meterNameToMeterToUpsertMap.get(longNumber).Customer_Contract__c));
            if(meterNameToMeterToUpsertMap.containsKey(longNumber) && customerContractIdToRequestIdSetMap.containsKey(meterNameToMeterToUpsertMap.get(longNumber).Customer_Contract__c)){
                for(Id requestId : customerContractIdToRequestIdSetMap.get(meterNameToMeterToUpsertMap.get(longNumber).Customer_Contract__c)){
                    if(caseIdFromRPMToMeterLongNumberMap.containsKey(requestId)){ // this is the new line!
                        if(meterNameToMeterToUpsertMap.get(longNumber).MeterTypeShoval__c != 'Main' && !caseIdFromRPMToMeterLongNumberMap.get(requestId).contains(longNumber)){
                            System.debug('######requestId: ' + requestId);
                            reqPerMeterToInsertList.add(createRequestPerMeter(meterNameToMeterToUpsertMap.get(longNumber), requestId));
                        }
                    }
                }
            } 
        }
        System.debug('###reqPerMeterToInsertList==> ' + reqPerMeterToInsertList);
        Database.SaveResult[] reqPerMeterSaveResultList = Database.insert(reqPerMeterToInsertList);
        for(Database.SaveResult rpmSR : reqPerMeterSaveResultList){
            System.debug('######rpmSR: ' + rpmSR);
        }
    }

    private static void createRemovalRequestPerMeter(Map<Id, List<Request_Per_Meter__c>> caseToExistingRPMListMap, Shoval_UpdateContractsMetersDataMapping mapping){
        // List<Request_Per_Meter__c> requestPerMeterToInsertLst = new List<Request_Per_Meter__c>();
        Map<String, Request_Per_Meter__c> keyToRequestPerMeterToInsertMap = new Map<String, Request_Per_Meter__c>();

        for (String contrName : contractNameToRelevantCaseListMap.keySet()) {
            for (Case cs : contractNameToRelevantCaseListMap.get(contrName)) {
                for (Inbound_Shoval_UpdateData.RequestPerMeter rm : contracNumberToRPMListMap.get(contrName)) {
                    if (!caseToExistingRPMListMap.containsKey(cs.Id)) {
                        Request_Per_Meter__c rpm = mapping.createRequestPerMeterToInsert(rm);
                        rpm.Request__c = cs.Id;
                        keyToRequestPerMeterToInsertMap.put(rpm.Short_Number__c + ' : ' + rpm.Meter_Code__c + ' : ' + contrName,  rpm);
                        // requestPerMeterToInsertLst.add(rpm);
                    }
                }                    
            }
        }
        // System.debug('##requestPerMeterToInsertLst==> ' + requestPerMeterToInsertLst);//!Max
        // Database.SaveResult[] requestPerMeterResult = Database.insert(requestPerMeterToInsertLst, false);
        System.debug('##keyToRequestPerMeterToInsertMap==> ' + keyToRequestPerMeterToInsertMap);//!Max
        Database.SaveResult[] requestPerMeterResult = Database.insert(keyToRequestPerMeterToInsertMap.values(), false);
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
    /* Task: R-02483
       Created By: Chana Erlich
       Created Date: 28/04/2025
    */
    public static void updateOldCustomerContractNumber(List <Contract__c> newList, Map <String ,Contract__c> oldMap){
        System.debug('***Chana : '+oldMap.values());
        for(Contract__c newContr : newList){
            System.debug('***oldContr : '+ oldMap.get(newContr.Name));
            System.debug('***newContr : '+ newContr.Name);
            System.debug('***new value : '+ newContr.Old_Customer_Contract_Number__c);
            if(oldMap.containsKey(newContr.Name)){
                if(newContr.Status__c == 'Inactive' && newContr.Old_Customer_Contract_Number__c != oldMap.get(newContr.Name).Old_Customer_Contract_Number__c &&  String.isNotBlank(oldMap.get(newContr.Name).Old_Customer_Contract_Number__c)){
                   newContr.Old_Customer_Contract_Number__c = oldMap.get(newContr.Name).Old_Customer_Contract_Number__c;
                }

             }
        }
    }
}