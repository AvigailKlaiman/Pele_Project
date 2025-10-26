@isTest
public with sharing class RollUpSummaryTest {
    @TestSetup
    static void makeData(){

        Supplier_in_Settlement__c[] detailParentRecords;
        Contract__c[] detailChildRecords;
        Meter__c[] detailRecords;
        Id recordTypeId =Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Supplier').getRecordTypeId();
        System.debug('****recordTypeId => '+recordTypeId);

        Account acc1 = new Account(Name='acc1 test1',RecordTypeId=recordTypeId,ID_BN__c='S123456789');//TestDataFactory.createAccount('System Administrator', 'acc1', 'test1');
        Account acc2 = new Account(Name='acc2 test2',RecordTypeId=recordTypeId,ID_BN__c='S123456788');//TestDataFactory.createAccount('System Administrator', 'acc2', 'test2');
        insert new Account[] {acc1, acc2};

        //Settlement__c recordTy = [SELECT RecordTypeId FROM Settlement__c LIMIT 1];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1',acc1.Id,settl.Id,'DORADS');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2',acc2.Id,settl.Id,'DORADD');
        detailParentRecords = new Supplier_in_Settlement__c[] {supp1, supp2};
        insert detailParentRecords;

        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910',supp1.Id);
        Contract__c contr2 = TestDataFactory.createCustomContract('12345678911',supp2.Id);
        detailChildRecords = new Contract__c[] {contr1, contr2};
        insert detailChildRecords;

        Meter__c mter1 = TestDataFactory.createMeter(contr1.Id,'19012136');
        Meter__c mter2 = TestDataFactory.createMeter(contr1.Id,'19012133');
        detailRecords = new Meter__c[] {mter1, mter2};
        insert detailRecords;

        Roll_Up_Summary_Settings__c rollup = new Roll_Up_Summary_Settings__c();
        rollup.Active__c = true;
        rollup.OperationType__c = 'SUM';
        rollup.SourceObject__c = 'Contract__c';
        rollup.SourceField__c = 'Total_KVA__c';
        rollup.TargetObject__c = 'Supplier_in_Settlement__c';
        rollup.TargetField__c = 'Total_Private_Limit_In_Use__c';
        rollup.TargetObjectRelationField__c = 'Supplier_License__c';
        rollup.FilterCriteria__c = 'Private__c=TRUE';
        insert rollup;
    }

    static testMethod void testRollUpSummary(){
        Test.startTest();
        //RollUpSummary.rollup(new Map<id, sObject>([SELECT Id, Total_KVA__c,Supplier_License__c FROM Contract__c]), null, false);
        RollUpSummary_Sched rusSched = new RollUpSummary_Sched();
        rusSched.execute(null);
        Test.stopTest();
    }
}