//!important : this class not in used, replaced by POACancelForExpSignatureRange_Test

@isTest
public with sharing class POACancelForExpSignatureRange_QueueTest {

    @TestSetup
    static void setup(){
        Account acc1 = TestDataFactory.createBusinessAccount('Supplier', 'TestAccFirst1', 'TestAccLast1', '234323456');
        insert acc1;
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        cont1.Portal_User__c = true;
        insert cont1;
    }

    @isTest
    static void makeEdditionalDataForSetup() {
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;

        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

        Power_of_Attorney__c poa1 = new Power_of_Attorney__c (Supplier__c = acc1.Id, Name = 'POA1', Last_Date_to_Sign__c = Date.today().addDays(-1), Status__c = 'Approved & Signed', Type_of_Request__c = 'Mobility');

        Power_of_Attorney__c poa2 = poa1.clone();
        poa2.Name = 'POA2';
        poa2.Status__c = 'New';

        Power_of_Attorney__c poa5 = poa1.clone();
        poa5.Name = 'POA5';
        poa5.Type_of_Request__c = 'Information';

        insert new List<Power_of_Attorney__c>{poa1, poa2, poa5};

        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Process',
            StatusReason__c = 'In POA process',
            LastDatetoSignPOA__c = Date.today().addDays(-1),
            Supplier_in_Settlement__c = supp1.Id,
            Customer_Contract__c = contr1.Id,
            Power_of_Attorney__c = poa1.Id,
            //SupplierDeclaration__c = true,
            Mobility_Sign_Check__c = 'Win');

        Case cs3 = cs1.clone(false, true, false, false);
        cs3.Comments__c = 'cs3';
        cs3.LastDatetoSignPOA__c = null;
        cs3.Power_of_Attorney__c = poa2.Id;

        Case cs6 = cs1.clone(false, true, false, false);
        cs6.Comments__c = 'cs6';
        cs6.SupplierDeclaration__c = true;
        cs6.Power_of_Attorney__c = null;
        cs6.POASignatureDateTime__c = null;

        Case cs7 = cs1.clone(false, true, false, false);
        cs7.Comments__c = 'cs7';
        cs7.Power_of_Attorney__c = poa5.Id;

        insert new List<Case>{cs1, cs3, cs6, cs7};
    }

    @isTest
    public static void POACancelForExpSignatureRangeTest_On() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        String jobId = System.schedule('POACancelForExpSignatureRange_Test', '0 10 15 * * ?', new POACancelForExpSignatureRange_Sched());
        System.enqueueJob(new POACancelForExpSignatureRange_Queue());
        Test.stopTest();

        Set<String> caseNamesSet = new Set<String>{'cs3', 'cs6', 'cs7'};
        Set<String> poaNamesSet = new Set<String>{'POA2', 'POA5'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Power_of_Attorney__c> poaNameToPOAMap = new Map<String, Power_of_Attorney__c>();
        
        for (Case cs : [SELECT Id, Status, StatusReason__c, Comments__c FROM Case WHERE Comments__c IN: caseNamesSet]){
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }

        for (Power_of_Attorney__c poa : [SELECT Name, Status__c FROM Power_of_Attorney__c WHERE Name IN: poaNamesSet]) {
            poaNameToPOAMap.put(poa.Name, poa);
        }

        System.assertEquals('Power of Attorney Failed', caseNameToCaseMap.get('cs3').StatusReason__c);
        System.assertEquals('Power of Attorney Failed', caseNameToCaseMap.get('cs6').StatusReason__c);
        System.assertEquals('In POA process', caseNameToCaseMap.get('cs7').StatusReason__c);

        System.assertEquals('Expired', poaNameToPOAMap.get('POA2').Status__c);
        System.assertEquals('Approved & Signed', poaNameToPOAMap.get('POA5').Status__c); 
    }
}