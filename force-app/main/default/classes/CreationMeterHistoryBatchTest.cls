@isTest
public with sharing class CreationMeterHistoryBatchTest {
    @TestSetup
    static void setup(){
        Account acc1 = TestDataFactory.createAccount('Supplier', 'acc1test1', 'Test');
        acc1.ID_BN__c = 'S123456789';
        Account acc2 = TestDataFactory.createAccount('Supplier', 'acc2test2', 'Test');
        acc2.ID_BN__c = 'S123456788';
        insert new Account[] {acc1, acc2};
            
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }

    @isTest
    static void makeEdditionalDataForSetup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name = 'acc1test1 Test'];

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id,settl.Id, 'DORADS');
        //Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2',acc2.Id,settl.Id,'IECIL');
        insert new List<Supplier_in_Settlement__c>{supp1};

        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        customerContract.Private__c = true;
        customerContract.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        customerContract.Supplier_License__c = supp1.Id;
        insert new List<Contract__c>{customerContract};

        Meter__c meter1 = new Meter__c();
        meter1.Name = 'testMeter1';
        meter1.Meter_Type__c = 'Main';
        meter1.KVA__c = 10;
        meter1.Customer_Contract__c = customerContract.Id;
        meter1.Meter_Code__c = '1234';
        meter1.ShortNumber__c = '12345678';
        meter1.MultiplyingFactor__c = 1;
        meter1.Voltage__c = 'High';
        meter1.Supplier_in_Settlement__c = supp1.Id;
        meter1.FlagForCreationOfHistory__c = Datetime.now();
        insert meter1;
    }

    @isTest 
    static void createMeterHistoryBatchTest(){
        makeEdditionalDataForSetup();
        Meter__c meter = [SELECT Id, FlagForCreationOfHistory__c, FutureMobilityDate__c FROM Meter__c WHERE Name = 'testMeter1'];
        meter.FutureMobilityDate__c = null;
         
        Test.startTest();
        update meter;
        CreationMeterHistoryBatch creationMeterHistory = new CreationMeterHistoryBatch();
        String jobId = System.schedule('Reject Cases Without Meters Batch TEST', '0 10 15 * * ?', creationMeterHistory);
        Id batchJobId = Database.executeBatch(new CreationMeterHistoryBatch());
        Test.stopTest();

        Meter__c meterForAssert = [SELECT Id, FlagForCreationOfHistory__c, FutureMobilityDate__c FROM Meter__c WHERE Name = 'testMeter1'];
        System.assertEquals(null, meterForAssert.FlagForCreationOfHistory__c);
    }
}