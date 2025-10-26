public with sharing class AccountTriggerHandler extends TriggerHandler {
    /*
    * @date:        25/12/2020
    * @author:      Yulia Liberman
    * @description: Account Trigger Handler
    */
    private List<Account> newAccountList;
    private List<Account> oldAccountList;
    private Map<Id, Account> newAccountMap;
    private Map<Id, Account> oldAccountMap;

    public AccountTriggerHandler() {
        newAccountList = (List<Account>) Trigger.new;
        oldAccountList = (List<Account>) Trigger.old;
        newAccountMap = (Map<Id, Account>) Trigger.newMap;
        oldAccountMap = (Map<Id, Account>) Trigger.oldMap;
    }

    protected override void afterInsert() {
        System.debug('###AccountTriggerHandler afterInsert ###');
        AccountTriggerHelper.MakeAccountAsPartner(newAccountList);

    }

    protected override void beforeUpdate(){
        AccountTriggerHelper.createQueue(newAccountList,oldAccountMap);
    }

}