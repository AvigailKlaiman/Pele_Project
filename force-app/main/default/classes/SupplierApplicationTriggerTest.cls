/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-18-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@isTest 
public with sharing class SupplierApplicationTriggerTest {
    
    @TestSetup
     static void setup() {
        Id recordTypeId =Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Supplier').getRecordTypeId();
        Id SupplierRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('SupplierContact').getRecordTypeId();

        Account acc1 = TestDataFactory.createAccount('Supplier', 'acc1test1', 'Test');
        acc1.ID_BN__c = 'S123456789';
        Account acc2 = TestDataFactory.createAccount('Supplier', 'acc2test2', 'Test');
        acc2.ID_BN__c = 'S123456788';
        insert new Account[] {acc1, acc2};
            
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'test@test.gmail.com';
        cont1.Portal_User__c = true;

        Contact cont2 = cont1.clone();
        cont2.AccountId = acc2.Id;
        cont2.ID__c = '323825117';
        cont2.Title = 'cont2';
        insert new List<Contact>{cont1, cont2};
               
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
 

        // Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acct.Id, settl.Id, 'DORADS');
        // Supplier_in_Settlement__c suppIEC = TestDataFactory.createSupplierInSettlement('testSupp2', acctIEC.Id, settl.Id, 'IECIL');
        // insert new List<Supplier_in_Settlement__c>{supp1, suppIEC};

        // Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', app.Id);
        // insert contr1;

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

        Id recordTypeId =Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Supplier').getRecordTypeId();
        Id SupplierRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('SupplierContact').getRecordTypeId();

        Supplier_Application__c app = new Supplier_Application__c();
        app.Supplier__c = acc1.Id;
        app.Request_Date__c = DateTime.now();
        app.Request_Type__c = 'Mobility';
        app.TrigerForReject__c = false; 
        app.Create_Application_On_Button__c = 'app';
        insert app; 

        Case cs1 = TestDataFactory.createCase('Approved', System.Date.today());
        //cs1.Customer_Contract__c = contr1.Id;
        Id aseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        cs1.RecordTypeId = aseRecordTypeId;
        cs1.Requested_Mobility_Date__c = Date.today();
        cs1.Supplier_Application__c = app.Id;
        cs1.Comments__c = 'cs1';
        cs1.Status = 'In Process';
        insert cs1;
    }

    @isTest 
    static void testOwnerAssociationWithQueueId() {
        Account acct = [SELECT Id, CreateQueue__c, SupplierQueueId__c FROM Account WHERE Name = 'acc1test1 Test' LIMIT 1];
        Account acctIEC = [SELECT Id, CreateQueue__c, SupplierQueueId__c FROM Account WHERE Name = 'acc2test2 Test' LIMIT 1];

        // System.debug('###acct==> ' + acct);
        makeEdditionalDataForSetup();
        Supplier_Application__c app = new Supplier_Application__c();
        app.Supplier__c=acct.Id;
        app.Request_Date__c=DateTime.now();
        app.Request_Type__c='Information';
    
        Supplier_Application__c appIECSupplier = new Supplier_Application__c();
        appIECSupplier.Request_Date__c=DateTime.now();
        appIECSupplier.Request_Type__c='Mobility';

        Test.startTest();
        insert new List<Supplier_Application__c>{app, appIECSupplier};
        Test.stopTest();

        Set<String> requestTypeSet = new Set<String>{'Information', 'Mobility'};
        Map<String, Supplier_Application__c> reqTypeToSuppAppMap = new Map<String, Supplier_Application__c>();
        for(Supplier_Application__c supplierApplicationForAssertList : [SELECT Id, OwnerId, Request_Type__c, Supplier__c FROM Supplier_Application__c WHERE Request_Type__c IN: requestTypeSet]){
            reqTypeToSuppAppMap.put(supplierApplicationForAssertList.Request_Type__c, supplierApplicationForAssertList);
            System.debug('##reqTypeToSuppAppMap==> ' + reqTypeToSuppAppMap);
        }
        System.assertNotEquals(null, reqTypeToSuppAppMap.get('Mobility').OwnerId, 'OwnerId shouldn\'t be null.');
        System.assertEquals(System.Label.PELE_Automation_ID, reqTypeToSuppAppMap.get('Mobility').OwnerId, 'OwnerId should be set to PELE_Automation_ID');
        System.assertEquals(acct.SupplierQueueId__c, reqTypeToSuppAppMap.get('Information').OwnerId, 'OwnerId should be set to the supplier');
    }
    @isTest 
    static void testChangeStatus() { 
        makeEdditionalDataForSetup();
        Supplier_Application__c SA = [SELECT Id FROM Supplier_Application__c LIMIT 1];
        System.debug('SA'+SA);
        Test.startTest();
        SA.TrigerForReject__c = true;
        update SA;
        Test.stopTest();
        Case caseReason = [SELECT Id, StatusReason__c, Comments__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];
        System.assertEquals('Manually closed by Hanam', caseReason.StatusReason__c);      
    }

    // @isTest 
    // static void testChangeStatusCommunityProfile() { 
    //     makeEdditionalDataForSetup();
    //     Id profileId = [SELECT Id FROM Profile WHERE Name='Custom Community User' LIMIT 1].Id;
    //     Contact cont2 = [SELECT Id FROM Contact WHERE Title = 'cont2'];
    //     Account acc1 = [SELECT Id, Name FROM Account WHERE Name='acc1test1 Test'];

    //     User newUser = new User(                    
    //         Email = 'test138929@test.com', 
    //         EmailEncodingKey = 'UTF-8', 
    //         FirstName = 'test1', 
    //         LastName = 'testovitch1sdsss', 
    //         Alias = 'testbla1',
    //         LanguageLocaleKey = 'iw', 
    //         LocaleSidKey = 'iw_IL', 
    //         ContactId = cont2.Id, 
    //         TimeZoneSidKey = 'Asia/Jerusalem', 
    //         Username = 'test@test.com.pele--dev', 
    //         CommunityNickname = 'testNewNickname1', 
    //         ProfileId = profileId, 
    //         IsActive = true);
    //     insert newUser;

    //     User communityUser = [SELECT Id, Email FROM User WHERE Email = 'test138929@test.com' LIMIT 1]; 
    //    // Supplier_Application__c SA1 = [SELECT Id, TrigerForReject__c FROM Supplier_Application__c WHERE Create_Application_On_Button__c = 'app' LIMIT 1];
    //     Test.startTest();
    //      System.runAs(communityUser) {
    //         System.debug('inside run as');
    //         Supplier_Application__c SA1 = new Supplier_Application__c();
    //         SA1.Supplier__c=acc1.Id;
    //         SA1.Request_Date__c=DateTime.now();
    //         SA1.Request_Type__c='Information';  
    //         insert SA1; 
    //         // fetch?
    //         SA1.TrigerForReject__c = true;
    //         update SA1;
    //      }
    //     Test.stopTest();
    //     Case caseReason2 = [SELECT Id, StatusReason__c, Comments__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];
    //     System.assertEquals('Closed By Supplier', caseReason2.StatusReason__c);  

    // }


}