/*
Task: R-02829
Last Modified By: Avigail Klaiman
Last Modified Date: 27/07/2025
Created By: Gal Zuck
*/
@isTest
public with sharing class CaseMobilityProcess_BatchTest {

    @TestSetup
    static void setup(){
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();

        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;
        
        Account acc2 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc2.ID_BN__c = 'S514007160';
        insert acc2;
      
     Account acc3 = TestDataFactory.createAccount('Supplier', 'TestAccFirst3', 'TestAccLast3');
     acc3.ID_BN__c = 'S514007161';
     insert acc3;
        
     Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;
        
        Settlement__c sett2 = TestDataFactory.createSettlement('testSettlement2');
        insert sett2;
        
        Settlement__c sett3 = TestDataFactory.createSettlement('testSettlement3');
        insert sett3;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc2.Id, sett2.Id, 'DORAD');
        insert supp2;
        
        Supplier_in_Settlement__c supp3 = TestDataFactory.createSupplierInSettlement('testSupp3', acc3.Id, sett3.Id, 'BEZEK');
        insert supp3;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

        Contract__c contr2 = TestDataFactory.createCustomContract('12345678920', supp1.Id);
        insert contr2;
       
        Contract__c contr4 = TestDataFactory.createCustomContract('12345678940', supp1.Id);
        insert contr4;
       
        Contract__c contr3 = TestDataFactory.createCustomContract('12345678930', supp2.Id);
        contr3.Old_Customer_Contract_Number__c = '12345678940';
        insert contr3;
       //חוזה חדש
        Contract__c contr5 = TestDataFactory.createCustomContract('12345678950',supp1.Id);
        insert contr5;
        //חווזה ישן
         Contract__c contr6 = TestDataFactory.createCustomContract('12345678960', supp3.Id);
         contr6.Old_Customer_Contract_Number__c = '12345678950';
         insert contr6;

         Contract__c contr7 = TestDataFactory.createCustomContract('12345678950',supp1.Id);
         contr7.Status__c = 'Inactive';
         insert contr7;
        
         Contract__c contr8 = TestDataFactory.createCustomContract('12345678980', supp2.Id);
        insert contr8;
       
        Meter__c meter = new Meter__c();
        meter.Name = 'testMeter';
        meter.Meter_Type__c = 'Main';
        meter.KVA__c = 10;
        meter.Customer_Contract__c = contr1.Id;
        meter.Meter_Code__c = '1234';
        meter.ShortNumber__c = '12345678';
        meter.MultiplyingFactor__c = 1;
        meter.Voltage__c = 'High';
        insert meter;
       
        Power_of_Attorney__c poa = new Power_of_Attorney__c();
        poa.Signature_Date__c = Date.today().addDays(-10);
        insert poa;
       
       Case cs1 = TestDataFactory.createCase('Approved', System.Date.today());
        cs1.Customer_Contract__c = contr1.Id;
        cs1.RecordTypeId = mobilityRecordTypeId;
        cs1.Requested_Mobility_Date__c = Date.today();


        Case cs2 = TestDataFactory.createCase('Approved', System.Date.today());
        cs2.Customer_Contract__c = contr2.Id;
        cs2.RecordTypeId = mobilityRecordTypeId;
        cs2.Requested_Mobility_Date__c = Date.today();
        cs2.SupplierDeclaration__c = true;
        cs2.POASignatureDateTime__c = Date.newInstance(Date.today().year(), Date.today().month() - 1, 1);

        
        Case cs3 = TestDataFactory.createCase('Approved', System.Date.today());
        cs3.Customer_Contract__c = contr2.Id;
        cs3.Supplier_in_Settlement__c = supp1.Id;
        cs3.RecordTypeId = mobilityRecordTypeId;
        cs3.Requested_Mobility_Date__c = Date.today();
        cs3.SupplierDeclaration__c = true;
        cs3.POASignatureDateTime__c = Date.newInstance(Date.today().year(), Date.today().month() - 1, 1);
        cs3.Comments__c = 'testSameSupplier';

       
        Case cs4 = TestDataFactory.createCase('Approved', System.Date.today());
        cs4.Customer_Contract__c = contr4.Id;
        cs4.Supplier_in_Settlement__c = supp1.Id;
        cs4.RecordTypeId = mobilityRecordTypeId;
        cs4.Requested_Mobility_Date__c = Date.today();
        cs4.SupplierDeclaration__c = true;
        cs4.POASignatureDateTime__c = Date.newInstance(Date.today().year(), Date.today().month() - 1, 1);
        cs4.Comments__c = 'CustomerExchange';
        cs4.Mobility_Due_Customer_Exchange__c=true;
        cs4.PreviousContract__c = contr3.Id;
     
        Case cs5 = TestDataFactory.createCase('Approved', System.Date.today());
        cs5.Customer_Contract__c = contr5.Id;
        cs5.Supplier_in_Settlement__c = supp3.Id;
        cs5.RecordTypeId = mobilityRecordTypeId;
        cs5.Requested_Mobility_Date__c = Date.today();
        cs5.SupplierDeclaration__c = true;
        cs5.POASignatureDateTime__c = Date.newInstance(Date.today().year(), Date.today().month() - 1, 1);
        cs5.Comments__c = 'CustomerExchange2';
        cs5.Mobility_Due_Customer_Exchange__c=true;
        cs5.PreviousContract__c = contr6.Id;

        Case cs6 = TestDataFactory.createCase('Approved', System.Date.today());
        cs6.Customer_Contract__c = contr7.Id;
        cs6.RecordTypeId = mobilityRecordTypeId;
        cs6.Requested_Mobility_Date__c = Date.today();
      
        Case cs7 = TestDataFactory.createCase('Approved', System.Date.today());
        cs7.Customer_Contract__c = contr8.Id;
        cs7.Supplier_in_Settlement__c = supp1.Id; 
        cs7.RecordTypeId = mobilityRecordTypeId;
        cs7.Requested_Mobility_Date__c = Date.today();
        cs7.SupplierDeclaration__c = true;
        cs7.POASignatureDateTime__c = null; 
        cs7.Power_of_Attorney__c = poa.Id; 
        cs7.Comments__c = 'testPowerOfAttorney';

      insert new Case[] {cs1,cs2,cs3,cs4,cs5,cs6,cs7};


        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = cs1.Id;
        
        Request_Per_Meter__c reqPerMeter2 = new Request_Per_Meter__c();
        reqPerMeter2.Name = '1112333444';
        reqPerMeter2.Meter__c = meter.Id;
        reqPerMeter2.Request__c = cs3.Id;
        insert new Request_Per_Meter__c[] {reqPerMeter1,reqPerMeter2};

        Special_arrangement__c specArr1 = new Special_arrangement__c(Customer_Contract__c = contr1.Id, 
                                                                     Type__c = 'Nearness Deal', 
                                                                     End_date__c = null,
                                                                     Created_For_Future_Mobile_Date__c = null);
        insert specArr1;
    }

    @isTest
    public static void CaseMobilityProcessTest() {
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        String jobId = System.schedule('CaseMobilityProcess_Test', '0 10 15 * * ?', new CaseMobilityProcess_Batch());
        Id batchJobId = Database.executeBatch(new CaseMobilityProcess_Batch());
        Test.stopTest();

        List<Special_arrangement__c> specialArrangementForAssertList = [SELECT Id, End_date__c FROM Special_arrangement__c LIMIT 1];
        List<Contract__c> contractForAssertList = [SELECT Id, Supplier_License__c FROM Contract__c LIMIT 1];
        List<Request_Per_Meter__c> rPMForAssertList = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = '111222333444'];
        List<Case> caseForAssertList = [SELECT Id, Requested_Mobility_Date__c, Supplier_in_Settlement__c, StatusReason__c FROM Case LIMIT 1];
        Case csSameSupplier = [SELECT Id, Supplier_in_Settlement__c, StatusReason__c FROM Case WHERE Comments__c = 'testSameSupplier'];
        Request_Per_Meter__c rPMForReject = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = '1112333444'];
        Case csCustomerExchange = [SELECT Id, Supplier_in_Settlement__c, StatusReason__c, Status FROM Case WHERE Comments__c = 'CustomerExchange'];
         Case csCustomerExchange2 = [SELECT Id, Supplier_in_Settlement__c, StatusReason__c,Customer_Contract__r.Supplier_License__c,PreviousContract__r.Supplier_License__c, Status FROM Case WHERE Comments__c = 'CustomerExchange2'];
      
        Assert.areEqual((caseForAssertList[0].Requested_Mobility_Date__c).addDays(-1), specialArrangementForAssertList[0].End_date__c, 'Requested Mobility Date wasn\'t updated.');
        Assert.areEqual((caseForAssertList[0].Supplier_in_Settlement__c), contractForAssertList[0].Supplier_License__c, 'Supplier License wasn\'t updated.');
        Assert.areEqual('Moved Successfully', rPMForAssertList[0].Status__c, 'Status wasn\'t updated.');
        Assert.areEqual('Rejected', rPMForReject.Status__c, 'Status wasn\'t updated.');
        Assert.areEqual('Mobility Process Completed', caseForAssertList[0].StatusReason__c, 'Status Reason wasn\'t updated.');
        Assert.areEqual('Contract exists for this supplier', csSameSupplier.StatusReason__c, 'Status Reason wasn\'t updated.');
        System.debug('statusssssReasonnnn222'+csCustomerExchange.StatusReason__c);
        Assert.areEqual('Invalid Supplier', csCustomerExchange.StatusReason__c, 'Status Reason wasn\'t updated.');
        Assert.areEqual('Close', csCustomerExchange.Status, 'Status wasn\'t updated.');
         System.debug('statusssss'+csCustomerExchange2.Status);
         System.debug('statusssssReasonnnn'+csCustomerExchange2.StatusReason__c);
         System.debug('supplierrr'+csCustomerExchange2.Supplier_in_Settlement__c);
         System.debug('suppliercontract'+csCustomerExchange2.PreviousContract__r.Supplier_License__c);
         
        Assert.areEqual('Mobility Completed', csCustomerExchange2.Status, 'Status wasn\'t updated.');
        Assert.areEqual('Mobility Process Completed', csCustomerExchange2.StatusReason__c, 'Status Reason wasn\'t updated.');
        
      
       
        
    }
    
    @isTest
    public static void CaseFromApprovedMobilityProcessTest() {
        Datetime todayDT = System.now();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        Id batchJobId = Database.executeBatch(new CaseMobilityProcess_Batch(todayDT));
        Test.stopTest();
       
       
    }}