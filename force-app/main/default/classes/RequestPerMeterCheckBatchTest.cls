@isTest
public class RequestPerMeterCheckBatchTest {

    static void setup(){        
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        insert customerContract;

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter1';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = customerContract.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        insert meter;

        Case homeCase = TestDataFactory.createCase('In Process', Date.today());
        homeCase.Customer_Contract__c = customerContract.Id;
        homeCase.RecordTypeId = mobilityRecordTypeId;
        homeCase.StatusReason__c = 'After Approved Power of Attorney';
        homeCase.Consumer_Type__c = 'Home';
        insert homeCase;

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = homeCase.Id;
        reqPerMeter1.Status_Reason__c = 'After First Check in Shoval';

        Request_Per_Meter__c reqPerMeter2 = new Request_Per_Meter__c();
        reqPerMeter2.Name = '111222333445';
        reqPerMeter2.Meter__c = meter.Id;
        reqPerMeter2.Request__c = homeCase.Id;
        insert new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2};
    }
 
    @isTest
    public static void requestPerMeterCheckTest(){
        Test.setMock(WebServiceMock.class, new RequestPerMeterCheckMock());
        setup();
        
        Test.startTest();
        	RequestPerMeterCheckBatch btch = new RequestPerMeterCheckBatch();
            Id batchJobId = Database.executeBatch(btch); 
        Test.stopTest();   
    }
}