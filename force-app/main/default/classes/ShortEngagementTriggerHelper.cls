/*
Task: R-02825
Last Modified By: Avigail Klaiman
Last Modified Date: 13/07/2025
Created By: Avigail
*/
public with sharing class ShortEngagementTriggerHelper {
    public static void ownerAssociation(List<Short_Engagement__c> newShortEngagementList, Map<Id, Short_Engagement__c> oldShortEngagementMap) {
        List<Short_Engagement__c> filteredEngagements = new List<Short_Engagement__c>();
        System.debug('newShortEngagementList'+newShortEngagementList);
        System.debug('oldShortEngagementMap'+oldShortEngagementMap);
        for (Short_Engagement__c newEng : newShortEngagementList) {
            if ((oldShortEngagementMap != null && newEng.Supplier__c != oldShortEngagementMap.get(newEng.Id).Supplier__c) || oldShortEngagementMap == null) {
                filteredEngagements.add(newEng);
                
            }
        }
        if (!filteredEngagements.isEmpty()) {
            Map<String, String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(filteredEngagements);
            System.debug('Map: ' + supplierQueueIDMap);
            for (Short_Engagement__c se : filteredEngagements) {
                System.debug('se: ' + supplierQueueIDMap.get(se.Supplier__c));
                if (supplierQueueIDMap.get(se.Supplier__c) == null) {
                    se.OwnerId = Label.PELE_Automation_ID;
                } else {
                    se.OwnerId = supplierQueueIDMap.get(se.Supplier__c);
                }
            }
        }
    }

}