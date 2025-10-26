public with sharing class DeactivatePortalUserTriggerHelper {

    public static void DeactivatePortalUser(List<DeactivatePortalUser__e> newDeactivatePortalUserList){
        System.debug('###DeactivatePortalUserTriggerHelper###');
        List<User> usersToUpdate = new List<User>();
        for (DeactivatePortalUser__e event : newDeactivatePortalUserList) {
            User userToUpdate = new User();
            userToUpdate.Id = event.UserId__c;
            userToUpdate.IsActive = event.isActivate__c ? true : false;
            //userToUpdate.IsPortalEnabled = event.isActivate__c ? true : false;
            usersToUpdate.add(userToUpdate);
        }

        if(usersToUpdate.size() > 0){
            Utils_Global_Functions.dmlOnObjectList(usersToUpdate, 'User', 'update');
        }
    }
}