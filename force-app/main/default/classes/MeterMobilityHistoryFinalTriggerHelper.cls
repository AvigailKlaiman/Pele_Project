/*
Task: R-0164
Last Modified By: Avigail Klaiman
Last Modified Date: 27/07/2025
Created By: Avigail
*/
public with sharing class MeterMobilityHistoryFinalTriggerHelper {
    public static void ownerAssociation(List<Meter_Mobility_History_Final__c> newMeterMobilityHistoryFinalList, Map<Id,Meter_Mobility_History_Final__c> oldMeterMobilityHistoryFinalMap) {
        List<Meter_Mobility_History_Final__c> filteredMHistory = new List<Meter_Mobility_History_Final__c>();
        System.debug('newMeterMobilityHistoryFinalList'+newMeterMobilityHistoryFinalList);
        System.debug('oldMeterMobilityHistoryFinalMap'+oldMeterMobilityHistoryFinalMap);
        for (Meter_Mobility_History_Final__c newMHistory : newMeterMobilityHistoryFinalList) {
            if ((oldMeterMobilityHistoryFinalMap != null && newMHistory.Supplier__c != oldMeterMobilityHistoryFinalMap.get(newMHistory.Id).Supplier__c) || oldMeterMobilityHistoryFinalMap == null) {
                filteredMHistory.add(newMHistory);
                
            }
        }
        if (!filteredMHistory.isEmpty()) {
            Map<String, String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(filteredMHistory);
            System.debug('Map: ' + supplierQueueIDMap);
            for (Meter_Mobility_History_Final__c MHistory : filteredMHistory) {
                System.debug('MHistory: ' + supplierQueueIDMap.get(MHistory.Supplier__c));
                if (supplierQueueIDMap.get(MHistory.Supplier__c) == null) {
                    MHistory.OwnerId = Label.PELE_Automation_ID;
                } else {
                    MHistory.OwnerId = supplierQueueIDMap.get(MHistory.Supplier__c);
                }
            }
        }
    }
}