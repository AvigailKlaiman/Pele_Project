public with sharing class Shoval_UpdateContractsMetersData {

    // public static Map<String, Id> contractNumberToId = new Map<String, Id>();
    // public static Map<String, Id> customerIdToAccIdMap = new Map<String, Id>();
    // public static Map<String, String> contractToAccountMap = new Map<String, String>();
    // public static Map<String, String> contractPrivateToAccountMap = new Map<String, String>();
    // public static Map<String, String> meterToContractMap = new Map<String, String>();
    // public static Map<Id, Boolean> accIdToIsPrivateMap = new Map<Id, Boolean>();
    

    public static Inbound_Shoval_UpdateData.GeneralResponse updateContractMetersData(Inbound_Shoval_UpdateData.FullRequest request){

        Shoval_UpdateContractsMetersDataMapping mapping = new Shoval_UpdateContractsMetersDataMapping();
        Map<String, Account> IDBN_ToUpsertAccountMap = new Map<String, Account>();
 
        Inbound_Shoval_UpdateData.GeneralResponse response = new Inbound_Shoval_UpdateData.GeneralResponse();
        Inbound_Shoval_UpdateData.GeneralRequest[] genReqList = request.genRequest;
        List<List<Inbound_Shoval_UpdateData.GeneralRequest>> genReqListList = (List<List<Inbound_Shoval_UpdateData.GeneralRequest>>) Utils_Partitions.doPartions(genReqList, 20, List<List<Inbound_Shoval_UpdateData.GeneralRequest>>.class);
        System.debug('****genReqListList ==> '+genReqListList.size());
        for(List<Inbound_Shoval_UpdateData.GeneralRequest> genReqLst : genReqListList){
            System.debug('****genReqLst size ==> '+genReqLst.size());
            for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqLst){
                System.debug('****req contract ==> '+req.contract.size());
                System.debug('****req  ==> '+req);
                if(!IDBN_ToUpsertAccountMap.containsKey(req.contact.customerID)){
                    Account accountToUpsert = mapping.createAccountToUpsert(req, false);
                    IDBN_ToUpsertAccountMap.put(accountToUpsert.ID_BN__c, accountToUpsert);
                }
            }
        }
        // Upsert Account
        Schema.SObjectField accountFieldName = Account.Fields.ID_BN__c;
        Database.UpsertResult[] accountURList = Database.upsert(IDBN_ToUpsertAccountMap.values(), accountFieldName, false);
        
        for(List<Inbound_Shoval_UpdateData.GeneralRequest> genReqLst : genReqListList){
            System.enqueueJob(new Shoval_UpdateContractsMetersDataQueue(genReqLst, IDBN_ToUpsertAccountMap));
            //System.enqueueJob(new Shoval_UpdateContractsMetersData_Queue(genReqLst));
        }

        response.requestStatus = '0';
        return response;
    }

    //     Shoval_UpdateContractsMetersDataMapping mapping = new Shoval_UpdateContractsMetersDataMapping();
    //     Inbound_Shoval_UpdateData.GeneralResponse response = new Inbound_Shoval_UpdateData.GeneralResponse();
    //     Set<Id> contractIdSet = new Set<Id>();
    //     Set<Id> meterIdSet = new Set<Id>();
    //     Set<String> accPrivateIDSet = new Set<String>();
    //     Set<String> contactIDSet = new Set<String>();
    //     Set<String> existingContactIdSet = new Set<String>();
    //     List<Contract__c> contractToUpdatetList = new List<Contract__c>();
    //     List<Contract__c> contractToUpsertList = new List<Contract__c>();//Customer__c - Lookup(Account)
    //     List<Account> accBuinessToUpsertList = new List<Account>();
    //     List<Account> accPrivateToInsertList = new List<Account>();
    //     List<Account> accPrivateToUpdateList = new List<Account>();
    //     Map<String, Account> accPrivateToUpsertMap = new Map<String, Account>();
    //     Map<String, Contact> contactToUpsertMap = new Map<String, Contact>();
    //     List<Contact> contToUpsertList = new List<Contact>();//AccountId - Lookup(Account)
    //     List<Meter__c> meterToUpsertList = new List<Meter__c>();//Customer_Contract__c - Master-Detail(Customer Contract)

    //     Map<String, Id> privateAccToUpdateMap = new Map<String, Id>();
    //     List<Account> accToInsert = new List<Account>();

    //     for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqList){
    //         req.contact.customerID = req.contact.customerID.leftPad(9, '0');
    //         System.debug('#########isPrivate: ' + req.contract[0].isPrivate);
    //         System.debug('#########firstName: ' + req.contact.firstName);
    //         System.debug('#########customerID: ' + req.contact.customerID);
    //         System.debug('#########customerAuthorized.id: ' + req.customerAuthorized.id);
    //         System.debug('#########customerAuthorized.firsName: ' + req.customerAuthorized.firstName);

    //         Account accToUpsert = mapping.createAccountToUpsert(req, req.contract[0].isPrivate);
    //         if(req.contract[0].isPrivate){
    //             accPrivateIDSet.add(req.contact.customerID);
    //             accPrivateToUpsertMap.put(accToUpsert.ID__pc, accToUpsert);
    //         } else {
    //             accBuinessToUpsertList.add(accToUpsert);
    //         }
    //         if(req.customerAuthorized != null){
    //             contactIDSet.add(req.customerAuthorized.id);
    //         }
            
    //     }

    //     System.debug('accPrivateToUpsertMap: ' + accPrivateToUpsertMap);
    //     System.debug('accBuinessToUpsertList: ' + accBuinessToUpsertList);

    //     if(!accPrivateIDSet.isEmpty()){
    //         for(Account acc : [SELECT Id, ID__pc, ID_Type__c, ConsumerName__c, Name, PersonEmail, PersonMobilePhone 
    //                            FROM Account 
    //                            WHERE ID__pc IN: accPrivateIDSet]){
    //             privateAccToUpdateMap.put(acc.ID__pc, acc.Id);                
    //         }
    //         System.debug('privateAccToUpdateMap: ' + privateAccToUpdateMap);

    //         System.debug('accPrivateIDSet: ' + accPrivateIDSet);
    //         for(String idAcc : accPrivateIDSet){
    //             if(!privateAccToUpdateMap.containsKey(idAcc)){
    //                 Account accToINns = accPrivateToUpsertMap.get(idAcc);
    //                 accPrivateToInsertList.add(accToINns);                
    //             } else {
    //                 Account accToINns = accPrivateToUpsertMap.get(idAcc);
    //                 accToINns.Id = privateAccToUpdateMap.get(idAcc);
    //                 accPrivateToUpdateList.add(accToINns);                    
    //             }
    //         }
    //         System.debug('accPrivateToInsertList: ' + accPrivateToInsertList);
    //         System.debug('accPrivateToUpdateList: ' + accPrivateToUpdateList);
    //         Set<Id> accTempIdSet = new Set<Id>();
    //         Database.SaveResult[] accPrivateSRList = Database.insert(accPrivateToInsertList); 
    //         System.debug('@@@@@accPrivateSRList: ' + accPrivateSRList);

    //         for(Database.SaveResult sr : accPrivateSRList){
    //             accTempIdSet.add(sr.getId());
    //         }
    //         update accPrivateToUpdateList;
    //         System.debug('@@@@@accTempIdSet: ' + accTempIdSet);

            
    //         accPrivateToUpdateList.addAll([SELECT Id, ID__pc FROM Account WHERE Id IN: accTempIdSet]);
    //         for(Account acc : accPrivateToUpdateList){
    //             System.debug('@@@@@acc.Id__pc: ' + acc.ID__pc);
    //             accIdToIsPrivateMap.put(acc.Id, true);
    //             customerIdToAccIdMap.put(acc.ID__pc, acc.Id);
    //         }
    //     }

    //     System.debug('#######accIdToIsPrivateMap: '+ accIdToIsPrivateMap);
    //     System.debug('#######customerIdToAccIdMap: '+ customerIdToAccIdMap);
    //     System.debug('accBuinessToUpsertList: ' + accBuinessToUpsertList);

    //     Schema.SObjectField accId = Account.Fields.ID_BN__c;
    //     Database.UpsertResult[] accURList = Database.upsert(accBuinessToUpsertList, accId, false);
    //     for(Database.UpsertResult UR : accURList){
    //         System.debug('UR: ' + UR);
    //     }

    //     for(Account acc : accBuinessToUpsertList){
    //         accIdToIsPrivateMap.put(acc.Id, false);
    //         customerIdToAccIdMap.put(acc.ID_BN__c, acc.Id);
    //     }
        
    //     for(Inbound_Shoval_UpdateData.GeneralRequest req : genReqList){
    //         if(!req.contract[0].isPrivate){
    //             System.debug('#######row 103 request: '+ req);
    //             System.debug('#######row 103 request.Account: '+ req.contact);
    //             System.debug('#######row 103 req.customerAuthorized: '+ req.customerAuthorized);
    //             if(!existingContactIdSet.contains(req.customerAuthorized.id)){
    //                 contToUpsertList.add(createContact(req));
    //                 existingContactIdSet.add(req.customerAuthorized.id);
    //             }
    //         }
    //         if(req.contract != null){
    //             for(Inbound_Shoval_UpdateData.Contract contr : req.contract){
    //                 if(contr.isPrivate){
    //                     contractPrivateToAccountMap.put(contr.contractNumber, req.contact.customerID);                    
    //                 } else {
    //                     contractToAccountMap.put(contr.contractNumber, req.contact.customerID);
    //                 }
    //                 Contract__c contractToUpsert = mapping.createContractToUpsert(contr);
    //                 contractToUpsertList.add(contractToUpsert);
    //                 System.debug('#######131 contr.meters ' + contr.meters);
    //                 System.debug('#######132 contractToUpsertList ' + contractToUpsertList);
    //                 if(contr.meters != null){
    //                     for(Inbound_Shoval_UpdateData.Meter meter : contr.meters){
    //                         meterToContractMap.put(meter.longMeterNumber, contr.contractNumber);
    //                         meterToUpsertList.add(mapping.createMeterToUpsert(meter));                   
    //                     }
    //                 }
    //             }
    //         }
    //     }

    //     Schema.SObjectField contactID = Contact.Fields.ID__c;
    //     Database.UpsertResult[] contactURList = Database.upsert(contToUpsertList, contactID, false);
    //     for(Database.UpsertResult contactUR : contactURList){
    //         System.debug('#######contactUR ' + contactUR);
    //     }

    //     Schema.SObjectField contractName = Contract__c.Fields.Name;
    //     Database.UpsertResult[] contractURList = Database.upsert(contractToUpsertList, contractName, false);
    //     System.debug('#######contRactUR ' + contractURList);

    //     for(Database.UpsertResult contractUR : contractURList){
    //         contractIdSet.add(contractUR.getId());
    //     }

    //     updateContracts(contractToUpsertList);        
    //     updateCase(contractToUpsertList, contractIdSet);

    //     for(Meter__c meter :  meterToUpsertList){
    //         System.debug('#######meter: '+meter);
    //         System.debug('#######meterToContractMap: '+meterToContractMap);
    //         System.debug('#######contractNumberToId: '+contractNumberToId);
    //         System.debug('#######meter.Customer_Contract__c: '+contractNumberToId.get(meterToContractMap.get(meter.Name)));
    //         meter.Customer_Contract__c = contractNumberToId.get(meterToContractMap.get(meter.Name));
    //     }

    //     Schema.SObjectField meterNr = Meter__c.Fields.Name;
    //     Database.UpsertResult[] meterURList = Database.upsert(meterToUpsertList, meterNr, false);

    //     for(Database.UpsertResult metertUR : meterURList){
    //         meterIdSet.add(metertUR.getId());
    //     }
        
    //     meterToUpsertList = [SELECT Id, Customer_Contract__c, Name FROM Meter__c WHERE Id IN: meterIdSet];
    //     System.debug('#######meterToUpsertList: '+meterToUpsertList);
    //     updateMeters(meterToUpsertList);
    //     updateRequestPerMeter(meterToUpsertList);

    //     response.requestStatus = '0';
    //     return response;
    // }

    // private static Contact createContact (Inbound_Shoval_UpdateData.GeneralRequest req){
    //     Contact cont = new Contact();
    //     cont.AccountId = customerIdToAccIdMap.get(req.Contact.customerID);
    //     cont.MobilePhone = req.customerAuthorized.mobilePhone;
    //     cont.Email = req.customerAuthorized.email;
    //     cont.AuthorizedSignature__c = req.customerAuthorized.authorizedSignature;
    //     cont.ID__c = req.customerAuthorized.id;
    //     cont.FirstName = req.customerAuthorized.firstName;
    //     cont.LastName = req.customerAuthorized.lastName;
    //     System.debug('#######createContact: '+ cont);
    //     return cont;
    // }

    // private static void updateContracts(List<Contract__c> contractToUpsertList){
    //     Set<Id> contrIds = new Set<Id>();
    //     for(Contract__c contr : contractToUpsertList){
    //         contractNumberToId.put(contr.Name, contr.Id);
    //         System.debug('#######contractNumberToId: '+contractNumberToId);
    //         System.debug('#######contractToAccountMap: '+contractToAccountMap);
    //         System.debug('#######contr.Name: '+contr.Name);
    //         System.debug('#######customerIdToAccIdMap: '+customerIdToAccIdMap);
    //         System.debug('#######contractPrivateToAccountMap: '+contractPrivateToAccountMap);
    //         if(contractToAccountMap.containsKey(contr.Name)){
    //             contr.Customer__c = customerIdToAccIdMap.get(contractToAccountMap.get(contr.Name));
    //         } else if(contractPrivateToAccountMap.containsKey(contr.Name)){ 
    //             contr.Customer__c = customerIdToAccIdMap.get(contractPrivateToAccountMap.get(contr.Name));
    //         }  
    //         contrIds.add(contr.Id);        
    //     }
    //     System.debug('#######contractToUpsertList BEFORE UPDATE: '+contractToUpsertList[0].Customer__r.PersonContactId);
    //     update contractToUpsertList;
    // }

    // private static void updateCase(List<Contract__c> contractToUpsertList, Set<Id> contractIdSet){

    //     Map<String, Contract__c> contractMap = new Map<String, Contract__c>();
    //     Map<Id, Id> accToContactMap = new Map<Id, Id>();
    //     Map<Id, Id> contactToAccMap = new Map<Id, Id>();
    //     Set<Id> customerIdSet = new Set<Id>();

    //     contractToUpsertList = [SELECT Id, Customer__c, Customer__r.PersonContactId, Name FROM Contract__c WHERE Id IN: contractIdSet];
    //     System.debug('#######contractToUpsertList: '+ contractToUpsertList);

    //     for(Contract__c cont : contractToUpsertList){
    //         contractMap.put(cont.Name, cont);
    //     }

    //     System.debug('#######contractMap: '+contractMap);
    //     List<Case> caseToUpdateList = new List<Case>();

    //     for(Case cs : [SELECT Id, CaseNumber, End_Customer__c, Customer_Contract__c, Contract_Number__c, Customer_Contact_From_Shoval__c
    //                    FROM Case 
    //                    WHERE Contract_Number__c IN: contractMap.keySet()]){

    //         Contract__c contr = contractMap.get(cs.Contract_Number__c);
    //         Case caseToUpdate = new Case();
    //         caseToUpdate.Id = cs.Id;
    //         caseToUpdate.Contract_Number__c = cs.Contract_Number__c;
    //         caseToUpdate.Customer_Contract__c = contr.Id;
    //         caseToUpdate.End_Customer__c = contr.Customer__c;
    //         System.debug('######isPrivate: ' + accIdToIsPrivateMap.get(contr.Customer__c));
    //         System.debug('######contr.Customer__c: ' + contr.Customer__c);
    //         System.debug('######contr.Customer__r.PersonContactId: ' + contr.Customer__r.PersonContactId);
    //         System.debug('######cs.CaseNumber: ' + cs.CaseNumber);
    //         if(accIdToIsPrivateMap.get(contr.Customer__c)){
    //             caseToUpdate.Customer_Contact_From_Shoval__c = contr.Customer__r.PersonContactId;
    //         } else {
    //             customerIdSet.add(contr.Customer__c);
    //             System.debug('######contr.Customer__c: ' + contr.Customer__c);
    //         }
    //         caseToUpdateList.add(caseToUpdate);
    //     }
    //     if(!customerIdSet.isEmpty()){
    //         for(Contact cont : [SELECT Id, AccountId FROM Contact WHERE AccountId IN: customerIdSet]){
    //             accToContactMap.put(cont.AccountId, cont.Id);
    //         }
    //         System.debug('#######accToContactMap: '+ accToContactMap);
    //         for(Case cs : caseToUpdateList){
    //             System.debug('#######Customer_Contact_From_Shoval_: '+ cs.Customer_Contact_From_Shoval__c + ' CaseNum: '+ cs.CaseNumber);
    //             if(cs.Customer_Contact_From_Shoval__c == null){
    //                 cs.Customer_Contact_From_Shoval__c = accToContactMap.get(cs.End_Customer__c);
    //             }
    //         }
    //     }
    //     update caseToUpdateList;
    // }

    // private static void updateMeters(List<Meter__c> meterToUpsertList){
    //     for(Meter__c meter : meterToUpsertList){
    //         if(meterToContractMap.containsKey(meter.Name)){
    //             Meter__c meterToUpdate = new Meter__c();
    //             meterToUpdate.Id = meter.Id;
    //             meterToUpdate.Customer_Contract__c = contractNumberToId.get(meterToContractMap.get(meter.Name));
    //         }
    //     }
    //     update meterToUpsertList;  
    // }

    // private static void updateRequestPerMeter(List<Meter__c> meterToUpsertList){

    //     Map<String, Id> meterMap = new Map<String, Id>();
    //     for(Meter__c meter : meterToUpsertList){
    //         meterMap.put(meter.Name, meter.Id);
    //     }
    //     List<Request_Per_Meter__c> reqPerMeterToUpdateList = [SELECT Id, Name FROM Request_Per_Meter__c WHERE Name IN: meterMap.keySet()];
    //     for(Request_Per_Meter__c rpm : reqPerMeterToUpdateList){
    //         rpm.Meter__c = meterMap.get(rpm.Name);
    //     }
    //     update reqPerMeterToUpdateList;
    // }
}