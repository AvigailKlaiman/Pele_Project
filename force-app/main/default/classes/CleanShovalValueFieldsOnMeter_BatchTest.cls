@isTest
public with sharing class CleanShovalValueFieldsOnMeter_BatchTest {
 
    @TestSetup
    static void setup() {
        Account acc1 = TestDataFactory.createAccount('Supplier', 'acc1test1', 'Test');
        acc1.ID_BN__c = 'S123456789';
        Account acc2 = TestDataFactory.createAccount('Supplier', 'acc2test2', 'Test');
        acc2.ID_BN__c = 'S123456788';
        insert new Account[] {acc1, acc2};

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1',acc1.Id,settl.Id,'DORADS');
        insert new List<Supplier_in_Settlement__c>{supp1};

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'contr1';
        customerContract.Status__c = 'Active';
        customerContract.Private__c = true;
        customerContract.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        customerContract.Supplier_License__c = supp1.Id;
        insert new List<Contract__c>{customerContract};

        Meter__c meter1 = new Meter__c();
        meter1.Name = 'meter1';
        meter1.Meter_Type__c = 'Main';
        meter1.KVA__c = 10;
        meter1.Customer_Contract__c = customerContract.Id;
        meter1.Meter_Code__c = '1234';
        meter1.ShortNumber__c = '12345678';
        meter1.MultiplyingFactor__c = 1;
        meter1.Voltage__c = 'High';
        meter1.Supplier_in_Settlement__c = supp1.Id;
        meter1.Status__c = 'Valid';
        meter1.MeterReadType__c = '1';
        meter1.LastMeterReadTypeForMobility__c = '2';
        meter1.PredealFailurereason__c = 'testReason';
        meter1.PredealReadDate__c = Date.today();
        insert new List<Meter__c>{meter1};
    }
    
    @isTest
    public static void clearShovalValueFieldsOnMeterTest() {
        Business_Days_Calculation__c businessDaysCalc = new Business_Days_Calculation__c();
        businessDaysCalc.My_Developer_Name__c = 'TestDevName';
        businessDaysCalc.Start_Date_End_Month_Basic_Checks__c = Date.today();
        businessDaysCalc.First_Day_of_Next_Month__c = Date.today().addDays(-1);
        businessDaysCalc.Day_7_of_the_month__c = Date.today();
        insert businessDaysCalc;

        Test.startTest();
        CleanShovalValueFieldsOnMeter_Batch cleanShovalValSched = new CleanShovalValueFieldsOnMeter_Batch();
        String jobId = System.schedule('Clean Shoval Values Fields On Meter_Test', '0 10 15 * * ?', cleanShovalValSched);
        Id batchJobId = Database.executeBatch(new CleanShovalValueFieldsOnMeter_Batch());
        Test.stopTest();
        
        List<Meter__c> metersForAssertList = [SELECT Id, PredealReadDate__c, PredealFailurereason__c FROM Meter__c WHERE Name = 'meter1' LIMIT 1];
        
        System.assertEquals(null, metersForAssertList[0].PredealReadDate__c);
        System.assertEquals(null, metersForAssertList[0].PredealFailurereason__c);
    }
    
    @isTest
    public static void clearShovalValueFieldsOnMeterPreventRunningTest() {
        Business_Days_Calculation__c businessDaysCalc = new Business_Days_Calculation__c();
        businessDaysCalc.My_Developer_Name__c = 'TestDevName';
        businessDaysCalc.Start_Date_End_Month_Basic_Checks__c = Date.today();
        businessDaysCalc.First_Day_of_Next_Month__c = Date.today().addDays(-1);
        businessDaysCalc.Day_7_of_the_month__c = Date.today().addDays(+1);
        insert businessDaysCalc;

        Test.startTest();
        Id batchJobId = Database.executeBatch(new CleanShovalValueFieldsOnMeter_Batch());
        Test.stopTest();
        
        List<Meter__c> metersForAssertList = [SELECT Id, PredealReadDate__c, PredealFailurereason__c FROM Meter__c WHERE Name = 'meter1' LIMIT 1];
        
        System.assertEquals(Date.today(), metersForAssertList[0].PredealReadDate__c);
        System.assertEquals('testReason', metersForAssertList[0].PredealFailurereason__c);
    }
}