/*
    * @author         Yulia Liberman   <yliberman@deloitte.co.il>  
    * @version        1.0
    * @created        15-12-2020
    * @description    Manage an activation of triggers by meta data Trigger_Setting__mdt
    * ──────────────────────────────────────────────────────────────────────────────────────────────────
    * @changes
    * vX.X            mail@mail.com
    * YYYY-MM-DD      Explanation of the change.  Multiple lines can be used to explain the change, but
    *                 each line should be indented till left aligned with the previous description text.
    * ─────────────────────────────────────────────────────────────────────────────────────────────────┘
*/

public class TriggerSetting {

    private static TriggerSetting instance = null;
    private List<Trigger_Setting__mdt> getTriggerDetails;
    private static Map<String, Boolean> triggerNameMap {get; private set;}  

    private TriggerSetting(){
        getTriggerDetails = new List<Trigger_Setting__mdt>([SELECT Id, TriggerName__c, IsActive__c FROM Trigger_Setting__mdt]);
        triggerNameMap = new Map<String, Boolean>();
        for(Trigger_Setting__mdt triggerDetails :getTriggerDetails){
            triggerNameMap.put(triggerDetails.TriggerName__c, triggerDetails.IsActive__c);
        }
    }

    public static Boolean isTriggerActive(String triggerName){
        System.debug('TriggerSetting.isTriggerActive...');
        return (triggerNameMap.get(triggerName) == null || (!(triggerNameMap.get(triggerName) == null)
        && triggerNameMap.get(triggerName)));
    }

    public static TriggerSetting getInstance(){
        if(instance == null) instance = new TriggerSetting();
        return instance;
    }
}