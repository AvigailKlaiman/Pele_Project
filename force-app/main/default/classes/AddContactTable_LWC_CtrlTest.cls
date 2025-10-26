@isTest
public with sharing class AddContactTable_LWC_CtrlTest {

    @TestSetup
    static void setup(){
        Account acct = TestDataFactory.createAccount('Supplier', 'TestAcc', 'Test');
        acct.ID_BN__c = '515654785';
        insert acct;
        
        Contact cont = TestDataFactory.createContact(acct.Id,'854698521');//, 'firstnametest', 'lastnametest'
        Contact cont2 = TestDataFactory.createContact(acct.Id,'854698522');//, 'firstnametest1', 'lastnametest1'
        insert new List<Contact>{cont, cont2};
    }

    @isTest private static void checkIfContactsExistsByEmailTest(){
        List<String> emailslist = new List<String>{'test854698521@test.com', 'test854698522@test.com'};

        Test.startTest();
            List<String> strList = AddContactTable_LWC_Ctrl.checkIfContactsExistsByEmail(emailslist);
        Test.stopTest();

        System.assertEquals(strList.size(), 2);
    }

    @isTest private static void checkIfContactsExistsByAccNumTest(){
        List<String> contNumList = new List<String>{'854698521', '854698522'};

        Test.startTest();
            List<String> strList = AddContactTable_LWC_Ctrl.checkIfContactsExistsByAccNum(contNumList);
        Test.stopTest();

        System.assertEquals(strList.size(), 2);
    }

    @isTest private static void getPickListValuesTest(){
        Test.startTest();
        Map<String, String> pickListMap = AddContactTable_LWC_Ctrl.getPickListValues('Contact', 'TypeID__c');
        Test.stopTest();

        System.assertEquals(pickListMap.isEmpty(), false);
    }

    @isTest private static void createCustomersTest(){
        Map<String, Object> customer = new Map<String, Object>{
            'IDType' => 'checkWorkOrders', 
            'IDNum' => '854698528',
            'Email' => 'mail787@mail.com',
            'FirstName' => 'FirstTSETName',
            'LastName' => 'LastTESTName',
            'Phone' => '088555885',
            'MobilePhone' => '0501445217',
            'Fax' => '088545887',
            'Role' => 'some Role',
            'MailinApproved' => 'true',
            'PortalUser' => 'false'};

        List<Object> customerList = new List<Object>{customer};
        List<Object> customerEmptyList = new List<Object>{};
        String customersList = JSON.serialize(customerList);
        String customersEmptyList = JSON.serialize(customerEmptyList);
        Id accId = [SELECT Id FROM Account LIMIT 1].Id;
        Test.startTest();
            AddContactTable_LWC_Ctrl.createCustomers(accId, customersList);
            AddContactTable_LWC_Ctrl.createCustomers(accId, customersEmptyList);
        Test.stopTest();
    }
}