/*
Task: R-0164
Last Modified By: Avigail Klaiman
Last Modified Date: 04/08/2025
Created By: Avigail
*/

@isTest
public class MeterMobilityHistoryFinalTriggerTest {
    @TestSetup
    static void setup(){
        Id supplierRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Supplier').getRecordTypeId();
       
        Account acc1 = new Account(
               Name = 'Test Supplier 1',
               RecordTypeId = supplierRecordTypeId,
               ID_BN__c = 'S123456789'
           );
      
       Account acc2 = new Account(
               Name = 'Test Supplier 2',
               RecordTypeId = supplierRecordTypeId,
               ID_BN__c = 'S123456788'
           );
      
           insert new List<Account>{acc1, acc2};
    
     List<Account> accountsToUpdate = [SELECT Id, CreateQueue__c FROM Account WHERE Id IN :new List<Id>{acc1.Id, acc2.Id}];
           for (Account acc : accountsToUpdate) {
               acc.CreateQueue__c = true;
           }
           update accountsToUpdate;

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'Test1';
        customerContract.Status__c = 'Active';
        insert customerContract;
        
        Contract__c customerContract2 = new Contract__c();
        customerContract2.Name = 'Test2';
        customerContract2.Status__c = 'Active';
        insert customerContract2;

           Meter__c meter1 = new Meter__c();
        meter1.Name = 'testMeter1';
        meter1.Meter_Type__c = 'Main';
        meter1.Customer_Contract__c = customerContract.Id;
        meter1.Meter_Code__c = '1234';
        meter1.ShortNumber__c = '12345678';
        insert meter1;

        Meter__c meter2 = new Meter__c();
        meter2.Name = 'testMeter2';
        meter2.Meter_Type__c = 'Main';
        meter2.Customer_Contract__c = customerContract2.Id; 
        meter2.Meter_Code__c = '1234';
        meter2.ShortNumber__c = '12345678';
        insert meter2;


    }
     @isTest
    static void makeEdditionalDataForSetup() {

        Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
        Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
        
        Meter__c meter1 = [SELECT Id,Name FROM Meter__c WHERE Name = 'testMeter1'];
        Meter__c meter2 = [SELECT Id,Name FROM Meter__c WHERE Name = 'testMeter2'];
       
    
        Meter_Mobility_History_Final__c mhf1 = new Meter_Mobility_History_Final__c(
            MeterLongNumber__c =meter1.Name,
            Supplier__c = acc2.Id
            );
           
        Meter_Mobility_History_Final__c mhf2 = new Meter_Mobility_History_Final__c(
            MeterLongNumber__c =meter2.Name,
            Supplier__c = acc1.Id
            );
 
        List<Meter_Mobility_History_Final__c> MeterHistoryFListToInsert = new List<Meter_Mobility_History_Final__c>{mhf1,mhf2};
        insert MeterHistoryFListToInsert;
    }
    @isTest
    static void insertMhfTest() {
        
       
        Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
        Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
        
        Meter__c meter1 = [SELECT Id,Name FROM Meter__c WHERE Name = 'testMeter1'];
        Meter__c meter2 = [SELECT Id,Name FROM Meter__c WHERE Name = 'testMeter2'];
        
        System.assertNotEquals(null, acc1, 'Account Test Supplier 1 should exist');
        System.assertNotEquals(null, acc2, 'Account Test Supplier 2 should exist');
     
       
        // Meter_Mobility_History_Final
        Meter_Mobility_History_Final__c mhf1 = new Meter_Mobility_History_Final__c(
            MeterLongNumber__c=meter1.Name,
            Supplier__c = acc1.Id 
        );
     
        Meter_Mobility_History_Final__c mhf3 = new Meter_Mobility_History_Final__c(
            MeterLongNumber__c =meter2.Name
        );
     
        List<Meter_Mobility_History_Final__c> MeterHistoryFListToInsert = new List<Meter_Mobility_History_Final__c>{mhf1,mhf3};
       
       
        Test.startTest();
        insert MeterHistoryFListToInsert;
        Test.stopTest();
       
        Map<Id, Meter_Mobility_History_Final__c> mhfMap = new Map<Id, Meter_Mobility_History_Final__c>([
            SELECT Id, OwnerId, Supplier__c
            FROM Meter_Mobility_History_Final__c
            WHERE Id IN :MeterHistoryFListToInsert
        ]);
       
        System.assertEquals(System.Label.PELE_Automation_ID, mhfMap.get(mhf3.Id).OwnerId, 'OwnerId should be set to PELE_Automation_ID');
        System.assertEquals(acc1.SupplierQueueId__c, mhfMap.get(mhf1.Id).OwnerId, 'OwnerId should be set to the supplier');
        }


        @isTest
        static void updateMhfTest() {

            makeEdditionalDataForSetup();

            Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
            Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
            
          
            Meter_Mobility_History_Final__c  mhf1 = [SELECT Id,OwnerId, Supplier__c FROM Meter_Mobility_History_Final__c  WHERE Supplier__c = :acc2.id LIMIT 1];
            Meter_Mobility_History_Final__c  mhf2 = [SELECT Id,OwnerId, Supplier__c FROM Meter_Mobility_History_Final__c  WHERE Supplier__c = :acc1.id LIMIT 1];
     
           
            Test.startTest();
            mhf1.Supplier__c = acc1.Id;
            mhf2.Supplier__c = null;
            update mhf1;
            update mhf2;
            Test.stopTest();  
     
            Meter_Mobility_History_Final__c  mhf1After = [SELECT Id,OwnerId, Supplier__c FROM Meter_Mobility_History_Final__c  WHERE Supplier__c = :acc1.id LIMIT 1];
            Meter_Mobility_History_Final__c  mhf2After = [SELECT Id,OwnerId, Supplier__c FROM Meter_Mobility_History_Final__c  WHERE Supplier__c = null LIMIT 1];
     
           
            System.assertEquals(acc1.SupplierQueueId__c, mhf1After.OwnerId, 'OwnerId should be change to the supplier');
            System.assertEquals(System.Label.PELE_Automation_ID, mhf2After.OwnerId, 'OwnerId should be set to PELE_Automation_ID');
     
        }
       }