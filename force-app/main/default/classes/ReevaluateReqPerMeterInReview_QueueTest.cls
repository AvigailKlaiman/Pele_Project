@isTest
public with sharing class ReevaluateReqPerMeterInReview_QueueTest {

    @TestSetup
    static void setup() {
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
        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
        // Submission_Date__c sd1 = new Submission_Date__c(
        //     First_date_for_Mobility_Submission__c = Date.today().addDays(-1), 
        //     Last_date_for_Mobility_Submission__c = Date.today().addDays(1),
        //     Month_Year__c = Date.today().addMonths(1).toStartOfMonth(),
        //     SLA_Date_Before_Mobility__c = Date.today());
        // insert sd1;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc1.Id, System.Label.New_Settlement_ID, 'DORADS');
        Supplier_in_Settlement__c supp3 = TestDataFactory.createSupplierInSettlement('testSupp3', acc1.Id, settl.Id, 'BOBR');
        
        List<Supplier_in_Settlement__c> supList = new List<Supplier_in_Settlement__c>{supp1, supp2, supp3};
        insert supList;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            Supplier__c = acc1.Id,
            Request_Date__c = System.now(), 
            Supplier_in_Settlement__c = supp1.Id);
        insert supplApp;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        Contract__c contr2 = TestDataFactory.createCustomContract('12345678911', supp1.Id);
        Contract__c contr3 = TestDataFactory.createCustomContract('12345678912', supp2.Id);
        contr3.Private__c = false;
        Contract__c contr4 = TestDataFactory.createCustomContract('12345678913', supp3.Id);
        
        List<Contract__c> contrList = new List<Contract__c>{contr1, contr2, contr3, contr4};
        insert contrList;

        Meter__c meter1 = TestDataFactory.createMeter(contr1.Id, 'meter1');
        meter1.Meter_Type__c = 'Main';
        meter1.MeterSettlementType__c = '171';
        
        Meter__c meter2 = meter1.clone(false, true, false, false);
        meter2.Name = 'meter2';
        meter2.MeterSettlementType__c = '195';
        
        Meter__c meter3 = meter1.clone(false, true, false, false);
        meter3.Name = 'meter3';
        
        Meter__c meter4 = meter1.clone(false, true, false, false);
        meter4.Name = 'meter4';
        meter4.Meter_Type__c = 'Main';
        meter4.Status__c = 'Not Valid- Remote Reading Removed';
        
        Meter__c meter5 = meter1.clone(false, true, false, false);
        meter5.Name = 'meter5';
        meter5.Meter_Type__c = 'Main';
        meter5.Status__c = 'Not exist';
        
        Meter__c meter6 = meter1.clone(false, true, false, false);
        meter6.Name = 'meter6';
        meter6.Continuous_Registration__c = 'Valid';
        
        Meter__c meter7 = meter1.clone(false, true, false, false);
        meter7.Name = 'meter7';
        meter7.Status__c = 'Valid';
        
        Meter__c meter8 = meter1.clone(false, true, false, false);
        meter8.Name = 'meter8';
        
        Meter__c meter9 = meter1.clone(false, true, false, false);
        meter9.Name = 'meter9';
        meter9.MeterReadType__c='1';
        
        List<Meter__c> meterList = new List<Meter__c>{meter1, meter2, meter3, meter4, meter5, meter6, meter7, meter8,meter9};
        insert meterList;
        
        Case cs1 = new Case(
            Comments__c = 'cs1',
            RecordTypeId = mobilityRecordTypeId,
            Status = 'In Review',
            StatusReason__c = 'At Least One Meter is being Set Up in IEC Systems',
            Supplier_in_Settlement__c = supp1.Id,
            // Requested_Mobility_Date__c = Date.today(),
            // Update_Date_Check_7_Days_Before_Mobility__c = Date.today().addDays(-7),
            // Fictitious_Date_for_Scheduled_Flow__c = Date.today(),
            Customer_Contract__c = contr1.Id);
        
        Case cs2 = cs1.clone(false, true, false, false);
        cs2.Comments__c = 'cs2';
        cs2.StatusReason__c = 'At Least 1 Meter Without Continuous Registration Capabilities';
        cs2.Supplier_in_Settlement__c = supp2.Id;
        cs2.Customer_Contract__c = contr2.Id;
        
        Case cs3 = cs2.clone(false, true, false, false);
        cs3.Comments__c = 'cs3';
        cs3.StatusReason__c = 'Basic Meter for Private Customer';
        cs3.Customer_Contract__c = contr4.Id;
        
        Case cs4 = cs2.clone(false, true, false, false);
        cs4.Comments__c = 'cs4';
        cs4.StatusReason__c = 'At least 1 Meter is Not Exist';
        cs4.Customer_Contract__c = contr2.Id;
        
        Case cs5 = cs4.clone(false, true, false, false);
        cs5.Comments__c = 'cs5';
        cs5.StatusReason__c = 'Least one of meters an incompatibility was found in type of meter assembly';
        
        Case cs6 = cs2.clone(false, true, false, false);
        cs6.Comments__c = 'cs6';
        
        Case cs7 = cs2.clone(false, true, false, false);
        cs7.Comments__c = 'cs7';
        cs7.StatusReason__c = 'At least 1 Meter is Not Exist';
        
        Case cs8 = cs2.clone(false, true, false, false);
        cs8.Comments__c = 'cs8';
        cs8.StatusReason__c = 'At least 1 Meter Doesnt Have Remote Reading Capabilities Due To Technical Issues';
        
        Case cs9 = cs2.clone(false, true, false, false);
        cs9.Comments__c = 'cs9';
        cs9.StatusReason__c = 'Awaiting Read Type from IEC';
        
        List<Case> csList = new List<Case>{cs1, cs2, cs3, cs4, cs5, cs6, cs7, cs8,cs9};
        insert csList;
        
        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Meter__c = meter1.Id,
            Request__c = cs1.Id,
            Status__c = 'Pending Approval',
            Indication_Of_Meter_Replacement__c = false,
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone(false, true, false, false);
        rpm2.Name = 'rpm2';
        rpm2.MeterSettlementType__c = '195';
        rpm2.Request__c = cs2.Id;
        rpm2.Status__c = 'New';
        
        Request_Per_Meter__c rpm3 = rpm2.clone(false, true, false, false);
        rpm3.Name = 'rpm3';
        rpm3.Meter__c = meter2.Id;
        rpm3.Request__c = cs3.Id;
        rpm3.Status__c = 'In Process';
        
        Request_Per_Meter__c rpm4 = rpm2.clone(false, true, false, false);
        rpm4.Name = 'rpm4';
        rpm4.Meter__c = meter3.Id;
        rpm4.Request__c = cs4.Id;
        rpm4.MeterSettlementType__c = '';
        
        Request_Per_Meter__c rpm5 = rpm4.clone(false, true, false, false);
        rpm5.Name = 'rpm5';
        rpm5.Meter__c = meter4.Id;
        rpm5.Request__c = cs5.Id;
        
        Request_Per_Meter__c rpm6 = rpm5.clone(false, true, false, false);
        rpm6.Name = 'rpm6';
        rpm6.Meter__c = meter6.Id;
        rpm6.Request__c = cs6.Id;
        
        Request_Per_Meter__c rpm7 = rpm5.clone(false, true, false, false);
        rpm7.Name = 'rpm7';
        rpm7.Meter__c = meter7.Id;
        rpm7.Request__c = cs7.Id;
        
        Request_Per_Meter__c rpm8 = rpm5.clone(false, true, false, false);
        rpm8.Name = 'rpm8';
        rpm8.Meter__c = meter8.Id;
        rpm8.Request__c = cs8.Id;
        
        Request_Per_Meter__c rpm9 = rpm5.clone(false, true, false, false);
        rpm9.Name = 'rpm9';
        rpm9.Meter__c = meter9.Id;
        rpm9.Request__c = cs9.Id;
      
        List<Request_Per_Meter__c> rpmList = new List<Request_Per_Meter__c>{rpm1, rpm2, rpm3, rpm4, rpm5, rpm6, rpm7, rpm8,rpm9};
        insert rpmList;
    }
    
    //Test when Basic_Meter_On_Off label = 'Off'.
    @isTest
    public static void CaseApproveMobilityProcessTest(){
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        String jobId = System.schedule('CaseApproveMobilityProcess_Test', '0 10 15 * * ?', new ReevaluateReqPerMeterInReview_Sched());
        System.enqueueJob(new ReevaluateReqPerMeterInReview_Queue('Off'));
        Test.stopTest();
        
        Set<String> casesNamesSet = new Set<String>{'cs1', 'cs5', 'cs6', 'cs7', 'cs8'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm5', 'rpm6', 'rpm7', 'rpm8'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();

        for (Case cs : [SELECT Comments__c, Last_S2_Run__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT LastModifiedDate, Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }
        
        System.debug('TEST_caseNameToCaseMap_Off==> ' + caseNameToCaseMap);
        System.debug('TEST_caseNameToCaseMap_Off==> ' + rpmNameToRpmMap);
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs1').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs5').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs6').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs7').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs8').Last_S2_Run__c.Date());

        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm1').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm5').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm6').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm7').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm8').Status__c);
    }

    //Test when Basic_Meter_On_Off label = 'On'.
    @isTest
    public static void CaseApproveMobilityProcessForBasicMetersTest(){
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        System.enqueueJob(new ReevaluateReqPerMeterInReview_Queue('On'));
        Test.stopTest();

        Set<String> casesNamesSet = new Set<String>{'cs1', 'cs2', 'cs3', 'cs4', 'cs5','cs9'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm2', 'rpm3', 'rpm4', 'rpm5','rpm9'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();

        for (Case cs : [SELECT Comments__c, Last_S2_Run__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT LastModifiedDate, Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }        
        
        System.debug('TEST_caseNameToCaseMap_On==> ' + caseNameToCaseMap);
        System.debug('TEST_rpmNameToRpmMap_On==> ' + rpmNameToRpmMap);
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs1').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs2').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs3').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs4').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs5').Last_S2_Run__c.Date());
        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cs9').Last_S2_Run__c.Date());

        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm1').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm2').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm3').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm4').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm5').Status__c);
        Assert.areNotEqual('Rejected', rpmNameToRpmMap.get('rpm9').Status__c);
    }
}