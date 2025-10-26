@isTest
public with sharing class MarkReplacedMetersAfterS3_Test {

    @TestSetup
    static void Setup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();

        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        contr1.Last_S3_Run__c = System.now();

        Contract__c contr2 = contr1.clone();
        contr2.Name = '12345678911';

        insert new List<Contract__c>{contr1, contr2};

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = contr1.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        meter.Status__c = 'Valid';
        meter.Last_S3_Run__c = System.today().addDays(-1);

        Meter__c meter1 = meter.clone();
        meter1.Name = 'testMeter1';
        meter1.Customer_Contract__c = contr1.Id;
        meter1.Last_S3_Run__c = System.today();

        Meter__c meter2 = meter.clone();
        meter2.Name = 'testMeter2';
        meter2.Customer_Contract__c = contr2.Id;
        meter2.Last_S3_Run__c = System.today().addDays(-2);
        insert new List<Meter__c>{meter, meter1, meter2};

        Case cs1 = TestDataFactory.createCase('In Process', System.Date.today());
        cs1.Customer_Contract__c = contr1.Id;
        cs1.StatusReason__c = '';
        cs1.RecordTypeId = mobilityRecordTypeId;
        insert cs1;

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = cs1.Id;
        reqPerMeter1.Status__c = 'In Process';
        insert reqPerMeter1;
    }
    
    @isTest
    public static void MarkReplacedMetersAfterS3Test() {
        
        Test.startTest();
        Id batchJobId = Database.executeBatch(new MarkReplacedMetersAfterS3_Batch());
        Test.stopTest();

        String syncError = System.Label.Meter_Sync_Error;
        Set<String> contractNamesSet = new Set<String>{'12345678910', '12345678911'};
        Set<String> meterNamesSet = new Set<String>{'testMeter', 'testMeter1', 'testMeter2'};
        Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();
        Map<String, Meter__c> meterNameToMeterMap = new Map<String, Meter__c>();

        for (Contract__c contr : [SELECT Id, Name, Sync_Error__c, Meters_Removed_Indication__c FROM Contract__c WHERE Name IN: contractNamesSet]){
            contractNameToContractMap.put(contr.Name, contr);
        }
        for (Meter__c meter : [SELECT Id, Name, Status__c FROM Meter__c WHERE Name IN: meterNamesSet]){
            meterNameToMeterMap.put(meter.Name, meter);
        }
        Assert.areEqual(syncError, contractNameToContractMap.get('12345678911').Sync_Error__c, 'Contract Sync_Error__c field wasn\'t updated.');
        Assert.areEqual('Removed/Replaced', meterNameToMeterMap.get('testMeter').Status__c, 'Meter status wasn\'t updated.');
    }
}