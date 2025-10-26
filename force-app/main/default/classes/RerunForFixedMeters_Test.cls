/*
Task: R-02634
Last Modified By: Avigail Klaiman
Last Modified Date: 30/03/2025
Created By: Dana
*/
@isTest
public with sharing class RerunForFixedMeters_Test {

    @TestSetup
    static void Setup(){
        Id caseInformationRTId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();

        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;
        
        Contact cont1 = TestDataFactory.createContact(acc1.Id, '123658749');
        cont1.Noga_Username__c = 'noga@noemail.com';
        insert cont1;
        
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
       
       Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(
            Request_Type__c = 'Mobility', 
            Application_Contact_Reference__c = cont1.Id, 
            Request_Date__c = System.now(), 
            Supplier_in_Settlement__c = supp1.Id
            );
        insert supplApp;
       
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        contr1.Supplier_License__c = null;
        
        Contract__c contr2 = contr1.clone();
        contr2.Name = '12345678911';
        insert new List<Contract__c>{contr1, contr2};
        
        Power_of_Attorney__c poa1 = new Power_of_Attorney__c(
            Name = 'PoA1',
            Last_Date_to_Sign__c = Date.today());
        insert poa1;

        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = contr1.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';

        Meter__c meter2 = meter.clone();
        meter2.Name = 'testMeter2';
        meter2.ShortNumber__c = '12345679';
        meter2.Meter_Type__c = 'Neto';
        meter2.Status__c = 'Valid';
        
        Meter__c meter3 = meter.clone();
        meter3.Customer_Contract__c = contr2.Id;
        meter3.Status__c = 'Not exist';
        insert new List<Meter__c>{meter, meter2, meter3};

        Case cs1 = TestDataFactory.createCase('In Review', System.Date.today());
        cs1.Comments__c = 'testCase1';
        cs1.Supplier_Application__c = supplApp.Id;
        cs1.Customer_Contract__c = contr1.Id;
        cs1.Contract_Number__c = '12345678910';
        cs1.Identification_Number__c = '233125483';
        cs1.StatusReason__c = 'At least 1 Meter is Not Exist';
        cs1.RecordTypeId = mobilityRecordTypeId;
        cs1.Power_of_Attorney__c = poa1.Id;
        cs1.EndDateforManualReevaluation__c = System.today();
        
      
        Case cs2 = cs1.clone();
        cs2.Comments__c = 'testCase2';
        cs2.StatusReason__c = 'At Least 1 Meter Without Continuous Registration Capabilities';
       
        Case cs3 = cs1.clone();
        cs3.Comments__c = 'testCase3';
        cs3.Customer_Contract__c = contr2.Id;
        insert new List<Case>{cs1, cs2, cs3};

        
        
        
        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Request__c = cs1.Id;
        reqPerMeter1.Status__c = 'In Process';

        Request_Per_Meter__c reqPerMeter2 = reqPerMeter1.clone();
        reqPerMeter2.Name = '222333444555';
        reqPerMeter2.Meter__c = meter2.Id;
        insert new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2};
    }
    
    @isTest
    public static void RerunForFixedMetersTest() {
        Test.startTest();
        Id apexJobId = System.enqueueJob(new RerunForFixedMeters_Queue());
        Test.stopTest();

        String reevaluationReason = System.Label.Reevaluation_Reason_Fixed_Meter;
        Set<String> caseNamesSet = new Set<String>{'testCase1', 'testCase2', 'testCase3'};
        Set<String> rpmNamesSet = new Set<String>{'111222333444', '222333444555'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRPMMap = new Map<String, Request_Per_Meter__c>();

        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, Reevaluation_Reason__c FROM Case WHERE Comments__c IN: caseNamesSet]){
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
     
        for (Case cs : [SELECT Id, Comments__c, Status, StatusReason__c, Reevaluation_Reason__c FROM Case WHERE Comments__c IN: caseNamesSet]) {
    caseNameToCaseMap.put(cs.Comments__c, cs);
  
}
        for (Request_Per_Meter__c rpm : [SELECT Id, Name, Status__c FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]){
            rpmNameToRPMMap.put(rpm.Name, rpm);
        }
    
        Assert.areEqual(reevaluationReason, caseNameToCaseMap.get('testCase1').Reevaluation_Reason__c, 'Case Reevaluation_Reason__c wasn\'t updated.');
        
        Assert.areEqual('New', rpmNameToRPMMap.get('111222333444').Status__c, 'RPM status wasn\'t updated.');
        Assert.areEqual('Pending Approval', rpmNameToRPMMap.get('222333444555').Status__c, 'RPM status wasn\'t updated.');
    }
}