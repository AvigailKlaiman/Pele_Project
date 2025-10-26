/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-13-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public with sharing class SupplierApplicationTriggerHandler extends TriggerHandler{

    private List<Supplier_Application__c> newSupplierApplicationList;
    private List<Supplier_Application__c> oldSupplierApplicationList;
    private Map<Id, Supplier_Application__c> newSupplierApplicationMap;
    private Map<Id, Supplier_Application__c> oldSupplierApplicationMap;

    public SupplierApplicationTriggerHandler() {
        newSupplierApplicationList = (List<Supplier_Application__c>) Trigger.new;
        oldSupplierApplicationList = (List<Supplier_Application__c>) Trigger.old;
        newSupplierApplicationMap = (Map<Id, Supplier_Application__c>) Trigger.newMap;
        oldSupplierApplicationMap = (Map<Id, Supplier_Application__c>) Trigger.oldMap;
    }

    protected override void beforeInsert(){
      SupplierApplicationTriggerHelper.ownerAssociation(newSupplierApplicationList);
    }
    protected override void beforeUpdate(){
        SupplierApplicationTriggerHelper.changeStatus(newSupplierApplicationList, oldSupplierApplicationMap);
    }

}