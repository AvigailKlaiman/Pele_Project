/*
Task: R-02825
Last Modified By: Avigail Klaiman
Last Modified Date: 04/08/2025
Created By: Avigail
*/
@isTest
private class ShortEngagementTriggerTest {
   
    @TestSetup
    static void setup() {
     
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
    }
    @isTest
    static void makeEdditionalDataForSetup() {

        Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
        Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
       
        Short_Engagement__c eng1 = new Short_Engagement__c(
            Supplier__c = acc2.Id
            );
        Short_Engagement__c eng2 = new Short_Engagement__c(
            Supplier__c = acc1.Id
            );

            List<Short_Engagement__c> shortEngListToInsert = new List<Short_Engagement__c>{eng1,eng2};
            insert shortEngListToInsert;
    }
   
    @isTest
    static void insertEngTest() {
       
        Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
        Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
       
        System.assertNotEquals(null, acc1, 'Account Test Supplier 1 should exist');
        System.assertNotEquals(null, acc2, 'Account Test Supplier 2 should exist');
     
       
        // Short_Engagement__c
        Short_Engagement__c eng1 = new Short_Engagement__c(
            Supplier__c = acc1.Id 
        );
     
        Short_Engagement__c eng3 = new Short_Engagement__c(
        );
     
        List<Short_Engagement__c> shortEngListToInsert = new List<Short_Engagement__c>{eng1,eng3};
       
       
        Test.startTest();
        insert shortEngListToInsert;
        Test.stopTest();
       
        Map<Id, Short_Engagement__c> engMap = new Map<Id, Short_Engagement__c>([
            SELECT Id, OwnerId, Supplier__c
            FROM Short_Engagement__c
            WHERE Id IN :shortEngListToInsert
        ]);
       
        System.assertEquals(System.Label.PELE_Automation_ID, engMap.get(eng3.Id).OwnerId, 'OwnerId should be set to PELE_Automation_ID');
        System.assertEquals(acc1.SupplierQueueId__c, engMap.get(eng1.Id).OwnerId, 'OwnerId should be set to the supplier');
        }
   
     @isTest
    static void updateEngTest() {

        makeEdditionalDataForSetup();
       
        Account acc1 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 1' LIMIT 1];
        Account acc2 = [SELECT Id, SupplierQueueId__c FROM Account WHERE Name = 'Test Supplier 2' LIMIT 1];
       
     
        Short_Engagement__c  eng1 = [SELECT Id,OwnerId, Supplier__c FROM Short_Engagement__c  WHERE Supplier__c = :acc2.Id LIMIT 1];
        Short_Engagement__c  eng2 = [SELECT Id,OwnerId, Supplier__c FROM Short_Engagement__c  WHERE Supplier__c = :acc1.Id LIMIT 1];
       
       
        Test.startTest();
        eng1.Supplier__c = acc1.Id;
        eng2.Supplier__c = null;
        update eng1;
        update eng2;
        Test.stopTest();  
 
        Short_Engagement__c  seng1After = [SELECT Id,OwnerId, Supplier__c FROM Short_Engagement__c  WHERE Supplier__c = :acc1.id LIMIT 1];
        Short_Engagement__c  seng2After = [SELECT Id,OwnerId, Supplier__c FROM Short_Engagement__c  WHERE Supplier__c = null LIMIT 1];
 
       
        System.assertEquals(acc1.SupplierQueueId__c, seng1After.OwnerId, 'OwnerId should be change to the supplier');
        System.debug('ID של הרשומה בפועל'+seng2After.OwnerId);
        System.debug('ID של המספק 1'+acc1.id);
       System.assertEquals(System.Label.PELE_Automation_ID, seng2After.OwnerId, 'OwnerId should be set to PELE_Automation_ID');
 
    }
}