@isTest
public with sharing class ReevaluationAuthorizedContact_QueueTest {

    @TestSetup
    static void Setup(){
        Id InformationRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Information').getRecordTypeId();

        Account acc1 = TestDataFactory.createAccount('Supplier', 'TestAccFirst1', 'TestAccLast1');
        acc1.ID_BN__c = 'S123456789';
        
        Account customer = TestDataFactory.createAccount('Private', 'TestCustomer', 'TestLastName');
        customer.ID_BN__c = '225254549';
        insert new List<Account>{acc1, customer};

        Settlement__c settl = TestDataFactory.createSettlement('testSettlement');
        insert settl;

        Supplier_in_Settlement__c supp1 = TestDataFactory.createSupplierInSettlement('testSupp1', acc1.Id, settl.Id, 'IECIL');
        insert supp1;
        
        Contract__c contr1 = TestDataFactory.createCustomContract('12345678910', supp1.Id);
        insert contr1;
       
        Contact cont = TestDataFactory.createContact(acc1.Id,'854698521');
        cont.Noga_Username__c = 'test@test11.com';
        cont.Role__c = 'Staff';
        cont.MobilePhone = '0548351182';
        cont.AuthorizedSignature__c = true;
        insert cont;

        Power_of_Attorney__c pofatt = new Power_of_Attorney__c (Supplier__c = acc1.Id, Name = '16579684');
        pofatt.Last_Date_to_Sign__c = Date.today();
        insert pofatt;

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
        meter2.Meter_Type__c = 'PV';
        meter2.Meter_Code__c = '1234';
        meter2.ShortNumber__c = '12345678';
        insert new List<Meter__c>{meter, meter2};

        Case cs1 = TestDataFactory.createCase('Close', System.Date.today());
        cs1.StatusReason__c = 'Supplier Contact not Authorized Signatory';
        cs1.Contract_Number__c = '12345678910';
        cs1.Contact_Id__c = '854698521';
        cs1.Contact_First_Name__c = 'Mike';
        cs1.Contact_Last_Name__c = 'Jacks';
        cs1.Contact_Mobile_Phone__c = '0548351182';
        cs1.Identification_Number__c = '225254549';
        cs1.Customer_Contract__c = contr1.Id;
        cs1.RecordTypeId = InformationRecordTypeId;
        cs1.SupplierDeclaration__c = true;
        cs1.ContactId = cont.Id;
        cs1.Power_of_Attorney__c = pofatt.Id;
        insert cs1;

        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c();
        rpm1.Name = 'rpm1';
        rpm1.Meter__c = meter.Id;
        rpm1.Request__c = cs1.Id;
        
        Request_Per_Meter__c rpm2 = rpm1.clone();
        rpm2.Name = 'rpm2';
        rpm2.Meter__c = meter2.Id;
        rpm2.Request__c = cs1.Id;
        insert new List<Request_Per_Meter__c>{rpm1, rpm2};
    }

    @isTest
    public static void ReevaluationAuthorizedContact() {
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        System.enqueueJob(new ReevaluationAuthorizedContact_Queue());
        String jobId = System.schedule('Reevaluation Authorized Contact Test', '0 10 15 * * ?', new ReevaluationAuthorizedContact_Sched());
        Test.stopTest();
        
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm2'};
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();
        
        List<Case> caseForAssertList = [SELECT Id, LastModifiedDate, Status, Requested_Mobility_Date__c, Supplier_in_Settlement__c, StatusReason__c FROM Case LIMIT 1];

        for (Request_Per_Meter__c rpm : [SELECT Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }

        System.assertEquals(Date.today(), caseForAssertList[0].LastModifiedDate.Date());

        System.assertEquals(null, rpmNameToRpmMap.get('rpm1').Status_Reason__c);
        System.assertEquals('Pending Approval', rpmNameToRpmMap.get('rpm2').Status_Reason__c);
    }
}