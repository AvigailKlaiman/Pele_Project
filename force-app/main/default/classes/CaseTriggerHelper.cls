public with sharing class CaseTriggerHelper {

    public static final String TRiGGER_CLASS_NAME =  'CaseTriggerHelper';

    
    public static void updateContactAfterS3(Map<Id, Case> oldCaseMap, List<Case> newCaseList) {
        Set<Id> caseIdsSet = new Set<Id>();
        Set<String> contactIdsSet = new Set<String>();
        Map<String, Contact> IdToContactMap = new Map<String, Contact>();
    
        // Find cases where S3__c changed from false to true
        for (Case newCase : newCaseList) {
            Case oldCase = oldCaseMap.get(newCase.Id);
            if (oldCase != null && oldCase.S3_Succeeded__c != true && newCase.S3_Succeeded__c == true &&
            newCase.Customer_Contact_From_Shoval__c == null) {
                caseIdsSet.add(newCase.Id);
                System.debug('###newCase.Contact_Id__c: ' + newCase.Contact_Id__c);    
                if (String.isNotBlank(newCase.Contact_Id__c)) {
                    contactIdsSet.add(newCase.Contact_Id__c);
                }
            }
        }
    
        if (!contactIdsSet.isEmpty()) {
            List<Contact> relatedContacts = [
                SELECT Id, Name, Email, MobilePhone, ID__c
                FROM Contact
                WHERE ID__c IN :contactIdsSet
            ];

            for (Contact c : relatedContacts) {
                IdToContactMap.put(c.ID__c, c);
            }
            // Populate Customer_Contact_From_Shoval__c on matching cases
            for (Case cas : newCaseList) {
                if (contactIdsSet.contains(cas.Contact_Id__c)) {
                    Contact matchedContact = IdToContactMap.get(cas.Contact_Id__c);
                    if (matchedContact != null) {
                        cas.Customer_Contact_From_Shoval__c = matchedContact.Id;
                    }
                }
            }
        }
    }

    public static void assginOwnerQueue(List<Case> newCaseList){

        Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(newCaseList);
        System.debug('supplierQueueIDMap--> '+supplierQueueIDMap);
        System.debug('newCaseList--> '+newCaseList);
		for(Case newCaseOwner : newCaseList){
            if(supplierQueueIDMap.get(newCaseOwner.Supplier__c)==null){
                newCaseOwner.OwnerId = Label.PELE_Automation_ID;
                System.debug('PELE AUTOMATION--> ');
            }
            else{
                newCaseOwner.OwnerId = supplierQueueIDMap.get(newCaseOwner.Supplier__c);
                System.debug('Supplier--> '+newCaseOwner.Supplier__c);
            }
		}
    }
    
    public static void updateRelatedRequestsOnCaseStatusChange(Map<Id, Case> oldCaseMap, List<Case> newCaseList){

        Map<String, String> statusRejectMap = new Map<String, String>();
        Map<Id, Case> caseToUpdateMap = new Map<Id, Case>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        String statusReasonRpm = '';

        List<Close_Request_and_Request_Per_Meter__mdt> closeRpmMDTLst = [SELECT Status_Reason_Request__c, Status_Reason_Request_Per_Meter__c FROM Close_Request_and_Request_Per_Meter__mdt];
        
        for (Close_Request_and_Request_Per_Meter__mdt metadata : closeRpmMDTLst) {
            statusRejectMap.put(metadata.Status_Reason_Request__c, metadata.Status_Reason_Request_Per_Meter__c);
        }

        for(Case newCase : newCaseList){
            if(newCase.StatusReason__c != oldCaseMap.get(newCase.Id).StatusReason__c && statusRejectMap.containsKey(newCase.StatusReason__c)){
                caseToUpdateMap.put(newCase.Id, newCase);
            }
       }

        if(!caseToUpdateMap.isEmpty()){                        
            for(Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c, Request__c, Request__r.StatusReason__c
                                            FROM Request_Per_Meter__c 
                                            WHERE Request__c IN: caseToUpdateMap.keySet()]){
                rpm.Status__c = 'Rejected';
                statusReasonRpm = statusRejectMap.get(rpm.Request__r.StatusReason__c);
                //Update the status reason only if it should bechanged according to the metadata
                if(statusReasonRpm != 'Dont Change'){
                    rpm.Status_Reason__c = statusReasonRpm;
                }

                rpmToUpdateList.add(rpm);
            }

            Map<Id, Request_Per_Meter__c> rpmToUpdateMap = new Map<Id, Request_Per_Meter__c>();
            for (Request_Per_Meter__c rpm : rpmToUpdateList) {
                rpmToUpdateMap.put(rpm.Id, rpm);
            }
            Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateMap.values(), 'Request_Per_Meter__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');

           // Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateList, 'Request_Per_Meter__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
        }
    }

    public static void contactDetailsCheck(Map<Id, Case> oldCaseMap, List<Case> newCaseList){

        Set<String> recordTypeNameSet = new Set<String>{'Mobility', 'Information'};
        Set<Id> accountFromCaseIdSet = new Set<Id>();
        Set<String> idNumberFromCaseSet = new Set<String>();
        Set<String> contactIdFromCaseSet = new Set<String>();
        List<Request_Per_Meter__c> rpmList = new List<Request_Per_Meter__c>();
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        String contIds = '';
        Map<String, Contact_Details_Supplier_and_customer_Re__c> fieldsTocDSaCReFullMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<String, Contact_Details_Supplier_and_customer_Re__c> fieldsTocDSaCReBasicMap = new Map<String, Contact_Details_Supplier_and_customer_Re__c>();
        Map<String, Contact> idToContactMap = new Map<String, Contact>();
        Map<Id, Case> caseToUpdateMap = new Map<Id, Case>();
        Map<Id, List<Request_Per_Meter__c>> caseToRequestPerMeterListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Boolean isRPMExist = false;

        for(Case newCase : newCaseList){
            if(newCase.StatusReason__c != oldCaseMap.get(newCase.Id).StatusReason__c && newCase.StatusReason__c == 'Data Submitted Successfully'
            && recordTypeNameSet.contains(newCase.Record_Type_Name__c)){
                caseToUpdateMap.put(newCase.Id, newCase);
                contIds += '\'' + newCase.Contact_Id__c + '\'' + ',';
            }
        }

        System.debug('###caseToUpdateMap===> ' + caseToUpdateMap);
		System.debug('####contIds: ' + contIds);
        if(!caseToUpdateMap.isEmpty()){ 
            System.debug('***** handle RPM!!!');
            for(Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c, Request__c 
                                            FROM Request_Per_Meter__c 
                                            WHERE Request__c IN: caseToUpdateMap.keySet()]){
                if(!caseToRequestPerMeterListMap.containsKey(rpm.Request__c)){                                
                    caseToRequestPerMeterListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
                }
                caseToRequestPerMeterListMap.get(rpm.Request__c).add(rpm);
            }
            System.debug('#####caseToRequestPerMeterListMap: ' + caseToRequestPerMeterListMap);
            Utils_Global_Functions.WithoutSharingWrapper withoutShareQuery = new Utils_Global_Functions.WithoutSharingWrapper();
            String queryString = 'SELECT Id, ID__c, Email, MobilePhone'+ 
                                ' FROM Contact '+
                                ' WHERE ID__c IN ('+contIds.removeEnd(',')+')';            
            List<Contact> contactList = withoutShareQuery.getRecords(queryString);
            System.debug('#####contactList ' + contactList);
            for(Contact contact : contactList){                                       
				idToContactMap.put(contact.ID__C, contact);
            }

            for(Case cs : caseToUpdateMap.values()){
                if(caseToRequestPerMeterListMap.containsKey(cs.id)){
                	rpmList = caseToRequestPerMeterListMap.get(cs.id); 
                    isRPMExist = true;
                }
                
                if(!idToContactMap.containsKey(cs.Contact_Id__c)){
                if(cs.Supplier_in_Settlement__c != System.Label.ID_IECIL && (String.isBlank(cs.Contact_First_Name__c) || String.isBlank(cs.Contact_Last_Name__c))){
                        System.debug('***** change case status!!!');
                        cs.Status = 'Close';
						cs.StatusReason__c = 'Invalid Customer Details';
                      if(isRPMExist){
                            for(Request_Per_Meter__c rpmToUpdate : rpmList){
                                rpmToUpdate.Status__c = 'Rejected';
                                rpmToUpdate.Status_Reason__c = 'Contract Request Failed';
                                rpmToUpdateList.add(rpmToUpdate);
                            }   
                        }
                    }
                }else {
                    accountFromCaseIdSet.add(cs.AccountId);
                    idNumberFromCaseSet.add(cs.Identification_Number__c);
                    contactIdFromCaseSet.add(idToContactMap.get(cs.Contact_Id__c).Id);
                }
            }
            System.debug('######accountFromCaseIdSet: ' + accountFromCaseIdSet);
            System.debug('######idNumberFromCaseSet: ' + idNumberFromCaseSet);
            System.debug('######contactIdFromCaseSet: ' + contactIdFromCaseSet);

            List<Contact_Details_Supplier_and_customer_Re__c> contDetailsSupAndCustReList = [SELECT Id, Email__c, Mobile__c, Supplier__c, Contact_Details__c, Contact_Details__r.Contact__c, Customer__r.ID_BN__c, Contact_Details__r.Contact_Record_ID__c
                                                                                             FROM Contact_Details_Supplier_and_customer_Re__c
                                                                                             WHERE Supplier__c IN: accountFromCaseIdSet
                                                                                             AND Customer__r.ID_BN__c IN: idNumberFromCaseSet
                                                                                             AND Contact_Details__r.Contact_Record_ID__c IN: contactIdFromCaseSet];
            System.debug('######contDetailsSupAndCustReList: ' + contDetailsSupAndCustReList.size());
            if(!contDetailsSupAndCustReList.isEmpty()) {
                for(Contact_Details_Supplier_and_customer_Re__c cDSaCRe : contDetailsSupAndCustReList){
                    fieldsTocDSaCReFullMap.put(cDSaCRe.Supplier__c + ':' + cDSaCRe.Customer__r.ID_BN__c + ':' + cDSaCRe.Contact_Details__r.Contact_Record_ID__c + ':' + cDSaCRe.Email__c + ':' + cDSaCRe.Mobile__c, cDSaCRe);
                    fieldsTocDSaCReBasicMap.put(cDSaCRe.Supplier__c + ':' + cDSaCRe.Customer__r.ID_BN__c + ':' + cDSaCRe.Contact_Details__r.Contact_Record_ID__c, cDSaCRe);
                }
                System.debug('######fieldsTocDSaCReFullMap~~~> ' + fieldsTocDSaCReFullMap.values());
                System.debug('######fieldsTocDSaCReBasicMap~~~> ' + fieldsTocDSaCReBasicMap.values());
                for(Case cs : caseToUpdateMap.values()) {
                    if(idToContactMap.containsKey(cs.Contact_Id__c)){
                        Contact_Details_Supplier_and_customer_Re__c cDSaCR = fieldsTocDSaCReFullMap?.get(cs.AccountId + ':' + cs.Identification_Number__c + ':' + idToContactMap.get(cs.Contact_Id__c).Id + ':' + cs.Contact_Email__c + ':' + cs.Contact_Mobile_Phone__c);
                        if(cDSaCR != null) {
                            cs.Customer_Contact_Details_From_Shoval__c = cDSaCR.Contact_Details__c;
                            cs.Customer_Contact_From_Shoval__c = cDSaCR.Contact_Details__r.Contact__c;                        
                        // }else {
                        //     cDSaCR = fieldsTocDSaCReBasicMap?.get(cs.AccountId + ':' + cs.Identification_Number__c + ':' + idToContactMap.get(cs.Contact_Id__c).Id);
                        //     if(cDSaCR != null) {
                        //         cs.Customer_Contact_From_Shoval__c = cDSaCR.Contact_Details__r.Contact__c;
                        //         cs.Status = 'In Review';
                        //         cs.StatusReason__c = 'Contact Details Under Review';
                        //         if(isRPMExist){
                        //             for(Request_Per_Meter__c rpmToUpdate : rpmList){
                        //                 rpmToUpdate.Status__c = 'In Review';
                        //                 rpmToUpdate.Status_Reason__c = null;
                        //                 rpmToUpdateList.add(rpmToUpdate);
                        //             }
                        //         }
                        // 	}
                        }
                    }
                }
            	Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateList, 'Request_Per_Meter__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
            }
        }
    }

    public static void shovalUpdateDate(Map<Id, Case> oldCaseMap, List<Case> newCaseList){
        System.debug('######CaseTriggerHelper shovalUpdateData######');
        Set<Id> custContractIdSet = new Set<Id>();
        Set<Id> caseIdSet = new Set<Id>();
        List<String> statusList = new List<String>{'In Process', 'Close'};// 'Mobility Completed'
        List<Case> caseToUpdateList = new List<Case>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>(); // CaseId, List<Request_Per_Meter__c>
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id caseEndDealRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Id caseMobilityRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        System.debug('######caseInformationRTId: '+caseInformationRTId);
        System.debug('###newListSize==> ' + newCaseList.size());

        try{
             for(Case newCase : newCaseList){
                //System.debug('######newCase : '+newCase);      
                //Previous Version
                /*if((newCase.HistoricalDistributorID__c == 'IECIL' || String.isEmpty(newCase.HistoricalDistributorID__c)) &&
                (!(newCase.Status != oldCaseMap.get(newCase.Id).Status && oldCaseMap.get(newCase.Id).Status == 'New' && newCase.Status == 'Close'))){
                    if((newCase.RecordTypeId == caseEndDealRTId && newCase.StatusReason__c == 'Mobile to Default Provider' && newCase.Status != oldCaseMap.get(newCase.Id).Status && newCase.Status == 'End Deal Completed') ||
                    (newCase.RecordTypeId == caseMobilityRTId && newCase.StatusReason__c == 'Mobility Process Completed' && newCase.Status != oldCaseMap.get(newCase.Id).Status && newCase.Status == 'Mobility Completed') ||
                    (newCase.RecordTypeId == caseInformationRTId && oldCaseMap.get(newCase.Id).Status == 'New' && newCase.Status == 'In Process') ||
                    (newCase.RecordTypeId != caseInformationRTId && newCase.Status != oldCaseMap.get(newCase.Id).Status && statusList.contains(newCase.Status)) ||
                    !(newCase.RecordTypeId == caseEndDealRTId && newCase.Customer_exchange_or_Contract_Terminatio__c == true && newCase.Customer_exchange_or_Contract_Terminatio__c != oldCaseMap.get(newCase.Id).Customer_exchange_or_Contract_Terminatio__c )){
                        caseIdSet.add(newCase.Id);
                    }
                if(System.Label.Fast_Mobility_On_Off == 'On'){
                    if((newCase.Status == 'Approved' && oldCaseMap.get(newCase.Id).Status != 'Approved') || 
                        (newCase.RecordTypeId == caseMobilityRTId  && newCase.Deal_Start_Date__c != null && newCase.Deal_Start_Date__c != oldCaseMap.get(newCase.Id).Deal_Start_Date__c)){
                            caseIdSet.add(newCase.Id);
                        }
                    }
                }*/
                if(
				//עבור בקשות של חחי ולא מחלקים
				(newCase.HistoricalDistributorID__c == 'IECIL' || String.isEmpty(newCase.HistoricalDistributorID__c)) 
                &&
				//החרגה של כאלה שעברו מחדש לנסגר
				(!(oldCaseMap.get(newCase.Id).Status == 'New' && newCase.Status == 'Close')) 
                &&
				//החרגה של סיום חוזה
				(!(newCase.RecordTypeId == System.Label.EndDealReqId && newCase.Customer_exchange_or_Contract_Terminatio__c == true))
                &&
				((newCase.Status != oldCaseMap.get(newCase.Id).Status &&
				(newCase.Status == 'In Process' ||
				(newCase.Status == 'Close' && newCase.RecordTypeId != System.Label.InformationReqID) ||
				(newCase.Status == 'Mobility Completed' && newCase.RecordTypeId == System.Label.MobilityReqID && newCase.StatusReason__c == 'Mobility Process Completed')||
				(newCase.Status == 'End Deal Completed' && newCase.RecordTypeId == System.Label.EndDealReqId && newCase.StatusReason__c == 'Mobile to Default Provider') ||
				(System.Label.Fast_Mobility_On_Off == 'On' && newCase.Status == 'Approved')))
				||
				(newCase.Deal_Start_Date__c != oldCaseMap.get(newCase.Id).Deal_Start_Date__c && (newCase.Status == 'In Process' || newCase.Status == 'Approved')))
				){
					caseIdSet.add(newCase.Id);
				}
            }
            System.debug('######caseIdSet: '+caseIdSet);
            for(Request_Per_Meter__c rpm : [SELECT Id, Short_Number__c, Meter_Code__c, Request__c
                                            FROM Request_Per_Meter__c 
                                            WHERE Historical_Info_Data_Without_Meters__c = false
                                            AND Request__c IN: caseIdSet]){
                //System.debug('######rpm: '+rpm);
                //System.debug('######rpm.Request__c: '+rpm.Request__c);
                if(caseIdToRPMListMap.containsKey(rpm.Request__c)){
                    caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
                } else {
                    caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>{rpm});
                }   
            }
            if(!caseIdToRPMListMap.isEmpty()){
               Id batchId = Database.executeBatch(new ShovalUpdateDataBatch(caseIdToRPMListMap), 100);
            }            
        } catch(Exception exp) {
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        }
    }

    //Duplicate Delete
 /*   public static void updateContractFields(List<Case> newCaseList, Map<Id,Case> oldCaseMap){
        List<Contract__c> contractToUpdate = new List<Contract__c>();
        Contract__c updateContract;

        for(Case newCase : newCaseList){
            System.debug('****newCase.Record_Type_Name__c ==> '+newCase.Record_Type_Name__c);
            if(newCase.Record_Type_Name__c == 'Mobility' || newCase.Record_Type_Name__c == 'End_Deal'){
                Case oldCase = (Case) oldCaseMap.get(newCase.Id);
                if(oldCase.Status == 'Approved' && newCase.Status == 'Close'){
                    updateContract = new Contract__c(Id = newCase.Customer_Contract__c);
                    if(newCase.Record_Type_Name__c == 'End_Deal' ){
                        updateContract.Future_End_Deal_Date__c = null;
                    }else if(newCase.Record_Type_Name__c == 'Mobility' ){
                            updateContract.ID_BN_of_Future_Supplier__c = '';
                            updateContract.Future_Mobility_Date__c = null;
                    }
                    contractToUpdate.add(updateContract);
                }
            }
        }
        Map<Id, Contract__c> contractToUpdateMap = new Map<Id, Contract__c>();
        contractToUpdateMap.put(updateContract.Id, updateContract);
        Database.SaveResult[] updateContractResult = Database.update(contractToUpdate, false);
    }*/

    public static void updateContractFields(List<Case> newCaseList, Map<Id,Case> oldCaseMap){
        Map<Id, Contract__c> contractToUpdateMap = new Map<Id, Contract__c>();
        Contract__c updateContract;

        for(Case newCase : newCaseList){
            if(newCase.Record_Type_Name__c == 'Mobility' || newCase.Record_Type_Name__c == 'End_Deal'){
                Case oldCase = (Case) oldCaseMap.get(newCase.Id);
                if(oldCase.Status == 'Approved' && newCase.Status == 'Close'){
                    updateContract = new Contract__c(Id = newCase.Customer_Contract__c);
                    if(newCase.Record_Type_Name__c == 'End_Deal'){
                        updateContract.Future_End_Deal_Date__c = null;
                    } else if(newCase.Record_Type_Name__c == 'Mobility'){
                        updateContract.ID_BN_of_Future_Supplier__c = '';
                        updateContract.Future_Mobility_Date__c = null;
                    }
                    contractToUpdateMap.put(updateContract.Id, updateContract); // de-duplicate
                }
            }
        }
        if (!contractToUpdateMap.isEmpty()) {
            Database.SaveResult[] updateContractResult = Database.update(contractToUpdateMap.values(), false);
        }
    }

    /*public static void closeDuplicateCasesForSupplier(List<Case> newCaseList, Map<Id,Case> oldCaseMap){
        Set<String> recordTypeNameSet = new Set<String>{'Mobility', 'End_Deal'};
        Set<String> statusSet = new Set<String>{'In Process', 'In Review', 'New'};
        Set<Date> dealStartDateSet = new Set<Date>();
        Set<Id> newCaseIdSet = new Set<Id>();
        Set<Id> casesToUpdateIdSet = new Set<Id>();
        Set<Id> supplierInSettlementIdSet = new Set<Id>();
        Set<String> contractNumberSet = new Set<String>();
        List<Case> caseToUpdateList = new List<Case>();
        List<Request_Per_Meter__c> rPMToUpdateList = new List<Request_Per_Meter__c>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Map<String, Case> fullkeyToCaseMap = new Map<String, Case>();

        for (Case newCase : newCaseList) {
            if (newCase.Status != oldCaseMap.get(newCase.Id).Status && statusSet.contains(newCase.Status) && recordTypeNameSet.contains(newCase.Record_Type_Name__c)) {
                newCaseIdSet.add(newCase.Id);
                dealStartDateSet.add(newCase.Deal_Start_Date__c);
                supplierInSettlementIdSet.add(newCase.Supplier_in_Settlement__c);
                contractNumberSet.add(newCase.Contract_Number__c);
            }
        }
        
        for (Case newCase : [SELECT Id, CaseNumber, Status, StatusReason__c, Record_Type_Name__c, Contract_Number__c, Deal_Start_Date__c, Supplier_in_Settlement__c, Power_of_Attorney__r.Status__c, POASignatureDateTime__c, Power_of_Attorney__r.Signature_Date__c, Comments__c
                             FROM Case
                             WHERE Id IN: newCaseIdSet]) {   
            caseIdToCaseMap.put(newCase.Id, newCase);
        }
        System.debug('##dealStartDateSet==> ' + dealStartDateSet);
        System.debug('##supplierInSettlementIdSet==> ' + supplierInSettlementIdSet);
        System.debug('##contractNumberSet==> ' + contractNumberSet);
        for (Case existCase : [SELECT Id, CaseNumber, Status, StatusReason__c, Record_Type_Name__c, Contract_Number__c, Deal_Start_Date__c, Supplier_in_Settlement__c, Power_of_Attorney__r.Status__c, POASignatureDateTime__c, Power_of_Attorney__r.Signature_Date__c, Comments__c
                               FROM Case
                               WHERE Deal_Start_Date__c IN: dealStartDateSet
                               AND Supplier_in_Settlement__c IN: supplierInSettlementIdSet
                               AND Record_Type_Name__c IN: recordTypeNameSet
                               AND Status IN: statusSet
                               AND Contract_Number__c IN: contractNumberSet
                               AND Id NOT IN: newCaseIdSet]) {
            //! Have to turn fullkeyToCaseMap in to a key to List<Case> map and change the logic respectively!
            fullkeyToCaseMap.put(existCase.Deal_Start_Date__c + ' : ' + existCase.Supplier_in_Settlement__c + ' : ' + existCase.Record_Type_Name__c + ' : ' + existCase.Contract_Number__c, existCase);
            casesToUpdateIdSet.add(existCase.Id);
        }

        System.debug('##fullkeyToCaseMap==> ' + fullkeyToCaseMap);
        System.debug('##casesToUpdateIdSet==> ' + casesToUpdateIdSet);
        for (Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c, Request__c
                                         FROM Request_Per_Meter__c
                                         WHERE Request__c IN: casesToUpdateIdSet
                                         OR Request__c IN: caseIdToCaseMap.keySet()]) {
            if (!caseIdToRPMListMap.containsKey(rpm.Request__c)) {
                caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
        }

        System.debug('##caseIdToCaseMap==> ' + caseIdToCaseMap);
        System.debug('##caseIdToRPMListMap==> ' + caseIdToRPMListMap);
        for (Case cs : caseIdToCaseMap.values()) {
            Case relevantCase = fullkeyToCaseMap.get(cs.Deal_Start_Date__c + ' : ' + cs.Supplier_in_Settlement__c + ' : ' + cs.Record_Type_Name__c + ' : ' + cs.Contract_Number__c);
            if (relevantCase != null) {
                // when cs is not signed & relevant is signed
                if (((cs.Power_of_Attorney__c != null && cs.Power_of_Attorney__r.Status__c != 'Approved & Signed') || cs.POASignatureDateTime__c != null) && 
                ((relevantCase.Power_of_Attorney__c != null && relevantCase.Power_of_Attorney__r.Status__c == 'Approved & Signed') || relevantCase.POASignatureDateTime__c == null)) {
                    System.debug('##if_1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                    System.debug('##CaseIf1==> ' + cs.Comments__c);
                    System.debug('##cs.POA: ' + cs.Power_of_Attorney__c);
                    System.debug('##cs.POA_Status: ' + cs.Power_of_Attorney__r.Status__c);
                    System.debug('##cs.POASignatureDateTime__c ' + cs.POASignatureDateTime__c);
                    System.debug('##relevantCaseIf1==> ' + relevantCase.Comments__c);
                    System.debug('##relevantCase.POA_Status: ' + relevantCase.Power_of_Attorney__r.Status__c);
                    System.debug('##relevantCase.POASignatureDateTime__c ' + relevantCase.POASignatureDateTime__c);
                    caseToUpdateList.add(cs);
                    if (caseIdToRPMListMap.containsKey(cs.Id)) {
                        for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                            System.debug('$#@rpm '  + rpm);
                            rPMToUpdateList.add(rpm);
                        }
                    }
                // when cs is signed & relevant is not signed
                }else if (((cs.Power_of_Attorney__c != null && cs.Power_of_Attorney__r.Status__c == 'Approved & Signed') || cs.POASignatureDateTime__c == null) && 
                ((relevantCase.Power_of_Attorney__c != null && relevantCase.Power_of_Attorney__r.Status__c != 'Approved & Signed') || relevantCase.POASignatureDateTime__c != null)) {
                    System.debug('##else_if_1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                    caseToUpdateList.add(relevantCase);
                    if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                        for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                            rPMToUpdateList.add(rpm);
                        }
                    }
                // when both cs & relevant are signed by POA Status
                }else if ((cs.Power_of_Attorney__c != null && relevantCase.Power_of_Attorney__c != null) && (cs.Power_of_Attorney__r.Status__c == 'Approved & Signed' && relevantCase.Power_of_Attorney__r.Status__c  == 'Approved & Signed')) {
                    if (cs.Power_of_Attorney__r.Signature_Date__c > relevantCase.Power_of_Attorney__r.Signature_Date__c) {
                        System.debug('##else_if_2_if_1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(relevantCase);
                        if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }else if ((cs.Power_of_Attorney__c != null && relevantCase.Power_of_Attorney__c != null) && (cs.Power_of_Attorney__r.Signature_Date__c < relevantCase.Power_of_Attorney__r.Signature_Date__c)) {
                        System.debug('##else_if_2_elseIf_1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(cs);
                        if (caseIdToRPMListMap.containsKey(cs.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }else if ((cs.Power_of_Attorney__c != null && relevantCase.Power_of_Attorney__c != null) && (cs.Power_of_Attorney__r.Signature_Date__c == relevantCase.Power_of_Attorney__r.Signature_Date__c)) {
                        if (Integer.valueOf(cs.CaseNumber) > Integer.valueOf(relevantCase.CaseNumber)) {
                            System.debug('##else_if_2_elseIf_2_if1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                            caseToUpdateList.add(relevantCase);
                            if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                                for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                                    rPMToUpdateList.add(rpm);
                                }
                            }
                        }else{
                            System.debug('##else_if_2_elseIf_2_else==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                            caseToUpdateList.add(cs);
                            if (caseIdToRPMListMap.containsKey(cs.Id)) {
                                for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                                    rPMToUpdateList.add(rpm);
                                }
                            }
                        }
                    }
                // when both cs & relevant are signed by POASignatureDateTime
                }else if (cs.POASignatureDateTime__c != null && relevantCase.POASignatureDateTime__c != null) {
                    if (cs.POASignatureDateTime__c > relevantCase.POASignatureDateTime__c) {
                        System.debug('##else_if_3_if1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(relevantCase);
                        if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }else if (cs.POASignatureDateTime__c < relevantCase.POASignatureDateTime__c) {
                        System.debug('##else_if_3_elseif1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(cs);
                        if (caseIdToRPMListMap.containsKey(cs.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }else if (cs.POASignatureDateTime__c == relevantCase.POASignatureDateTime__c) {
                        if (Integer.valueOf(cs.CaseNumber) > Integer.valueOf(relevantCase.CaseNumber)) {
                            System.debug('##else_if_3_elseif2_if1==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                            caseToUpdateList.add(relevantCase);
                            if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                                for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                                    rPMToUpdateList.add(rpm);
                                }
                            }
                        }else{
                            System.debug('##else_if_3_elseif2_else==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                            caseToUpdateList.add(cs);
                            if (caseIdToRPMListMap.containsKey(cs.Id)) {
                                for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                                    rPMToUpdateList.add(rpm);
                                }
                            }
                        }
                    }
                // when both cs & relevant aren't signed
                // } else if ((cs.POASignatureDateTime__c == null && relevantCase.POASignatureDateTime__c == null) || (cs.Power_of_Attorney__r.Status__c != 'Approved & Signed' && relevantCase.Power_of_Attorney__r.Status__c != 'Approved & Signed')) {
                }else if ((cs.POASignatureDateTime__c == null && (cs.Power_of_Attorney__c == null || cs.Power_of_Attorney__r.Status__c != 'Approved & Signed')) && (relevantCase.POASignatureDateTime__c == null && (relevantCase.Power_of_Attorney__c == null || relevantCase.Power_of_Attorney__r.Status__c != 'Approved & Signed')))  {
                    System.debug('##else_if_4==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                    if (Integer.valueOf(cs.CaseNumber) > Integer.valueOf(relevantCase.CaseNumber)) {
                        System.debug('##else_if_4_if==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(relevantCase);
                        if (caseIdToRPMListMap.containsKey(relevantCase.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(relevantCase.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }else{
                        System.debug('##else_if_4_else==> ' + cs.Comments__c + 'relevant: ' + relevantCase.Comments__c);
                        caseToUpdateList.add(cs);
                        if (caseIdToRPMListMap.containsKey(cs.Id)) {
                            for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                                rPMToUpdateList.add(rpm);
                            }
                        }
                    }
                }
            }
        }
        Map<Id, Request_Per_Meter__c> rpmIdTorpmToUpdateMap = new Map<Id, Request_Per_Meter__c>();
        if (!caseToUpdateList.isEmpty()) {
            for (Case caseUpdate : caseToUpdateList) {
                caseUpdate.Status = 'Close';
                caseUpdate.StatusReason__c = 'Duplicate Case for supplier';
            }
        }

        if (!rPMToUpdateList.isEmpty()) {
            for (Request_Per_Meter__c rpmToUpdate : rPMToUpdateList) {
                rpmToUpdate.Status__c = 'Rejected';
                rpmToUpdate.Status_Reason__c = 'Contract Request Failed';
                rpmIdTorpmToUpdateMap.put(rpmToUpdate.Id, rpmToUpdate);
            }    
        }
        System.debug('###rpmIdTorpmToUpdateMap==> ' + rpmIdTorpmToUpdateMap);
        Utils_Global_Functions.dmlOnObjectListWithLog(rpmIdTorpmToUpdateMap.values(), 'Request_Per_Meter__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
    }*/
}