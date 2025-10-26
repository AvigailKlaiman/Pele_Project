@isTest 
public class ContactDetailsSupplierReTriggerTest {
 	@TestSetup
    static void setup() {
        Account acct = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc1', 'Test1', '333910099');
        acct.Name = 'Acct';
        Account acctIEC = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc2', 'Test2', '337639751');
        acctIEC.Name = 'AcctIEC';
        
        Account customer = TestDataFactory.createAccount('Private', 'TestCustomer', 'TestLastName');
        customer.ID_BN__c = '225254549';
        insert new List<Account>{acct, acctIEC, customer};
            
        acct.CreateQueue__c = true;
        update acct;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {
        Id SupplierRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('SupplierContact').getRecordTypeId();
       	Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id businessContactRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Business_Customer_Contact').getRecordTypeId();
        
        Account acct = [SELECT Id, Name, CreateQueue__c FROM Account WHERE Name='Acct'];
        Account acctIEC = [SELECT Id, Name FROM Account WHERE Name='AcctIEC'];

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1',acct.Id,settl.Id,'DORADS');
        Supplier_in_Settlement__c suppIEC = TestDataFactory.createSupplierInSettlement('testSupp2',acctIEC.Id,settl.Id,'IECIL');
        insert new List<Supplier_in_Settlement__c>{supp1,suppIEC};

 		Contact contact = TestDataFactory.createContact(acct.Id, '325333078');
        contact.RecordTypeId = businessContactRTId;
        contact.Email = 'contTest@testmail.com';
        contact.MobilePhone = '0547421178';
        insert contact;
        
        Contact_Details__c contDet = new Contact_Details__c();
        contDet.Contact__c = contact.Id;
        contDet.Email__c = 'dif12234@mail.com';
        contDet.Mobile__c = '0546310067';
        contDet.Contact_Record_ID__c = contact.Id;
         
        Contact_Details__c contDet2 = new Contact_Details__c();
        contDet2.Contact__c = contact.Id;
        contDet2.Email__c = 'dif12234@mail.com';
        contDet2.Mobile__c = '0547987614';
        contDet2.Contact_Record_ID__c = contact.Id;
        insert new List<Contact_Details__c>{contDet,contDet2};
         
        Contract__c customerContract = new Contract__c();
        customerContract.Status__c = 'Active';
        insert customerContract;
         
        Case homeCase = TestDataFactory.createCase('In Process', Date.today());
        homeCase.Contact_Email__c = 'dif12234@mail.com';
        homeCase.Customer_Contract__c = customerContract.Id;
        homeCase.RecordTypeId = mobilityRecordTypeId;
        homeCase.StatusReason__c = 'After Approved Power of Attorney';
        homeCase.Consumer_Type__c = 'Home';
        homeCase.AccountId=acct.id;
        insert homeCase;
    }
    
    @isTest 
    static void testOwnerAssociationWithQueueId() {
        makeEdditionalDataForSetup();
        Account acct = [SELECT Id, CreateQueue__c, SupplierQueueId__c FROM Account WHERE Name = 'Acct' LIMIT 1];
        Account acctIEC = [SELECT Id, CreateQueue__c, SupplierQueueId__c FROM Account WHERE Name = 'AcctIEC' LIMIT 1];
        Account customer = [SELECT Id, CreateQueue__c,ID_BN__c FROM Account WHERE Name = 'TestCustomer TestLastName' LIMIT 1];
        Case homeCase=[SELECT id, AccountId FROM Case WHERE Consumer_Type__c = 'Home' LIMIT 1];
        Contact_Details__c contDet =[SELECT id FROM Contact_Details__c WHERE Mobile__c = '0546310067' LIMIT 1 ];
        Contact_Details__c contDet2=[SELECT id FROM Contact_Details__c WHERE Mobile__c = '0547987614' LIMIT 1 ];
        
        Contact_Details_Supplier_and_customer_Re__c cdsacr = new Contact_Details_Supplier_and_customer_Re__c();
        cdsacr.Supplier__c = homeCase.AccountId;
        cdsacr.Customer__c = customer.Id;
        cdsacr.Contact_Details__c = contDet.Id;
        Contact_Details_Supplier_and_customer_Re__c cdsacrIEC = new Contact_Details_Supplier_and_customer_Re__c();
        cdsacrIEC.Supplier__c = null;
        cdsacrIEC.Customer__c = customer.Id;
        cdsacrIEC.Contact_Details__c = contDet2.Id;
    
        Test.startTest();
        insert new List<Contact_Details_Supplier_and_customer_Re__c>{cdsacr, cdsacrIEC};
        Test.stopTest();

        List<Contact_Details_Supplier_and_customer_Re__c> cdsacrAfterInsertLst = [SELECT id, OwnerId,Supplier__c FROM Contact_Details_Supplier_and_customer_Re__c];
        System.debug('cdsacrAfterInsertLst: ' + cdsacrAfterInsertLst);
        
        for(Contact_Details_Supplier_and_customer_Re__c cds : cdsacrAfterInsertLst){
            if(cds.Supplier__c == null){
				System.assertEquals(Label.PELE_Automation_ID, cds.OwnerId, 'OwnerId should be set to PELE_Automation_ID');
            }else{
                System.assertEquals(acct.SupplierQueueId__c, cds.OwnerId, 'OwnerId should be set to the supplier');
            }
        }
		//System.debug('cdsacr.OwnerId'+cdsacr1.OwnerId);
       // System.debug('cdsacrIEC.OwnerId'+cdsacrIEC.OwnerId);
       // System.assertNotEquals(null,cdsacr.OwnerId, 'OwnerId shouldn\'t be null.');
    }
}