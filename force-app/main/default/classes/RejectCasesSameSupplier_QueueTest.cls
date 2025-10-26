@isTest
public with sharing class RejectCasesSameSupplier_QueueTest {

    private static Business_Days_Calculation__c businessDaysCalculation = Business_Days_Calculation__c.getInstance();

    @TestSetup
    static void TestSetup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        
        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S234323456';
        insert acc1;
        
        Account acc2 = TestDataFactory.createBusinessAccount('Business', 'TestAccFirst2', 'TestAccLast2', '234323123');
        insert acc2;

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;

        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        contr1.Future_End_Deal_Date__c = businessDaysCalculation.Initial_Mobility_Date__c;
        contr1.Future_Mobility_Date__c = businessDaysCalculation.Initial_Mobility_Date__c;
        contr1.ID_BN_of_Future_Supplier__c = acc1.ID_BN__c;
        insert contr1;

        Contract__c contr2 = TestDataFactory.createCustomContract('12345678920', supp1.Id);
        contr2.Future_End_Deal_Date__c = Date.today().addMonths(2);
        contr2.Future_Mobility_Date__c = Date.today().addMonths(2);
        insert contr2;

        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Process',
            LastDatetoSignPOA__c = Date.today().addDays(-1),
            Customer_Contract__c = contr1.Id,
            AccountId = acc1.Id,
            End_Customer__c = acc2.Id,
            Supplier_in_Settlement__c = supp1.Id);

        Case cs2 = new Case(
            Comments__c = 'cs2',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Review',
            LastDatetoSignPOA__c = Date.today().addDays(-1),
            Customer_Contract__c = contr2.Id,
            AccountId = acc1.Id,
            Supplier_in_Settlement__c = supp1.Id);
        
        Case cs3 = new Case(
            Comments__c = 'cs3',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'Approved',
            LastDatetoSignPOA__c = Date.today().addDays(-1),
            Customer_Contract__c = contr1.Id,
            AccountId = acc1.Id,
            End_Customer__c = acc2.Id,
            Supplier_in_Settlement__c = supp1.Id);

        insert new List<Case>{cs1, cs2, cs3};
    }

    @isTest
    public static void RejectCasesSameSupplier(){
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        System.enqueueJob(new RejectCasesSameSupplier_Queue());
        String jobId = System.schedule('RejectCasesSameSupplier_Test', '0 10 15 * * ?', new RejectCasesSameSupplier_Sched());
        Test.stopTest();
        
        Set<String> caseNamesSet = new Set<String>{'cs1', 'cs2', 'cs3'};
		Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
		for (Case cs : [SELECT Id, Status, StatusReason__c, Comments__c FROM Case WHERE Comments__c IN: caseNamesSet]){
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }

       	System.assertEquals('Close', caseNameToCaseMap.get('cs1').Status);
        System.assertEquals('Contract exists for this supplier', caseNameToCaseMap.get('cs1').StatusReason__c);  
        
        System.assertEquals('Close', caseNameToCaseMap.get('cs2').Status);
        System.assertEquals('Contract exists for this supplier', caseNameToCaseMap.get('cs2').StatusReason__c); 
        
        System.assertEquals('Approved', caseNameToCaseMap.get('cs3').Status);
    }
}