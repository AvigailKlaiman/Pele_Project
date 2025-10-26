public with sharing class ReevaluateReqPerMeterInReview_Queue implements Queueable, Database.AllowsCallouts {

    public String basicMeterOnOff;

    public ReevaluateReqPerMeterInReview_Queue() {
    }
    public ReevaluateReqPerMeterInReview_Queue(String basicMeterOnOff) {
        this.basicMeterOnOff = basicMeterOnOff;
    }

    public void execute(QueueableContext qc){
        if (!Test.isRunningTest()) {
            basicMeterOnOff = System.Label.Basic_Meter_On_Off;
        }
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id informationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        String status = 'In Review';
        Set<Id> caseRelevantRecordTypeIdSet = new Set<Id>{mobilityRecordTypeId, informationRecordTypeId};
        Set<String> meterTypeFromMeterRelevantSet = new Set<String>{'Error', 'Main', 'ראשי'};
        Set<String> statusReasonSet = new Set<String>{'At Least One Meter is being Set Up in IEC Systems',
                                                      'At Least 1 Meter Without Continuous Registration Capabilities',
                                                      'At least 1 Meter Doesnt Have Remote Reading Capabilities Due To Technical Issues',
                                                      'At least 1 Meter is Not Exist',
                                                      'Basic Meter for Private Customer',
                                                      'Least one of meters an incompatibility was found in type of meter assembly',
                                                      'Awaiting Read Type from IEC'};
        List<Case> caseToUpdateList = new List<Case>();
        Map<Id, List<Request_Per_Meter__c>> caseIdToRPMListMap = new Map<Id, List<Request_Per_Meter__c>>();
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();

        for (Case cs : [SELECT Id, Status, StatusReason__c, Reevaluation_Reason__c, Irrelevant_request__c, Error_Code_From_Shoval__c, Last_S2_Run__c, S3_Succeeded__c, Supplier_in_Settlement__r.Settlement__c,
                        Customer_Contract__r.Supplier_License__c
                        FROM Case
                        WHERE Status =: status
                        AND StatusReason__c IN: statusReasonSet]) {
            caseIdToCaseMap.put(cs.Id, cs);
        }
        System.debug('###caseIdToCaseMap==> ' + caseIdToCaseMap);

        for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c, Status_Reason__c, Status_First_Check__c, Request__c, MeterSettlementType__c, Request__r.Supplier_in_Settlement__r.Settlement__c, Request__r.Comments__c, 
                                         MeterSettlementTypeFromMeter__c, Meter__r.Continuous_Registration__c, Meter__r.Private__c, Meter__r.MeterSettlementType__c, Meter__r.Meter_Type__c, Meter__r.MeterReadType__c, Meter__r.Status__c
                                         FROM Request_Per_Meter__c 
                                         WHERE Request__c IN: caseIdToCaseMap.keySet()
                                         AND Status__c != 'Removed/Replaced'
                                         AND Indication_Of_Meter_Replacement__c = false
                                         AND (Meter_Type_from_meter__c IN: meterTypeFromMeterRelevantSet
                                         OR MeterSettlementType__c = '195'
                                         OR MeterSettlementTypeFromMeter__c = '195')]){
            if (!caseIdToRPMListMap.containsKey(rpm.Request__c)){
                caseIdToRPMListMap.put(rpm.Request__c, new List<Request_Per_Meter__c>());
            }
            caseIdToRPMListMap.get(rpm.Request__c).add(rpm);
        }

        System.debug('###caseIdToRPMListMap==> ' + caseIdToRPMListMap);
        if (!caseIdToCaseMap.isEmpty()) {
            for (Case cs : caseIdToCaseMap.values()) {
                if (caseIdToRPMListMap.containsKey(cs.Id)) {
                    for (Request_Per_Meter__c rpm : caseIdToRPMListMap?.get(cs.Id)) {
                        if (basicMeterOnOff == 'On') {
                            System.debug('###cs==> ' + cs.StatusReason__c + ' rpm==> ' + rpm.Meter__r.Meter_Type__c + ' rpm.Name==> ' + rpm.Name);
                            if (cs.StatusReason__c == 'Awaiting Read Type from IEC' && rpm.Meter__r.MeterReadType__c != null) {
                                System.debug('###rpmIf_On_1==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At Least One Meter is being Set Up in IEC Systems' && rpm.Meter__r.Meter_Type__c != 'Error') {
                                System.debug('###rpmIf_On_2==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At Least 1 Meter Without Continuous Registration Capabilities' && !(rpm.Meter__r.Meter_Type__c == 'Main' && ((rpm.Meter__r.Continuous_Registration__c != 'Valid' &&
                            rpm.Meter__r.MeterReadType__c == '1') || (rpm.Meter__r.MeterReadType__c == '2' && cs.Supplier_in_Settlement__r.Settlement__c != System.Label.New_Settlement_ID)))) {
                                System.debug('###rpmIf_On_2==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'Basic Meter for Private Customer' && !(((rpm.Meter__r.Meter_Type__c == 'Main' && rpm.Meter__r.MeterReadType__c == '2' && rpm.Meter__r.Private__c == false) || 
                            (rpm.Meter__r.MeterReadType__c == '3')))) {
                                System.debug('###rpmIf_On_3==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At least 1 Meter is Not Exist' && !(rpm.Meter__r.MeterReadType__c == '1' && rpm.Meter__r.Meter_Type__c == 'Main' && rpm.Meter__r.Status__c != 'Valid' && 
                            rpm.Meter__r.Status__c != 'Not Valid')) {
                                System.debug('###rpmIf_On_4==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'Least one of meters an incompatibility was found in type of meter assembly' && !(rpm.MeterSettlementType__c != rpm.MeterSettlementTypeFromMeter__c && 
                            (rpm.MeterSettlementType__c == '195' || rpm.MeterSettlementTypeFromMeter__c == '195') && cs.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID)) {
                                System.debug('###rpmIf_On_5==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                        }else if (basicMeterOnOff == 'Off') {
                            if (cs.StatusReason__c == 'At Least One Meter is being Set Up in IEC Systems' && rpm.Meter__r.Meter_Type__c != 'Error') {
                                System.debug('###rpmIf_Off_1==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At Least 1 Meter Without Continuous Registration Capabilities' && !(rpm.Meter__r.Continuous_Registration__c != 'Valid' && ((rpm.Meter__r.Meter_Type__c == 'Main') || 
                            (rpm.MeterSettlementType__c == '195' && rpm.MeterSettlementTypeFromMeter__c == '195' && cs.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID)))) {
                                System.debug('###rpmIf_Off_2==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At least 1 Meter is Not Exist' && !(rpm.Meter__r.Status__c != 'Valid' && rpm.Meter__r.Status__c != 'Not Valid' && ((rpm.Meter__r.Meter_Type__c == 'Main') || 
                            (rpm.MeterSettlementType__c == '195' && rpm.MeterSettlementTypeFromMeter__c == '195' && cs.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID)))) {
                                System.debug('###rpmIf_Off_3==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'At least 1 Meter Doesnt Have Remote Reading Capabilities Due To Technical Issues' && !(rpm.Meter__r.Status__c == 'Not Valid- Remote Reading Removed' && ((rpm.Meter__r.Meter_Type__c == 'Main') || 
                            (rpm.MeterSettlementType__c == '195' && rpm.MeterSettlementTypeFromMeter__c == '195' && cs.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID)))) {
                                System.debug('###rpmIf_Off_4==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                            if (cs.StatusReason__c == 'Least one of meters an incompatibility was found in type of meter assembly' && !(rpm.MeterSettlementType__c != rpm.MeterSettlementTypeFromMeter__c && (rpm.MeterSettlementTypeFromMeter__c == '195' || 
                            rpm.MeterSettlementType__c =='195') && cs.Supplier_in_Settlement__r.Settlement__c == System.Label.New_Settlement_ID)) {
                                System.debug('###rpmIf_Off_5==> ' + rpm.Name + ' case==> ' + rpm.Request__r.Comments__c);
                                caseToUpdateList.add(cs);
                                break;
                            }
                        }
                    }
                }
            }
            System.debug('###caseToUpdateList==> ' + caseToUpdateList);
            if (!caseToUpdateList.isEmpty()) {
                Utils_Global_Functions.requestsUpdateForFlowToCodeUtils(caseToUpdateList, 'ReevaluateReqPerMeterInReview_Queue');
            }
        }
    }
}