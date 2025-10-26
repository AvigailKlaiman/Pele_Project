/*
Task:R-02634
Last Modified By:Avigail Klaiman
Last Modified Date: 04/03/2025
Created By: Dana
*/
@isTest
public with sharing class RerunStuckRequestsForInterfaces_Test {

    @TestSetup
    static void Setup(){
        Id contPrivateRTId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Private_Customer_Contact').getRecordTypeId();
        
        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        insert acc1;
        
        Contact cont = TestDataFactory.createContact(acc1.Id, '339944688');
        cont.RecordTypeId = contPrivateRTId;
        cont.FirstName = 'שי';
        cont.LastName = 'כהן';
        cont.Email = 'contTest@testmail.com';
        cont.MobilePhone = '0547421178';
        cont.Noga_Username__c = 'noga@noemail.com';
        cont.Portal_User__c = true;
        insert cont;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Date today = Date.today();

        Account acc1 = [SELECT Id, Name FROM Account WHERE Name='TestAccFirst1 TestAccLast1'];
        Contact cont = [SELECT Id, FirstName, LastName, Email, MobilePhone, ID__c FROM Contact WHERE Noga_Username__c = 'noga@noemail.com'];
        
       
        Settlement__c settl = TestDataFactory.createSettlement('testSettlement1');
        insert settl;

        Settlement__c settl2 = TestDataFactory.createSettlement('testSettlement2');
        insert settl2;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;

        Supplier_in_Settlement__c supp2 = TestDataFactory.createSupplierInSettlement('testSupp2', acc1.Id, settl2.Id, 'AECIL');
        insert supp2;
        
        Supplier_Application__c supplApp = new Supplier_Application__c(Request_Type__c = 'Mobility', 
                                                                       Application_Contact_Reference__c = cont.Id, 
                                                                       Supplier__c = acc1.Id, 
                                                                       Request_Date__c = System.now(), 
                                                                       Supplier_in_Settlement__c = supp1.Id);
        insert supplApp;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;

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
        insert new List<Meter__c>{meter, meter2};

        Case cs1 = TestDataFactory.createCase('In Process', today.addMonths(2).toStartOfMonth());
        cs1.Comments__c = 'TestCase1';
        cs1.Customer_Contract__c = contr1.Id;
        cs1.Contact_Id__c = cont.ID__c;
        cs1.Contact_First_Name__c = cont.FirstName;
        cs1.Contact_Last_Name__c = cont.LastName;
        cs1.Contact_Mobile_Phone__c = cont.MobilePhone;
        cs1.Contact_Email__c = cont.Email;
        cs1.Contract_Number__c = '12345678910';
        cs1.Identification_Number__c = '233125483';
        cs1.Supplier_Application__c = supplApp.Id;
        cs1.Supplier_in_Settlement__c = supp2.Id;
        cs1.StatusReason__c = null;
        cs1.RecordTypeId = mobilityRecordTypeId;

        Case cs2 = cs1.clone();
        cs2.Comments__c = 'TestCase2';
        cs2.S3_Succeeded__c = false;
        cs2.StatusReason__c = 'Data Submitted Successfully';
        insert new List<Case>{cs1, cs2};
        
        Datetime yesterday = Datetime.now().addDays(-1);
		Test.setCreatedDate(cs2.Id, yesterday);

        Request_Per_Meter__c reqPerMeter1 = new Request_Per_Meter__c();
        reqPerMeter1.Name = '111222333444';
        reqPerMeter1.Meter__c = meter.Id;
        reqPerMeter1.Request__c = cs1.Id;
        reqPerMeter1.Status__c = 'In Process';

        Request_Per_Meter__c reqPerMeter2 = reqPerMeter1.clone();
        reqPerMeter2.Name = '222333444555';
        reqPerMeter2.Meter__c = meter2.Id;
        reqPerMeter2.Request__c = cs2.Id;
        insert new List<Request_Per_Meter__c>{reqPerMeter1, reqPerMeter2};
    }

    @isTest
    public static void RerunS2ofRequestsTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        Id apexJobId = System.enqueueJob(new RerunStuckRequestsForInterfaces_Queue('RerunS2ofRequests'));
        Test.stopTest();

        List<Request_Per_Meter__c> rPMForAssertList = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = '111222333444'];
        List<Case> caseForAssertList = [SELECT Id, Status, StatusReason__c, Last_S2_Run__c FROM Case WHERE Comments__c = 'TestCase1'];
        System.debug('1@#rPMForAssertList==> ' + rPMForAssertList);
        System.debug('1@#caseForAssertList==> ' + caseForAssertList);
        Assert.areEqual('In Process', caseForAssertList[0].Status, 'case status wasn\'t updated.');
        Assert.areEqual('New', rPMForAssertList[0].Status__c, 'RPM status wasn\'t updated.');
    }

    @isTest
    public static void ReqStuckDataSubmittedSuccessfullyTest() {
        makeEdditionalDataForSetup();
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        Id apexJobId = System.enqueueJob(new RerunStuckRequestsForInterfaces_Queue('ReqStuckDataSubmittedSuccessfully'));
        Test.stopTest();

        List<Request_Per_Meter__c> rPMForAssertList = [SELECT Id, Status__c FROM Request_Per_Meter__c WHERE Name = '222333444555'];
        List<Case> caseForAssertList = [SELECT Id, Status, StatusReason__c, Last_S2_Run__c FROM Case WHERE Comments__c = 'TestCase2'];
        System.debug('2@#rPMForAssertList==> ' + rPMForAssertList);
        System.debug('2@#caseForAssertList==> ' + caseForAssertList);
        Assert.areEqual('In Process', caseForAssertList[0].Status, 'case status wasn\'t updated.');
        Assert.areEqual('New', rPMForAssertList[0].Status__c, 'RPM status wasn\'t updated.');
    }
}