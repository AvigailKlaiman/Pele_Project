/*
Task: R-02825
Last Modified By: Avigail Klaiman
Last Modified Date: 13/07/2025
Created By: Avigail Klaiman
*/
trigger ShortEngagementTrigger on Short_Engagement__c (before insert,before update) {
   TriggerSetting triggerObj = TriggerSetting.getInstance();
   if(TriggerSetting.isTriggerActive('ShortEngagement')){
       new ShortEngagementTriggerHandler().run();
   }
}