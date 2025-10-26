/*
Task: R-02772
Last Modified By: Chana Erlich
Last Modified Date: 26/05/2025
*/
@isTest
public with sharing class ContractTriggerTest {
    
    @TestSetup
    static void setup(){
        
        Id recordTypeId =Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Supplier').getRecordTypeId();
        System.debug(';'+recordTypeId);
               
        Account acc = new Account(Name='acc test',RecordTypeId=recordTypeId,ID_BN__c='239587983');
        Account acc1 = new Account(Name='acc1 test1',RecordTypeId=recordTypeId,ID_BN__c='S123456789');//TestDataFactory.createAccount('System Administrator', 'acc1', 'test1');
        Account acc2 = new Account(Name='acc2 test2',RecordTypeId=recordTypeId,ID_BN__c='S123456788');//TestDataFactory.createAccount('System Administrator', 'acc2', 'test2');
        insert new Account[] {acc, acc1, acc2};
 
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }
    
    @isTest
    static void makeEdditionalDataForSetup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account acc = [SELECT Id, Name, CreateQueue__c FROM Account WHERE Name='acc test'];
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='acc1 test1'];
        Account acc2 = [SELECT Id, Name FROM Account WHERE Name='acc2 test2'];
        
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp = TestDataFactory.createSupplierInSettlement('testSupp',acc1.Id.to15(),settl.Id,'BLABL');
        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1',acc1.Id,settl.Id,'DORADS');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2',acc2.Id.to15(),settl.Id,'IECIL');
        insert new List<Supplier_in_Settlement__c>{supp, supp1, supp2};
        
        Contract__c customerContract = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        customerContract.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        customerContract.Future_Mobility_Date__c = Date.newInstance(2023, 12, 4);
        customerContract.Name = 'customerContract';
        
        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Test12345';
        customerContract2.Status__c = 'Active';
        customerContract2.Private__c = true;
        customerContract2.Last_Mobility_Date__c = Date.newInstance(2022, 12, 4);
        customerContract2.Future_Mobility_Date__c = Date.newInstance(2024, 12, 4);
        customerContract2.CustomerExchangeRangeEndDate__c = System.today().addDays(14);
        customerContract2.Old_Customer_Contract_Number__c = '10987654321';

        Contract__c customerContract3 = new Contract__c();
        customerContract3.Name = 'Test112233';
        customerContract3.Future_Mobility_Date__c = Date.newInstance(2023, 12, 4);
        customerContract3.ID_BN_of_Future_Supplier__c = 'S999494689';
        customerContract3.Status__c = 'Active';
        customerContract3.Supplier_License__c = supp1.Id;

        Contract__c customerContract4 = new Contract__c();
        customerContract4.Name = 'Test445566';
        customerContract4.Future_End_Deal_Date__c = Date.newInstance(2024, 12, 4);
        customerContract4.ID_BN_of_Future_Supplier__c = 'S999494689';
        customerContract4.Status__c = 'Active';
        customerContract4.Supplier_License__c = supp1.Id;

        insert new List<Contract__c>{customerContract, customerContract2, customerContract3, customerContract4};
            
		Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Process',
            Supplier_in_Settlement__c = supp1.Id,
            Requested_Mobility_Date__c = Date.today(),
            Update_Date_Check_7_Days_Before_Mobility__c = Date.today().addDays(-7),
            Fictitious_Date_for_Scheduled_Flow__c = Date.today(),
            Customer_Contract__c = customerContract.Id);
        insert new List<Case>{cs1};

       // Set up Meter__c records
        Meter__c meter = new Meter__c(
            Name = 'testMeter',
            Meter_Type__c = 'Main',
            KVA__c = 10,
            Customer_Contract__c = customerContract2.Id,
            Meter_Code__c = '1234',
            ShortNumber__c = '12345678',
            MultiplyingFactor__c = 1,
            Voltage__c = 'High',
            MeterReadType__c = '2'
        );

        Meter__c meter1 = new Meter__c(
            Name = 'testMeter1',
            Meter_Type__c = 'Main',
            KVA__c = 10,
            Customer_Contract__c = customerContract.Id,
            Meter_Code__c = '3254',
            ShortNumber__c = '12345699',
            MultiplyingFactor__c = 1,
            Voltage__c = 'High',
            Meter_Installation_Date__c = Datetime.newInstance(2023, 4, 10, 12, 0, 0) 
           // MeterReadType__c = '3'
        );
        
		Meter__c meter2 = meter1.clone(false, true, false, false);
        meter2.Name = 'testMeter2';
        meter2.Customer_Contract__c = customerContract2.Id;
        
        Meter__c removedMeter = new Meter__c(
            Name = 'RemovedMeter',
            Meter_Type__c = 'Main',
            KVA__c = 10,
            Customer_Contract__c = customerContract.Id,
            Meter_Code__c = '3254',
            ShortNumber__c = '12345699',
            MultiplyingFactor__c = 1,
            Voltage__c = 'High',
            Status__c = 'Removed/Replaced'
        );
        // Insert all meters in a single DML operation
        insert new List<Meter__c>{meter, meter1, removedMeter, meter2};
                
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Meter__c = meter1.Id,
            Request__c = cs1.Id,
            Status__c = 'New',
            MeterSettlementType__c = '195',
        	Meter_Read_Type_After_Preliminary_Test__c = '1');
        
         Request_Per_Meter__c rpm2 = new Request_Per_Meter__c(
            Name = 'rpm2',
            Meter__c = meter2.Id,
            Request__c = cs1.Id,
            Status__c = 'New',
            MeterSettlementType__c = '195',
        	Meter_Read_Type_After_Preliminary_Test__c = '1');
       
        insert new List<Request_Per_Meter__c>{rpm1, rpm2};
    }

    @isTest
    static void updateMeterTest(){
        makeEdditionalDataForSetup();
        Contract__c contr = [SELECT Id, SA_Sub_frequency_End_date__c, Taoz__c FROM Contract__c WHERE Name = 'customerContract' LIMIT 1];
        contr.Taoz__c = true;
        contr.SA_Sub_frequency_End_date__c = Date.newInstance(2022, 12, 30);
        contr.Future_Mobility_Date__c = Date.newInstance(2022, 12, 30);
        contr.ID_BN_of_Future_Supplier__c = 'S999494689';
        
        Test.startTest();
            update contr;
        Test.stopTest();
        // Set<Id> meterIds = new Set<Id>();
        // for(Meter__c meter : [SELECT Id, Customer_Contract__c FROM Meter__c WHERE Customer_Contract__c =: contr.Id]){
        //     meterIds.add(meter.Id);
        // }
        // List<Meter_Historical_Tracking__c> histList = [SELECT Id, Historical_Tracking_Numerator__c 
        //                                                FROM Meter_Historical_Tracking__c
        //                                                WHERE Meter__c IN: meterIds];
        // System.assert(histList.size() == 4);
    }

    @isTest
    static void updateApprovedMobilityContract(){
        makeEdditionalDataForSetup();
        Contract__c contr2 = [SELECT Id,ID_BN_of_Future_Supplier__c FROM Contract__c WHERE Name = 'Test12345' LIMIT 1];
        contr2.ID_BN_of_Future_Supplier__c = 'S999494689';
        Test.startTest();
            update contr2;
        Test.stopTest();
    }

    @isTest 
    static void testAssignLastMobilityDateTometer() {
		makeEdditionalDataForSetup();
        Contract__c updatedContract = [SELECT Id, Last_Mobility_Date__c FROM Contract__c WHERE Name ='customerContract' LIMIT 1];
        Contract__c updatedContract2 = [SELECT Id, Last_Mobility_Date__c FROM Contract__c WHERE Name ='Test12345' LIMIT 1];
        updatedContract.Last_Mobility_Date__c = Date.today();
        updatedContract2.Future_Mobility_Date__c = Date.today();
        
        
        Test.startTest();
        // Update the contract, triggering the logic in the test
        update updatedContract;
        update updatedContract2;
        Test.stopTest();

        // Verify that the Meter__c record's Meter_Last_Mobility_Date__c field is updated
        Meter__c updatedMeter = [SELECT Id, Meter_Last_Mobility_Date__c FROM Meter__c WHERE Name = 'testMeter1'];
        Meter__c updatedMeter2 = [SELECT Id, Meter_Last_Mobility_Date__c, LastMeterReadTypeForMobility__c FROM Meter__c WHERE Name = 'testMeter2'];
        Meter__c removedMeter= [SELECT Id, Meter_Last_Mobility_Date__c FROM Meter__c WHERE Name ='removedMeter'];
        System.assertEquals('1', updatedMeter2.LastMeterReadTypeForMobility__c, 'Meter Last Read Type should be updated to match meter read type');
        System.assertEquals(updatedContract.Last_Mobility_Date__c, updatedMeter.Meter_Last_Mobility_Date__c, 'Meter Last Mobility Date should be updated to match Contract Last Mobility Date');
        System.assertNotEquals(updatedContract.Last_Mobility_Date__c, removedMeter.Meter_Last_Mobility_Date__c, 'Meter Last Mobility Date should not match the Contract Last Mobility Date');
    }
    
    @isTest
    static void ownerAssociationWithQueueIdTest() {
        makeEdditionalDataForSetup();
        Supplier_in_Settlement__c supp = [SELECT Id, Supplier__c, Supplier__r.Id, Supplier__r.SupplierQueueId__c FROM Supplier_in_Settlement__c WHERE Name = 'testSupp' LIMIT 1];
        Supplier_in_Settlement__c suppIEC = [SELECT Id, Supplier__c, Supplier__r.SupplierQueueId__c FROM Supplier_in_Settlement__c WHERE Name = 'testSupp2' LIMIT 1];
        System.debug('###supp==> ' + supp);
       
        Contract__c contr = TestDataFactory.createCustomContract('12345678911', supp.Id);
        Contract__c contrIECSupplier = TestDataFactory.createCustomContract('12345678912', suppIEC.Id);
   
        Test.startTest();
        insert new List<Contract__c>{contr, contrIECSupplier};
        Test.stopTest();
       
        System.debug('contr.Supplier_License__c ' + contr.Supplier_License__c);
        System.debug('contrIECSupplier.Supplier_License__c ' + contrIECSupplier.Supplier_License__c);
        Set<String> contractNameSet = new Set<String>{'12345678911', '12345678912'};
        Map<String, Contract__c> contractNameToContractMap = new Map<String, Contract__c>();
        for(Contract__c contractForAssertList : [SELECT Id, Name, OwnerId, Supplier__c FROM Contract__c WHERE Name IN: contractNameSet]){
            contractNameToContractMap.put(contractForAssertList.Name, contractForAssertList);
        }
 
        System.debug('contr.Supplier__c ' + contractNameToContractMap.get('12345678911').Supplier__c);
        System.debug('contrIECSupplier.Supplier__c ' + contractNameToContractMap.get('12345678912').Supplier__c);
        System.assertNotEquals(null, contractNameToContractMap.get('12345678912').OwnerId, 'OwnerId shouldn\'t be null.');
        System.assertEquals(Label.PELE_Automation_ID, contractNameToContractMap.get('12345678912').OwnerId, 'OwnerId should be set to PELE_Automation_ID');
        System.assertEquals(supp.Supplier__r.SupplierQueueId__c, contractNameToContractMap.get('12345678911').OwnerId, 'OwnerId should be set to the supplier');
    }

    @isTest
    static void clearFutureDatesTest() {
        makeEdditionalDataForSetup();
        Supplier_in_Settlement__c supp = [SELECT Id, Supplier__c, Supplier__r.Id, Supplier__r.SupplierQueueId__c FROM Supplier_in_Settlement__c WHERE Name = 'testSupp' LIMIT 1];

        List<Contract__c> contracts = [SELECT Id, Last_Mobility_Date__c, ID_BN_of_Future_Supplier__c, Future_Mobility_Date__c, Future_End_Deal_Date__c, Supplier_License__c FROM Contract__c WHERE (Name ='Test112233' OR Name = 'Test445566') LIMIT 2];
        for (Contract__c c : contracts) {
            c.Last_Mobility_Date__c = Date.today();
            c.Supplier_License__c = supp.Id;
        }

        Test.startTest();
        update contracts;
        Test.stopTest();

        Contract__c contract =  [SELECT ID_BN_of_Future_Supplier__c, Future_Mobility_Date__c, Future_End_Deal_Date__c FROM Contract__c WHERE Name ='Test112233' LIMIT 1];
        Contract__c contract2 =  [SELECT ID_BN_of_Future_Supplier__c, Future_Mobility_Date__c, Future_End_Deal_Date__c FROM Contract__c WHERE Name ='Test445566' LIMIT 1];

        System.assertEquals(null,  contract.Future_Mobility_Date__c);
        System.assertEquals(null,  contract.ID_BN_of_Future_Supplier__c);
        System.assertEquals(null,  contract2.Future_End_Deal_Date__c);
    }
     @isTest
    static void updateCERangeNewContrTest(){
        makeEdditionalDataForSetup();
        
        Contract__c contract = new Contract__c();
        contract.Name = '10987654321';
        contract.Status__c = 'Active';
       
        Test.startTest();
        insert contract;
        Test.stopTest();

        Contract__c oldContr =  [SELECT Id, CustomerExchangeRangeEndDate__c FROM Contract__c WHERE Name ='Test12345' LIMIT 1];
        Contract__c newContr =  [SELECT Id, CERangeEndDateNewContract__c FROM Contract__c WHERE Name ='10987654321' LIMIT 1];

        System.assertEquals( oldContr.CustomerExchangeRangeEndDate__c, newContr.CERangeEndDateNewContract__c);

    }


}