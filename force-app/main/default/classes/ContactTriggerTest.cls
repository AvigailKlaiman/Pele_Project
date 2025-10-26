@isTest
public with sharing class ContactTriggerTest {

    @TestSetup
    static void setup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
		Id InformationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
        Account acct = TestDataFactory.createAccount('Supplier', 'דנה', 'כהן');
        acct.ID_BN__c = '336650486';
        insert acct;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acct.Id, settl.Id, 'IECIL');
        insert supp1;

        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

        Contact cont = TestDataFactory.createContact(acct.Id,'854698521');
        cont.Noga_Username__c = 'test@test11.com';
        cont.Role__c = 'Staff';
        cont.MobilePhone = '0548351182';
        insert cont;
        Contact cont2 = TestDataFactory.createContact(acct.Id,'854698522');
        cont.Role__c = 'Test 2';
        cont2.Noga_Username__c = 'test@test22.com';
        cont2.MobilePhone = '0548351182';
        insert cont2;
  
        Case cs1 = TestDataFactory.createCase('Close', Date.valueOf('2023-12-01'));
        	cs1.RecordTypeId = InformationRecordTypeId;
            cs1.StatusReason__c = 'Supplier Contact not Authorized Signatory';
            cs1.SupplierDeclaration__c= true;
        	//cs1.Supplier_Application__c= SA1.id;
        	cs1.Replaced__c=false;
        	cs1.ContactId=cont.id;
		insert cs1;
        
        Meter__c meter1 = TestDataFactory.createMeter(contr1.Id, 'testMeterMain');
        meter1.Meter_Type__c ='Main';
        insert meter1;
        Meter__c meter2 = TestDataFactory.createMeter(contr1.Id, 'testMeterBackup');
        meter2.Meter_Type__c ='Backup';
        insert meter2;
            
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Meter__c = meter1.Id,
            Request__c = cs1.Id
            //Status__c = 'Pending Approval'
            );
        insert rpm1;
        Request_Per_Meter__c rpm2 = new Request_Per_Meter__c(
            Name = 'rpm2',
             Meter__c = meter2.Id,
             Request__c = cs1.Id
             //Status__c = 'Pending Approval'
             );
        insert rpm2;
    }

    @isTest
    public static void CreatePortalUserTest(){
        Contact cont = [SELECT Id, Portal_User__c FROM Contact LIMIT 1];
        cont.Portal_User__c = true;
        update cont;
        cont.Portal_User__c = false;
        update cont;
    }

    //Not In Use If not used until 1.1.2024 delete
   /* public static void updateForGefenFlagTest(){
        Set<String> nogaUsernameSet = new Set<String>{'test@test11.com', 'test@test22.com'};
        List<Contact> contToUpdateList = [SELECT Id, Role__c, MobilePhone FROM Contact];

        contToUpdateList[0].Role__c = 'Manager';
        contToUpdateList[1].MobilePhone = '5467678797';

        Test.startTest();
        update contToUpdateList;
        Test.stopTest(); 

        List<Contact> contToAssertList = [SELECT Id, Role__c, MobilePhone, Is_Update_For_Gefen_Flag__c FROM Contact WHERE Noga_Username__c IN: nogaUsernameSet];
        System.assertEquals(true, contToAssertList[0].Is_Update_For_Gefen_Flag__c, 'Is_Update_For_Gefen_Flag didn\'t check');
        System.assertEquals(true, contToAssertList[1].Is_Update_For_Gefen_Flag__c, 'Is_Update_For_Gefen_Flag didn\'t check');
    }*/
    
    @isTest
    public static void publishEventTest(){
        
        Contact cont = [SELECT Id FROM Contact LIMIT 1];
    	DeactivatePortalUser__e dpu = new DeactivatePortalUser__e(UserId__c= cont.Id, isActivate__c = false);
        List<DeactivatePortalUser__e> usersToDeactivate = new List<DeactivatePortalUser__e>{dpu};
            ContactTriggerHelper.publishEvent(usersToDeactivate);
        
    }
}