/*
Task: R-02825
Last Modified By: Avigail Klaiman
Last Modified Date: 13/07/2025
Created By: Avigail Klaiman
*/
public with sharing class ShortEngagementTriggerHandler extends TriggerHandler {
    private List<Short_Engagement__c> newShortEngagementList;
    private List<Short_Engagement__c> oldShortEngagementList;
    private Map<Id, Short_Engagement__c> newShortEngagementMap;
    private Map<Id, Short_Engagement__c> oldShortEngagementMap;

    public ShortEngagementTriggerHandler() {
        newShortEngagementList = (List<Short_Engagement__c>) Trigger.new;
        oldShortEngagementList = (List<Short_Engagement__c>) Trigger.old;
        newShortEngagementMap = (Map<Id, Short_Engagement__c>) Trigger.newMap;
        oldShortEngagementMap = (Map<Id, Short_Engagement__c>) Trigger.oldMap;
    }

    protected override void beforeInsert() {
        ShortEngagementTriggerHelper.ownerAssociation(newShortEngagementList,null);
    }
    protected override void beforeUpdate() {
    ShortEngagementTriggerHelper.ownerAssociation(newShortEngagementList,oldShortEngagementMap);
        
    }
    }