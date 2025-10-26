@isTest
public with sharing class LCSupplierApplication_QueueTest {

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
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
    	Id endDealRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_Deal').getRecordTypeId();
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        Settlement__c sett2 = settl.clone();
        sett2.Name = 'testSettlement2';
        insert new List<Settlement__c>{settl, sett2};

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc1.Id, sett2.Id, 'DORADS');
        insert new List<Supplier_in_Settlement__c>{supp1, supp2};
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        Contract__c contr2 = TestDataFactory.createCustomContract('12345678911', supp1.Id);
        Contract__c contr3 = TestDataFactory.createCustomContract('12345678912', supp2.Id);
        contr3.Private__c = false;
        insert new List<Contract__c>{contr1, contr2, contr3};

        Meter__c meter1 = TestDataFactory.createMeter(contr1.Id, 'meter1');
        meter1.MeterSettlementType__c = '171';
        
        Meter__c meter2 = meter1.clone(false, true, false, false);
        meter2.Name = 'meter2';
        meter2.MeterSettlementType__c = '195';
        
        List<Meter__c> meterList = new List<Meter__c>{meter1, meter2};
        insert meterList;
        
        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'On Hold',
            Supplier_in_Settlement__c = supp1.Id,
            Requested_Mobility_Date__c = Date.today(),
            Update_Date_Check_7_Days_Before_Mobility__c = Date.today().addDays(-7),
            Fictitious_Date_for_Scheduled_Flow__c = Date.today(),
            Deal_Start_Date__c = Date.today().addMonths(2).addDays(-5),
            Customer_Contract__c = contr1.Id);
        
        Case cs2 = cs1.clone();
        cs2.Comments__c = 'cs2';
    	cs2.RecordTypeId = endDealRecordTypeId;
        cs2.Supplier_in_Settlement__c = supp2.Id;
        cs2.Deal_Start_Date__c = null;
        cs2.Requested_End_Deal_Date__c = Date.today().addDays(3);
        cs2.Customer_Contract__c = contr2.Id;
        insert new List<Case>{cs1, cs2};
        
        List<Case> caseListAfterInsert = [SELECT Id, Comments__c, Status, Record_Type_Name__c, Requested_End_Deal_Date__c FROM Case WHERE Comments__c = 'cs2'];
        System.debug('##caseListAfterInsert==> ' + caseListAfterInsert);
        
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Status__c = 'On Hold',
            Meter__c = meter1.Id,
            Request__c = cs1.Id,
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone();
        rpm2.Name = 'rpm2';
        rpm2.Request__c = cs2.Id;
        insert new List<Request_Per_Meter__c>{rpm1, rpm2};
        
        List<Request_Per_Meter__c> rpmListAfterInsert = [SELECT Id, Name, Status__c, Request__c, Request__r.Comments__c, Request__r.Requested_End_Deal_Date__c FROM Request_Per_Meter__c WHERE Request__r.Status = 'On Hold' AND Request__r.Record_Type_Name__c = 'End Deal' AND Request__r.Requested_End_Deal_Date__c = THIS_MONTH];
        System.debug('##rpmListAfterInsert==> ' + rpmListAfterInsert);
        
        List<Case> caseListAfterInsert2 = [SELECT Id, Comments__c, Status, Record_Type_Name__c, Requested_End_Deal_Date__c FROM Case WHERE Deal_Start_Date__c = NEXT_N_MONTHS:2];
        System.debug('##caseListAfterInsert2==> ' + caseListAfterInsert);
    }
    
    @isTest
    public static void LCSupplierApplicationMobilityTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Supplier_in_Settlement__c supp1 = [SELECT Id, Name FROM Supplier_in_Settlement__c WHERE Name = 'testSupp1'];

        Submission_Date__c sd1 = new Submission_Date__c(
        	First_date_for_Mobility_Submission__c = Date.today().addDays(-1), 
        	Last_date_for_Mobility_Submission__c = Date.today().addDays(1),
        	Month_Year__c = Date.today().toStartOfMonth());
        insert sd1;

        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            Submission_Date__c = sd1.Id,
            Supplier_in_Settlement__c = supp1.Id);
        insert supplApp;

        Test.startTest();
        String jobId = System.schedule('LC Supplier Application Batch Schedule', '0 10 15 * * ?', new LCSupplierApplication_QueueSched());
        Test.stopTest();
    }

    @isTest
    public static void LCSupplierApplicationEndDealTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Supplier_in_Settlement__c supp2 = [SELECT Id, Name FROM Supplier_in_Settlement__c WHERE Name = 'testSupp2'];

        Submission_Date__c sd2 = new Submission_Date__c(
            First_Date_to_End_Deal_Submission__c = Date.today().addDays(-1),
            Last_Date_to_End_Deal_Submission__c = Date.today().addDays(1),
        	Month_Year__c = Date.today().toStartOfMonth());
        insert sd2;

        Supplier_Application__c supplApp2 = new Supplier_Application__c(
            Request_Type__c = 'End Deal', 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            Submission_Date__c = sd2.Id,
            Supplier_in_Settlement__c = supp2.Id);
        insert supplApp2;

        Test.startTest();
        String jobId = System.schedule('LC Supplier Application Batch Schedule', '0 10 15 * * ?', new LCSupplierApplication_QueueSched());
        Test.stopTest();
    }
}