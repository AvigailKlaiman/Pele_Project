@isTest
public class MarkBasicMetersToSmart_BatchTest {

    @TestSetup
    static void setup(){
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
        meter1.LastMeterReadTypeForMobilityCD__c =Date.newInstance(2022, 12, 4);
        insert new List<Meter__c>{meter1};

    }

    @isTest
    public static void markBasicMetersToSmartTest() {
        
        Business_Days_Calculation__c businessDaysCalc = new Business_Days_Calculation__c();
        businessDaysCalc.My_Developer_Name__c = 'TestDevName';
        businessDaysCalc.Start_Date_End_Month_Basic_Checks__c = Date.today();
        businessDaysCalc.First_Day_of_Next_Month__c = Date.today().addDays(1);
        insert businessDaysCalc;

        Test.startTest();
        String jobId = System.schedule('Mark Basic Meters To Smart Batch_TEST', '0 10 15 * * ?', new MarkBasicMetersToSmart_Batch());
        Id batchJobId = Database.executeBatch(new MarkBasicMetersToSmart_Batch());
        Test.stopTest();
        
        List<Business_Days_Calculation__c> BusinessDaysCalcForAssertList = [SELECT Id, First_Day_of_Next_Month__c FROM Business_Days_Calculation__c WHERE My_Developer_Name__c = 'TestDevName' LIMIT 1];
        List<Meter__c> metersForAssertList = [SELECT Id, LastMeterReadTypeForMobility__c, LastMeterReadTypeForMobilityCD__c FROM Meter__c WHERE Name = 'meter1' LIMIT 1];
        List<Contract__c> contractsForAssertList = [SELECT Id, ContainsSmartMeters__c FROM Contract__c WHERE Name = 'contr1' LIMIT 1];
        
        System.assertEquals('1', metersForAssertList[0].LastMeterReadTypeForMobility__c);
        System.assertEquals(BusinessDaysCalcForAssertList[0].First_Day_of_Next_Month__c, metersForAssertList[0].LastMeterReadTypeForMobilityCD__c);
        System.assertEquals(true, contractsForAssertList[0].ContainsSmartMeters__c);
    }
    
    @isTest
    public static void markBasicMetersToSmartNegativeTest() {
        
        Business_Days_Calculation__c businessDaysCalc = new Business_Days_Calculation__c();
        businessDaysCalc.My_Developer_Name__c = 'TestDevName';
        businessDaysCalc.Start_Date_End_Month_Basic_Checks__c = Date.today();
        businessDaysCalc.First_Day_of_Next_Month__c = Date.today();
        insert businessDaysCalc;
        
        Test.startTest();
        Id batchJobId = Database.executeBatch(new MarkBasicMetersToSmart_Batch());
        Test.stopTest();
        
        List<Meter__c> metersForAssertList = [SELECT Id, LastMeterReadTypeForMobility__c, LastMeterReadTypeForMobilityCD__c FROM Meter__c WHERE Name = 'meter1' LIMIT 1];
        
        System.assertEquals('2', metersForAssertList[0].LastMeterReadTypeForMobility__c);
    }
}