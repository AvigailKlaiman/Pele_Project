@isTest
public with sharing class DynamicGetRecordInFlowTest {
    @TestSetup
    static void makeData(){
        Account acc = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acc.ID_BN__c = '515654785';
        insert acc;
    }

    @isTest 
    public static void testGetRecordId(){
        String name = 'TestAcc Test';
        List<DynamicGetRecordInFlow.FlowOutputs> responseLst = new List<DynamicGetRecordInFlow.FlowOutputs>();
        List<DynamicGetRecordInFlow.FlowInputs> requestLst = new List<DynamicGetRecordInFlow.FlowInputs>();
        DynamicGetRecordInFlow.FlowInputs request = new DynamicGetRecordInFlow.FlowInputs();
        request.objectName = 'Account';
        request.whereClous = 'Name=\''+name+'\'';
        requestLst.add(request);
        Test.StartTest();
        responseLst = DynamicGetRecordInFlow.getRecordId(requestLst);
        Test.StopTest();
    }

    @isTest 
    public static void testGetRecordId2(){
        String name = 'TestAcc Test';
        List<DynamicGetRecordInFlow.FlowOutputs> responseLst = new List<DynamicGetRecordInFlow.FlowOutputs>();
        List<DynamicGetRecordInFlow.FlowInputs> requestLst = new List<DynamicGetRecordInFlow.FlowInputs>();
        DynamicGetRecordInFlow.FlowInputs request = new DynamicGetRecordInFlow.FlowInputs();
        request.objectName = 'Account';
        requestLst.add(request);
        Test.StartTest();
        responseLst = DynamicGetRecordInFlow.getRecordId(requestLst);
        Test.StopTest();
    }
    
}