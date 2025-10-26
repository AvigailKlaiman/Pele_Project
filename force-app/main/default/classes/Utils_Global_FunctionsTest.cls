@isTest
public with sharing class Utils_Global_FunctionsTest {

    @TestSetup
    static void makeData() {
        Id profileId = [SELECT Id FROM Profile WHERE Name = 'Custom Community User'].Id;
        
        Account endCustomer = TestDataFactory.createAccount('Business', 'TestAcc', 'Test');
        endCustomer.ID_BN__c = '123456789';
        insert endCustomer;

        Account supplierAcct = TestDataFactory.createBusinessAccount('Supplier', 'TestAccTest', 'TestAcc', '987654321');
        insert supplierAcct;

        Contact supplierCon = TestDataFactory.createContact(supplierAcct.Id, '854698521');
        supplierCon.Noga_Username__c = 'noga@noemail.com';
        supplierCon.Portal_User__c = true;
        insert supplierCon;
    }
    
    @isTest
    static void makeEdditionalDataForSetup() {
        Id mobilityRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Mobility').getRecordTypeId();
        Account supplierAcct = [SELECT Id FROM Account WHERE Name = 'TestAccTest TestAcc'];

        Contract__c customerContract = new Contract__c();
        customerContract.Name = 'RYFH-34521';
        customerContract.Status__c = 'Active';
        insert customerContract;

        Settlement__c settlement = new Settlement__c();
        settlement.Name = 'testSettlement';
        settlement.StartDate__c = Date.today();
        settlement.EndDate__c = Date.today().addYears(9);
        settlement.Private_Limit__c = 20;
        settlement.Business_Limit__c = 20;
        insert settlement;
        
        Supplier_in_Settlement__c supInSet = new Supplier_in_Settlement__c();
        supInSet.Settlement__c = settlement.Id;
        supInSet.Supplier__c = supplierAcct.Id;
        supInSet.Hanam_ID__c = 'RYFH';
        insert supInSet;

        Meter__c meter = TestDataFactory.createMeter(customerContract.Id, 'meter');
        meter.Meter_Type__c = 'PV';
        meter.MeterSettlementType__c = '195';
        insert meter;

        Case cas = TestDataFactory.createCase('In Process', Date.today());
        cas.Contact_Email__c = 'dif12234@mail.com';
        cas.Customer_Contract__c = customerContract.Id;
        cas.RecordTypeId = mobilityRecordTypeId;
        cas.StatusReason__c = 'After Approved Power of Attorney';
        cas.Consumer_Type__c = 'Home';
        cas.Supplier_in_Settlement__c = supInSet.Id;

        Case cas1 = cas.clone();
        cas1.Comments__c = 'cas1';
        cas1.Status = 'In Review';
        cas1.StatusReason__c = 'At Least One Meter is being Set Up in IEC Systems';
        insert new List<Case>{cas, cas1};

        Request_Per_Meter__c rpm1 = new Request_Per_Meter__c(
            Name = 'rpm1',
            Request__c = cas1.Id,
            Status__c = 'Pending Approval',
            MeterSettlementType__c = '195');
        
        Request_Per_Meter__c rpm2 = rpm1.clone();
        rpm2.Name = 'rpm2';
        rpm2.Request__c = cas1.Id;
        rpm2.Meter__c = meter.Id;
        insert new List<Request_Per_Meter__c>{rpm1, rpm2};
    }

    @isTest static void dmlOnObjectListTest() {
        makeEdditionalDataForSetup();
        List<Account> accListToupdate = new List<Account>();
        for(Account acc : [SELECT Id FROM Account]){
            acc.phone = '0504888888';
            accListToupdate.add(acc);
        }
        Utils_Global_Functions.dmlOnObjectList(accListToupdate, 'Account', 'update');
        List<Account> accList = [SELECT Id, Name FROM Account WHERE phone = '0504888888'];
        System.assert(accList.size() == 2);
    }

    @isTest static void dmlOnObjectListInsertTest() {
        makeEdditionalDataForSetup();
        Account supplierAcct = TestDataFactory.createAccount('Supplier', 'TestAccTest', 'TestAcc');
        List<Account> accListToupdate = new List<Account>{supplierAcct};
        Utils_Global_Functions.dmlOnObjectList(accListToupdate, 'Account', 'insert');
        List<Account> accList = [SELECT Id, Name FROM Account];
        System.assert(accList.size() == 2);
    }

    @isTest static void dmlOnObjectListWithLogTest() {
        makeEdditionalDataForSetup();
        Account supplierAcct = TestDataFactory.createAccount('Supplier', 'TestAccTest', 'TestAcc');
        List<Account> accListToInsert = new List<Account>{supplierAcct};
        Utils_Global_Functions.dmlOnObjectListWithLog(accListToInsert, 'Account', 'insert', 'Apex class name', 'Batch');
        List<Account> accList = [SELECT Id, Name FROM Account];
        System.assert(accList.size() == 2);
    }

    @isTest static void dmlOnObjectListWithLogFailTest() {
        makeEdditionalDataForSetup();
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact supplierCon = TestDataFactory.createContact(acc.Id, '854698521');
        List<Contact> contListToInsert = new List<Contact>{supplierCon};
        try{
          Utils_Global_Functions.dmlOnObjectListWithLog(contListToInsert, 'Contact', 'insert', 'Apex class name', 'Batch');  
        } catch (Exception e) {}
        
        List<Contact> accList = [SELECT Id, Name FROM Contact];
        System.assert(accList.size() == 1);
    }
        
    @isTest static void insertLogWebServiceTest(){
        makeEdditionalDataForSetup();
        Utils_Global_Functions.insertLogWebService('errorDesc', 'Error', 'webServiceName', 'serviceEndpiont', 'serviceName', 'requestBody');
        Custom_Log__c cl = [SELECT Id, FROM_Source__c FROM Custom_Log__c LIMIT 1];
        //System.assert(cl.FROM_Source__c == 'webServiceName');
    }
    
    @isTest static void insertLogCalloutTest(){
        makeEdditionalDataForSetup();
        Utils_Global_Functions.insertLogCallout('errorDesc', 'Error', 'serviceName', 'res', 'req', 'http://sap.com/xi/WebService');
        Custom_Log__c cl = [SELECT Id, From_Source__c FROM Custom_Log__c LIMIT 1];
        //System.assert(cl.FROM_Source__c == 'serviceName');
    }
    
    @isTest static void insertListLogCalloutTest(){
        makeEdditionalDataForSetup();
        List<ShovalUpdateDataBatch.ErrorData> listLogCallOutToInsert = new List<ShovalUpdateDataBatch.ErrorData>();
        ShovalUpdateDataBatch.ErrorData errorData = new ShovalUpdateDataBatch.ErrorData();
        errorData.message = 'errorDesc'; 
        errorData.messageType = 'Error';
        errorData.webServiceName = 'serviceName'; 
        errorData.res = 'res'; 
        errorData.req = 'req';
        errorData.serviceEndpoint = 'http://sap.com/xi/WebService';
        listLogCallOutToInsert.add(errorData);
        Test.startTest();
        Utils_Global_Functions.insertListLogCallout(listLogCallOutToInsert);
        Test.stopTest();
        
        Custom_Log__c cl = [SELECT Id, Message_Type__c FROM Custom_Log__c WHERE Message_Type__c = 'Error' LIMIT 1];
        System.assert(cl != null);
    }

    @isTest static void generateRandomKeyTest() {
        makeEdditionalDataForSetup();
        String randomKey = Utils_Global_Functions.generateRandomKey(5);
        System.assert(randomKey != '');
    }

    @isTest static void generateRandomNumberTest() {
        makeEdditionalDataForSetup();
        String randomNum = Utils_Global_Functions.generateRandomNumber(5);
        System.assert(randomNum != '');
    }

    @isTest static void insertLogTriggerTest() {
        makeEdditionalDataForSetup();
        Utils_Global_Functions.insertLogTrigger('Some Exception', 'SomeTriggername');
        Custom_Log__c cl = [SELECT Id, FROM_Source__c FROM Custom_Log__c LIMIT 1];
        //System.assert(cl.FROM_Source__c == 'SomeTriggername');
    } 

    @isTest static void CreateQueueTest(){
        makeEdditionalDataForSetup();
        List<sObject> objList = (List<sObject>)[SELECT Id, Supplier__c FROM Case LIMIT 1];
        Utils_Global_Functions.assginOwnerQueueUtils(objList);
    }

    @isTest static void requestsUpdateForFlowToCodeUtilsTest(){
        makeEdditionalDataForSetup();
        List<Case> caseList = [SELECT Id, Comments__c FROM Case WHERE Comments__c = 'cas1' LIMIT 1];
        
        Test.setMock(WebServiceMock.class, new ShovalUpdateDataMock());
        Test.startTest();
        Utils_Global_Functions.requestsUpdateForFlowToCodeUtils(caseList, 'UtilsTest');
        Test.stopTest();

        Set<String> casesNamesSet = new Set<String>{'cas1'};
        Set<String> rpmNamesSet = new Set<String>{'rpm1', 'rpm2'};
        Map<String, Case> caseNameToCaseMap = new Map<String, Case>();
        Map<String, Request_Per_Meter__c> rpmNameToRpmMap = new Map<String, Request_Per_Meter__c>();

        for (Case cs : [SELECT LastModifiedDate, Comments__c, Last_S2_Run__c FROM Case WHERE Comments__c IN: casesNamesSet]) {
            caseNameToCaseMap.put(cs.Comments__c, cs);
        }
        for (Request_Per_Meter__c rpm : [SELECT LastModifiedDate, Status__c, Status_Reason__c, Name FROM Request_Per_Meter__c WHERE Name IN: rpmNamesSet]) {
            rpmNameToRpmMap.put(rpm.Name, rpm);
        }

        Assert.areEqual(Date.today(), caseNameToCaseMap.get('cas1').LastModifiedDate.Date());

        Assert.areEqual('New', rpmNameToRpmMap.get('rpm1').Status__c);
        Assert.areEqual('Pending Approval', rpmNameToRpmMap.get('rpm2').Status__c);
    }
}