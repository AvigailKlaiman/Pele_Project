public with sharing class UserTriggerHelper {

    private static Id profileId = [SELECT Id FROM Profile WHERE Name = 'Custom Community User' LIMIT 1].Id;

    public static void updateUsersContactOnInsert(List<User> userList){
        System.debug('@@@ USER TRIGGER AFTER INSERT');
        Set<Id> contactIdSet = new Set<Id>();

        for(User newUser : userList){
            if(newUser.IsPortalEnabled && newUser.ProfileId == profileId){
                contactIdSet.add(newUser.ContactId);
            }
        }
        updateContactOnInsert(contactIdSet);
    }

    @future
    public static void updateContactOnInsert(Set<Id> contactIdSet){
        List<Contact> contactToUpdateList = new List<Contact>();

        for(Contact cnt : [SELECT Id, Portal_User__c FROM Contact WHERE Id IN: contactIdSet]){
            cnt.Portal_User__c  = true;
            contactToUpdateList.add(cnt);
        }
        System.debug('contactToUpdateList1 ' + contactToUpdateList);
        TriggerHandler.bypass('ContactTriggerHandler');
        update contactToUpdateList;
        TriggerHandler.clearBypass('ContactTriggerHandler');

    }

    public static void updateUsersContactOnUpdate(Map<Id, User> oldMap, Map<Id, User> newMap){
        System.debug('@@@ USER TRIGGER AFTER UPDATE');
        Set<Id> contactIdSet = new Set<Id>();
        List<Contact> contactToUpdateList = new List<Contact>();
        Map<Id, Boolean> contactIdToIsUserActiveMap = new Map<Id, Boolean>();

        System.debug('profileId ' + profileId);
        for(User newUser : newMap.values()){
            if(newUser.IsActive != oldMap.get(newUser.Id).IsActive && newUser.ProfileId == profileId){
                contactIdSet.add(newUser.ContactId);
                contactIdToIsUserActiveMap.put(newUser.ContactId, newUser.IsActive);
            }
        }
        System.debug('contactIdSet ' + contactIdSet);
        System.debug('contactIdToIsUserActiveMap ' + contactIdToIsUserActiveMap);
        updateContactOnUpdate(contactIdSet, contactIdToIsUserActiveMap);
    }

    @future
    public static void updateContactOnUpdate(Set<Id> contactIdSet, Map<Id, Boolean> contactIdToIsUserActiveMap){
        List<Contact> contactToUpdateList = new List<Contact>();

        for(Contact cnt : [SELECT Id, Portal_User__c FROM Contact WHERE Id IN: contactIdSet]){
            cnt.Portal_User__c = contactIdToIsUserActiveMap.get(cnt.Id);
            contactToUpdateList.add(cnt);
        }
        System.debug('contactToUpdateList2 ' + contactToUpdateList);

        TriggerHandler.bypass('ContactTriggerHandler');
        update contactToUpdateList;
        TriggerHandler.clearBypass('ContactTriggerHandler');
//        update contactToUpdateList;
    }
}