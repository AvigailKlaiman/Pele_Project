public with sharing class ReevaluationAuthorizedContact_Queue implements Queueable, Database.AllowsCallouts {

    public ReevaluationAuthorizedContact_Queue() {
    }

    public void execute(QueueableContext qc){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id informationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        String status = 'Close';
        String statusReason = 'Supplier Contact not Authorized Signatory';
        Set<Id> caseRelevantRecordTypeIdSet = new Set<Id>{mobilityRecordTypeId, informationRecordTypeId};
        Set<String> meterTypeSet = new Set<String>{'ראשי', 'Main', 'Error'};
        List<Request_Per_Meter__c> rpmToUpdateList = new List<Request_Per_Meter__c>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();

        for (Case cs : [SELECT Id, Status, StatusReason__c, Reevaluation_Reason__c, Irrelevant_request__c, Error_Code_From_Shoval__c, Last_S2_Run__c, S3_Succeeded__c, Contact.AuthorizedSignature__c
                        FROM Case
                        WHERE StatusReason__c =: statusReason
                        AND Status =: status
                        AND RecordTypeId IN: caseRelevantRecordTypeIdSet
                        AND SupplierDeclaration__c = true
                        AND Valid_for_Manual_Reevaluation__c = true
                        AND Contact.AuthorizedSignature__c = true]) {
            cs.Status = 'New';
            cs.StatusReason__c = null;
            cs.Reevaluation_Reason__c = System.Label.ReevaluationReasonApprovedSign;
            cs.Irrelevant_request__c = false;
            cs.Last_S2_Run__c = null;
            cs.Error_Code_From_Shoval__c = null;
            cs.S3_Succeeded__c = false;
            caseIdToCaseMap.put(cs.Id, cs);
        }
        
        if (!caseIdToCaseMap.isEmpty()) {
            for (Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c 
                                             FROM Request_Per_Meter__c 
                                             WHERE Request__c IN: caseIdToCaseMap.keySet()
                                             AND (Meter_Type_from_meter__c IN: meterTypeSet
                                             OR Meter__c = null)]) {
                rpm.Status__c = 'New';
                rpm.Status_Reason__c = null;
                rpmToUpdateList.add(rpm);
                System.debug('###rpm1==> ' + rpm);
            }

            for (Request_Per_Meter__c rpm : [SELECT Id, Status__c, Status_Reason__c 
                                             FROM Request_Per_Meter__c 
                                             WHERE Request__c IN: caseIdToCaseMap.keySet()
                                             AND Meter_Type_from_meter__c NOT IN: meterTypeSet
                                             AND Meter__c != null]) {
                rpm.Status__c = 'Pending Approval';
                rpm.Status_Reason__c = 'Pending Approval';
                rpmToUpdateList.add(rpm);
                System.debug('###rpm2==> ' + rpm);
            }
        }

        System.debug('###rpmToUpdateList==> ' + rpmToUpdateList);
        if (!rpmToUpdateList.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(rpmToUpdateList, 'Request_Per_Meter__c', 'update', 'ReevaluationAuthorizedContact_Batch', 'Batch');
        }
        System.debug('###caseIdToCaseMap.values()==> ' + caseIdToCaseMap.values());
        if (!caseIdToCaseMap.isEmpty()){
            Utils_Global_Functions.dmlOnObjectListWithLog(caseIdToCaseMap.values(), 'Case', 'update', 'ReevaluationAuthorizedContact_Batch', 'Batch');
        }
    }
}