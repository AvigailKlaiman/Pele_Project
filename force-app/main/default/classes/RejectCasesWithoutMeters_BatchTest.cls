@isTest
public with sharing class RejectCasesWithoutMeters_BatchTest {

    @TestSetup
    static void setup(){
        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;
        
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }
    
    @isTest
    static void makeEdditionalDataForSetup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name = 'TestAccFirst1 TestAccLast1'];

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
      

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            // Application_Contact_Reference__c = cont1.Id, 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            // Status__c = 'In Progress', 
            Supplier_in_Settlement__c = supp1.Id
        	);
        insert supplApp;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;
        
        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'New',
            Supplier_in_Settlement__c = supp1.Id,
            Requested_Mobility_Date__c = Date.today(),
            Update_Date_Check_7_Days_Before_Mobility__c = Date.today().addDays(-7),
            Fictitious_Date_for_Scheduled_Flow__c = Date.today(),
            Customer_Contract__c = contr1.Id);
        insert cs1;
    }

    @isTest
    public static void RejectCasesWithoutMetersTest() {
        makeEdditionalDataForSetup();
        Test.startTest();
        RejectCasesWithoutMeters_Batch rejectCasesWithoutMeters = new RejectCasesWithoutMeters_Batch();
        String jobId = System.schedule('Reject Cases Without Meters Batch TEST', '0 10 15 * * ?', rejectCasesWithoutMeters);
        Id batchJobId = Database.executeBatch(new RejectCasesWithoutMeters_Batch());
        Test.stopTest();

        List<Case> casesForAssertList = [SELECT Id, Comments__c, Status, StatusReason__c FROM Case WHERE Comments__c = 'cs1' LIMIT 1];

        System.assertEquals('Close', casesForAssertList[0].Status);
        System.assertEquals('Not all mandatory fields have comed', casesForAssertList[0].StatusReason__c);
    }
}