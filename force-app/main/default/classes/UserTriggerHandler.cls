public with sharing class UserTriggerHandler extends TriggerHandler {

    private List<User> newUserList;
    private List<User> oldUserList;
    private Map<Id, User> newUserMap;
    private Map<Id, User> oldUserMap;

    public UserTriggerHandler() {
        newUserList = (List<User>) Trigger.new;
        oldUserList = (List<User>) Trigger.old;
        newUserMap = (Map<Id, User>) Trigger.newMap;
        oldUserMap = (Map<Id, User>) Trigger.oldMap;
    }
    
    protected override void afterInsert() {
        UserTriggerHelper.updateUsersContactOnInsert(newUserList);
    }

   protected override void afterUpdate() {
       UserTriggerHelper.updateUsersContactOnUpdate(oldUserMap, newUserMap);
   }
}