@isTest
public with sharing class MeterTriggerTest {

    @TestSetup
    static void setup(){
        Account acc1 = TestDataFactory.createAccount('Supplier', 'acc1test1', 'Test');
        acc1.ID_BN__c = 'S123456789';
        acc1.CreateQueue__c = true;
        Account acc2 = TestDataFactory.createAccount('Supplier', 'acc2test2', 'Test');
        acc2.ID_BN__c = 'S123456788';
        acc2.CreateQueue__c = true;
        insert new Account[] {acc1, acc2};
            
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='acc1test1 Test'];
        Account acc2 = [SELECT Id, Name FROM Account WHERE Name='acc2test2 Test'];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1',acc1.Id,settl.Id,'DORADS');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2',acc2.Id,settl.Id,'IECIL');
        insert new List<Supplier_in_Settlement__c>{supp1, supp2};
        
        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        customerContract.Private__c = true;
        customerContract.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        customerContract.Supplier_License__c = supp1.Id;

        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Test12345';
        customerContract2.Status__c = 'Active';
        customerContract2.Private__c = true;
        customerContract2.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        
        Contract__c customerContractMeterChange = customerContract2.clone();
        customerContractMeterChange.Supplier_License__c = supp1.Id;
        insert new List<Contract__c>{customerContract, customerContract2, customerContractMeterChange};
       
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
        meter1.HistoricalDistributor__c = supp1.Id;
        meter1.Meter_Removal_Date__c = Date.today() + 1;
           
        Meter__c meter2 = new Meter__c();
        meter2.Name = 'testMeter2';
        meter2.Meter_Type__c = 'Main';
        meter2.KVA__c = 10;
        meter2.Customer_Contract__c = customerContract.Id; 
        meter2.Meter_Code__c = '1234';
        meter2.ShortNumber__c = '12345678';
        meter2.MultiplyingFactor__c = 1;
        meter2.Voltage__c = 'High';
        meter2.Supplier_in_Settlement__c = supp1.Id;
        meter2.LastMeterReadTypeForMobility__c = '2';
        
        Meter__c meter3 = meter1.clone();
        meter3.Name = 'testMeter3';
        meter3.Old_Meter_Long_Number_Pele__c = null;
        meter3.Supplier_in_Settlement__c = supp2.Id;
        meter3.HistoricalDistributor__c = supp1.Id;
        meter3.Meter_Removal_Date__c = System.today();
        meter3.Meter_Installation_Date__c = System.today();
        System.debug('###meter3BeforeInsert==> ' + meter3);
        
        Meter__c meter4 = meter3.clone();
        meter4.Name = 'testMeter4';
        meter4.Meter_Removal_Date__c = Date.today();
        meter4.Meter_Installation_Date__c = Date.today();
        meter4.HistoricalDistributor__c = null;
        // System.debug('###meter3BeforeInsert==> ' + meter4);
        
        Meter__c removedMeter = meter1.clone();
        removedMeter.Name = 'removedMeter';
        removedMeter.Meter_Removal_Date__c = Date.today();
        removedMeter.Supplier_in_Settlement__c = null;
        removedMeter.HistoricalDistributor__c = null;

        Meter__c removedMeter2 = meter1.clone();
        removedMeter2.Name = 'removedMetr2';
        removedMeter2.Status__c = 'Removed/Replaced';
        removedMeter2.Removal_Date__c = meter4.Meter_Removal_Date__c;
        removedMeter2.Supplier_in_Settlement__c = supp1.Id;
        removedMeter2.Customer_Contract__c = customerContractMeterChange.Id;

        Meter__c approvedMobilMeter = new Meter__c();
        approvedMobilMeter.Name = 'approvedMobilMeter';
        approvedMobilMeter.Meter_Type__c = 'Main';
        approvedMobilMeter.KVA__c = 10;
        approvedMobilMeter.Customer_Contract__c = customerContract.Id; 
        approvedMobilMeter.Meter_Code__c = '1234';
        approvedMobilMeter.ShortNumber__c = '12345678';
        approvedMobilMeter.MultiplyingFactor__c = 1;
        approvedMobilMeter.Voltage__c = 'High';
        
        Meter__c approvedMobilMeter2 = approvedMobilMeter.clone();
        approvedMobilMeter2.Name = 'approvedMobilMeter2';
        approvedMobilMeter2.Meter_Code__c = '5673';
        approvedMobilMeter2.ShortNumber__c = '12345693';
        approvedMobilMeter2.FutureMobilityDate__c = Date.today().addDays(+1);

        insert new Meter__c[] {meter1, meter2, meter3, meter4, removedMeter, removedMeter2, approvedMobilMeter, approvedMobilMeter2};
        System.debug('###meter3AfterInsert==> ' + [SELECT Id, KVA__c, Supplier_in_Settlement__r.Name FROM Meter__c WHERE Name = 'testMeter3']);
        System.debug('###meterRemovedMeterAfterInsert==> ' + [SELECT Id, Name, Removal_Date__c FROM Meter__c WHERE Name = 'removedMeter']);
    }
    
    @isTest
    static void ownerAssociationWithQueueIdTest() {
        makeEdditionalDataForSetup();
        System.debug('AFTER_makeEdditionalDataForSetup==> ');
        Supplier_in_Settlement__c supp = [SELECT Id, Supplier__c, Supplier__r.Id, Supplier__r.SupplierQueueId__c FROM Supplier_in_Settlement__c WHERE Name = 'testSupp1'];
        Supplier_in_Settlement__c suppIEC = [SELECT Id, Supplier__c, Supplier__r.SupplierQueueId__c FROM Supplier_in_Settlement__c WHERE Name = 'testSupp2'];
        Meter__c meter = [SELECT Id, KVA__c, Supplier_in_Settlement__c FROM Meter__c WHERE Name = 'testMeter2'];
        Meter__c meterIEC = [SELECT Id, KVA__c, Supplier_in_Settlement__c,HistoricalDistributor__c FROM Meter__c WHERE Name = 'testMeter3'];
        meterIEC.HistoricalDistributor__c = null;
        meterIEC.Supplier_in_Settlement__c = suppIEC.Id;
        meterIEC.KVA__c = 3;
        meter.KVA__c = 4;
        
        Test.startTest();
        update meter;
        update meterIEC;
        Test.stopTest();
        
       /* Meter_Historical_Tracking__c MHT=[SELECT Id,OwnerId,KVA__c FROM Meter_Historical_Tracking__c WHERE 	Meter__r.Name = 'testMeter2' AND KVA__c = 4];
        System.debug('MHT==> ' + MHT);
       	Meter_Historical_Tracking__c MHTIEC=[SELECT Id,OwnerId,KVA__c FROM Meter_Historical_Tracking__c WHERE Meter__r.Name = 'testMeter3' AND Valid_Until__c = null];
        System.debug('MHTIEC==> ' + MHTIEC);
        System.assertEquals(Label.PELE_Automation_ID, MHTIEC.OwnerId, 'OwnerId should be set to PELE_Automation_ID');
        System.assertEquals(supp.Supplier__r.SupplierQueueId__c, MHT.OwnerId, 'OwnerId should be set to the supplier');*/
    }

    @isTest
    static void updateMeterTest(){
        makeEdditionalDataForSetup();
        Supplier_in_Settlement__c suppInSett = [SELECT Id FROM Supplier_in_Settlement__c  WHERE Name = 'testSupp2' LIMIT 1];
        Meter__c meter = [SELECT Id, KVA__c, Supplier_in_Settlement__c FROM Meter__c WHERE Name = 'testMeter2' LIMIT 1];
        meter.KVA__c = 5;
        meter.Supplier_in_Settlement__c = suppInSett.Id;
        Test.startTest();
            update meter;
        Test.stopTest();
        List<Meter_Historical_Tracking__c> histList = [SELECT Id, Historical_Tracking_Numerator__c 
                                                       FROM Meter_Historical_Tracking__c
                                                       WHERE Meter__c =: meter.Id];
   //     System.assert(histList.size() == 2);
    }

    @isTest
    static void updateApprovedMobilityTest(){
        makeEdditionalDataForSetup();
        Meter__c meter = [SELECT Id, KVA__c, FutureSupplierIDBN__c, FutureMobilityDate__c FROM Meter__c WHERE Name = 'approvedMobilMeter' LIMIT 1];
        meter.FutureMobilityDate__c = Date.newInstance(2030, 12, 9);
        meter.FutureSupplierIDBN__c = 'S1234567';
        Test.startTest();
        update meter;
        Test.stopTest();
    }
    
	@isTest
    static void updateApprovedMobility2Test(){
        makeEdditionalDataForSetup();
        Meter__c meter = [SELECT Id, Meter_Last_Mobility_Date__c, Supplier_in_Settlement__c, FutureSupplierIDBN__c, FutureMobilityDate__c FROM Meter__c WHERE Name = 'approvedMobilMeter2' LIMIT 1];
        
        System.debug('TestMeter_before==> ' + meter);
        meter.FutureMobilityDate__c = null;
       
        Test.startTest();
        update meter;
        Test.stopTest();
        
        Meter__c meterforAssert = [SELECT Id, Meter_Last_Mobility_Date__c, Supplier_in_Settlement__c, FutureSupplierIDBN__c, FutureMobilityDate__c FROM Meter__c WHERE Name = 'approvedMobilMeter2' LIMIT 1];
        System.debug('TestMeter_after==> ' + meterforAssert);
    }

    @isTest 
    static void updateMeterCustomerTest(){
        makeEdditionalDataForSetup();
        Contract__c customerContract = [SELECT Id FROM Contract__c WHERE Name = 'Test12345' LIMIT 1];
        Meter__c meter = [SELECT Id, KVA__c, MeterReadType__c, Customer_Contract__c, Meter_Installation_Date__c, MultiplyingFactor__c FROM Meter__c WHERE Name = 'testMeter2' LIMIT 1];
        meter.Customer_Contract__c = customerContract.Id;
        meter.MultiplyingFactor__c = 25.00;
        meter.Meter_Installation_Date__c = System.now();
        meter.LastMeterReadTypeForMobilityCD__c = Date.today();
        meter.MeterReadType__c = '2';
        Test.startTest();
        update meter;
        Test.stopTest();
        
        Set<String> metersNameSet = new Set<String>{'testMeter2'};
        Map<String, Meter__c> metersNameToMeterMap = new Map<String, Meter__c>();

        for (Meter__c metersForAssert : [SELECT Id, Name, MeterReadType__c, Meter_Installation_Date__c, LastMeterReadTypeForMobility__c, LastMeterReadTypeForMobilityCD__c, Status__c FROM Meter__c WHERE Name IN: metersNameSet]) {
             metersNameToMeterMap.put(metersForAssert.Name, metersForAssert);
        }
        System.assertEquals(metersNameToMeterMap.get('testMeter2').Meter_Installation_Date__c.Date(), metersNameToMeterMap.get('testMeter2').LastMeterReadTypeForMobilityCD__c, 'Last meter read type for mobility change date didn\'t changed.');
        System.assertEquals(metersNameToMeterMap.get('testMeter2').MeterReadType__c, metersNameToMeterMap.get('testMeter2').LastMeterReadTypeForMobility__c, 'Last meter read type for mobility didn\'t changed.');    
    }

    @isTest
    static void updateOnMeterChangeTest(){
        makeEdditionalDataForSetup();
   
       
    String suppInSettlementLabel = System.Label.ID_IECIL;
        Meter__c removedMeter = [SELECT Id, Name, Supplier_in_Settlement__c, HistoricalDistributor__c, Removal_Date__c, Meter_Installation_Date__c FROM Meter__c WHERE Name = 'removedMeter'];
        Meter__c removedMeter2 = [SELECT Id, Name, Supplier_in_Settlement__c, HistoricalDistributor__c, Removal_Date__c, Meter_Installation_Date__c FROM Meter__c WHERE Name = 'removedMetr2'];
        Meter__c meter = [SELECT Id, Supplier_in_Settlement__c, HistoricalDistributor__c, Old_Meter_Long_Number_Pele__c,Meter_Removal_Date__c, Meter_Installation_Date__c  FROM Meter__c WHERE Name = 'testMeter3'];
        Meter__c meter2 = [SELECT Id, Supplier_in_Settlement__c, HistoricalDistributor__c, Old_Meter_Long_Number_Pele__c, Meter_Removal_Date__c, Meter_Installation_Date__c FROM Meter__c WHERE Name = 'testMeter4'];
    
   
       removedMeter.Meter_Installation_Date__c = Date.today();
       removedMeter.Removal_Date__c = Date.today(); 
       update removedMeter;

        meter.Old_Meter_Long_Number__c = removedMeter.Name;
        meter.Meter_Removal_Date__c = Date.today();
        meter.Meter_Installation_Date__c = Date.today();
        
      
 
        removedMeter2.Meter_Installation_Date__c = Date.today();
        removedMeter2.Removal_Date__c = Date.today(); 
         update removedMeter2;

        
        meter2.Old_Meter_Long_Number__c = removedMeter2.Name;
        meter2.Meter_Removal_Date__c = Date.today();
        meter2.Meter_Installation_Date__c = Date.today() - 1;
      
       
        System.debug('###removedMeter==> ' + removedMeter);
        System.debug('##NewMeter: '+meter);
       
        Test.startTest();
        update meter;
        update meter2;
        Test.stopTest();

        Set<String> metersNameSet = new Set<String>{'testMeter3', 'testMeter3', 'removedMeter', 'removedMetr2'};
        Map<String, Meter__c> metersNameToMeterMap = new Map<String, Meter__c>();
        for (Meter__c metersForAssert : [SELECT Id, Old_Meter_Long_Number_Pele__c, Name, Status__c, Supplier_in_Settlement__c, HistoricalDistributor__c, HistoricalDistributor__r.Hanam_ID__c, Removal_Date__c FROM Meter__c WHERE Name IN: metersNameSet]) {
             metersNameToMeterMap.put(metersForAssert.Name, metersForAssert);
        }
        
        // for (String muetr : metersNameToMeterMap.keySet()){
        //     System.debug('metersMap#@#@' + metersNameToMeterMap.get(muetr));
        // }
        System.assertEquals('Removed/Replaced', metersNameToMeterMap.get('removedMeter').Status__c, 'Meter status didn\'t changed.');
        System.assertEquals(metersNameToMeterMap.get('removedMeter').Name, metersNameToMeterMap.get('testMeter3').Old_Meter_Long_Number_Pele__c, 'Old meter long number Pele didn\'t changed.');
      //  System.assertEquals(metersNameToMeterMap.get('testMeter3').HistoricalDistributor__c, metersNameToMeterMap.get('removedMeter').Supplier_in_Settlement__c, 'Removed meter supplier In settlement set uncorrectly.');
        //System.assertEquals(suppInSettlementLabel, metersNameToMeterMap.get('removedMetr2').Supplier_in_Settlement__c, 'Removed meter supplier In settlement set uncorrectly.');
    }
    
    @isTest
    static void onMeterRemovalTest(){
        makeEdditionalDataForSetup();
        Contract__c customerContract = [SELECT Id FROM Contract__c WHERE Name = 'Test12345' LIMIT 1];
        Supplier_in_Settlement__c suppInSett = [SELECT Id FROM Supplier_in_Settlement__c  WHERE Name = 'testSupp1' LIMIT 1];
        Supplier_in_Settlement__c suppInSett2 = [SELECT Id FROM Supplier_in_Settlement__c  WHERE Name = 'testSupp2' LIMIT 1];
        Meter__c meter = [SELECT Id, Name, Supplier_in_Settlement__c, Meter_Removal_Date__c, Meter_Installation_Date__c, HistoricalDistributor__c FROM Meter__c WHERE Name = 'testMeter1' LIMIT 1];
      
      
        meter.Meter_Removal_Date__c = Date.today();
        meter.Meter_Installation_Date__c = Date.today(); 
  
        Meter__c insertMeter = new Meter__c();
        insertMeter.Name = 'insertedMeter1';
        insertMeter.Meter_Type__c = 'Main';
        insertMeter.Customer_Contract__c = customerContract.Id;
        insertMeter.Meter_Code__c = '1234';
        insertMeter.ShortNumber__c = '12345678';
        insertMeter.Supplier_in_Settlement__c = suppInSett2.Id;
        insertMeter.Meter_Removal_Date__c = Date.today();
        insertMeter.Meter_Installation_Date__c = Date.today() - 1; 

        Test.startTest();
        update meter;
        insert insertMeter;
        Test.stopTest();
        
        Set<String> metersNameSet = new Set<String>{'testMeter1', 'insertedMeter1'};
        Map<String, Meter__c> metersNameToMeterMap = new Map<String, Meter__c>();
        
        for (Meter__c meterForAssert : [SELECT Id, Name, Status__c, Supplier_in_Settlement__c, Meter_Last_Mobility_Date__c, Removal_Date__c, Meter_Removal_Date__c, Old_Meter_Long_Number__c, HistoricalDistributor__c 
                                        FROM Meter__c 
                                        WHERE Name IN: metersNameSet]){
        	metersNameToMeterMap.put(meterForAssert.Name, meterForAssert);
        }
        //Check
        System.assertEquals('Removed/Replaced', metersNameToMeterMap.get('testMeter1').Status__c, 'Meter status didn\'t changed.');
        System.assertEquals(Date.today(), metersNameToMeterMap.get('insertedMeter1').Removal_Date__c, 'Removal date didn\'t populated.');
        System.assertEquals(suppInSett.Id, metersNameToMeterMap.get('testMeter1').Supplier_in_Settlement__c, 'Wrong Supplier in Settlement.');
        //System.assertEquals(System.Label.ID_IECIL, metersNameToMeterMap.get('insertedMeter1').Supplier_in_Settlement__c, 'Wrong Supplier in Settlement.');
    }

    @isTest
    static void testassuignSupplierInSettlement(){
        makeEdditionalDataForSetup();
        Contract__c customerContract = [SELECT Id FROM Contract__c WHERE Name = 'Test12345' LIMIT 1];
        Meter__c meter1 = new Meter__c();
        meter1.Name = 'testMeter123';
        meter1.Meter_Type__c = 'Main';
        meter1.KVA__c = 10;
        meter1.Customer_Contract__c = customerContract.Id;
        meter1.Meter_Code__c = '1234';
        meter1.ShortNumber__c = '12345678';
        meter1.MultiplyingFactor__c = 1;
        meter1.Voltage__c = 'High';

        Test.startTest();
        insert meter1;
        Test.stopTest();
        
    }

}