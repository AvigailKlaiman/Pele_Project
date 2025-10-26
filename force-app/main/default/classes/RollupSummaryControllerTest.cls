@isTest
public with sharing class RollupSummaryControllerTest {
    @TestSetup
    static void makeData(){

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

    @isTest
    private static void testRollUpController(){
        List<Roll_Up_Summary_Settings__c> rollup = [SELECT Id,Name, Active__c, OperationType__c, SourceObject__c, SourceField__c, TargetObject__c,TargetField__c,TargetObjectRelationField__c,FilterCriteria__c
          FROM Roll_Up_Summary_Settings__c];
            System.debug('****rollup in test => '+rollup);
          Test.startTest();
          RollUpSummaryControler.deleteRecord(rollup[0].Id);
          RollUpSummaryControler.getAllObjects();
          RollUpSummaryControler.getDatatableRow();
          RollUpSummaryControler.getfieldsName('Contract__c', 'SUM', true);
          RollUpSummaryControler.getChildReferenceObject('Supplier_in_Settlement__c');
          RollUpSummaryControler.getrelationFieldsName('Contract__c');
          RollUpSummaryControler.saveToDB('Contract__c-Supplier_License__c', 'Supplier_in_Settlement__c', 'Total_KVA__c', 'Total_Other_Limit_In_Use__c', 'SUM', 'Private__c=FALSE');
          RollUpSummaryControler.isActivateRecord(true, rollup[0].Id);
          Test.stopTest();
    }
}